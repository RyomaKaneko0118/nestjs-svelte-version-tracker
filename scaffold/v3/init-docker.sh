#!/bin/bash
set -e

# 引数チェック
if [ -z "$1" ]; then
  echo "Usage: ./bin/init-docker.sh <app-name>"
  echo "Example: ./bin/init-docker.sh my-awesome-app"
  exit 1
fi

APP_NAME="$1"
# ハイフンをアンダースコアに変換（DB名用）
APP_NAME_UNDERSCORE="${APP_NAME//-/_}"

echo "Creating Docker environment for: $APP_NAME"

# ディレクトリ作成
mkdir -p dev/docker/db
mkdir -p dev/docker/nginx
mkdir -p dev/scripts

# ===================
# Step 4: Docker環境
# ===================

# MySQL設定ファイル
cat << 'EOF' > dev/docker/db/my.cnf
[mysqld]
character-set-server=utf8mb4
collation-server=utf8mb4_bin
default_authentication_plugin=mysql_native_password

[client]
default-character-set=utf8mb4
EOF

# Nginx設定ファイル
cat << EOF > dev/docker/nginx/nginx.conf
user nginx;
worker_processes auto;
error_log /var/log/nginx/error.log warn;
pid /var/run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    log_format main '\$remote_addr - \$remote_user [\$time_local] "\$request" '
                    '\$status \$body_bytes_sent "\$http_referer" '
                    '"\$http_user_agent" "\$http_x_forwarded_for"';

    access_log /var/log/nginx/access.log main;

    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;
    client_max_body_size 20M;

    gzip on;
    gzip_disable "msie6";
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript
               application/json application/javascript application/xml+rss
               application/rss+xml font/truetype font/opentype
               application/vnd.ms-fontobject image/svg+xml;

    # HTTP -> HTTPS リダイレクト
    server {
        listen 80;
        server_name localhost;
        return 301 https://\$host\$request_uri;
    }

    # リバースプロキシ用の設定
    upstream sveltekit_backend {
        server ${APP_NAME}:3444;
    }

    # HTTPS サーバー
    server {
        listen 443 ssl http2;
        server_name localhost;

        ssl_certificate /etc/nginx/ssl/server.crt;
        ssl_certificate_key /etc/nginx/ssl/server.key;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;
        ssl_prefer_server_ciphers on;

        # SvelteKit開発サーバーへのリバースプロキシ
        location / {
            proxy_pass http://sveltekit_backend;
            proxy_http_version 1.1;

            # WebSocket対応（HMR用）
            proxy_set_header Upgrade \$http_upgrade;
            proxy_set_header Connection "upgrade";

            # プロキシヘッダー
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;
            proxy_set_header X-Forwarded-Host \$host;
            proxy_set_header X-Forwarded-Port \$server_port;

            # タイムアウト設定
            proxy_connect_timeout 60s;
            proxy_send_timeout 60s;
            proxy_read_timeout 60s;

            # バッファリング無効（開発環境用）
            proxy_buffering off;
        }

        # セキュリティヘッダー
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header X-XSS-Protection "1; mode=block" always;
        add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    }
}
EOF

# Dockerfile
cat << 'EOF' > dev/docker/Dockerfile
FROM node:24.12.0-slim

# 必要なパッケージをインストール
# - procps: NestJS ホットリロード用（ファイル監視に必要）
# - openssl: Prisma Client 用
RUN apt-get update -qq && apt-get install -y \
    procps \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# pnpm を有効化
RUN corepack enable && corepack prepare pnpm@10.26.1 --activate \
    && pnpm config set store-dir /tmp/pnpm/store

WORKDIR /app
EOF

# docker-compose.yml
cat << EOF > dev/docker/docker-compose.yml
name: ${APP_NAME}

# 共通設定（YAML アンカー）
x-root: &root
  build:
    context: ../..
    dockerfile: dev/docker/Dockerfile
  volumes:
    - ../..:/app
  environment:
    TZ: Asia/Tokyo

services:
  # ===================
  # 開発ツール
  # ===================
  prisma-studio:
    container_name: ${APP_NAME}-prisma-studio
    <<: *root
    working_dir: /app/apps/server
    command: pnpm prisma studio --port 5555 --browser none
    depends_on:
      - db
    ports:
      - "5555:5555"

  # ===================
  # インフラ
  # ===================
  nginx:
    container_name: ${APP_NAME}-nginx
    image: nginx:alpine
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/ssl:/etc/nginx/ssl:ro
    ports:
      - "80:80"
      - "443:443"
    depends_on:
      - ${APP_NAME}
    restart: unless-stopped

  db:
    container_name: ${APP_NAME}-db
    image: mysql:8.0
    platform: linux/x86_64
    volumes:
      - ./db/my.cnf:/etc/mysql/conf.d/my.cnf
      - ./db/data:/var/lib/mysql
    environment:
      MYSQL_DATABASE: ${APP_NAME_UNDERSCORE}
      MYSQL_USER: admin
      MYSQL_PASSWORD: password
      MYSQL_ROOT_PASSWORD: password
      TZ: Asia/Tokyo
    ports:
      - "3307:3306"
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5

  # ===================
  # アプリケーション
  # ===================
  ${APP_NAME}:
    container_name: ${APP_NAME}
    <<: *root
    command: pnpm dev
    tty: true
    stdin_open: true
    depends_on:
      db:
        condition: service_healthy
    ports:
      - "3444:3444"
      - "4000:4000"
EOF

# ===================
# Step 5: セットアップスクリプト
# ===================

# setup.sh
cat << EOF > dev/scripts/setup.sh
#!/bin/bash

set -e

SCRIPT_DIR="\$(cd "\$(dirname "\$0")" && pwd)"
APPS_DIR="\$SCRIPT_DIR/../../apps"

cd "\$SCRIPT_DIR/../docker"

echo -e "\033[0;32mSetting up ${APP_NAME}...\033[0m"

# Dockerコンテナビルド&pnpm依存関係のインストール
docker compose build
docker compose run --rm ${APP_NAME} pnpm install

# 各アプリケーションの.envファイルを作成
for app_dir in \$(find \$APPS_DIR -maxdepth 1 -type d -exec test -e "{}/.env.example" \; -print); do
  if [ -e "\$app_dir/.env" ]; then
    echo -e "\033[0;33m.env file already exists in \$app_dir. Skipping...\033[0m"
  else
    cp \$app_dir/.env.example \$app_dir/.env
    echo -e "\033[0;32m.env file created in \$app_dir.\033[0m"
  fi
done

# マイグレーション実行（コメントアウト）
# docker compose run --rm -w /app/apps/server ${APP_NAME} pnpm prisma migrate deploy
# docker compose run --rm -w /app/apps/server ${APP_NAME} pnpm prisma generate

# DB停止
docker compose stop db

echo -e "\033[0;32mSetup completed successfully.\033[0m"
echo "Next step: \"make start\""
EOF
chmod +x dev/scripts/setup.sh

# generate-ssl.sh
cat << 'EOF' > dev/scripts/generate-ssl.sh
#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SSL_DIR="$SCRIPT_DIR/../docker/nginx/ssl"

mkdir -p "$SSL_DIR"

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "$SSL_DIR/server.key" \
  -out "$SSL_DIR/server.crt" \
  -subj "/C=JP/ST=Tokyo/L=Tokyo/O=Development/OU=IT/CN=localhost"

echo "SSL証明書が生成されました:"
echo "  証明書: $SSL_DIR/server.crt"
echo "  秘密鍵: $SSL_DIR/server.key"
echo ""
echo "注意: これは開発環境用の自己署名証明書です。"
echo "ブラウザでアクセスする際は、セキュリティ警告が表示されます。"
EOF
chmod +x dev/scripts/generate-ssl.sh

# Makefile
cat << EOF > dev/Makefile
.PHONY: setup start stop shell logs reinit-migration

MAKEFLAGS += -s

COMPOSE := docker compose -f docker/docker-compose.yml
ARGS := \$(wordlist 2,\$(words \$(MAKECMDGOALS)),\$(MAKECMDGOALS))
\$(eval \$(ARGS):;@:)
SERVICE := \$(or \$(word 1,\$(ARGS)),${APP_NAME})

setup:
	./scripts/setup.sh

start:
	\$(COMPOSE) up -d

stop:
	\$(COMPOSE) stop

down:
	\$(COMPOSE) down

shell:
	\$(COMPOSE) run --rm ${APP_NAME} bash

logs:
	\$(COMPOSE) logs -f --tail=500

reinit-migration:
	\$(COMPOSE) run --rm ${APP_NAME} dev/scripts/reinit_migration.sh

ps:
	\$(COMPOSE) ps

attach:
ifeq (\$(ARGS),nginx)
	@echo "Not supported: Use 'make attach-nginx' instead."
	@exit 1
else
	\$(COMPOSE) exec \$(SERVICE) bash
endif

attach-nginx:
	\$(COMPOSE) exec nginx sh

generate-ssl:
	./scripts/generate-ssl.sh
EOF

# .gitignore に SSL と DB データを追加（ルートの .gitignore を更新）
if ! grep -q "dev/docker/nginx/ssl" .gitignore 2>/dev/null; then
  cat << 'EOF' >> .gitignore

# SSL certificates
dev/docker/nginx/ssl/
EOF
fi

echo ""
echo "✅ Created Docker environment for: $APP_NAME"
echo ""
echo "Structure:"
echo "  dev/"
echo "  ├── docker/"
echo "  │   ├── db/my.cnf"
echo "  │   ├── nginx/nginx.conf"
echo "  │   ├── Dockerfile"
echo "  │   └── docker-compose.yml"
echo "  ├── scripts/"
echo "  │   ├── setup.sh"
echo "  │   └── generate-ssl.sh"
echo "  └── Makefile"
echo ""
echo "Next steps:"
echo "  1. cd dev && make generate-ssl"
echo "  2. make setup"
echo "  3. make start"
