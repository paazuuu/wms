# 参考ファィルの整理

`参考ファィル/` を案件ごとにまとめ直し、`参考ファィル/整理後/`（README.md に一覧）を作り直すスクリプト。
ファイルを足したら、もう一度流せば作り直されます（`参考ファィル/整理後/` は作り直し）。

```
pip install openpyxl          # pdftotext（poppler-utils）も使います
python tools/reference_files/build.py tools/reference_files /tmp/plan.json
python tools/reference_files/write.py /tmp/plan.json
```

- build.py: 注文・回答・納品明細・請求書・振込・PL/INV・輸出許可通知書を結びつけ、plan.json に書く。
- write.py: plan.json から、欠けている書類の数ごとのフォルダと README.md を作る（今日の日付は中に固定、必要なら直す）。

## 試験用の案件（架空）

`test_cases.py` は、架空の案件 TEST-001・TEST-002 の全段階のファイルと、段階ごとの「あればいい」見本を作ります。実在の取引先・商品は入れません。

```
python tools/reference_files/test_cases.py '参考ファィル/試験用（TEST）'
```

式の値を入れるには、作ったあと LibreOffice か Excel で開いて保存します。
