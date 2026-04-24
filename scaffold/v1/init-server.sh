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
    "@apollo/server": "^4.12.2",
    "@as-integrations/express5": "^1.1.2",
    "@nestjs/apollo": "^13.2.0",
    "@nestjs/common": "^11.0.1",
    "@nestjs/config": "^4.0.2",
    "@nestjs/core": "^11.0.1",
    "@nestjs/graphql": "^13.2.0",
    "@nestjs/platform-express": "^11.0.1",
    "@nestjs/schedule": "^6.0.1",
    "@prisma/adapter-mariadb": "^7.1.0",
    "@prisma/client": "7.1.0",
    "class-transformer": "^0.5.1",
    "class-validator": "^0.14.2",
    "dayjs": "^1.11.18",
    "graphql": "^16.11.0",
    "helmet": "^8.1.0",
    "reflect-metadata": "^0.2.2",
    "rxjs": "^7.8.1",
    "winston": "^3.17.0"
  },
  "devDependencies": {
    "@eslint/eslintrc": "^3.2.0",
    "@eslint/js": "^9.18.0",
    "@nestjs/cli": "^11.0.0",
    "@nestjs/schematics": "^11.0.0",
    "@nestjs/testing": "^11.0.1",
    "@types/express": "^5.0.0",
    "@types/jest": "^30.0.0",
    "@types/node": "^22.10.7",
    "eslint": "^9.18.0",
    "eslint-config-prettier": "^10.0.1",
    "jest": "^30.0.0",
    "prettier": "^3.4.2",
    "prisma": "^7.1.0",
    "source-map-support": "^0.5.21",
    "ts-jest": "^29.2.5",
    "ts-loader": "^9.5.2",
    "ts-node": "^10.9.2",
    "tsconfig-paths": "^4.2.0",
    "tsx": "^4.21.0",
    "typescript": "^5.7.3",
    "typescript-eslint": "^8.20.0"
  },
  "jest": {
    "moduleFileExtensions": ["js", "json", "ts"],
    "rootDir": "src",
    "testRegex": ".*\\\\.spec\\\\.ts$",
    "transform": {
      "^.+\\\\.(t|j)s$": "ts-jest"
    },
    "collectCoverageFrom": ["**/*.(t|j)s"],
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
