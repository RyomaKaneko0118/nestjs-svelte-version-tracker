#!/bin/bash

set -e

# 引数チェック
if [ -z "$1" ]; then
  echo "Usage: ./scaffold/v1/init-all.sh <app-name> [author]"
  echo "Example: ./scaffold/v1/init-all.sh my-awesome-app your-name"
  echo ""
  echo "This script will:"
  echo "  1. Initialize turbo structure"
  echo "  2. Create SvelteKit client (apps/client)"
  echo "  3. Create NestJS server (apps/server)"
  echo "  4. Setup Docker environment (dev/)"
  echo "  5. Install dependencies"
  echo "  6. Generate SSL certificates"
  echo "  7. Run initial setup"
  exit 1
fi

APP_NAME="$1"
AUTHOR="${2:-your-name}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo "========================================="
echo "Starting full stack turbo setup"
echo "========================================="
echo "App name: $APP_NAME"
echo "Author: $AUTHOR"
echo "Root directory: $ROOT_DIR"
echo ""

# 現在のディレクトリをルートに移動
cd "$ROOT_DIR"

# ========================================
# Step 1: Initialize turbo
# ========================================
echo "========================================="
echo "Step 1/7: Initializing turbo"
echo "========================================="
"$SCRIPT_DIR/init-turbo.sh" "$APP_NAME" "$AUTHOR"

# ========================================
# Step 2: Create SvelteKit client
# ========================================
echo ""
echo "========================================="
echo "Step 2/7: Creating SvelteKit client"
echo "========================================="
"$SCRIPT_DIR/init-client.sh" "$APP_NAME" "$AUTHOR"

# ルートに戻る
cd "$ROOT_DIR"

# ========================================
# option: Initialize grabcss with SvelteKit
# ========================================
echo ""
echo "========================================="
echo "Step 2/7: Initializing grabcss with SvelteKit"
echo "========================================="
"$SCRIPT_DIR/init-grabcss.sh" "$APP_NAME" "$AUTHOR"

# ルートに戻る
cd "$ROOT_DIR"

# ========================================
# Step 3: Create NestJS server
# ========================================
echo ""
echo "========================================="
echo "Step 3/7: Creating NestJS server"
echo "========================================="
"$SCRIPT_DIR/init-server.sh" "$APP_NAME" "$AUTHOR"

# ルートに戻る
cd "$ROOT_DIR"

# ========================================
# Step 4: Setup Docker environment
# ========================================
echo ""
echo "========================================="
echo "Step 4/7: Setting up Docker environment"
echo "========================================="
"$SCRIPT_DIR/init-docker.sh" "$APP_NAME"

# ========================================
# Step 5: Install dependencies
# ========================================
echo ""
echo "========================================="
echo "Step 5/7: Installing dependencies"
echo "========================================="
cd "$ROOT_DIR"
pnpm install

# ========================================
# Step 6: Generate SSL certificates
# ========================================
echo ""
echo "========================================="
echo "Step 6/7: Generating SSL certificates"
echo "========================================="
cd "$ROOT_DIR/dev"
./scripts/generate-ssl.sh

# ========================================
# Step 7: Run Docker setup
# ========================================
echo ""
echo "========================================="
echo "Step 7/7: Running Docker setup"
echo "========================================="
make setup

# ========================================
# 完了メッセージ
# ========================================
echo ""
echo "========================================="
echo "✅ Setup completed successfully!"
echo "========================================="
echo ""
echo "Project structure:"
echo "  $ROOT_DIR/"
echo "  ├── apps/"
echo "  │   ├── client/        (SvelteKit)"
echo "  │   └── server/        (NestJS)"
echo "  ├── dev/"
echo "  │   ├── docker/        (Docker configs)"
echo "  │   ├── scripts/       (Setup scripts)"
echo "  │   └── Makefile"
echo "  ├── package.json"
echo "  ├── pnpm-workspace.yaml"
echo "  └── turbo.json"
echo ""
echo "To start development:"
echo "  cd dev"
echo "  make start"
echo ""
echo "Services will be available at:"
echo "  - HTTPS: https://localhost (via Nginx)"
echo "  - Client: http://localhost:3444 (SvelteKit)"
echo "  - Server: http://localhost:4000 (NestJS/GraphQL)"
echo "  - Prisma Studio: http://localhost:5555"
echo "  - MySQL: localhost:3307"
echo ""
echo "Useful commands:"
echo "  cd dev && make start   - Start all services"
echo "  cd dev && make stop    - Stop all services"
echo "  cd dev && make logs    - View logs"
echo "  cd dev && make shell   - Enter container shell"
echo "  cd dev && make ps      - Show running containers"
echo ""
