// Chongko WMS｜品番から JAN を埋める (0264)
// The sheet's 品番 whose JAN is empty are sent to Chongko (office-jan) with
// the key the editor was opened with; the JANs known are written in (light
// green), the rest marked yellow. Nothing else on the sheet is touched.
(function (window) {
  "use strict";
  var token = null, api = null, busy = false;

  function $(id) { return document.getElementById(id); }
  function say(text, err) { var s = $("status"); s.textContent = text; s.className = err ? "err" : ""; }

  // The key: the plugin's options, else the callback's address (?wms=…).
  function readKey() {
    var info = window.Asc.plugin.info || {};
    var opt = info.options || {};
    if (opt && opt.wmsToken) { token = opt.wmsToken; api = opt.wmsApi || null; }
    if ((!token || !api) && info.documentCallbackUrl) {
      try {
        var u = new URL(info.documentCallbackUrl);
        token = token || u.searchParams.get("wms");
        api = api || (u.origin + u.pathname.replace(/office-callback\/?$/, "office-jan"));
      } catch (e) { /* not an address */ }
    }
  }

  // Until when the key lasts (its exp), to say so in the panel.
  function keyUntil() {
    try {
      var p = JSON.parse(atob(token.split(".")[1].replace(/-/g, "+").replace(/_/g, "/")));
      return typeof p.exp === "number" ? new Date(p.exp * 1000) : null;
    } catch (e) { return null; }
  }

  function showKey() {
    var until = token ? keyUntil() : null;
    $("key").textContent = !token
      ? "鍵がありません。Chongko の書類から「ONLYOFFICEで編集」で開き直してください。"
      : "鍵の期限: " + (until ? until.toLocaleString("ja-JP", { month: "numeric", day: "numeric", hour: "2-digit", minute: "2-digit" }) : "?") +
        "（期限が切れたら、このタブを閉じて Chongko から開き直す）";
  }

  // In the editor: the heading row, the 品番 / maker / JAN columns and the
  // rows whose 品番 has no JAN. Runs inside the editor (Api), so it stands
  // alone and gives back a JSON string.
  function readSheet() {
    var sh = Api.GetActiveSheet();
    function cell(r, c) { var v = sh.GetRangeByNumber(r, c).GetValue(); return v == null ? "" : String(v).trim(); }
    function key(t) { return t.normalize("NFKC").replace(/[\s　（）()【】\[\]・:：]/g, "").toLowerCase(); }
    var CODE = /^(品番|品番号|型番|型式|品目コード|品目番号|商品コード|製品コード|商品番号|メーカー品番|itemno|itemcode|itemnumber|model|partno|partnumber|sku)$/;
    var JAN = /^(jan|janコード|jancode|ジャパンコード|ジャンコード|バーコード|ean|eancode|upc|gtin)$/;
    var MAKER = /^(メーカー|メーカー名|ブランド|製造元|maker|brand|manufacturer)$/;
    var head = -1, code = -1, jan = -1, maker = -1, last = -1;
    for (var r = 0; r < 15 && head < 0; r++) {
      var c1 = -1, j1 = -1, m1 = -1, l1 = -1;
      for (var c = 0; c < 40; c++) {
        var t = key(cell(r, c));
        if (!t) continue;
        l1 = c;
        if (c1 < 0 && CODE.test(t)) c1 = c;
        else if (j1 < 0 && JAN.test(t)) j1 = c;
        else if (m1 < 0 && MAKER.test(t)) m1 = c;
      }
      if (c1 >= 0) { head = r; code = c1; jan = j1; maker = m1; last = l1; }
    }
    if (head < 0) return JSON.stringify({ error: "no_heading" });
    var added = false;
    if (jan < 0) { jan = last + 1; added = true; }
    var rows = [], blank = 0;
    for (var r2 = head + 1; r2 < head + 5000 && blank < 30; r2++) {
      var cd = cell(r2, code);
      if (!cd) { blank++; continue; }
      blank = 0;
      if (cell(r2, jan) === "") rows.push({ key: r2, code: cd, maker: maker >= 0 ? cell(r2, maker) : "" });
    }
    return JSON.stringify({ head: head, code: code, jan: jan, added: added, rows: rows });
  }

  // In the editor: the JANs written (as text, so a leading 0 stays) and the
  // rows still without one marked.
  function writeSheet() {
    var sh = Api.GetActiveSheet();
    var s = Asc.scope.wms;
    if (s.added) {
      var h = sh.GetRangeByNumber(s.head, s.jan);
      h.SetValue("ジャパンコード");
      h.SetBold(true);
    }
    for (var i = 0; i < s.found.length; i++) {
      var c = sh.GetRangeByNumber(s.found[i].key, s.jan);
      c.SetNumberFormat("@");
      c.SetValue(String(s.found[i].jan));
      c.SetFillColor(Api.CreateColorFromRGB(226, 240, 217));
    }
    for (var k = 0; k < s.missing.length; k++) {
      sh.GetRangeByNumber(s.missing[k], s.jan).SetFillColor(Api.CreateColorFromRGB(255, 242, 168));
    }
    return s.found.length;
  }

  function post(items) {
    return fetch(api, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ token: token, items: items }),
    }).then(function (r) {
      return r.json().catch(function () { return {}; }).then(function (j) { return { ok: r.ok, status: r.status, body: j }; });
    });
  }

  function fill() {
    if (busy) return;
    if (!token || !api) { say("鍵がありません。Chongko の書類から「ONLYOFFICEで編集」で開き直してください。", true); return; }
    if (keyUntil() && keyUntil() < new Date()) {
      say("鍵の期限が切れています。このタブを閉じて（保存されます）、Chongko の書類から開き直してください。", true);
      return;
    }
    busy = true;
    $("fill").disabled = true;
    say("表を読んでいます…");
    window.Asc.plugin.callCommand(readSheet, false, false, function (raw) {
      var sheet;
      try { sheet = JSON.parse(raw); } catch (e) { sheet = { error: "read" }; }
      if (sheet.error) {
        done(sheet.error === "no_heading" ? "「品番」の見出しが見つかりません（上から15行までに「品番」の列が必要です）。" : "表を読めませんでした。", true);
        return;
      }
      if (!sheet.rows.length) { done("JAN が空いている行はありません。"); return; }
      say(sheet.rows.length + " 行の品番を Chongko に問い合わせています…");
      var chunks = [];
      for (var i = 0; i < sheet.rows.length; i += 500) chunks.push(sheet.rows.slice(i, i + 500));
      var found = [];
      var next = function (n) {
        if (n >= chunks.length) return Promise.resolve();
        return post(chunks[n]).then(function (res) {
          if (res.status === 401) throw new Error("expired");
          if (res.status === 403) throw new Error("forbidden");
          if (!res.ok) throw new Error((res.body && res.body.message) || ("HTTP " + res.status));
          found = found.concat((res.body.data && res.body.data.results) || []);
          return next(n + 1);
        });
      };
      next(0).then(function () {
        var got = {};
        found.forEach(function (f) { got[f.key] = f.jan; });
        var hits = [], missing = [];
        sheet.rows.forEach(function (r) { if (got[r.key]) hits.push({ key: r.key, jan: got[r.key] }); else missing.push(r.key); });
        window.Asc.scope.wms = { head: sheet.head, jan: sheet.jan, added: sheet.added, found: hits, missing: missing };
        window.Asc.plugin.callCommand(writeSheet, false, true, function () {
          done("入れた JAN: " + hits.length + " 行（緑）\nまだ分からない: " + missing.length + " 行（黄色）" +
            (missing.length ? "\n→ 保存して Chongko に読み込むと、残りを Web などで調べます。" : ""));
        });
      }).catch(function (e) {
        var m = String(e && e.message || e);
        done(m === "expired" ? "鍵の期限が切れています。このタブを閉じて（保存されます）、Chongko の書類から開き直してください。"
          : m === "forbidden" ? "この操作の権限がありません（発注を見る権限が必要です）。"
          : "問い合わせに失敗しました: " + m, true);
      });
    });
  }

  function done(text, err) {
    busy = false;
    $("fill").disabled = false;
    say(text, err);
  }

  window.Asc.plugin.init = function () {
    readKey();
    showKey();
    $("fill").addEventListener("click", fill);
  };
  window.Asc.plugin.button = function () { this.executeCommand("close", ""); };
})(window);
