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
