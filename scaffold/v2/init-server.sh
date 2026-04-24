#!/bin/bash
set -e

# 引数チェック
if [ -z "$1" ]; then
  echo "Usage: ./bin/init-server.sh <app-name> [author]"
  echo "Example: ./bin/init-server.sh my-awesome-app"
  exit 1
fi

APP_NAME="$1"
# ハイフンをアンダースコアに変換（DB名用）
APP_NAME_UNDERSCORE="${APP_NAME//-/_}"
AUTHOR="${2:-your-name}"

echo "Creating NestJS server: apps/server"

# ディレクトリ作成
mkdir -p apps/server
cd apps/server

# NestJSプロジェクト作成（非対話モード）
pnpm dlx @nestjs/cli new . --skip-git --package-manager pnpm

# .gitignore
cat << 'EOF' > .gitignore
# compiled output
/dist
/node_modules
/build

# Logs
logs
*.log
npm-debug.log*
pnpm-debug.log*

# OS
.DS_Store

# Tests
/coverage

# IDEs
/.idea
.vscode/*
!.vscode/settings.json

# dotenv
.env
.env.*
!.env.example

# Prisma
/src/generated/prisma
uploads/*
EOF

# .env.example
cat << EOF > .env.example
NODE_ENV=development

HTTP_SERVER_PORT=4000

DATABASE_URL="mysql://root:password@db:3306/${APP_NAME_UNDERSCORE}?connect_timeout=10"
UPLOADED_FILES_URL="http://localhost:4000"
CLIENT_URL="http://localhost:3444"

AUTH_SECRET="your-secret-key-here"
EOF

# package.json を上書き
cat << EOF > package.json
{
  "name": "${APP_NAME}-server",
  "author": "${AUTHOR}",
  "private": true,
  "license": "UNLICENSED",
  "version": "0.0.1",
  "packageManager": "pnpm@10.26.1",
  "scripts": {
    "dev": "nest start --watch",
    "build": "nest build",
    "lint": "eslint \"{src,test}/**/*.ts\" --fix",
    "format": "prettier --write \"src/**/*.ts\" \"test/**/*.ts\"",
    "test": "jest"
  },
  "dependencies": {
    "@apollo/server": "^5.2.0",
    "@as-integrations/express5": "^1.1.2",
    "@nestjs/apollo": "^13.2.3",
    "@nestjs/common": "^11.1.11",
    "@nestjs/config": "^4.0.2",
    "@nestjs/core": "^11.1.11",
    "@nestjs/graphql": "^13.2.3",
    "@nestjs/platform-express": "^11.1.11",
    "@nestjs/schedule": "^6.1.0",
    "@prisma/adapter-mariadb": "^7.2.0",
    "@prisma/client": "7.2.0",
    "class-transformer": "^0.5.1",
    "class-validator": "^0.14.3",
    "dayjs": "^1.11.19",
    "graphql": "^16.12.0",
    "helmet": "^8.1.0",
    "reflect-metadata": "^0.2.2",
    "rxjs": "^7.8.2",
    "winston": "^3.19.0"
  },
  "devDependencies": {
    "@eslint/eslintrc": "^3.3.3",
    "@eslint/js": "^9.39.2",
    "@nestjs/cli": "^11.0.14",
    "@nestjs/schematics": "^11.0.9",
    "@nestjs/testing": "^11.1.11",
    "@types/express": "^5.0.6",
    "@types/jest": "^30.0.0",
    "@types/node": "^25.0.3",
    "eslint": "^9.39.2",
    "eslint-config-prettier": "^10.1.8",
    "jest": "^30.2.0",
    "prettier": "^3.7.4",
    "prisma": "^7.2.0",
    "source-map-support": "^0.5.21",
    "ts-jest": "^29.4.6",
    "ts-loader": "^9.5.4",
    "ts-node": "^10.9.2",
    "tsconfig-paths": "^4.2.0",
    "tsx": "^4.21.0",
    "typescript": "^5.9.3",
    "typescript-eslint": "^8.51.0"
  },
  "jest": {
    "moduleFileExtensions": [
      "js",
      "json",
      "ts"
    ],
    "rootDir": "src",
    "testRegex": ".*\\\\.spec\\\\.ts$",
    "transform": {
      "^.+\\\\.(t|j)s$": "ts-jest"
    },
    "collectCoverageFrom": [
      "**/*.(t|j)s"
    ],
    "coverageDirectory": "../coverage",
    "testEnvironment": "node"
  }
}

EOF

# tsconfig.json
cat << 'EOF' > tsconfig.json
{
  "compilerOptions": {
    "module": "nodenext",
    "moduleResolution": "nodenext",
    "resolvePackageJsonExports": true,
    "esModuleInterop": true,
    "isolatedModules": true,
    "declaration": true,
    "removeComments": true,
    "emitDecoratorMetadata": true,
    "experimentalDecorators": true,
    "allowSyntheticDefaultImports": true,
    "target": "ES2023",
    "sourceMap": true,
    "outDir": "./dist",
    "baseUrl": "./",
    "incremental": true,
    "skipLibCheck": true,
    "strictNullChecks": true,
    "forceConsistentCasingInFileNames": true,
    "noImplicitAny": false,
    "strictBindCallApply": false,
    "noFallthroughCasesInSwitch": false,
    "paths": {
      "@src/*": ["src/*"],
      "@api/*": ["src/api/*"],
      "@generated/*": ["src/generated/*"],
      "@lib/*": ["src/lib/*"]
    }
  }
}
EOF

# 設定モジュール用ディレクトリ作成
mkdir -p src/lib/config

# app.config.ts
cat << 'EOF' > src/lib/config/app.config.ts
import { registerAs } from '@nestjs/config'

export default registerAs('app', () => ({
  env: process.env.NODE_ENV || 'development',
  debug: process.env.NODE_ENV === 'development',
  port: parseInt(process.env.HTTP_SERVER_PORT as string, 10)
}))
EOF

# config.module.ts
cat << 'EOF' > src/lib/config/config.module.ts
import { Module } from '@nestjs/common'
import { ConfigModule as NestConfigModule } from '@nestjs/config'

import appConfig from './app.config.js'

const configModule = NestConfigModule.forRoot({
  load: [appConfig]
})

@Module({
  imports: [configModule]
})
export class ConfigModule {}
EOF

# app.module.ts
cat << 'EOF' > src/app.module.ts
import { Module } from '@nestjs/common'
import { ConfigModule } from '@lib/config/config.module'

const libModules = [
  ConfigModule
]

@Module({
  imports: [
    ...libModules,
  ]
})
export class AppModule {}
EOF

# main.ts
cat << 'EOF' > src/main.ts
import { NestFactory } from '@nestjs/core'
import { AppModule } from './app.module'
import { ConfigService } from '@nestjs/config'

async function bootstrap() {
  const app = await NestFactory.create(AppModule)

  const configService = app.get(ConfigService)
  await app.listen(configService.get<number>('app.port') ?? 4000)
}

async function main() {
  await bootstrap()
}

void main()
EOF

# NestJS CLIが生成した不要ファイルを削除
rm -f src/app.controller.ts src/app.controller.spec.ts src/app.service.ts

pnpm install

echo ""
echo "✅ Created NestJS server: apps/server"
echo ""
echo "Files:"
ls -la
echo ""
echo "src/lib/config:"
ls -la src/lib/config/
echo ""
echo "Next: cd ../.. && pnpm install"
