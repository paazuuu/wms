# Chongko を VPS ＋ Cloudflare Tunnel で公開する（ONLYOFFICE 付き）

## 構成

| 名前 | 中身 | どこで動く |
|---|---|---|
| `wms.aitelin.com` | Chongko の画面（Web 版） | VPS（Caddy） |
| `office.aitelin.com` | ONLYOFFICE Docs（書類の編集） | VPS（Docker） |
| データ・ログイン・書類ファイル | Supabase | そのまま |

- VPS は **Cloudflare Tunnel** で Cloudflare に外向きにつなぐので、**ポートを開ける必要がなく、IP も公開されません**。HTTPS は Cloudflare が受け持ちます。
- ONLYOFFICE はサブドメインを分けます（`office.`）。`office.wms.aitelin.com` のような 2 段のサブドメインは Cloudflare の無料証明書の対象外のためです。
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
   | `wms` | `aitelin.com` | `HTTP` `web:80` |
   | `office` | `aitelin.com` | `HTTP` `onlyoffice:80` |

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

確認: ブラウザで `https://office.aitelin.com/healthcheck` → `true`。

## 3. Supabase に ONLYOFFICE の場所と合言葉を入れる

Supabase ダッシュボード → **Edge Functions → Secrets** に 2 つ追加:

| 名前 | 値 |
|---|---|
| `ONLYOFFICE_URL` | `https://office.aitelin.com` |
| `ONLYOFFICE_JWT_SECRET` | 2. の合言葉（VPS の `.env` と同じ値） |

あわせて **Authentication → URL Configuration → Site URL** を `https://wms.aitelin.com` にします。

## 4. Chongko の画面を送る（更新のたび）

Flutter が入った PC で、リポジトリのルートから:

```bash
./deploy/build_web.sh
VPS_HOST=user@VPSのIPかホスト名 VPS_DIR=/opt/chongko ./deploy/publish_web.sh
```

`https://wms.aitelin.com` で新しい画面が開きます（ONLYOFFICE 用の `office.html` も一緒に送られます）。

## 使い方

社員の方に案内するアドレスは **`https://wms.aitelin.com` だけ**です。`office.aitelin.com` は Chongko が裏で使う編集エンジンの場所で、直接開いても書類の一覧などはありません（ONLYOFFICE の案内ページが出るだけ）。

- Chongko の左メニュー「書類」の上に **書類の編集（ONLYOFFICE）** の欄があり、編集サーバーに「つながっています（office.aitelin.com）」かどうかと、使い方の流れが出ます。
- 注文画面・出庫画面で書類（発注希望・比較表・パッキングリスト・インボイスなど）を作ると、その場で「**ONLYOFFICEで編集**」が出ます。あとからは各画面の「書類」や左メニュー「書類」の各行の「**ONLYOFFICEで編集**」ボタンから → ブラウザの新しいタブで Excel/Word が開きます。
- 開いたタブの上には「Chongko WMS｜書類名 v1｜このタブを閉じると、Chongko の書類に新しい版として戻ります｜Chongko に戻る」の帯が出ます。
- 編集して閉じる（または保存ボタン）と、数秒後に Chongko にその書類の**次の版**として記録され、注文の時系列にも載ります。同じ書類を複数人で同時に編集できます。
- PDF は見るだけ（編集は Excel などで）。
- パソコンの Excel や ONLYOFFICE デスクトップ版で直したファイルは、**新しい版をアップロード**で戻せます。

## 品番から JAN を埋める（ONLYOFFICE のプラグイン）

Excel（発注表など）を Chongko から「ONLYOFFICEで編集」で開くと、左に **「Chongko WMS｜品番から JAN を埋める」** の欄が出ます（出ていなければ上の「プラグイン」タブの「品番からJAN」）。

- ボタンを押すと、**JAN が空いている行だけ**、その品番の JAN を入れます（入れた JAN は薄い緑）。Chongko がすでに知っている JAN（ナレッジ・自社商品・仕入先のコード・過去のファイル・カタログ・以前の Web 結果）だけなので、すぐに終わります。入っている JAN は書き換えません。
- 分からなかった行は黄色。保存して Chongko に読み込むと、残りを Web などで調べます。
- 表の上から 15 行までに「品番」の見出しが必要です。「ジャパンコード（JAN）」の列がなければ、右端に作ります。

**鍵と時間の制限**

- プラグインは、エディタを**開いた人の権限**で Chongko に問い合わせます。そのための鍵は、Chongko から開いたときに作られ、**開いてから 12 時間**使えます。サーバーの秘密の鍵はエディタに置きません。
- 編集そのものには時間の制限はありません（自動で保存されます）。12 時間を過ぎるとボタンだけが「鍵の期限が切れています」と止まります。
- 続けるには: **タブを閉じる**（数秒後に Chongko の書類に次の版として保存される）→ Chongko の書類（その注文の「書類」か左メニュー「書類」）で同じ書類の最新版の「**ONLYOFFICEで編集**」→ 新しい鍵で 12 時間使えます。同じファイルを何度でも開き直せます。

**入れ方（VPS で一度だけ）**

`docker-compose.yml` が `onlyoffice-plugins/` の中を ONLYOFFICE に渡します。このディレクトリを VPS の `/opt/chongko` に置いたあと:

```bash
cd /opt/chongko
docker compose up -d onlyoffice      # 入れ直し（数十秒）
```

あわせて Supabase の Edge Function **office-jan** が要ります（Chongko 側で配置済み）。

## office.aitelin.com を直接開いた人を Chongko へ（おすすめ）

`https://office.aitelin.com/` を直接開くと ONLYOFFICE の「installed successfully」ページが出て、Chongko とのつながりが分かりにくくなります。Cloudflare のリダイレクトで、**その案内ページだけ** Chongko の「書類」へ送ります（編集に使う他のアドレスは今まで通り）。

1. Cloudflare ダッシュボード → `aitelin.com` → **Rules → Redirect Rules → Create rule**（Single Redirect）。
2. 名前: `office トップは Chongko へ`
3. 条件は **Custom filter expression** → **Edit expression** で次を貼り付け:

   ```
   (http.host eq "office.aitelin.com" and (http.request.uri.path eq "/" or starts_with(http.request.uri.path, "/welcome") or starts_with(http.request.uri.path, "/example")))
   ```
4. Then: **Static** / URL `https://wms.aitelin.com/#/documents` / Status code `302` / Preserve query string はオフ → Deploy。
5. 確認: `https://office.aitelin.com/` → Chongko の「書類」に移る。`https://office.aitelin.com/healthcheck` は今まで通り `true`。

あわせて、ONLYOFFICE の案内ページの **Test example は止めたまま**にしてください（動かすと、誰でもそのアドレスで試し用の書類を作り・編集できる状態になります）。

## パソコンの ONLYOFFICE（ローカル）はどうなるか

- **デスクトップ版（ONLYOFFICE Desktop Editors）**: これまで通り使えます。VPS の ONLYOFFICE とは別物で、つながりはしません。Chongko からダウンロードしたファイルを手元で直し、「新しい版をアップロード」で戻す使い方になります。
- **パソコンで Docker の ONLYOFFICE Docs（サーバー版）を動かしている場合**: Chongko がつなぐのは Supabase に入れた `ONLYOFFICE_URL` の 1 か所だけなので、VPS 版に切り替えたあとは Chongko からは使われません（試験用にはそのまま残して構いません）。試験で使いたいときは、同じ手順でトンネルを作って `ONLYOFFICE_URL` をそちらに向けます。

## AIの記憶（Hindsight）: 「あの注文はどうなった？」を AI に聞く

[Hindsight](https://github.com/hindsightai/hindsight)（MIT）を同じ VPS で動かし、注文ごとの記録（仕入先ごとの段階、商品ごとの数と状態、食い違い、請求と支払、出荷、書類）を覚えさせます。注文の画面と注文一覧の「AIに聞く」から質問すると、記憶から答えます。

1. `.env` に AI のキーを入れる（Gemini なら Chongko の AI設定と同じキーでよい）:
   ```
   MEMORY_LLM_PROVIDER=gemini
   MEMORY_LLM_API_KEY=（キー）
   ```
2. `bash setup.sh` をもう一度流す。合言葉（`MEMORY_TOKEN`）とデータベースのパスワードが作られ、Hindsight・その専用データベース（pgvector）・入口（memory-gate）が起動します。画面に出た合言葉を控える。
3. Cloudflare のトンネルに公開ホスト名を 1 つ足す:

   | サブドメイン | ドメイン | サービス |
   |---|---|---|
   | `memory` | `aitelin.com` | `HTTP` `memory-gate:80` |

4. Supabase の **Edge Function Secrets** に入れる:
   - `HINDSIGHT_URL` = `https://memory.aitelin.com`
   - `HINDSIGHT_TOKEN` = 2. の合言葉
5. 注文一覧の「AIに聞く」→「全注文を記憶に入れる」で、今までの注文を一度まとめて覚えさせる。あとは注文の画面を開くたび、変わった注文だけが自動で記憶し直されます。

- 合言葉のない要求は入口（memory-gate）で 401 になります。Hindsight の管理画面（9999）は VPS の中だけ。見るときは `ssh -L 9999:localhost:9999 VPS` でつなぎ、手元のブラウザで `http://localhost:9999`。
- 記憶は注文 1 件につき 1 つ（`order-注文ID`）で、更新すると置き換わります。タグ `order:注文番号`・`supplier:仕入先` が付きます。
- 記憶の整理と答えには `MEMORY_LLM_*` の AI を使います。Chongko の AI設定と同じ Gemini のキー（gemini-3.8-flash）でよく、そのキーが無料枠なら無料枠の中で動きます（料金がかかるのは、キーに支払いを設定している場合だけ）。
- 無料枠の 1 日・1 分あたりの回数は、Chongko の読み取りと Hindsight で分け合います。Hindsight は 1 件の記憶に何度か AI を使うので、「全注文を記憶に入れる」は注文ごとに少し間を空けて送ります。無料枠では、送った内容が Google の改善に使われることがある点にも注意してください。

## うまくいかないとき

- 「ONLYOFFICE がまだ設定されていません」: 3. の Secrets が入っていない。
- エディタに「ドキュメントのセキュリティトークンが正しくありません」: VPS の `.env` と Supabase の `ONLYOFFICE_JWT_SECRET` が違う。直したら `docker compose up -d`。
- 保存しても新しい版が出ない: VPS から Supabase に届いていない可能性。`docker compose logs onlyoffice | tail` を見る。
- 文字化け: `docker compose exec onlyoffice documentserver-generate-allfonts.sh` を実行。
