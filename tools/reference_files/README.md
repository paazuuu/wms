# 参考ファィルの整理

`参考ファィル/` を案件ごとにまとめ直し、`参考ファィル_整理後/`（README.md に一覧）を作り直すスクリプト。
ファイルを足したら、もう一度流せば作り直されます（`参考ファィル_整理後/` は作り直し）。

```
pip install openpyxl          # pdftotext（poppler-utils）も使います
python tools/reference_files/build.py tools/reference_files /tmp/plan.json
python tools/reference_files/write.py /tmp/plan.json
```

- build.py: 注文・回答・納品明細・請求書・振込・PL/INV・輸出許可通知書を結びつけ、plan.json に書く。
- write.py: plan.json から、欠けている書類の数ごとのフォルダと README.md を作る（今日の日付は中に固定、必要なら直す）。
