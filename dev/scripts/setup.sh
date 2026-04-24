#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APPS_DIR="$SCRIPT_DIR/../../apps"

cd "$SCRIPT_DIR/../docker"

echo -e "\033[0;32mSetting up nestjs-svelte-version-tracker...\033[0m"

# Dockerコンテナビルド&pnpm依存関係のインストール
docker compose build
docker compose run --rm nestjs-svelte-version-tracker pnpm install

# 各アプリケーションの.envファイルを作成
for app_dir in $(find $APPS_DIR -maxdepth 1 -type d -exec test -e "{}/.env.example" \; -print); do
  if [ -e "$app_dir/.env" ]; then
    echo -e "\033[0;33m.env file already exists in $app_dir. Skipping...\033[0m"
  else
    cp $app_dir/.env.example $app_dir/.env
    echo -e "\033[0;32m.env file created in $app_dir.\033[0m"
  fi
done

# マイグレーション実行（コメントアウト）
# docker compose run --rm -w /app/apps/server nestjs-svelte-version-tracker pnpm prisma migrate deploy
# docker compose run --rm -w /app/apps/server nestjs-svelte-version-tracker pnpm prisma generate

# DB停止
docker compose stop db

echo -e "\033[0;32mSetup completed successfully.\033[0m"
echo "Next step: \"make start\""
