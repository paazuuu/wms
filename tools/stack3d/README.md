# 3Dの積み付け（mobile/web/stack3d）

出庫の画面の「3Dで動かす」が別のタブで開くページ。Flutter ではなく、そのまま配信される素の HTML/JS。

| ファイル | 中身 |
|---|---|
| `index.html` `stack3d.css` `texts.js` | 画面・見た目・文言（日英中） |
| `main.js` | 表示と操作、出庫の画面との受け渡し（`postMessage`） |
| `stack.js` | 積み方の計算（画面なしで試験できる） |
| `shake.js` | 崩れるかの試験（Rapier） |
| `three.js` `rapier.js` | ライブラリをまとめたもの（three 0.188.0 / rapier3d-compat 0.21.0）。`rapier.js` は「崩れるか試す」を押すまで読み込まない |

試験: `node --test tools/stack3d/*_test.mjs`

ライブラリの作り直し（版を上げるとき。空のフォルダで）:

```bash
npm i three@0.188.0 @dimforge/rapier3d-compat@0.21.0 esbuild
cp <repo>/tools/stack3d/vendor.entry.mjs three.entry.mjs
echo 'export { default } from "@dimforge/rapier3d-compat";' > rapier.entry.mjs
npx esbuild three.entry.mjs  --bundle --minify --format=esm --legal-comments=none --outfile=<repo>/mobile/web/stack3d/three.js
npx esbuild rapier.entry.mjs --bundle --minify --format=esm --legal-comments=none --outfile=<repo>/mobile/web/stack3d/rapier.js
```

## 高さの計算はほかでも使う

`stack.js` の `arrange` / `restore` は、AI・計算での振り分け（`supabase/functions/_shared/pallet_plan.ts`、そのまま読み込む）と、アプリの出庫の画面
（`mobile/lib/features/shipping/domain/carton_stack.dart`、同じ計算の Dart 版）でも使う。積み方を変えたら Dart も変えて、次を実行してから Flutter の試験をする。

```bash
node tools/stack3d/heights_make.mjs   # heights.json（合成の箱と、その高さ）を作り直す
```

`steady.js`（「安定に積み直す」）は、何通りか積んで `shake.js` で揺らし、動く箱がいちばん少ないものを選ぶ。3Dの画面だけで使う。
