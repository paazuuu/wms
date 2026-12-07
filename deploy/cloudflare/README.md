# Chongko を VPS ＋ Cloudflare Tunnel で公開する（ONLYOFFICE 付き）

## 構成

| 名前 | 中身 | どこで動く |
|---|---|---|
| `wms.warakutrade.com` | Chongko の画面（Web 版） | VPS（Caddy） |
| `office.warakutrade.com` | ONLYOFFICE Docs（書類の編集） | VPS（Docker） |
| データ・ログイン・書類ファイル | Supabase | そのまま |

- VPS は **Cloudflare Tunnel** で Cloudflare に外向きにつなぐので、**ポートを開ける必要がなく、IP も公開されません**。HTTPS は Cloudflare が受け持ちます。
- ONLYOFFICE はサブドメインを分けます（`office.`）。`office.wms.warakutrade.com` のような 2 段のサブドメインは Cloudflare の無料証明書の対象外のためです。
- 書類の正本は Supabase に置いたまま。ONLYOFFICE は「編集する場所」で、保存すると Chongko に**新しい版（v2, v3…）**として戻ります。

## VPS の目安

4 コア / メモリ 8GB / SSD 80GB 以上、Ubuntu 22.04 か 24.04。日本（東京）リージョン。

## 1. Cloudflare でトンネルを作る（ブラウザで 5 分）

1. Cloudflare ダッシュボード → **Zero Trust** → **ネットワーク → Tunnels** → **トンネルを作成**。
2. 種類は **Cloudflared**、名前は `chongko-vps`。
3. 環境の選択で **Docker** を選び、表示されたコマンドの `--token` の後ろの長い文字列（トークン）をコピー。
4. **公開ホスト名（Public Hostname）** を 2 つ追加:

   | サブドメイン | ドメイン | サービス |
   |---|---|---|
   | `wms` | `warakutrade.com` | `HTTP` `web:80` |
   | `office` | `warakutrade.com` | `HTTP` `onlyoffice:80` |

   DNS（CNAME）は Cloudflare が自動で作ります。すでに `wms` の DNS レコードがある場合は、先にそちらを消してください。

## 2. VPS で起動する

```bash
sudo mkdir -p /opt/chongko && sudo chown $USER /opt/chongko
# このディレクトリ（deploy/cloudflare/）の中身を /opt/chongko に置く（git clone か scp）
cd /opt/chongko
cp .env.example .env
nano .env            # TUNNEL_TOKEN に 1. のトークンを貼る
./setup.sh           # Docker・フォント・合言葉を用意して起動
```

`setup.sh` が表示する**合言葉（ONLYOFFICE_JWT_SECRET）**は次の 3. で使います（`.env` にも入っています）。

確認: ブラウザで `https://office.warakutrade.com/healthcheck` → `true`。

## 3. Supabase に ONLYOFFICE の場所と合言葉を入れる

Supabase ダッシュボード → **Edge Functions → Secrets** に 2 つ追加:

| 名前 | 値 |
|---|---|
| `ONLYOFFICE_URL` | `https://office.warakutrade.com` |
| `ONLYOFFICE_JWT_SECRET` | 2. の合言葉（VPS の `.env` と同じ値） |

あわせて **Authentication → URL Configuration → Site URL** を `https://wms.warakutrade.com` にします。

## 4. Chongko の画面を送る（更新のたび）

Flutter が入った PC で、リポジトリのルートから:

```bash
./deploy/build_web.sh
VPS_HOST=user@VPSのIPかホスト名 VPS_DIR=/opt/chongko ./deploy/publish_web.sh
```

`https://wms.warakutrade.com` で新しい画面が開きます（ONLYOFFICE 用の `office.html` も一緒に送られます）。

## 使い方

- 注文画面・出庫画面の「書類」で **ONLYOFFICE で開く**（鉛筆の書類アイコン）→ ブラウザの新しいタブで Excel/Word が開きます。
- 編集して閉じる（または保存ボタン）と、数秒後に Chongko にその書類の**次の版**として記録され、注文の時系列にも載ります。同じ書類を複数人で同時に編集できます。
- PDF は見るだけ（編集は Excel などで）。
- パソコンの Excel や ONLYOFFICE デスクトップ版で直したファイルは、**新しい版をアップロード**で戻せます。

## パソコンの ONLYOFFICE（ローカル）はどうなるか

- **デスクトップ版（ONLYOFFICE Desktop Editors）**: これまで通り使えます。VPS の ONLYOFFICE とは別物で、つながりはしません。Chongko からダウンロードしたファイルを手元で直し、「新しい版をアップロード」で戻す使い方になります。
- **パソコンで Docker の ONLYOFFICE Docs（サーバー版）を動かしている場合**: Chongko がつなぐのは Supabase に入れた `ONLYOFFICE_URL` の 1 か所だけなので、VPS 版に切り替えたあとは Chongko からは使われません（試験用にはそのまま残して構いません）。試験で使いたいときは、同じ手順でトンネルを作って `ONLYOFFICE_URL` をそちらに向けます。

## うまくいかないとき

- 「ONLYOFFICE がまだ設定されていません」: 3. の Secrets が入っていない。
- エディタに「ドキュメントのセキュリティトークンが正しくありません」: VPS の `.env` と Supabase の `ONLYOFFICE_JWT_SECRET` が違う。直したら `docker compose up -d`。
- 保存しても新しい版が出ない: VPS から Supabase に届いていない可能性。`docker compose logs onlyoffice | tail` を見る。
- 文字化け: `docker compose exec onlyoffice documentserver-generate-allfonts.sh` を実行。
