#!/bin/bash
set -e

# 引数チェック
if [ -z "$1" ]; then
  echo "Usage: ./bin/init-client.sh <app-name> [author]"
  echo "Example: ./bin/init-client.sh my-awesome-app"
  exit 1
fi

APP_NAME="$1"
AUTHOR="${2:-your-name}"

echo "Creating SvelteKit client: apps/client"

# ディレクトリ作成
mkdir -p apps/client
cd apps/client

# SvelteKitプロジェクト作成（対話形式）
pnpm dlx sv create .

# .gitignore
cat << 'EOF' > .gitignore
node_modules

# Output
.output
.vercel
.netlify
.wrangler
/.svelte-kit
/build

# OS
.DS_Store
Thumbs.db

# Env
.env
.env.*
!.env.example
!.env.test

# Vite
vite.config.js.timestamp-*
vite.config.ts.timestamp-*
EOF

# .env.example
cat << 'EOF' > .env.example
NODE_ENV=development

# Public（クライアント側で参照可能）
PUBLIC_TITLE=アプリ名
PUBLIC_API_URL=http://localhost:4000
PUBLIC_SESSION_COOKIE_NAME=app-name-session

# Private（サーバー側のみ）
HTTP_SERVER_PORT=3444
EOF

# package.json を上書き
cat << EOF > package.json
{
  "name": "${APP_NAME}-client",
  "author": "${AUTHOR}",
  "private": true,
  "license": "UNLICENSED",
  "version": "0.0.1",
  "packageManager": "pnpm@10.26.1",
  "type": "module",
  "scripts": {
    "dev": "vite dev",
    "build": "vite build",
    "prepare": "svelte-kit sync || echo ''",
    "check": "svelte-kit sync && svelte-check --tsconfig ./tsconfig.json",
    "format": "prettier --write .",
    "lint": "prettier --check . && eslint .",
    "test": "echo 'TODO: implement test'",
    "graphql:codegen": "graphql-codegen --config src/lib/api/graphql/graphql.codegen.ts"
  },
  "devDependencies": {
    "@eslint/compat": "^1.2.5",
    "@eslint/js": "^9.22.0",
    "@graphql-codegen/cli": "^6.0.0",
    "@graphql-codegen/client-preset": "^5.0.2",
    "@graphql-codegen/typescript": "^5.0.1",
    "@sveltejs/adapter-auto": "^6.0.0",
    "@sveltejs/adapter-node": "^5.4.0",
    "@sveltejs/kit": "^2.22.0",
    "@sveltejs/vite-plugin-svelte": "^6.0.0",
    "@types/js-cookie": "^3.0.6",
    "@types/node": "^22",
    "autoprefixer": "^10.4.21",
    "eslint": "^9.22.0",
    "eslint-config-prettier": "^10.0.1",
    "eslint-plugin-import": "^2.32.0",
    "eslint-plugin-svelte": "^3.0.0",
    "eslint-plugin-unused-imports": "^4.2.0",
    "globals": "^16.0.0",
    "prettier": "^3.4.2",
    "prettier-plugin-svelte": "^3.3.3",
    "svelte": "^5.0.0",
    "svelte-check": "^4.0.0",
    "typescript": "^5.0.0",
    "typescript-eslint": "^8.20.0",
    "vite": "^7.0.4"
  },
  "dependencies": {
    "@apollo/client": "^4.0.7",
    "@graphql-typed-document-node/core": "^3.2.0",
    "axios": "^1.12.2",
    "bowser": "^2.13.1",
    "dayjs": "^1.11.18",
    "grabcss": "^0.7.1",
    "graphql": "^16.11.0",
    "js-cookie": "^3.0.5",
    "sass-embedded": "^1.93.2",
    "svelte-dnd-action": "^0.9.65",
    "sveltekit-superforms": "^2.27.1",
    "yup": "^1.7.1",
    "yup-locale-ja": "^1.0.0"
  }
}
EOF

# adapter-auto を追加
pnpm add -D @sveltejs/adapter-auto

# vite.config.ts
cat << 'EOF' > vite.config.ts
import { sveltekit } from '@sveltejs/kit/vite'
import { defineConfig, loadEnv } from 'vite'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  return {
    plugins: [sveltekit()],
    server: {
      host: '0.0.0.0',
      port: Number(env.HTTP_SERVER_PORT)
    }
  }
})
EOF

# tsconfig.json
cat << 'EOF' > tsconfig.json
{
  "extends": "./.svelte-kit/tsconfig.json",
  "compilerOptions": {
    "allowJs": true,
    "checkJs": true,
    "esModuleInterop": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "skipLibCheck": true,
    "sourceMap": true,
    "strict": true,
    "moduleResolution": "bundler"
  }
}
EOF

echo ""
echo "✅ Created SvelteKit client: apps/client"
echo ""
echo "Files:"
ls -la
echo ""
echo "Next: cd ../.. && pnpm install"
