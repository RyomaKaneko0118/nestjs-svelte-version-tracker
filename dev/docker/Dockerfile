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
