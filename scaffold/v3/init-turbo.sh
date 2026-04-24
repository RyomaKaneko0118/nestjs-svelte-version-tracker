#!/bin/bash

set -e

# 引数チェック
if [ -z "$1" ]; then
  echo "Usage: ./bin/init-turbo.sh <app-name> [author]"
  echo "Example: ./bin/init-turbo.sh my-awesome-app"
  exit 1
fi

APP_NAME="$1"
AUTHOR="${2:-your-name}"

echo "Initializing turbo: $APP_NAME"

# .gitignore
cat << 'EOF' > .gitignore
# Node modules and pnpm store
.pnpm-store
node_modules
pnpm-debug.log*

# OS generated files
.DS_Store
Thumbs.db

# Docker
/dev/docker/db/data

# Turborepo
.turbo
EOF

# .npmrc
echo "engine-strict=true" > .npmrc

# package.json
cat << EOF > package.json
{
  "name": "${APP_NAME}",
  "author": "${AUTHOR}",
  "private": true,
  "license": "UNLICENSED",
  "version": "0.0.1",
  "packageManager": "pnpm@10.33.0+sha512.10568bb4a6afb58c9eb3630da90cc9516417abebd3fabbe6739f0ae795728da1491e9db5a544c76ad8eb7570f5c4bb3d6c637b2cb41bfdcdb47fa823c8649319",
  "engines": {
    "node": "^24.12.0",
    "pnpm": "10.33.0",
    "npm": "please_use_pnpm_instead",
    "yarn": "please_use_pnpm_instead"
  },
  "scripts": {
    "dev": "turbo dev",
    "build": "turbo build",
    "lint": "turbo lint",
    "format": "turbo format",
    "test": "turbo test"
  },
  "devDependencies": {
    "turbo": "^2.6.3"
  },
  "pnpm": {
    "overrides": {
      "rollup": "npm:@rollup/wasm-node"
    },
    "supportedArchitectures": {
      "os": [
        "current",
        "darwin"
      ],
      "cpu": [
        "current"
      ]
    }
  }
}
EOF

# pnpm-workspace.yaml
cat << 'EOF' > pnpm-workspace.yaml
packages:
  - apps/*

onlyBuiltDependencies:
  - '@apollo/protobufjs'
  - '@nestjs/core'
  - '@prisma/engines'
  - bcrypt
  - esbuild
  - prisma
  - sharp
  - unrs-resolver
EOF

# turbo.json
cat << 'EOF' > turbo.json
{
  "$schema": "https://turbo.build/schema.json",
  "tasks": {
    "dev": {
      "cache": false,
      "persistent": true
    },
    "build": {
      "dependsOn": ["^build"],
      "outputs": ["dist/**", ".svelte-kit/**", "build/**"]
    },
    "lint": {},
    "format": {},
    "test": {
      "dependsOn": ["^build"]
    }
  }
}
EOF

# appsディレクトリ作成
mkdir -p apps

echo ""
echo "✅ Initialized turbo: $APP_NAME"
echo ""
echo "Files created:"
ls -la
echo ""
echo "Next: pnpm install"
