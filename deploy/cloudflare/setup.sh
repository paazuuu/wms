#!/usr/bin/env bash
# VPS の初回準備: Docker、日本語・中国語フォント、合言葉、起動まで。
#   cd /opt/chongko && ./setup.sh
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v docker >/dev/null 2>&1; then
  echo "== Docker を入れます"
  curl -fsSL https://get.docker.com | sh
fi

echo "== フォント（日本語・中国語）を用意します"
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update -y
  sudo apt-get install -y fonts-noto-cjk fonts-ipaexfont
fi
mkdir -p fonts site
for d in /usr/share/fonts/opentype/noto /usr/share/fonts/opentype/ipaexfont-gothic /usr/share/fonts/opentype/ipaexfont-mincho; do
  [ -d "$d" ] && cp -n "$d"/*.[ot]t[fc] fonts/ 2>/dev/null || true
done

[ -f .env ] || cp .env.example .env
if ! grep -q '^ONLYOFFICE_JWT_SECRET=.\+' .env; then
  secret="$(openssl rand -hex 32)"
  sed -i "s/^ONLYOFFICE_JWT_SECRET=.*/ONLYOFFICE_JWT_SECRET=${secret}/" .env
  echo "== 合言葉を作りました（.env の ONLYOFFICE_JWT_SECRET）。Supabase にも同じ値を入れてください:"
  echo "   ${secret}"
fi
# AIの記憶（Hindsight）: AI のキーがあれば、合言葉とパスワードを作って動かす。
for k in COMPOSE_PROFILES MEMORY_TOKEN MEMORY_DB_PASSWORD MEMORY_LLM_API_KEY; do
  grep -q "^${k}=" .env || echo "${k}=" >> .env
done
if grep -q '^MEMORY_LLM_API_KEY=.\+' .env; then
  if ! grep -q '^MEMORY_TOKEN=.\+' .env; then
    token="$(openssl rand -hex 32)"
    sed -i "s/^MEMORY_TOKEN=.*/MEMORY_TOKEN=${token}/" .env
    echo "== AIの記憶の合言葉を作りました（.env の MEMORY_TOKEN）。Supabase の HINDSIGHT_TOKEN に同じ値を入れてください:"
    echo "   ${token}"
  fi
  grep -q '^MEMORY_DB_PASSWORD=.\+' .env || sed -i "s/^MEMORY_DB_PASSWORD=.*/MEMORY_DB_PASSWORD=$(openssl rand -hex 24)/" .env
  sed -i "s/^COMPOSE_PROFILES=.*/COMPOSE_PROFILES=memory/" .env
fi
if ! grep -q '^TUNNEL_TOKEN=.\+' .env; then
  echo "!! .env の TUNNEL_TOKEN が空です。Cloudflare でトンネルを作り、トークンを入れてから再実行してください。"
  exit 1
fi

[ -f site/index.html ] || echo '<!doctype html><meta charset="utf-8"><p>Chongko: 画面はまだ公開されていません（publish_web.sh で送ってください）。</p>' > site/index.html

echo "== 起動します"
docker compose up -d
echo "== ONLYOFFICE の起動を待ちます（初回は数分かかります）"
for i in $(seq 1 60); do
  if docker compose exec -T onlyoffice curl -fsS http://localhost/healthcheck 2>/dev/null | grep -q true; then
    break
  fi
  sleep 5
done
docker compose exec -T onlyoffice documentserver-generate-allfonts.sh >/dev/null 2>&1 || true
echo "== 完了: https://office.aitelin.com/healthcheck が true になれば ONLYOFFICE が使えます"
