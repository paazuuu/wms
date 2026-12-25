// 仕入れ案件の読み取り (0235): the pure parts — what the AI is told, the
// shape it answers in, and its answer made tidy. Kept apart so they can be
// tested without the AI.

export type PcKind = "inquiry" | "answer" | "reply" | "confirm" | "invoice" | "delivery";

export const PC_KINDS: PcKind[] = ["inquiry", "answer", "reply", "confirm", "invoice", "delivery"];

export type PcLine = {
  jan_code: string | null;
  maker: string | null;
  product_code: string | null;
  name: string | null;
  name_en: string | null;
  class_code: string | null;
  wished_qty: number | null;
  available: "yes" | "no" | "partial" | null;
  available_qty: number | null;
  reply_qty: number | null;
  confirmed_qty: number | null;
  delivered_qty: number | null;
  unit_price: number | null;
  note: string | null;
  /** The ordered product (its line_no in the expected set) it is (0253). */
  match_no?: number | null;
  /** The row of the sheet it came from (as Excel numbers it, 0257). */
  row_no?: number | null;
  /** The row's other columns, by their heading (0263): what the step does
   * not need is kept behind, not dropped. */
  extra?: Record<string, string> | null;
  /** What the supplier asks for it, as its sheet says (0275): list_price,
   * rate, unit — kept as the supplier's prices when the step is saved. */
  price_info?: Record<string, string> | null;
  /** What judging the file's own values found wrong with the line (0279):
   * shown on the row before anything is looked up. */
  content?: string[] | null;
  /** The 単価 as read, when it was a rounding of the line's 金額 ÷ 数量 and
   * so set back to that (0297). */
  price_read?: number | null;
  /** The 注文日 a delivery note or bill gives the line (0293): on the line
   * itself, or on a row of a date alone heading the lines under it. */
  order_date?: string | null;
  /** A bill's line: its amount (金額), from which a missing unit price is
   * worked out; and how many pieces a case holds (入数), to set the count
   * against an order made in cases. */
  amount?: number | null;
  pack_qty?: number | null;
};

/** A product of the case, as the reading is told to expect it (0253). */
export type PcExpect = { no: number; jan?: string | null; code?: string | null; maker?: string | null; name?: string | null; qty?: number | null };

export type PcHeader = {
  supplier: string | null;
  doc_date: string | null;
  class_code: string | null;
  title: string | null;
  invoice_no: string | null;
  amount: number | null;
  /** A bill: the carriage (運賃・送料) in [amount], and what was owed
   * before (前月からの繰越) in it — not goods. */
  freight?: number | null;
  carry_over?: number | null;
  /** A bill: 前月御請求額 and 御入金額 (minus: given back) (0298). */
  prev_amount?: number | null;
  received?: number | null;
  /** Where on the paper each thing is written (0298): the boxes the 資料
   * of a bill paid twice draws. */
  marks?: PcMark[];
};

/** A thing on a paper and where it is (0298): [box] is [x0, y0, x1, y1]
 * with the page's width and height each 1000, from its top left; [page]
 * from 1; [value] the number written there, when it is one. */
export type PcMark = {
  field: string;
  page: number;
  box: [number, number, number, number];
  value?: number | null;
  /** What is written there in words: a payment row's 備考, a handwritten
   * note (memo) — e.g. 「11月2日入金分」 (0302). */
  note?: string | null;
};

/** What a bill's (or transfer slip's) marks may name. */
export const PC_MARK_FIELDS = [
  "doc_date", "amount", "prev_amount", "received", "carry_over", "purchase", "tax", "payment", "payee", "status", "memo",
] as const;

const NUM_FIELDS = ["wished_qty", "available_qty", "reply_qty", "confirmed_qty", "delivered_qty"] as const;

const nullableNum = { type: "number", nullable: true };
const nullableStr = { type: "string", nullable: true };

export const PC_SCHEMA = {
  type: "object",
  properties: {
    header: {
      type: "object",
      properties: {
        supplier: nullableStr, doc_date: nullableStr, class_code: nullableStr, title: nullableStr,
        invoice_no: nullableStr, amount: nullableNum, freight: nullableNum, carry_over: nullableNum,
        prev_amount: nullableNum, received: nullableNum,
        marks: {
          type: "array",
          nullable: true,
          items: {
            type: "object",
            properties: {
              field: { type: "string", enum: [...PC_MARK_FIELDS] },
              page: { type: "number", nullable: true },
              box: { type: "array", items: { type: "number" } },
              value: nullableNum,
              note: nullableStr,
            },
          },
        },
      },
    },
    lines: {
      type: "array",
      items: {
        type: "object",
        properties: {
          jan_code: nullableStr, maker: nullableStr, product_code: nullableStr, name: nullableStr,
          name_en: nullableStr, class_code: nullableStr, wished_qty: nullableNum,
          available: { type: "string", enum: ["yes", "no", "partial", "unknown"], nullable: true },
          available_qty: nullableNum, reply_qty: nullableNum, confirmed_qty: nullableNum,
          delivered_qty: nullableNum, unit_price: nullableNum, note: nullableStr, match_no: nullableNum,
          order_date: nullableStr, amount: nullableNum, pack_qty: nullableNum,
          list_price: nullableNum, rate: nullableStr,
        },
      },
    },
  },
  required: ["lines"],
};

/** 注文日 on a delivery note or a bill (0293): which order a line is for.
 * Suppliers write it in many ways (a 月日 column with no year, a 備考 of
 * 「20261020 BL」, a row of a date alone over the rows) — and write other
 * days that are not it (the slip's day, the day it is due to come). */
const ORDER_DATE_WORDS =
  "order_date（注文日）: 各行がどの注文の分かを示す日付。次のどれかで書かれていれば YYYY-MM-DD で入れる。" +
  "(1) 「注文日・発注日・受注日・ご注文日」の列。" +
  "(2) 明細の左端の「月日」の列（例「10月16日」「9/29」）で、序号・注番（10E・11A のような番号）や識別コード（HL・BL）と同じ行にあるもの。年が書かれていなければ書類の日付から補う（書類の日付より後の月なら前の年）。" +
  "(3) 備考などに書かれた 8 桁の日付（例「20261020 BL」の 20261020）。" +
  "(4) 日付だけの行（例「2026/10/01 ご注文分」「【10月1日注文】」）の下の行。" +
  "次は注文日ではないので order_date に入れない: 伝票ごとの見出しの日付（例「26/11/02 10940916 売上」の伝票日付・売上日）、出荷日・納品日・納品予定日、請求日、入金日。" +
  "分からなければ null。";

/** What a bill says that is not a line. */
const BILL_WORDS =
  "header.amount は今回お支払いいただく請求金額（税込。「当月御請求額」「ご請求金額」「総合計」など）。" +
  "header.freight は請求金額に含まれる運賃・送料（なければ null）。header.carry_over は請求金額に含まれる前回からの繰越・未入金の残り（前月御請求額 − 御入金額 など。なければ null）。" +
  "各行の unit_price は 1 個あたりの単価（「単価」「下代」「仕切」）。単価は書類に書かれた数字をそのまま写す。小数点以下も全部写し、絶対に丸めない（58.8 は 58.8、609.5 は 609.5、12.345 は 12.345）。「定価」「上代」「希望小売価格」は単価ではない。単価の欄がなければ null のままにして、行の金額を amount に入れる。" +
  "単価や金額が「サービス」「無償」「0」の行は unit_price を 0 にする。" +
  "入数（1 ケースの個数）の欄があれば pack_qty に。数量は個数（バラの数）で入れ、ケース数（CT・ケース・箱）の欄は数量にしない。" +
  "序号・注番（10E・11A のような注文の番号）は note に「注番 10E」と入れる。class_code は英字の記号だけ（「BL 75」なら BL）。" +
  "振込受付書・振込控え・入金の控えなら header.amount は振込金額（手数料・合計出金額ではない）、header.doc_date は振込日（指定日）。" +
  "header.prev_amount は前月御請求額（前回のご請求額）、header.received は御入金額（今回までに入金された額。仕入先からの返金はマイナス）。書かれていなければ null。" +
  "マイナスの金額（-、−、▲、△ の付いた数）はマイナスの数で入れる。" +
  "header.marks には、書類の上で次の項目が書かれている場所を枠で入れる（書かれている項目だけ）: " +
  "doc_date（書類の日付・請求日。振込の控えなら指定日）、amount（今回の請求金額。振込の控えなら振込金額）、prev_amount（前月御請求額）、" +
  "received（御入金額）、carry_over（繰越金額）、purchase（当月御買上額・今回お買上額）、tax（消費税額）、" +
  "payment（明細の入金・振込の行。行ごとに 1 つ）、payee（振込の控えの受取人）、status（振込の控えの手続状況）、" +
  "memo（手書きの書き込み。備考欄などにペンで書かれた文字。書き込みごとに 1 つ。手書きの文字だけを小さく囲む。行の備考が手書きなら、その行の payment とは別に memo も入れる）。" +
  "box は [ymin, xmin, ymax, xmax] で、ページの高さと幅をそれぞれ 1000 とした数。見出しと数字の両方を囲む。page は 1 から数えたページ。value にはそこに書かれた金額（日付なら null）。" +
  "payment の note には、その行の備考に書かれた文字を写す（手書きも読む。例「3月15日入金分」）。" +
  "memo の note には手書きの文字をそのまま写し、value にはその書き込みが横に書かれている行の金額を入れる（なければ null）。手書きの数字・日付は特によく見て、読めない字は推測しない。";

const KIND_WORDS: Record<PcKind, string> = {
  inquiry: "こちらから仕入先への問い合わせ（希望リスト）。数量の列は wished_qty（希望数・発注希望数）に入れる。",
  answer:
    "仕入先からの回答。在庫の有無を available に（○・有・あり・在庫あり→yes、×・無・なし・欠品・廃番・終売→no、△・一部→partial、わからない→unknown）。" +
    "線で消された行（取り消し線・赤い線）は、その商品を断られたもの: 飛ばさずに読み、available を no、available_qty を 0 にする。" +
    "「定価・上代」は list_price、「掛率・原価率・仕切率」は rate に書かれたまま（例 49%）。どちらも unit_price には入れない。" +
    "「回答数」「在庫数」「出荷可能数」「提供可能数」などは available_qty に。こちらの希望数の列もあれば wished_qty に。",
  reply: "こちらから仕入先への返答。取りたい数量は reply_qty に。",
  confirm: "正式発注（注文書・注文請書）。確定した数量は confirmed_qty に。",
  invoice:
    "仕入先からの請求書（複数の注文をまとめた請求書、請求書兼納品明細のこともある）。各行の単価は unit_price、数量は confirmed_qty、" +
    "行の金額は amount に。header.invoice_no に請求書番号、header.doc_date に請求日。" + BILL_WORDS + ORDER_DATE_WORDS,
  delivery: "納品書・出荷案内。届いた（届く）数量は delivered_qty に。" + ORDER_DATE_WORDS,
};

/** What the AI is told for a document of [kind]. */
export function pcPrompt(kind: PcKind, fileName: string): string {
  return "あなたは仕入れ担当のアシスタントです。添付の書類（または表）は仕入先とのやり取りの書類です。\n" +
    `ファイル名: ${fileName}\n書類の種類: ${KIND_WORDS[kind]}\n` +
    "明細の各行について読み取ってください: jan_code（JANコード8〜13桁。なければ null）、maker（メーカー）、" +
    "product_code（品番）、name（商品名）、" +
    "name_en（英語の一般名称: インボイス用のおおまかな一般名。例 Hair dryer, Rice cooker, Face cream。商品名から考えてよい）、class_code（識別コード: HL・BL のような英字の記号。行の中や日付の横にあれば）、" +
    "数量（上の指示の欄へ）、unit_price（単価）、note（備考）。\n" +
    "header: supplier（仕入先の会社名。当社ではない方）、doc_date（書類の日付 YYYY-MM-DD）、class_code（書類全体の識別コード）、title（件名）。\n" +
    "書類にない項目は null。数字はカンマや円を除いた数（小数は書かれたとおり全部写し、丸めない）。合計・小計・伝票合計・消費税・送料・運賃・振込先・入金・振込・前月繰越・内金・差し引きの行は明細に含めない。" +
    "品名と品番が1つの欄にまとめて書かれていれば分けて入れる。1行も漏らさないこと。";
}

/** The products of the case, set before the reading (0253): the AI matches
 * each line it reads to one of them (match_no) and, for those, need give
 * only the count — less to write, so the reading is quicker, and nothing
 * to look up afterwards. A line that is none of them (発注外) is read in
 * full. */
export function expectSection(expect: PcExpect[]): string {
  if (!expect.length) return "";
  const cell = (v: unknown) => (v === null || v === undefined || v === "" ? "-" : String(v).replace(/[\t\r\n|]+/g, " ").slice(0, 80));
  return "\n\n## この案件で発注した商品（照合の候補）\n" +
    "No | 品番 | JAN | メーカー | 品名 | 発注数\n" +
    expect.slice(0, 400).map((e) => [e.no, e.code, e.jan, e.maker, e.name, e.qty].map(cell).join(" | ")).join("\n") +
    "\n\n照合のしかた:\n" +
    "- 書類の各行が上の候補のどれと同じ商品かを、品番・JAN・品名で判断し、その No を match_no に入れる" +
    "（仕入先独自の略し方・ハイフンや空白の違い・色番号の書き方の違いもありうる）。\n" +
    "- 候補と一致した行は match_no と数量（と、書かれていれば単価・定価・掛率・備考）だけでよい。ほかの欄は null でよい。\n" +
    "- 候補にない商品（発注していない商品）は match_no を null にし、全ての欄を読む。\n" +
    "- 同じ候補に2行を当てない（同じ商品が2行に分かれているときは、数量を足して1行にしてよい）。";
}

/** Matched lines given what the case knows of them (the AI need not have
 * written it): JAN, 品番, maker, name. */
export function fillFromExpect(lines: PcLine[], expect: PcExpect[]): PcLine[] {
  const byNo = new Map(expect.map((e) => [e.no, e]));
  return lines.map((l) => {
    const e = l.match_no == null ? undefined : byNo.get(l.match_no);
    if (!e) return { ...l, match_no: null };
    return {
      ...l,
      jan_code: l.jan_code ?? e.jan ?? null,
      product_code: l.product_code ?? e.code ?? null,
      maker: l.maker ?? e.maker ?? null,
      name: l.name ?? e.name ?? null,
    };
  });
}

// ---- A sheet read by its headings, without the AI (0257) ----

const HEAD: Record<string, RegExp> = {
  code: /^(品番|メーカー品番|メーカー型番|型番|型式|品番号|model|modelno|part\s*(no|number)|item\s*no)$/i,
  jan: /^(jan|janコード|ｊａｎ|jan\s*code|ジャパンコード|ジャンコード|バーコード|ean|ean\s*code|upc|gtin)$/i,
  maker: /^(メーカー|メーカー名|ブランド|ブランド名|製造元|製造者|maker|brand|brand\s*name|manufacturer)$/i,
  name: /^(品名|商品名1?|商品名称|製品名|名称|品目名|item\s*name|description|product\s*name|name)$/i,
  cls: /^(注番|識別|識別コード|区分|class)$/i,
  price: /^(単価|下代|見積単価|仕入単価|卸単価|納入単価|売上単価|販売単価|unit\s*price|price)$/i,
  note: /^(備考|行備考|メモ|注記|note|remarks?)$/i,
  amount: /^(金額|税抜金額|金額税抜|明細金額|売上金額|amount|lineamount)$/i,
  pack: /^(入数|入り数|ケース入数|ct入数|casequantity|pcspercase)$/i,
};
/** A supplier's own number for a product (商品コード 506745 …): theirs, not
 * ours — never taken as the 品番 (0275); left behind with the line. */
const SUPPLIER_CODE_HEAD = /^(品目コード|品目番号|商品コード|製品コード|商品番号|社内コード|自社コード|仕入先コード|取引先コード|得意先コード|item\s*(code|number)|sku)$/i;
/** Headings of what a supplier asks (0275): kept as the line's prices. */
const PRICE_HEAD: Record<string, RegExp> = {
  list_price: /^(定価|小売価格|上代|上代単価|希望小売価格|メーカー希望小売価格|標準価格|参考上代|list\s*price|retail\s*price)$/i,
  rate: /^(原価率|掛率|掛け率|掛|掛け|仕切率|仕切り率|rate)$/i,
  unit: /^(単位|unit)$/i,
};
/** Headings of a column that is never the 識別コード, though it may hold two
 * letters (PC, KG, JP …). */
const NOT_CLS_HEAD = /単位|unit|入数|色|カラー|color|サイズ|size|国|原産|origin|通貨|currency/i;
/** The count each kind of sheet speaks of, by its heading — the most
 * particular first: a purchase order carries 発注数量 and 確定数, and the
 * 確定数 is its count (0263). */
/** A count of cases (注文CT数, 希望数量（CT）, ケース数, 箱数): never taken for
 * pieces — times the 入数 it is (0328). */
const CASES_HEAD = /^(注文|発注|希望|納品|出荷|回答|合計)*(数量?|個数)?(ct|c\/t|ctn|cs|ケース|箱|カートン)(数量?)?$/i;
/** Any heading of pieces, for a sheet whose words are its own. */
const PIECES_HEAD = /^((注文|発注|納品|出荷)?数(量)?合計|合計(数量?|個数)|総(数|数量|個数)|個数(合計)?|バラ数|ピース数|pcs数?)$/i;
/** What a supplier says it can give, beside what was asked (0328): the
 * answer's count, when it is filled in. */
const OFFER_HEAD = /^(確定数量?|回答数量?|出荷可能数|提供可能数|提供可能|可能数|在庫数)$/i;
/** What was asked, on the answer that comes back. */
const ASKED_HEAD = /^(発注数量?|注文数量?|注文数|希望数量?|数量|qty|quantity)$/i;
/** What goes first of a delivery made in parts: said beside the count. */
const PART_HEAD = /^(納品(予定)?数量?|今回(納品|出荷)数量?|見込数量?)$/i;
/** A column of 〇 and × (在庫 …), by its heading. */
const STOCK_HEAD = /^(在庫(有無|状況)?|(提供|出荷|納品)?可否|ご?回答|状況|進捗|ステータス|status)$/i;
/** A row that stands in for the one above it. */
const INSTEAD_WORD = /^(代替え?(品|商品)?|代品|後継(品|商品)?)$/;
const NONE_MARK = /^([×✕✖╳]|x|無(し)?|なし|不可|否|ng|n\/a)$/i;
/** Columns whose words a person needs to see on the line (0328): when it
 * comes, what is short, what was changed. */
const TELL_HEAD = /備考|摘要|納期|(入荷|出荷|納品)予定|進捗|状況|コメント|連絡|在庫|可否/;
const DAY_HEAD = /納期|(入荷|出荷|納品)予定/;
/** What stands under a table in words (内金, 運賃 …): not goods (0328). */
const FOOT_WORD = /合計|小計|総計|内金|運賃|送料|差し?引|消費税|代金/;
/** On a delivery note: named there, and maybe not in the box. */
const SHORT_WORD = /欠品|後送|未納|分納|次回|残り/;
const FREE_WORD = /サービス|無償|無料|サンプル/;
const QTY_HEAD: Record<PcKind, RegExp[]> = {
  inquiry: [/^(発注数量|発注数|発注希望数|希望数|希望数量|希望)$/i, /^(数量|注文数|注文数量|個数|qty|quantity|order\s*qty)$/i],
  answer: [/^(回答数|在庫数|出荷可能数|提供可能数|提供可能|可能数)$/i, /^(数量|qty|quantity)$/i],
  reply: [/^(返答数|返答|最終案)$/i, /^(発注数量|発注数|注文数)$/i, /^(数量|qty|quantity)$/i],
  confirm: [/^(確定数|確定数量|正式発注)$/i, /^(発注数量|発注数|注文数|注文数量)$/i, /^(数量|qty|quantity)$/i],
  invoice: [/^(請求数|請求数量|数量)$/i, /^(個数|納品数|出荷数|売上数|売上数量|qty|quantity)$/i],
  delivery: [/^(納品数|納品数量|出荷数|出荷数量|入荷数|売上数|売上数量)$/i, /^(数量|qty|quantity)$/i],
};
const QTY_FIELD: Record<PcKind, keyof PcLine> = {
  inquiry: "wished_qty", answer: "available_qty", reply: "reply_qty", confirm: "confirmed_qty", invoice: "confirmed_qty",
  delivery: "delivered_qty",
};
const headKey = (v: unknown) => String(v ?? "").normalize("NFKC").replace(/[\s　（）()【】\[\]・:：]/g, "").trim();
export const codeKeyOf = (v: unknown) => String(v ?? "").normalize("NFKC").toUpperCase().replace(/[^A-Z0-9]/g, "");
const cellText = (v: unknown) => String(v ?? "").replace(/　/g, " ").trim();

/** Whether a 13-digit JAN's last digit checks. */
function janChecks(j: string): boolean {
  if (!/^\d{13}$/.test(j)) return false;
  const d = [...j].map(Number);
  const sum = d.slice(0, 12).reduce((a, x, i) => a + x * (i % 2 ? 3 : 1), 0);
  return (10 - (sum % 10)) % 10 === d[12];
}

export type TableRead = {
  lines: PcLine[];
  header_row: number;
  columns: Record<string, number>;
  extra_columns: string[];
  /** What a person should know of the sheet as a whole (0328): its own
   * total that is not the sum of its lines, answers left open, goods named
   * but short, the words under the table (内金 …). */
  notes: string[];
};

/** A number under a table, in words: 「￥８１０、５７２」「10，000－」. */
const footNumber = (v: string): number | null => {
  const m = /[¥￥]\s*([\d,，、.]+)/.exec(v.normalize("NFKC"));
  return m ? n(m[1].replace(/[、.]/g, ",")) : null;
};

/** The heading of a 注文日 column (0293). */
const ORDER_DATE_HEAD = /^(注文日|発注日|受注日|ご注文日|注文年月日|発注年月日|受注年月日|orderdate)$/i;

/** The heading of the order's own number on a supplier's paper (注文NO). Some
 * write the day of the order there (20261001), or the 識別コード (BL). */
const ORDER_NO_HEAD = /^(注文no\.?|注文番号|発注no\.?|発注番号|客先注文no\.?|貴社注文no\.?)$/i;

/** A day written as eight digits alone (20261001). */
const dayOfDigits = (v: string): string | null => {
  const m = /^(20\d{2})(\d{2})(\d{2})$/.exec(v.normalize("NFKC").trim());
  return m ? dateOf(`${m[1]}-${m[2]}-${m[3]}`) : null;
};

/** A day written in a cell (2026/10/01, 2026-10-1, 2026年10月1日, within
 * other words too); with [serial], an Excel day number as well. */
export function dateOf(v: unknown, serial = false): string | null {
  const ok = (y: number, m: number, d: number) => {
    const dt = new Date(Date.UTC(y, m - 1, d));
    return y >= 2000 && y <= 2100 && dt.getUTCMonth() === m - 1 && dt.getUTCDate() === d
      ? `${y}-${String(m).padStart(2, "0")}-${String(d).padStart(2, "0")}`
      : null;
  };
  const t = String(v ?? "").normalize("NFKC").trim();
  if (serial && /^\d{5}(\.\d+)?$/.test(t)) {
    const days = Math.floor(Number(t));
    if (days > 36000 && days < 73000) {
      const dt = new Date(Date.UTC(1899, 11, 30) + days * 86400000);
      return ok(dt.getUTCFullYear(), dt.getUTCMonth() + 1, dt.getUTCDate());
    }
  }
  const m = /(\d{4})\s*[\/\-.年]\s*(\d{1,2})\s*[\/\-.月]\s*(\d{1,2})/.exec(t);
  return m ? ok(Number(m[1]), Number(m[2]), Number(m[3])) : null;
}

/** A heading that only numbers the rows (No., 番号 …): not kept. */
const ROW_NO_HEAD = /^(no\.?|№|番号|連番|行|行番号|#)$/i;

/** The heading row of a sheet (the first, in its top 40 rows, with a 品番 or
 * JAN heading and a count heading) and what its headings alone say each
 * column is. */
export function tableHeads(rows: unknown[][], kind: PcKind): { h: number; col: Record<string, number> } | null {
  for (let h = 0; h < Math.min(rows.length, 40); h++) {
    const heads = (Array.isArray(rows[h]) ? rows[h] : []).map(headKey);
    const col: Record<string, number> = {};
    heads.forEach((t, i) => {
      if (!t) return;
      for (const [k, re] of Object.entries(HEAD)) {
        // A line's 金額 and 入数 are a bill's or a delivery note's (0295); other sheets keep them behind.
        if ((k === "amount" || k === "pack") && kind !== "invoice" && kind !== "delivery") continue;
        if (col[k] === undefined && re.test(t)) col[k] = i;
      }
    });
    // The count this kind speaks of; else any count (a 注文回答 read as an
    // order: the AI then says which count it is, 0274).
    const qtyHeads = [...QTY_HEAD[kind], ...Object.values(QTY_HEAD).flat(), PIECES_HEAD];
    for (const re of qtyHeads) {
      const i = heads.findIndex((t, at) => t && re.test(t) && !Object.values(col).includes(at));
      if (i >= 0) {
        col.qty = i;
        break;
      }
    }
    const cases = casesOf(heads);
    if (col.qty === undefined && cases) Object.assign(col, cases);
    if (col.qty === undefined && col.cases === undefined) continue;
    if (col.code === undefined && col.jan === undefined) {
      // 商品コード whose values are JANs, 項目 or 商品 whose values are 品番:
      // told by what stands under them (0328).
      const prof = columnProfiles(rows, h);
      const j = prof.filter((p) => p.head && p.jan >= 0.6).sort((a, b) => b.jan - a.jan)[0];
      const c = prof.find((p) => ITEM_HEAD.test(headKey(p.head)) && (p.model >= 0.5 || (p.prefixed ?? 0) >= 0.6));
      if (j) col.jan = j.index;
      if (c) col.code = c.index;
      if (!j && !c) continue;
      for (const [k, i] of Object.entries(col)) if (k !== "jan" && k !== "code" && (i === j?.index || i === c?.index)) delete col[k];
      if (!hasCount(col)) continue;
    }
    return { h, col };
  }
  return null;
}

/** A heading that says only "item" (項目, 商品): the 品番 when what stands
 * under it looks like one. */
const ITEM_HEAD = /^(項目|摘要|品目|商品)$/;

/** The count of cases and the 入数 it is taken times, when a sheet gives both. */
function casesOf(heads: string[]): { cases: number; pack: number } | null {
  const pack = heads.findIndex((t) => HEAD.pack.test(t));
  const cases = heads.findIndex((t, i) => i !== pack && !!t && CASES_HEAD.test(t));
  return pack >= 0 && cases >= 0 ? { cases, pack } : null;
}

/** Whether the columns say how many: in pieces, or in cases with their 入数. */
export const hasCount = (col: Record<string, number>): boolean =>
  col.qty !== undefined || (col.cases !== undefined && col.pack !== undefined);

/** The heading row found by what is under it, when no heading names a
 * 品番, JAN and count (0275): the first of the top rows with three or more
 * words, under which a column holds JANs or 品番-like values. Its columns
 * are left for the AI and the checks to say what each is (no column is
 * taken for granted by its place). */
export function headerByContent(rows: unknown[][]): { h: number; col: Record<string, number> } | null {
  for (let h = 0; h < Math.min(rows.length, 30); h++) {
    const head = (Array.isArray(rows[h]) ? rows[h] : []).map(cellText);
    const words = head.filter((t) => t && n(t) === null && !janChecks(t.replace(/[\s-]/g, "")));
    if (words.length < 3) continue;
    const prof = columnProfiles(rows.slice(0, h + 11), h);
    if (prof.some((p) => p.jan >= 0.6 || (p.model >= 0.8 && p.distinct >= 0.8))) return { h, col: {} };
  }
  return null;
}

/** What one column holds (0274): its heading, a few of its values, and how
 * many of its values are JANs that check, digits only, a maker's 品番
 * (letters and digits), a number. */
export interface ColProfile {
  index: number;
  letter: string;
  head: string;
  samples: string[];
  filled: number;
  jan: number;
  digits: number;
  model: number;
  num: number;
  /** Two letters (HL, BL, and others to come): a 識別コード, whatever its
   * heading (行備考, 注番 …). */
  cls: number;
  /** Of its digits-only values, how many stand in the JAN of their row (a
   * maker's own number is part of it, a wholesaler's is not); and how many
   * rows have a value here and no JAN at all (0328). */
  in_jan?: number;
  alone?: number;
  /** Values with a wholesaler's maker number before the 品番 (003---LP2RF). */
  prefixed?: number;
  /** How many of its values differ (a 品番 differs row by row; a 件名 does not). */
  distinct: number;
}

/** 「003---LP2RF-8EF」「306---101036」: a wholesaler's maker number, then the 品番. */
const PREFIXED = /^\d{2,4}-{2,}(?=[A-Za-z0-9])/;

const colLetter = (i: number): string => (i >= 26 ? colLetter(Math.floor(i / 26) - 1) : "") + String.fromCharCode(65 + (i % 26));

export function columnProfiles(rows: unknown[][], h: number): ColProfile[] {
  const head = Array.isArray(rows[h]) ? rows[h] : [];
  const body = rows.slice(h + 1, h + 1 + 60).map((r) => (Array.isArray(r) ? r : []));
  const width = Math.max(head.length, ...body.map((r) => r.length), 0);
  const out: ColProfile[] = [];
  for (let i = 0; i < Math.min(width, 40); i++) {
    const vals = body.map((r) => cellText(r[i])).filter((v) => v);
    if (!vals.length && !cellText(head[i])) continue;
    const share = (f: (v: string) => boolean) => (vals.length ? Math.round((vals.filter(f).length / vals.length) * 100) / 100 : 0);
    const nk = (v: string) => v.normalize("NFKC").replace(/[\s-]/g, "");
    const own = body.filter((r) => cellText(r[i]));
    const janOf = (r: unknown[]) => r.map((c, k) => (k === i ? "" : nk(cellText(c)))).find(janChecks) ?? "";
    const part = (f: (r: unknown[]) => boolean, of: unknown[][]) => (of.length ? Math.round((of.filter(f).length / of.length) * 100) / 100 : 0);
    const digitRows = own.filter((r) => /^\d{5,9}$/.test(nk(cellText(r[i]))));
    out.push({
      index: i,
      letter: colLetter(i),
      head: cellText(head[i]).slice(0, 40),
      samples: [...new Set(vals)].slice(0, 6).map((v) => v.slice(0, 40)),
      filled: vals.length,
      jan: share((v) => janChecks(nk(v))),
      digits: share((v) => /^\d{4,9}$/.test(nk(v))),
      model: share((v) => { const k = codeKeyOf(v); return k.length >= 3 && /[A-Z]/.test(k) && /[0-9]/.test(k) && v.length <= 30; }),
      num: share((v) => n(v) !== null),
      cls: share((v) => /^[A-Za-z]{2}$/.test(v.normalize("NFKC").trim())),
      in_jan: part((r) => janOf(r).includes(nk(cellText(r[i])).slice(0, 5)), digitRows.filter((r) => janOf(r))),
      alone: part((r) => !janOf(r), own),
      prefixed: share((v) => PREFIXED.test(v)),
      distinct: vals.length ? Math.round((new Set(vals).size / vals.length) * 100) / 100 : 0,
    });
  }
  return out;
}

const QTY_MEANS: Record<PcKind, string> = {
  inquiry: "発注する数（発注数量・希望数）", answer: "仕入先が出せる数（回答数・在庫数・提供可能数）", reply: "こちらの返答の数",
  confirm: "確定した数（確定数・正式発注数）", invoice: "請求の数", delivery: "納品された数（納品数・出荷数）",
};
const PLAN_FIELDS = ["code", "supplier_code", "jan", "maker", "name", "cls", "qty", "price", "amount", "pack", "note", "other"] as const;

export const COLUMN_PLAN_SCHEMA = {
  type: "object",
  properties: {
    columns: {
      type: "array",
      items: {
        type: "object",
        properties: { index: { type: "integer" }, field: { type: "string", enum: [...PLAN_FIELDS] }, why: { type: "string" } },
        required: ["index", "field"],
      },
    },
  },
  required: ["columns"],
};

/** What the AI is asked before a sheet is copied (0274): each column's
 * heading and what it holds, to say which is the maker's 品番, which a
 * wholesaler's own code, which the JAN, the count … — by what is in it,
 * not only by its heading. */
export function columnPlanPrompt(profiles: ColProfile[], kind: PcKind): string {
  return [
    "発注・仕入れの Excel を写す前に、各列が何かを判断してください。見出しの言葉だけで決めず、中身の例と割合を見て判断すること。",
    "列の位置（何列目か）で決めないこと。ファイルごとに列の並びも見出しの言葉も違う。",
    "field の意味:",
    "- code: メーカーの品番・型番（例 BLN125-C, J3J2-BK, SXN-150-38, CE755M。英字と数字・ハイフンの組み合わせが多い）。",
    "- supplier_code: 卸・問屋・仕入先が独自に付けた商品コード・社内コード。相手の会社の番号なので当社では使わない。code にしない。",
    "  見出しが「商品コード」ならふつうはこれ（ただし中身が JAN として正しい 13 桁なら jan）。見出しが「品番」でも、中身が数字だけで、別に JAN の列があるなら、ほとんどの場合これ。",
    "- jan: JANコード（8 桁か 13 桁の数字。日本の商品は 45/49 で始まることが多い）。「JANとして正しい割合」が高い列。",
    "- maker: メーカー名・ブランド。 name: 商品名。",
    "- cls: 識別コード（英字2文字。HL, BL のほか、これから別の2文字も出る）。見出しが「行備考」「注番」「備考」など何でも、中身が英字2文字ならこれ。単位（PC, KG）や国（JP）の列は除く。",
    "- 品番の列の値に色などの言葉が付いていても（例「J3J2-BK ｸﾛ」）品番の列とする。",
    "- 見出しのない列も、中身（キャンセル・欠品などの書き込み）を見て note にしてよい。定価・上代・掛率は other（単価ではない）。",
    `- qty: ${QTY_MEANS[kind]}。数量の列がいくつかあるときは、この意味に合う列を 1 つだけ。個数（バラの数）の列があれば、ケース数（CT・ケース・箱）の列ではなくそちら。`,
    "- price: 1 個あたりの単価（単価・下代・仕切）。 amount: 行の金額（数量×単価）。 pack: 入数（1 ケースの個数）。 note: 備考。 other: それ以外（行番号・日付・納品予定など）。",
    "code・jan・qty などは同じ field を 1 列にだけ付ける。メーカーの品番の列が無ければ code は付けない（無理に付けない）。why に日本語で短く理由。",
    "",
    "列:",
    ...profiles.map((p) =>
      `${p.index}（${p.letter}列）「${p.head || "見出しなし"}」 例: ${p.samples.join(" / ") || "（空）"} ` +
      `｜JANとして正しい ${Math.round(p.jan * 100)}%・数字だけ ${Math.round(p.digits * 100)}%・英字+数字 ${Math.round(p.model * 100)}%・数値 ${Math.round(p.num * 100)}%・英字2文字 ${Math.round(p.cls * 100)}%・値の種類 ${Math.round(p.distinct * 100)}%`
    ),
  ].join("\n");
}

/** The AI's answer as a column for each field (the first it gave for each),
 * and why. */
export function tidyColumnPlan(raw: Record<string, unknown>, profiles: ColProfile[]): { col: Record<string, number>; why: string[] } {
  const col: Record<string, number> = {};
  const why: string[] = [];
  const known = new Set(profiles.map((p) => p.index));
  for (const c of Array.isArray(raw.columns) ? raw.columns : []) {
    if (!c || typeof c !== "object") continue;
    const o = c as Record<string, unknown>;
    const i = Number(o.index), f = String(o.field ?? "");
    if (!known.has(i) || !(PLAN_FIELDS as readonly string[]).includes(f) || f === "other") continue;
    if (col[f] !== undefined || Object.values(col).includes(i)) continue;
    const word: Record<string, string> = {
      code: "品番", supplier_code: "仕入先の社内コード（裏に保存）", jan: "JAN", maker: "メーカー", name: "品名", cls: "識別コード",
      qty: "数量", price: "単価", amount: "金額", pack: "入数", note: "備考",
    };
    if (typeof o.why === "string" && o.why.trim()) {
      why.push(`${profiles.find((p) => p.index === i)?.letter}列 → ${word[f] ?? f}: ${o.why.trim().slice(0, 120)}`);
    }
    // A wholesaler's own code is kept behind with the line, not copied as a field.
    if (f !== "supplier_code") col[f] = i;
  }
  return { col, why };
}

/** What a plan of the columns must hold to, whoever made it (0274): the
 * JAN is the column whose values check as JANs; a column of digits only is
 * not the maker's 品番 when there is a JAN beside it (a wholesaler's own
 * code, kept behind) — a column of 品番-like values is taken instead, if
 * there is one; the count is a column of numbers. What was changed, said. */
export function guardColumns(plan: Record<string, number>, profiles: ColProfile[]): { col: Record<string, number>; notes: string[] } {
  const col = { ...plan };
  const notes: string[] = [];
  const P = (i: number | undefined) => profiles.find((p) => p.index === i);
  const free = (i: number) => !Object.values(col).includes(i);
  const name = (p: ColProfile) => `${p.letter}列「${p.head || "見出しなし"}」`;
  const bestJan = [...profiles].sort((a, b) => b.jan - a.jan)[0];
  if (bestJan && bestJan.jan >= 0.6 && (P(col.jan)?.jan ?? 0) < 0.5) {
    for (const [k, v] of Object.entries(col)) if (v === bestJan.index) delete col[k];
    col.jan = bestJan.index;
    notes.push(`JAN は中身が JAN として正しい ${name(bestJan)} にしました`);
  }
  // A supplier's own code (商品コード) is never the 品番, whoever said it was.
  let dropped = false;
  if (P(col.code) && SUPPLIER_CODE_HEAD.test(headKey(P(col.code)!.head))) {
    notes.push(`${name(P(col.code)!)} は仕入先の社内コードなので使いません`);
    delete col.code;
    dropped = true;
  }
  const code = P(col.code);
  const hasJan = (P(col.jan)?.jan ?? 0) >= 0.5;
  // A 品番 of digits that is the maker's own: it stands in the row's JAN
  // (123450 in 4900000123457), or is all a row has to go by (0328).
  const makers = !!code && HEAD.code.test(headKey(code.head)) && ((code.in_jan ?? 0) >= 0.5 || (code.alone ?? 0) >= 0.2);
  if (code && hasJan && code.digits >= 0.8 && code.model < 0.2 && !makers) {
    delete col.code;
    dropped = true;
    notes.push(`${name(code)} は数字だけの仕入先の社内コードなので品番にしません（裏に保存し、品番は JAN から調べます）`);
  }
  if (col.code === undefined) {
    // The 品番 looked for: a column headed so (品番, 型番 …) whose values look
    // like one; else, when one was set aside above, the most 品番-like
    // column — its values differing row by row (not a 件名 repeated).
    const named = (p: ColProfile) => HEAD.code.test(headKey(p.head));
    const ok = (p: ColProfile) => free(p.index) && p.model >= 0.6 && p.jan < 0.2 && p.distinct >= 0.5 &&
      !SUPPLIER_CODE_HEAD.test(headKey(p.head));
    const alt = profiles.filter((p) => free(p.index) && (p.prefixed ?? 0) >= 0.6)[0] ??
      profiles.filter((p) => ok(p) && named(p)).sort((a, b) => b.model - a.model)[0] ??
      (dropped ? profiles.filter(ok).sort((a, b) => b.model - a.model)[0] : undefined) ??
      // Whatever its heading: nearly every value 品番-like and each different.
      profiles.filter((p) => ok(p) && p.model >= 0.8 && p.distinct >= 0.8 && p.head.length > 0).sort((a, b) => b.model - a.model)[0];
    if (alt) {
      col.code = alt.index;
      notes.push(`品番は中身がメーカーの品番らしい ${name(alt)} にしました`);
    }
  }
  // A column of two letters (HL, BL …) is the 識別コード, whatever its
  // heading says (行備考, 注番 …) — not a unit or a country.
  {
    const c = profiles
      .filter((p) => p.cls >= 0.6 && p.filled >= 1 && !NOT_CLS_HEAD.test(p.head) && (free(p.index) || p.index === col.note || p.index === col.cls))
      .sort((a, b) => b.cls - a.cls)[0];
    if (c && c.index !== col.cls && c.cls > (P(col.cls)?.cls ?? 0)) {
      if (col.note === c.index) delete col.note;
      col.cls = c.index;
      notes.push(`識別コードは中身が英字2文字（${c.samples.slice(0, 3).join("・")}）の ${name(c)} にしました`);
    }
  }
  // A column with no heading holding words (キャンセル, 欠品 …): the note.
  if (col.note === undefined) {
    const c = profiles.find((p) => !p.head && free(p.index) && p.filled >= 1 && p.num < 0.2 && p.jan === 0 && p.model < 0.2 && p.cls < 0.5);
    if (c) {
      col.note = c.index;
      notes.push(`見出しのない ${c.letter}列の書き込み（${c.samples.slice(0, 3).join("・")}）は備考として読みます`);
    }
  }
  // A count of cases is not the count: the pieces' column, else cases × 入数.
  if (P(col.qty) && CASES_HEAD.test(headKey(P(col.qty)!.head))) {
    const was = P(col.qty)!;
    const pieces = profiles.find((p) => free(p.index) && p.num >= 0.6 && (PIECES_HEAD.test(headKey(p.head)) || ASKED_HEAD.test(headKey(p.head))));
    const pack = profiles.find((p) => HEAD.pack.test(headKey(p.head)));
    if (pieces) {
      col.qty = pieces.index;
      notes.push(`${name(was)} は箱（CT）の数なので、数量は ${name(pieces)} にしました`);
    } else if (pack) {
      delete col.qty;
      col.cases = was.index;
      col.pack = pack.index;
    }
  }
  if (col.qty === undefined && col.cases !== undefined && col.pack !== undefined) {
    notes.push(`数量は ${name(P(col.cases)!)}（箱の数）× ${name(P(col.pack)!)} で計算します`);
  }
  const qty = P(col.qty);
  if (qty && qty.num < 0.6) notes.push(`数量の ${name(qty)} に数でない値が多くあります`);
  return { col, notes };
}

/** A sheet whose headings say what each column is (品番, JAN or ジャパンコー
 * ド, メーカー, the count of this step …) read row by row, by [plan] (the
 * columns thought over first, 0274; else by the headings alone): at once,
 * and nothing left out. Null when no heading row is found (the AI reads it
 * then). Each line keeps its row number as Excel shows it; the columns not
 * taken (a wholesaler's own code …) are kept behind in [extra]. */
export function tableRead(rows: unknown[][], kind: PcKind, plan?: { h: number; col: Record<string, number> } | null): TableRead | null {
  const found = plan ?? tableHeads(rows, kind);
  if (!found) return null;
  {
    const h = found.h, col = { ...found.col };
    if ((col.code === undefined && col.jan === undefined) || !hasCount(col)) return null;
    const heads = (Array.isArray(rows[h]) ? rows[h] : []).map(headKey);
    const at = (r: number, i: number) => (Array.isArray(rows[r]) ? cellText((rows[r] as unknown[])[i]) : "");
    const anyIn = (i: number) => rows.some((_, r) => r > h && n(at(r, i)) !== null);
    // An answer's count is what the supplier can give (確定数), when that
    // column is filled in; where it is left empty, what was asked (0328).
    let askedCol = -1;
    if (kind === "answer" && col.qty !== undefined) {
      const free = (i: number) => i === col.qty || !Object.values(col).includes(i);
      const offer = heads.findIndex((t, i) => !!t && OFFER_HEAD.test(t) && free(i) && anyIn(i));
      if (offer >= 0) {
        askedCol = offer !== col.qty ? col.qty : heads.findIndex((t, i) => !!t && ASKED_HEAD.test(t) && free(i) && i !== offer && anyIn(i));
        col.qty = offer;
      }
    }
    const countCol = col.qty ?? col.cases;
    // Cases beside the pieces: the count of a row whose pieces are left out.
    const casesCol = heads.findIndex((t, i) => i !== countCol && i !== col.pack && !!t && CASES_HEAD.test(t));
    const packCol = col.pack ?? heads.findIndex((t) => HEAD.pack.test(t));
    const used = new Set(Object.values(col));
    const stockCol = kind === "answer" || kind === "reply" ? heads.findIndex((t, i) => !!t && STOCK_HEAD.test(t) && !used.has(i)) : -1;
    const notes: string[] = [];
    const totals: { qty: number | null; amount: number | null }[] = [];
    const feet: string[] = [];
    const num = (x: number) => x.toLocaleString("en-US");
    let sumQty = 0, sumAmount = 0, open = 0, short = 0, nameOnly = 0, back = 0, backQty = 0, instead = 0;
    // The columns not taken, kept behind by their heading — one with no
    // heading but with something written in it by its letter (N列).
    const width = Math.max(heads.length, ...rows.slice(h + 1).map((r) => (Array.isArray(r) ? r.length : 0)));
    const extraCols = Array.from({ length: width }, (_, i) => [heads[i] ?? "", i] as const)
      .filter(([t, i]) => !used.has(i) && (t ? !ROW_NO_HEAD.test(t) : rows.slice(h + 1).some((r) => Array.isArray(r) && cellText(r[i]))))
      .map(([t, i]) => [t ? cellText((rows[h] as unknown[])[i]) : `${colLetter(i)}列`, i] as const);
    const priceCols = Object.entries(PRICE_HEAD)
      .map(([k, re]) => [k, heads.findIndex((t, i) => t && re.test(t) && !used.has(i))] as const)
      .filter(([, i]) => i >= 0);
    const lines: PcLine[] = [];
    // 注文日 (0293): a column of it, else a row of a date alone over the rows.
    const dateCol = heads.findIndex((t, i) => !!t && ORDER_DATE_HEAD.test(t) && !used.has(i));
    const orderNoCol = heads.findIndex((t, i) => !!t && ORDER_NO_HEAD.test(t) && !used.has(i));
    let dateLabel: string | null = null;
    for (let r = h + 1; r < rows.length; r++) {
      const row = Array.isArray(rows[r]) ? rows[r] : [];
      const get = (k: string) => (col[k] === undefined ? "" : cellText(row[col[k]]));
      // 「J3J2-BK ｸﾛ」: the 品番, and the colour word after it kept behind.
      const [code, codeRest] = splitCode(get("code"));
      const janRaw = get("jan").normalize("NFKC").replace(/[\s-]/g, "");
      // A row of a date alone (no JAN, no count): the 注文日 of the rows under it.
      if (!janRaw && n(get("qty")) === null) {
        const words = row.map(cellText).filter(Boolean);
        const d = words.length > 0 && words.length <= 3 ? words.map((w) => dateOf(w)).find((x) => x) : null;
        if (d) {
          dateLabel = d;
          continue;
        }
      }
      const hasJan = /^\d{8,14}$/.test(janRaw);
      const said = row.map(cellText).filter(Boolean).join(" ");
      const atCount = n(cellText(row[countCol])), atAmount = n(get("amount"));
      const words = row.map(cellText).filter((v) => v && n(v) === null);
      // The sheet's own total: a row that says so, or numbers alone.
      if (/合計|小計|総計|total/i.test(said) && !(hasJan && atCount !== null) || (!code && !janRaw && words.length === 0 && (atCount !== null || atAmount !== null))) {
        const foot = footNumber(said);
        if (foot !== null) feet.push(...words.filter((w) => footNumber(w) !== null));
        else if (atCount !== null || atAmount !== null) totals.push({ qty: atCount, amount: atAmount });
        continue;
      }
      // Words under the table (内金金額 ￥600,000), not goods.
      if (!janRaw && atCount === null && FOOT_WORD.test(said)) {
        feet.push(...words.filter((w) => footNumber(w) !== null));
        continue;
      }
      // Neither a 品番 nor a JAN: a product named and counted all the same
      // (a set with no JAN yet), else nothing to read.
      const nameHere = get("name");
      const boxes = casesCol >= 0 ? n(cellText(row[casesCol])) : null;
      // The headings written again over a second table in the sheet.
      if (n(cellText(row[countCol])) === null && headKey(row[countCol]) === heads[countCol] && heads[countCol]) continue;
      if (!code && !janRaw) {
        if (!nameHere || !((atCount ?? boxes ?? 0) > 0) || FOOT_WORD.test(nameHere) || n(nameHere) !== null) continue;
        nameOnly++;
      }
      // Cases (CT) with their 入数 are pieces.
      const inCase = packCol >= 0 ? n(cellText(row[packCol])) : null;
      let qty = col.qty !== undefined ? n(get("qty")) : atCount !== null && inCase !== null ? atCount * inCase : null;
      if (qty === null && boxes !== null && boxes > 0 && inCase !== null) qty = boxes * inCase;
      const loose = qty === null && (boxes ?? (col.qty === undefined ? atCount : null) ?? 0) > 0;
      let unsaid = false;
      if (qty === null && askedCol >= 0) {
        qty = n(cellText(row[askedCol]));
        unsaid = qty !== null;
        if (unsaid) open++;
      }
      sumQty += atCount ?? 0;
      sumAmount += atAmount ?? 0;
      const orderNo = orderNoCol >= 0 ? cellText(row[orderNoCol]).normalize("NFKC") : "";
      const cls = get("cls").normalize("NFKC").trim() || (/^[A-Za-z]{2}$/.test(orderNo) ? orderNo : "");
      const line: PcLine = {
        jan_code: /^\d{8,14}$/.test(janRaw) ? janRaw : null,
        maker: get("maker") || null,
        product_code: code || null,
        name: get("name") || null,
        name_en: null,
        class_code: /^[A-Za-z]{1,4}[0-9]{0,2}$/.test(cls) ? cls.toUpperCase() : null,
        wished_qty: null, available: null, available_qty: null, reply_qty: null, confirmed_qty: null, delivered_qty: null,
        unit_price: null,
        note: get("note") || null,
        row_no: r + 1,
      };
      if (!code && !janRaw) line.content = ["品番もJANもなく、商品名だけの行です"];
      if (loose) line.content = [...(line.content ?? []), `箱（CT）の数だけで入数がなく、個数が決まりません: ${boxes ?? atCount} CT`];
      // 単価, else the line's 金額 over its count (0295).
      const amount = n(get("amount"));
      const pack = n(get("pack"));
      if (kind === "invoice") {
        const p = priceRead(n(get("price")), amount, qty);
        line.unit_price = p.price;
        if (p.read !== undefined) withPriceNote(line, p.read);
      } else line.unit_price = n(get("price"));
      // 「サービス」 where the price goes: given free.
      if (line.unit_price === null && FREE_WORD.test(get("price"))) line.unit_price = 0;
      if (amount !== null) line.amount = amount;
      if (pack !== null && pack > 1) line.pack_qty = pack;
      const orderDate = (dateCol >= 0 ? dateOf(row[dateCol], true) : null) ?? dayOfDigits(orderNo) ?? dateLabel;
      if (orderDate) line.order_date = orderDate;
      const extra: Record<string, string> = {};
      for (const [head, i] of extraCols) {
        const v = cellText(row[i]);
        if (v) extra[head.slice(0, 40)] = v.slice(0, 200);
        // What the row's other columns tell a person: on its 備考, unless
        // it is a code (11E, BL 68) or there already.
        const key = heads[i] ?? "";
        if (!v || i === stockCol || (!PART_HEAD.test(key) && (line.note ?? "").includes(v))) continue;
        const day = DAY_HEAD.test(key);
        const tells = PART_HEAD.test(key)
          ? n(v) !== null && n(v) !== qty
          : TELL_HEAD.test(key) && !OFFER_HEAD.test(key) && (day || /[ぁ-んァ-ヶｦ-ﾟ一-龠]/.test(v));
        if (tells) line.note = [line.note, `${head}: ${day ? dateOf(v, true) ?? v : v}`].filter(Boolean).join(" / ").slice(0, 300);
      }
      if (codeRest) extra["品番の後ろの語"] = codeRest;
      // What the supplier asks for it (0275): 定価, 掛率, 単位 — for the prices kept.
      const priceInfo: Record<string, string> = {};
      for (const [k, i] of priceCols) {
        const v = cellText(row[i]);
        if (v) priceInfo[k] = v.slice(0, 40);
      }
      if (Object.keys(priceInfo).length) line.price_info = priceInfo;
      if (Object.keys(extra).length) line.extra = extra;
      (line as Record<string, unknown>)[QTY_FIELD[kind]] = qty;
      if (kind === "answer" && qty !== null) line.available = qty > 0 ? "yes" : "no";
      if (unsaid) line.note = [line.note, "確定数は空欄（数量は注文の数）"].filter(Boolean).join(" / ");
      // 在庫 ×, 不可, 終売: none; 〇 is as counted; other words are told (0328).
      const stock = stockCol >= 0 ? cellText(row[stockCol]).normalize("NFKC") : "";
      if (stock && (NONE_MARK.test(stock) || CANCEL_WORD.test(stock))) {
        if (kind === "answer") {
          line.available = "no";
          line.available_qty = 0;
        } else line.reply_qty = 0;
      }
      if (stock && !/^[〇○◯◎oO有可]$/.test(stock) && !(line.note ?? "").includes(stock)) {
        line.note = [line.note, `${cellText((rows[h] as unknown[])[stockCol])}: ${stock}`].filter(Boolean).join(" / ").slice(0, 300);
      }
      // A supplier's answer marking the row キャンセル・欠品・廃番・終売: none to be had.
      if (kind === "answer" && CANCEL_WORD.test(`${line.note ?? ""} ${Object.values(extra).join(" ")}`)) {
        line.available = "no";
        line.available_qty = 0;
      }
      // A 代替品 under a 廃番: the goods above it are not to be had, this is.
      if (kind === "answer" || kind === "reply") {
        const gone = CANCEL_WORD.exec(line.name ?? "")?.[0];
        const above = lines[lines.length - 1];
        if (above && row.some((c) => INSTEAD_WORD.test(cellText(c).normalize("NFKC")))) {
          const of = above.product_code ?? above.jan_code ?? above.name;
          line.content = [...(line.content ?? []), `代替品です（${of} の代わり）: 注文にない品番なので確かめてください`];
          line.note = [line.note, `代替品: ${of} の代わり`].filter(Boolean).join(" / ").slice(0, 300);
          if (CANCEL_WORD.test(`${above.name ?? ""} ${above.note ?? ""}`)) {
            if (kind === "answer") above.available = "no";
            (above as Record<string, unknown>)[QTY_FIELD[kind]] = 0;
            above.content = [`廃番などで代替品に替わっています: 数は 0 にしました`];
          }
          instead++;
        } else if (gone) {
          line.content = [...(line.content ?? []), `商品名に「${gone}」とあります: 手に入るか確かめてください`];
        }
      }
      // Goods sent back, on the delivery note as a count below nothing.
      if (kind === "delivery" && (line.delivered_qty ?? 0) < 0) {
        line.content = [...(line.content ?? []), `返品の行です（${num(line.delivered_qty!)}）: 入荷の画面では0個として扱うので、注文の納品から引いてください`];
        back++;
        backQty += line.delivered_qty!;
      }
      // Named on the delivery note, and said to be short or to follow.
      const shortSaid = kind === "delivery" ? SHORT_WORD.exec(line.note ?? "")?.[0] : undefined;
      if (shortSaid) {
        line.content = [...(line.content ?? []), `「${shortSaid}」と書かれています: 届いた数か確かめてください`];
        short++;
      }
      lines.push(line);
    }
    if (!lines.length) return null;
    const what = col.qty === undefined ? "箱（CT）" : "数量";
    const qs = totals.map((x) => x.qty).filter((x): x is number => x !== null);
    if (qs.length && !qs.includes(sumQty) && qs.reduce((a, b) => a + b, 0) !== sumQty) {
      notes.push(`ファイルに書かれた${what}の合計は ${num(qs[qs.length - 1])}、読んだ ${lines.length} 行の合計は ${num(sumQty)} です`);
    }
    // Amounts are rounded line by line: a yen a line is no difference.
    const as = totals.map((x) => x.amount).filter((x): x is number => x !== null);
    const near = (a: number) => Math.abs(a - sumAmount) <= lines.length;
    if (sumAmount && as.length && !as.some(near) && !near(as.reduce((a, b) => a + b, 0))) {
      // Several totals: the last when it is the whole, else all of them (a
      // table for each slip).
      const last = as[as.length - 1], all = as.reduce((a, b) => a + b, 0);
      notes.push(`ファイルに書かれた金額の合計は ${num(as.length > 1 && last < all - last ? all : last)}、読んだ行の合計は ${num(sumAmount)} です`);
    }
    if (open) notes.push(`確定数が空欄の行が ${open} 行あります（返事待ちか確かめてください）`);
    if (instead) notes.push(`代替品の行が ${instead} 行あります（もとの品番と替えてよいか確かめてください）`);
    if (back) notes.push(`返品の行が ${back} 行、合計 ${num(backQty)} あります。入荷の画面では0個として扱うので、注文の納品から引いてください`);
    if (short) notes.push(`欠品・後送などと書かれた行が ${short} 行あります（届いた数か確かめてください）`);
    if (nameOnly) notes.push(`品番もJANもない行が ${nameOnly} 行あります（商品名だけ）`);
    if (feet.length) notes.push(`表の下の記載: ${feet.map((x) => x.normalize("NFKC").replace(/[\s　]+/g, " ").replace(/(\d)[、.](?=\d)/g, "$1,").replace(/[ー-]$/, "").trim()).join("・").slice(0, 300)}`);
    return { lines, header_row: h + 1, columns: col, extra_columns: extraCols.map(([t]) => t), notes };
  }
}

/** The labels a bill's sheet writes beside (or over) what it says as a
 * whole. The amount asked: the surest words first. */
const BILL_NO_LABEL = /^(ご?請求書?(番号|no\.?|№|#)|invoice(no\.?|number|#))$/i;
const BILL_DAY_LABEL = /^(ご?請求(年月)?日|請求書(発行)?日|発行(年月)?日|invoicedate)$/i;
const BILL_FROM_LABEL = /^(請求元|発行元|発行者)$/;
const BILL_AMOUNT_LABELS = [
  /^((今回|当月|今月)の?[ごご御]?請求(金)?額|[ご御]請求(金)?額|請求(金)?額)(税込(み)?|円)?$/,
  /^([ご御]?お?支払(い)?(金)?額|総合計|総計|税込(み)?合計(金額)?|合計(金)?額?税込(み)?|grandtotal|totaldue|amountdue)$/i,
  /^(合計金?額?|total(amount)?)$/i,
];
/** The total written in words under a table: 「総合計込み金額 ￥2,161,954」;
 * 差引 is what is left to pay after the 内金, not the bill's amount. */
const FOOT_TOTAL = [/総合計/, /税込(み)?合計/, /合計/];
const BILL_PREV_LABEL = /^前(月|回)の?[ご御]?請求(金)?額$/;
const BILL_RECEIVED_LABEL = /^([ご御]?入金(金)?額)$/;
const BILL_CARRY_LABEL = /^(前(月|回)からの)?繰越(金)?額?$/;
const BILL_FREIGHT_LABEL = /^(運賃|送料|配送料|運賃送料)$/;

/** What a bill given as a sheet says outside its lines (headings at [h]):
 * its number, day, who from, and the amount asked — read by the labels, no
 * AI. 小計 and 消費税 are never the amount asked. */
export function sheetBillHeader(rows: unknown[][], h: number, codeCols: number[] = []): PcHeader {
  const out: PcHeader = { supplier: null, doc_date: null, class_code: null, title: null, invoice_no: null, amount: null };
  const at = (r: number, c: number) => (Array.isArray(rows[r]) ? cellText(rows[r][c]) : "");
  // A cell's own number, without a unit or a currency mark; a day is none.
  const num = (t: string) => (/^[-−－‐▲△]?[¥￥]?[-−－‐▲△]?[\d,，]+(\.\d+)?円?$/.test(t.normalize("NFKC")) ? n(t.normalize("NFKC")) : null);
  const key = (t: string) => headKey(t).replace(/[／\/]/g, "");
  let rank = BILL_AMOUNT_LABELS.length, footRank = FOOT_TOTAL.length;
  let foot: number | null = null;
  for (let r = 0; r < rows.length; r++) {
    if (r === h || !Array.isArray(rows[r])) continue;
    // A row of the table (a 品番 in its column) says nothing of the whole.
    const inTable = r > h && codeCols.some((c) => at(r, c) && /\d/.test(at(r, c)));
    if (inTable) continue;
    for (let c = 0; c < rows[r].length; c++) {
      const cell = at(r, c);
      if (!cell || num(cell) !== null) continue;
      // 「総合計込み金額　￥2，161，954」: words and their number in one cell.
      const inCell = r > h ? footNumber(cell) : null;
      if (inCell !== null) {
        if (/内金|差し?引/.test(cell)) continue;
        if (/運賃|送料/.test(cell)) out.freight ??= inCell;
        else {
          const i = FOOT_TOTAL.findIndex((re) => re.test(cell));
          if (i >= 0 && i < footRank) {
            footRank = i;
            foot = inCell;
          }
        }
        continue;
      }
      // 「請求書番号：R-201」 in one cell, else what stands to its right, up
      // to the next words.
      const [, own, rest] = /^([^:：]{2,20})[:：]\s*(.+)$/.exec(cell) ?? [];
      const label = key(own ?? cell);
      const right: string[] = rest ? [rest.trim()] : [];
      for (let k = c + 1; !rest && k < rows[r].length; k++) {
        const v = at(r, k);
        if (!v) continue;
        if (right.length && num(v) === null) break;
        right.push(v);
        if (num(v) === null) break;
      }
      // Under it, when nothing stands to its right (a box of totals).
      const under = r + 1 !== h && r + 1 < rows.length ? at(r + 1, c) : "";
      const nums = right.map(num).filter((x): x is number => x !== null);
      const value = nums.length ? nums[nums.length - 1] : num(under);
      const words = right[0] ?? under;
      if (BILL_NO_LABEL.test(label)) {
        if (!out.invoice_no && words && words.length <= 40) out.invoice_no = words;
      } else if (BILL_DAY_LABEL.test(label)) {
        out.doc_date ??= dateOf(words, true);
      } else if (BILL_FROM_LABEL.test(label)) {
        if (!out.supplier && words && num(words) === null) out.supplier = words.slice(0, 100);
      } else if (value !== null) {
        const i = BILL_AMOUNT_LABELS.findIndex((re) => re.test(label));
        if (i >= 0 && i <= rank) {
          rank = i;
          out.amount = value;
        } else if (BILL_PREV_LABEL.test(label)) out.prev_amount ??= value;
        else if (BILL_RECEIVED_LABEL.test(label)) out.received ??= value;
        else if (BILL_CARRY_LABEL.test(label)) out.carry_over ??= value;
        else if (r > h && BILL_FREIGHT_LABEL.test(label)) out.freight ??= value;
      }
    }
  }
  out.amount ??= foot;
  return out;
}

/** What a supplier writes on a row it cannot fill. */
const CANCEL_WORD = /キャンセル|欠品|在庫なし|在庫切れ|品切れ|廃番|廃盤|終売|生産終了|販売終了|取扱(い)?(不可|中止|なし)|入荷未定|受注(停止|終了|中止)|(製造|生産)中止|未発売|(手配|出荷|供給)不可|入荷なし/;

/** A 品番 cell split into the 品番 and the words after it that are not part
 * of it (「J3J2-BK ｸﾛ」 → J3J2-BK, ｸﾛ): kana or kanji after a space. */
export function splitCode(v: string): [string, string | null] {
  // 「002---MA53-COP」: a wholesaler's maker number before the 品番, not part of it.
  const t = v.trim().replace(PREFIXED, "");
  const m = /^([A-Za-z0-9][A-Za-z0-9\-._/]*)[\s　]+(.+)$/.exec(t);
  if (m && /[A-Za-z0-9]/.test(m[1]) && !/[A-Za-z0-9]/.test(m[2].normalize("NFKC"))) return [m[1], m[2].trim()];
  return [t, null];
}

/** For lines the AI read: the sheet row each came from (by its 品番, else its
 * JAN), and the rows below the headings with a 品番 or a JAN that no line
 * came from — what the reading left out, as Excel numbers them. */
export function sheetRowsOf(lines: PcLine[], rows: unknown[][]): { lines: PcLine[]; unread: number[] } {
  const byCode = new Map<string, number[]>(), byJan = new Map<string, number[]>();
  const dataRows: number[] = [];
  rows.forEach((row, r) => {
    const cells = (Array.isArray(row) ? row : []).map(cellText);
    let has = false;
    for (const c of cells) {
      const j = c.normalize("NFKC").replace(/[\s-]/g, "");
      if (janChecks(j)) {
        byJan.set(j, [...(byJan.get(j) ?? []), r + 1]);
        has = true;
      }
      const k = codeKeyOf(c);
      if (k.length >= 4 && /[A-Z]/.test(k) && /[0-9]/.test(k)) {
        byCode.set(k, [...(byCode.get(k) ?? []), r + 1]);
        has = true;
      }
    }
    if (has) dataRows.push(r + 1);
  });
  const used = new Set<number>();
  const take = (list?: number[]) => list?.find((x) => !used.has(x)) ?? null;
  const out = lines.map((l) => {
    if (l.row_no) {
      used.add(l.row_no);
      return l;
    }
    const at = take(byCode.get(codeKeyOf(l.product_code))) ?? take(l.jan_code ? byJan.get(l.jan_code) : undefined);
    if (at) used.add(at);
    return { ...l, row_no: at };
  });
  return { lines: out, unread: dataRows.filter((r) => !used.has(r)) };
}

/** Lines the AI read given the JAN their sheet row holds, when it left it
 * out (a light model drops long numbers). */
export function jansFromRows(lines: PcLine[], rows: unknown[][]): PcLine[] {
  return lines.map((l) => {
    if (l.jan_code || !l.row_no) return l;
    const row = Array.isArray(rows[l.row_no - 1]) ? rows[l.row_no - 1] : [];
    const j = row.map((c) => cellText(c).normalize("NFKC").replace(/[\s-]/g, "")).find(janChecks);
    return j ? { ...l, jan_code: j } : l;
  });
}

/** Spreadsheet rows as text the AI can read: tab-separated, the first
 * [limit] rows, each cell trimmed. */
export function rowsToText(rows: unknown[][], limit = 400): string {
  return rows.slice(0, limit)
    .map((r) => (Array.isArray(r) ? r : []).map((c) => String(c ?? "").replace(/[\t\r\n]+/g, " ").trim()).join("\t"))
    .filter((t) => t.replace(/\t/g, "").trim() !== "")
    .map((t) => t.slice(0, 1000))
    .join("\n");
}

function s(v: unknown): string | null {
  if (v === null || v === undefined) return null;
  const t = String(v).replace(/　/g, " ").trim();
  return t === "" || t.toLowerCase() === "null" ? null : t;
}

function n(v: unknown): number | null {
  if (typeof v === "number") return Number.isFinite(v) ? v : null;
  const t = s(v);
  if (!t) return null;
  // A minus written −, －, ▲ or △ (0298: a bill of what was paid too much).
  const c = t.replace(/[,，円¥\s]/g, "").replace(/[０-９]/g, (d) => String.fromCharCode(d.charCodeAt(0) - 0xfee0))
    .replace(/^[−－‐▲△]/, "-");
  return /^-?\d+(\.\d+)?$/.test(c) ? Number(c) : null;
}

/** The AI's boxes (0298): known things only, each box turned from the AI's
 * [ymin, xmin, ymax, xmax] to [x0, y0, x1, y1] within 0..1000, a box with
 * no size left out. At most 40. */
export function tidyMarks(v: unknown): PcMark[] {
  const out: PcMark[] = [];
  const fields: readonly string[] = PC_MARK_FIELDS;
  for (const m of (Array.isArray(v) ? v : []) as Record<string, unknown>[]) {
    if (!m || typeof m !== "object" || out.length >= 40) continue;
    const field = s(m.field);
    const b = Array.isArray(m.box) ? m.box.map((x) => (typeof x === "number" ? x : Number(x))) : [];
    if (!field || !fields.includes(field) || b.length !== 4 || b.some((x) => !Number.isFinite(x))) continue;
    const c = (x: number) => Math.min(1000, Math.max(0, Math.round(x)));
    const [ya, xa, yb, xb] = b.map(c);
    const box: [number, number, number, number] = [Math.min(xa, xb), Math.min(ya, yb), Math.max(xa, xb), Math.max(ya, yb)];
    if (box[2] - box[0] < 2 || box[3] - box[1] < 2) continue;
    const page = Math.max(1, Math.round(n(m.page) ?? 1));
    const note = s(m.note)?.slice(0, 120) ?? null;
    out.push({ field, page, box, value: n(m.value), ...(note ? { note } : {}) });
  }
  return out;
}

function jan(v: unknown): string | null {
  const t = s(v);
  if (!t) return null;
  const d = t.replace(/[０-９]/g, (c) => String.fromCharCode(c.charCodeAt(0) - 0xfee0)).replace(/[^0-9]/g, "");
  return d.length >= 8 && d.length <= 14 ? d : null;
}

function code(v: unknown): string | null {
  const t = s(v)?.normalize("NFKC");
  if (!t) return null;
  if (/^[A-Za-z]{1,4}[0-9]{0,2}$/.test(t)) return t.toUpperCase();
  // 「BL 75」「BL 10E」: the 識別コード is the letters before the rest.
  const m = /^([A-Za-z]{2,4})[\s]+\S+$/.exec(t);
  return m ? m[1].toUpperCase() : null;
}

/** The AI's answer made tidy: numbers as numbers, JANs as digits, the
 * 識別コード upper case, "unknown" as nothing, rows with nothing to tell
 * (a name alone: a total, a heading) left out. */
export function tidyAnswer(raw: Record<string, unknown>): { header: PcHeader; lines: PcLine[] } {
  const h = (raw.header && typeof raw.header === "object" ? raw.header : {}) as Record<string, unknown>;
  const date = s(h.doc_date);
  const header: PcHeader = {
    supplier: s(h.supplier),
    doc_date: date && /^\d{4}-\d{2}-\d{2}$/.test(date) ? date : null,
    class_code: code(h.class_code),
    title: s(h.title),
    invoice_no: s(h.invoice_no),
    amount: n(h.amount),
    freight: n(h.freight),
    carry_over: n(h.carry_over),
    prev_amount: n(h.prev_amount),
    received: n(h.received),
    marks: tidyMarks(h.marks),
  };
  const lines: PcLine[] = [];
  for (const r of (Array.isArray(raw.lines) ? raw.lines : []) as Record<string, unknown>[]) {
    const av = s(r.available);
    const line: PcLine = {
      jan_code: jan(r.jan_code),
      maker: s(r.maker),
      product_code: s(r.product_code),
      name: s(r.name),
      name_en: s(r.name_en),
      class_code: code(r.class_code),
      wished_qty: n(r.wished_qty),
      available: av === "yes" || av === "no" || av === "partial" ? av : null,
      available_qty: n(r.available_qty),
      reply_qty: n(r.reply_qty),
      confirmed_qty: n(r.confirmed_qty),
      delivered_qty: n(r.delivered_qty),
      unit_price: n(r.unit_price),
      note: s(r.note),
      match_no: n(r.match_no),
    };
    const orderDate = dateOf(r.order_date);
    if (orderDate) line.order_date = orderDate;
    const amount = n(r.amount);
    const pack = n(r.pack_qty);
    if (amount !== null) line.amount = amount;
    if (pack !== null && pack > 1) line.pack_qty = pack;
    const list = n(r.list_price), rate = s(r.rate);
    if (list !== null || rate) line.price_info = { ...(list !== null ? { list_price: String(list) } : {}), ...(rate ? { rate: rate.slice(0, 40) } : {}) };
    const p = priceRead(line.unit_price, amount, NUM_FIELDS.map((k) => line[k]).find((v) => v !== null) ?? null);
    line.unit_price = p.price;
    if (p.read !== undefined) withPriceNote(line, p.read);
    const named = line.jan_code || line.product_code || line.name || line.match_no !== null;
    const counted = NUM_FIELDS.some((k) => line[k] !== null) || line.available !== null || line.unit_price !== null;
    // A line of a 品番 (or JAN) alone stays: a wish list may give nothing else.
    if (named && (counted || line.maker || line.product_code || line.jan_code)) lines.push(line);
  }
  return { header, lines };
}

/** A number's digits as a whole number and its decimals (58.8 → 588, 1);
 * null for a number JavaScript writes with an exponent. */
function decimalOf(x: number): [bigint, number] | null {
  const t = String(x);
  if (!/^-?\d+(\.\d+)?$/.test(t)) return null;
  const [w, f = ""] = t.split(".");
  return [BigInt(w + f), f.length];
}

/** price × qty = amount, worked in whole numbers (no binary fractions). */
function timesIs(price: number, qty: number, amount: number): boolean {
  const p = decimalOf(price), q = decimalOf(qty), a = decimalOf(amount);
  if (!p || !q || !a) return false;
  return p[0] * q[0] * 10n ** BigInt(a[1]) === a[0] * 10n ** BigInt(p[1] + q[1]);
}

/** amount ÷ qty when it comes out exactly (at most 6 decimals: 11760 ÷ 200
 * = 58.8); null when it never ends (1000 ÷ 3), so no price is made up by
 * rounding. */
export function exactShare(amount: number, qty: number): number | null {
  if (!qty) return null;
  for (let k = 0; k <= 6; k++) {
    const c = Number((amount / qty).toFixed(k));
    if (timesIs(c, qty, amount)) return c;
  }
  return null;
}

/** [price] is [exact] cut or rounded to fewer decimals (58.8 → 59 or 58). */
function roundingOf(price: number, exact: number): boolean {
  const d = decimalOf(exact), p = decimalOf(price);
  if (!d || !p || p[1] >= d[1] || exact < 0) return false;
  const [w, f = ""] = String(exact).split(".");
  for (let k = 0; k < d[1]; k++) {
    const cut = Number(k ? `${w}.${f.slice(0, k)}` : w);
    const up = decimalOf(cut)![0] + 1n; // the next step up at k decimals
    const upN = Number(k ? `${up / 10n ** BigInt(k)}.${String(up % 10n ** BigInt(k)).padStart(k, "0")}` : `${up}`);
    if (price === cut || price === upN) return true;
  }
  return false;
}

/** A line's unit price, never rounded (0297): as written; else its amount
 * over its count when that comes out exactly (a bill with 金額 and no 単価);
 * a line given free (amount 0) costs 0. When the price read is the exact
 * 金額 ÷ 数量 rounded off (59 for 11,760 ÷ 200 = 58.8), the exact one is
 * taken and [read] keeps what was read; a 金額 that does not fit at all
 * (read wrong) leaves the price as written. */
export function priceRead(price: number | null, amount: number | null, qty: number | null): { price: number | null; read?: number } {
  if (price !== null) {
    if (amount === null || amount === 0 || !qty || timesIs(price, qty, amount)) return { price };
    const exact = exactShare(amount, qty);
    return exact !== null && exact !== price && roundingOf(price, exact) ? { price: exact, read: price } : { price };
  }
  if (amount === null) return { price: null };
  if (amount === 0) return { price: 0 };
  return { price: qty ? exactShare(amount, qty) : null };
}

/** [priceRead]'s price alone. */
export function priceOf(price: number | null, amount: number | null, qty: number | null): number | null {
  return priceRead(price, amount, qty).price;
}

/** Says on the line that its 単価 was set back from a rounded reading. */
function withPriceNote(line: PcLine, read: number): void {
  line.price_read = read;
  line.content = [...(line.content ?? []), `単価は 金額÷数量 の ${line.unit_price}（読み取りは ${read}: 丸められていたので直しました）`];
}

/** The first wish's day from a file name: its first 8 digits that make a
 * date (20261113_… → 2026-11-13); null when there are none. */
export function wishDateFromName(name: string): string | null {
  for (const m of name.matchAll(/(?<!\d)(\d{8})(?!\d)/g)) {
    const y = Number(m[1].slice(0, 4)), mo = Number(m[1].slice(4, 6)), d = Number(m[1].slice(6, 8));
    const dt = new Date(Date.UTC(y, mo - 1, d));
    if (y >= 2000 && y <= 2100 && dt.getUTCMonth() === mo - 1 && dt.getUTCDate() === d) {
      return `${m[1].slice(0, 4)}-${m[1].slice(4, 6)}-${m[1].slice(6, 8)}`;
    }
  }
  return null;
}

export const ENGLISH_SCHEMA = {
  type: "object",
  properties: { names: { type: "array", items: { type: "string" } } },
  required: ["names"],
};

/** What the AI is told to give each product an English general name (for
 * the invoice that goes with a shipment). */
export function englishPrompt(names: string[], known: string[] = []): string {
  return "次の商品それぞれに、インボイス（送り状）に書く英語の一般名称を付けてください。" +
    "ブランド名や品番は入れず、税関や運送会社が何の品物か分かるおおまかな一般名（2〜5語、例: Hair dryer, Rice cooker, " +
    "Face cream, Kitchen knife）。入力と同じ順番・同じ数で names に返すこと。\n" +
    (known.length
      ? "当社がこれまで使ってきた名称は次のとおりです。当てはまるものがあれば、必ずその綴りのまま使ってください" +
        `（当てはまらないときだけ新しい名称を付ける）: ${known.slice(0, 150).join(", ")}\n`
      : "") +
    names.map((v, i) => `${i + 1}. ${v.replace(/[\r\n]+/g, " ").slice(0, 200)}`).join("\n");
}

/** The AI's English names, as many as were asked (null where it gave none). */
export function tidyEnglish(raw: Record<string, unknown>, count: number): (string | null)[] {
  const got = Array.isArray(raw.names) ? raw.names : [];
  return Array.from({ length: count }, (_, i) => s(got[i])?.slice(0, 120) ?? null);
}

/** A GTIN (JAN-8, JAN-13 …) whose last digit checks. */
export function gtinOk(d: string): boolean {
  if (!/^\d{8,14}$/.test(d)) return false;
  let sum = 0;
  for (let i = d.length - 2, w = 3; i >= 0; i--, w = w === 3 ? 1 : 3) sum += Number(d[i]) * w;
  return (10 - (sum % 10)) % 10 === Number(d[d.length - 1]);
}

/** 中身の判定 (0279): every file read, by its headings or by the AI, has
 * its own values judged before anything is looked up — a JAN that cannot
 * be one (its length, its check digit), one JAN given to two 品番, one 品番
 * given two JANs. Each line keeps what was found ([content]); [notes] says
 * it in a few lines for the work log. */
export function contentChecks(lines: PcLine[]): { lines: PcLine[]; notes: string[]; flagged: number } {
  const ck = (v: unknown) => String(v ?? "").normalize("NFKC").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const dg = (v: unknown) => String(v ?? "").normalize("NFKC").replace(/[^0-9]/g, "");
  const byJan = new Map<string, Set<string>>(), byCode = new Map<string, Set<string>>();
  const codeOf = new Map<string, string>();
  for (const l of lines) {
    const jan = dg(l.jan_code), code = ck(l.product_code);
    if (!jan || !code) continue;
    codeOf.set(code, l.product_code ?? code);
    if (!byJan.has(jan)) byJan.set(jan, new Set());
    byJan.get(jan)!.add(code);
    if (!byCode.has(code)) byCode.set(code, new Set());
    byCode.get(code)!.add(jan);
  }
  let badDigit = 0, badLength = 0, sharedJan = 0, twoJans = 0;
  const out = lines.map((l) => {
    const had = l.content ?? [];
    const f: string[] = [...had];
    const jan = dg(l.jan_code), code = ck(l.product_code);
    if (jan) {
      if (jan.length !== 13 && jan.length !== 8) {
        f.push(`JANの桁数が ${jan.length} 桁（13桁のはず）`);
        badLength++;
      } else if (!gtinOk(jan)) {
        f.push(`JANのチェック桁が合わない（${jan}）: 書き写しの誤りの可能性`);
        badDigit++;
      }
    }
    if (jan && code && (byJan.get(jan)?.size ?? 0) > 1) {
      f.push(`同じJAN（${jan}）が別の品番にも: ${[...byJan.get(jan)!].filter((c) => c !== code).map((c) => codeOf.get(c) ?? c).join("・")}`);
      sharedJan++;
    }
    if (jan && code && (byCode.get(code)?.size ?? 0) > 1) {
      f.push(`同じ品番に別のJANも: ${[...byCode.get(code)!].filter((j) => j !== jan).join("・")}`);
      twoJans++;
    }
    return f.length > had.length ? { ...l, content: f } : l;
  });
  const notes: string[] = [];
  if (badDigit) notes.push(`中身の判定: JANのチェック桁が合わない行 ${badDigit} 行`);
  if (badLength) notes.push(`中身の判定: JANの桁数がおかしい行 ${badLength} 行`);
  if (sharedJan) notes.push(`中身の判定: 同じJANが別の品番に付いている行 ${sharedJan} 行`);
  if (twoJans) notes.push(`中身の判定: 同じ品番に別のJANが付いている行 ${twoJans} 行`);
  const flagged = out.filter((l, i) => l !== lines[i]).length;
  return { lines: out, notes, flagged };
}
