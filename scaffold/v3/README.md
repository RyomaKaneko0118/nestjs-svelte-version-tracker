# turbo Setup Scripts

フルスタックモノレポ（SvelteKit + NestJS + Docker）を自動セットアップするためのシェルスクリプト集です。

## 概要

このディレクトリには、完全なフルスタック開発環境を構築するための6つのスクリプトが含まれています。

## v2 との違い

v3はv2と比較して、以下のパッケージがアップデートされています：

| パッケージ | v2 | v3 |
|-----------|-----|-----|
| pnpm | 10.26.1 | 10.33.0 |
| TypeScript | 5.9+ | 6.0+ |
| ESLint | 9.39+ | 10.2+ |
| @eslint/js | 9.39+ | 10.0+ |
| Vite | 7.3+ | 8.0+ |
| @sveltejs/vite-plugin-svelte | 6.2+ | 7.0+ |
| globals | 16.5+ | 17.5+ |
| Prisma | 7.2+ | 7.7+ |
| class-validator | 0.14+ | 0.15+ |
| GrabCSS | 0.7+ | 0.8+ |

### スクリプト一覧

| スクリプト | 説明 |
|---------|-----|
| [init-all.sh](#init-allsh) | 全スクリプトを順番に実行する統合スクリプト |
| [init-turbo.sh](#init-turbo.sh) | Turborepoベースのモノレポ構造を初期化 |
| [init-client.sh](#init-clientsh) | SvelteKitフロントエンドアプリを作成 |
| [init-server.sh](#init-serversh) | NestJSバックエンドアプリを作成 |
| [init-docker.sh](#init-dockersh) | Docker開発環境を構築 |
| [init-grabcss.sh](#init-grabcsssh) | grabcss CSSライブラリをセットアップ |

## クイックスタート

### 全自動セットアップ（推奨）

```bash
./scaffold/v3/init-all.sh my-awesome-app your-name
```

このコマンド1つで、以下がすべて完了します：
- モノレポ構造の作成
- クライアント・サーバーアプリの生成
- Docker環境のセットアップ
- 依存関係のインストール
- SSL証明書の生成
- 初期セットアップ

### 開発環境の起動

```bash
cd dev
make start
```

## 詳細

### init-all.sh

全スクリプトを自動実行する統合スクリプトです。

**使用方法:**
```bash
./scaffold/v3/init-all.sh <app-name> [author]
```

**引数:**
- `app-name` (必須): アプリケーション名（例: `my-awesome-app`）
- `author` (オプション): 作成者名（デフォルト: `your-name`）

**実行内容:**
1. モノレポ初期化
2. SvelteKitクライアント作成
3. NestJSサーバー作成
4. Docker環境セットアップ
5. 依存関係インストール
6. SSL証明書生成
7. Docker初期セットアップ

---

### init-turbo.sh

Turborepoを使用したモノレポ構造を初期化します。

**使用方法:**
```bash
./scaffold/v3/init-turbo.sh <app-name> [author]
```

**生成されるファイル:**
- `.gitignore` - Git除外設定
- `.npmrc` - npm設定（engine-strict有効化）
- `package.json` - モノレポのルート設定
- `pnpm-workspace.yaml` - pnpmワークスペース設定
- `turbo.json` - Turborepo設定
- `apps/` - アプリケーションディレクトリ

**技術スタック:**
- **パッケージマネージャー**: pnpm 10.33.0
- **モノレポツール**: Turborepo 2.6.3+
- **Node.js**: 24.12.0+
- **Apple Silicon対応**: rollup → @rollup/wasm-node

**Turborepoタスク:**
- `pnpm dev` - 開発モード起動
- `pnpm build` - ビルド
- `pnpm lint` - リント
- `pnpm format` - フォーマット
- `pnpm test` - テスト

---

### init-client.sh

SvelteKit 5 ベースのフロントエンドアプリケーションを作成します。

**使用方法:**
```bash
./scaffold/v3/init-client.sh <app-name> [author]
```

**生成される場所:**
```
apps/client/
```

**主要な技術スタック:**

| カテゴリ | 技術 |
|---------|-----|
| フレームワーク | SvelteKit 2.49+, Svelte 5.46+ |
| ビルドツール | Vite 8.0+ |
| GraphQL | Apollo Client 4.0+, GraphQL CodeGen 6.1+ |
| フォーム | Superforms 2.29+, Yup 1.7+ |
| スタイリング | Sass Embedded 1.97+, GrabCSS 0.8+ |
| ユーティリティ | dayjs 1.11+, js-cookie 3.0+, bowser 2.13+ |
| 開発ツール | TypeScript 6.0+, ESLint 10.2+, Prettier 3.7+ |

**設定ファイル:**
- `.env.example` - 環境変数テンプレート
- `vite.config.ts` - Vite設定
- `tsconfig.json` - TypeScript設定
- `package.json` - 依存関係とスクリプト

**npm スクリプト:**
- `pnpm dev` - 開発サーバー起動（ポート3444）
- `pnpm build` - プロダクションビルド
- `pnpm lint` - ESLint + Prettier チェック
- `pnpm format` - コードフォーマット
- `pnpm graphql:codegen` - GraphQL型生成

**環境変数（.env.example）:**
```env
NODE_ENV=development
PUBLIC_TITLE=アプリ名
PUBLIC_API_URL=http://localhost:4000
PUBLIC_SESSION_COOKIE_NAME=app-name-session
HTTP_SERVER_PORT=3444
```

---

### init-server.sh

NestJS ベースのバックエンドアプリケーションを作成します。

**使用方法:**
```bash
./scaffold/v3/init-server.sh <app-name> [author]
```

**生成される場所:**
```
apps/server/
```

**主要な技術スタック:**

| カテゴリ | 技術 |
|---------|-----|
| フレームワーク | NestJS 11.1+ |
| GraphQL | Apollo Server 5.2+, @nestjs/graphql 13.2+ |
| データベース | Prisma 7.7+, @prisma/adapter-mariadb |
| バリデーション | class-validator 0.15+, class-transformer 0.5+ |
| セキュリティ | helmet 8.1+ |
| ログ | winston 3.19+ |
| ユーティリティ | dayjs 1.11+, rxjs 7.8+ |

**TypeScript パスエイリアス:**
```typescript
@src/*       → src/*
@api/*       → src/api/*
@generated/* → src/generated/*
@lib/*       → src/lib/*
```

**生成されるモジュール構造:**
```
src/
├── lib/
│   └── config/
│       ├── app.config.ts      # アプリ設定
│       └── config.module.ts   # 設定モジュール
├── app.module.ts              # ルートモジュール
└── main.ts                    # エントリーポイント
```

**npm スクリプト:**
- `pnpm dev` - 開発モード（ホットリロード）
- `pnpm build` - プロダクションビルド
- `pnpm lint` - ESLint実行
- `pnpm format` - コードフォーマット
- `pnpm test` - Jest実行

**環境変数（.env.example）:**
```env
NODE_ENV=development
HTTP_SERVER_PORT=4000
DATABASE_URL="mysql://root:password@db:3306/app_name?connect_timeout=10"
UPLOADED_FILES_URL="http://localhost:4000"
CLIENT_URL="http://localhost:3444"
AUTH_SECRET="your-secret-key-here"
```

---

### init-grabcss.sh

grabcss CSSライブラリをSvelteKitプロジェクトにセットアップします。

**使用方法:**
```bash
./scaffold/v3/init-grabcss.sh <app-name> [author]
```

**引数:**
- `app-name` (必須): アプリケーション名
- `author` (オプション): 作成者名（デフォルト: `your-name`）

**生成されるファイル:**

```
apps/client/
├── src/
│   ├── styles/
│   │   ├── overrides/
│   │   │   └── _variables.scss   # カスタム変数（カラー、フォント等）
│   │   ├── _reset.scss           # CSSリセット
│   │   ├── _common.scss          # 共通スタイル
│   │   └── app.scss              # メインスタイルシート
│   └── routes/
│       ├── +page.svelte          # デモページ
│       └── +layout.svelte        # レイアウト
├── svelte.config.js              # Svelte設定（SCSS対応）
└── vite.config.ts                # Vite設定（SCSS/PostCSS）
```

**カスタム変数（_variables.scss）:**

| カテゴリ | 設定内容 |
|---------|---------|
| カラー | primary, secondary, background, border, body, white, gray, attention |
| フォントサイズ | 3xs(10px) ~ xl(26px) |
| フォントウェイト | normal(300), bold(600) |
| 行の高さ | md(1.2) |
| ボーダー幅 | none(0), default(1px) |
| ボーダー半径 | none(0), sm(5px), md(8px), lg(10px) |

**共通スタイル（_common.scss）:**
- インタラクティブ要素（a, button）のホバー効果
- テーブルスタイル（`.table`）
- リストスタイル（`.list`）
- フォームスタイル（`.form`, `.input-group`）
- バッジスタイル（`.badge`）
- ドラッグ&ドロップスタイル（`.dropzone`, `.dragged`）

**デモページ機能:**
- パーティクルアニメーション背景
- グラデーションアニメーション
- インタラクティブカウンター
- レスポンシブレイアウトテスト
- 各種CSSアニメーション（bounce, wave, rainbow等）

---

### init-docker.sh

Docker開発環境を構築します。

**使用方法:**
```bash
./scaffold/v3/init-docker.sh <app-name>
```

**生成される構造:**
```
dev/
├── docker/
│   ├── db/
│   │   └── my.cnf              # MySQL設定
│   ├── nginx/
│   │   └── nginx.conf          # Nginx設定
│   ├── Dockerfile              # Node.js開発環境
│   └── docker-compose.yml      # コンテナ構成
├── scripts/
│   ├── setup.sh                # 初回セットアップ
│   └── generate-ssl.sh         # SSL証明書生成
└── Makefile                    # 開発用コマンド
```

**Docker構成:**

| サービス | 説明 | ポート |
|---------|-----|-------|
| nginx | HTTPSリバースプロキシ | 80, 443 |
| db | MySQL 8.0 | 3307→3306 |
| app | SvelteKit + NestJS | 3444, 4000 |
| prisma-studio | Prisma Studio | 5555 |

**Nginx機能:**
- HTTP → HTTPS 自動リダイレクト
- WebSocket/HMR対応（SvelteKit開発サーバー用）
- セキュリティヘッダー設定
- gzip圧縮有効化

**Makefile コマンド:**
```bash
make setup           # 初回セットアップ（ビルド+依存関係インストール）
make start           # 全コンテナ起動
make stop            # 全コンテナ停止
make down            # コンテナ削除
make shell           # コンテナ内シェル起動
make logs            # ログ表示
make ps              # コンテナ一覧
make attach [service] # 実行中コンテナにアタッチ
make generate-ssl    # SSL証明書生成
```

**setup.sh の処理内容:**
1. Dockerイメージビルド
2. pnpm依存関係インストール
3. `.env.example` から `.env` を生成
4. DBコンテナを停止

---

## プロジェクト構成

init-all.sh 実行後のディレクトリ構造：

```
my-awesome-app/
├── apps/
│   ├── client/                 # SvelteKit フロントエンド
│   │   ├── src/
│   │   ├── static/
│   │   ├── .env.example
│   │   ├── package.json
│   │   ├── vite.config.ts
│   │   └── tsconfig.json
│   └── server/                 # NestJS バックエンド
│       ├── src/
│       │   ├── lib/
│       │   │   └── config/
│       │   ├── app.module.ts
│       │   └── main.ts
│       ├── .env.example
│       ├── package.json
│       └── tsconfig.json
├── dev/
│   ├── docker/
│   │   ├── db/
│   │   ├── nginx/
│   │   ├── Dockerfile
│   │   └── docker-compose.yml
│   ├── scripts/
│   │   ├── setup.sh
│   │   └── generate-ssl.sh
│   └── Makefile
├── .gitignore
├── .npmrc
├── package.json
├── pnpm-workspace.yaml
└── turbo.json
```

## サービス一覧

| サービス | URL | 説明 |
|---------|-----|-----|
| HTTPS | https://localhost | Nginx経由のHTTPSアクセス |
| Client | http://localhost:3444 | SvelteKit開発サーバー |
| Server | http://localhost:4000 | NestJS GraphQLサーバー |
| Prisma Studio | http://localhost:5555 | データベースGUI |
| MySQL | localhost:3307 | MySQLデータベース |

## 開発フロー

### 1. 初回セットアップ

```bash
# プロジェクト作成
./scaffold/v3/init-all.sh my-app your-name

# 開発環境起動
cd dev
make start
```

### 2. 日常的な開発

```bash
# 開発環境起動
cd dev
make start

# ログ確認
make logs

# コンテナ内作業
make shell

# 開発環境停止
make stop
```

### 3. Prismaセットアップ（初回のみ）

```bash
# コンテナ内で実行
make shell

# Prismaスキーマ作成（apps/server/prisma/schema.prisma）
cd apps/server
pnpm prisma init

# マイグレーション実行
pnpm prisma migrate dev --name init

# Prisma Clientを生成
pnpm prisma generate
```

### 4. GraphQL開発

**サーバー側（NestJS）:**
```bash
# apps/server/src/api にリゾルバーを追加
```

**クライアント側（SvelteKit）:**
```bash
# GraphQL型を生成
cd apps/client
pnpm graphql:codegen
```

## トラブルシューティング

### ポートが既に使用されている

```bash
# 使用中のポートを確認
lsof -i :3444
lsof -i :4000
lsof -i :3307

# プロセスを停止してから再起動
make stop
make start
```

### Docker イメージの再ビルド

```bash
cd dev
make down
docker compose -f docker/docker-compose.yml build --no-cache
make setup
make start
```

### pnpm インストールエラー

```bash
# コンテナ内で再インストール
make shell
rm -rf node_modules apps/*/node_modules
pnpm install
```

### SSL証明書エラー

```bash
cd dev
make generate-ssl
make start
```

ブラウザで自己署名証明書の警告が表示された場合：
- Chrome/Edge: 「詳細設定」→「安全でないサイトに進む」
- Firefox: 「詳細を表示」→「危険性を承知で続行」

## 技術仕様

### システム要件

- **Node.js**: 24.12.0+
- **pnpm**: 10.33.0
- **Docker**: 最新版
- **Docker Compose**: v2+

### 対応プラットフォーム

- macOS (Apple Silicon / Intel)
- Linux
- Windows (WSL2推奨)

### パッケージマネージャー制限

このプロジェクトは **pnpm専用** です。npm/yarnは使用できません：

```json
{
  "engines": {
    "npm": "please_use_pnpm_instead",
    "yarn": "please_use_pnpm_instead"
  }
}
```

## ライセンス

UNLICENSED（プライベートプロジェクト）

## 参考リンク

- [SvelteKit](https://kit.svelte.dev/)
- [NestJS](https://nestjs.com/)
- [Turborepo](https://turbo.build/)
- [Prisma](https://www.prisma.io/)
- [Apollo GraphQL](https://www.apollographql.com/)
- [pnpm](https://pnpm.io/)
