# Migration Plan

_Additive, non-breaking, migration-first (spec §36, §47). Existing migrations
`0001`–`0009` stay; new work continues the sequence. No `DROP DATABASE`, no
unplanned table re-creation. Every stock change becomes a movement + snapshot
update inside a transaction._

## 0. Compatibility rules

- Extend existing tables with nullable columns / new tables; never break the
  delivery / shipment / stock flows in use.
- Backfill the current single implicit warehouse as a seeded **default company +
  default warehouse**; attach existing `stock_levels`, `delivery_plans`,
  `shipment_plans` to it via nullable `warehouse_id` defaulted to that warehouse.
- Ship each migration with a matching RPC/edge-function change and Flutter repo
  change behind the existing `ApiResult` pattern; keep the test suite green.

## Step-by-step (aligned to spec §46)

> Status: **0010–0042 applied.** Step 13 (seed/demo) deliberately skipped —
> see below.

### 0010 — Tenancy & warehouse (Steps 1) ✅
- `companies`, `warehouses`, `zones`, `bins` (+ bin_type enum/check).
- Seed default company + default warehouse (is_default = true).
- Add nullable `warehouse_id` to `stock_levels`, `delivery_plans`,
  `shipment_plans`; backfill to the default warehouse; keep old queries working.

### 0011 — Warehouse picker/context support (Step 2) ✅
- Views/RPCs to list warehouses with per-warehouse KPI rollups (extends
  `dashboard_metrics` to accept a `warehouse_id`, defaulting to all/default).

### 0012 — Identity, roles, scope (Step 3) ✅ (guards transitional — see permission_model.md)
- Adopt Supabase Auth. `app_users` (link to auth.uid), `roles`, `user_roles`,
  `user_warehouses`. RLS policies keyed on company/warehouse membership.
- SECURITY DEFINER RPCs re-check role + scope; record actor id everywhere.
- `audit_log` table introduced here (used by all later steps).

### 0013/0014 — Inventory ledger (precondition for ops) ✅
- `stock_movements` ledger (signed delta + before/after + reference + actor).
- `stock_levels` kept as the snapshot but **re-keyed to (warehouse_id, jan_code)**
  — the old jan_code-only key made per-warehouse stock impossible. Renaming it to
  `inventory` was dropped as churn: the table already is the snapshot, and not
  touching a table the whole app reads and writes kept the blast radius small.
  A bin-level balance table arrives with put-away, when it is actually needed.
- `apply_stock_movement` is the single place stock moves: locks the row, computes
  the effective delta, appends the movement, updates the snapshot.
- reconcile/cancel/ship/cancel_shipment rewritten to go through it, each also
  writing an `audit_log` entry.
- `stock_ledger()` answers "why did stock change" (spec §18).
- Hardening: mutating routines revoked from PUBLIC/anon/authenticated (Postgres
  grants EXECUTE to PUBLIC by default, so anon could previously call
  `reconcile_delivery_plan` and fabricate stock) and granted to service_role.

### 0015 — Receiving + inspection (Steps 4–5) ✅
- `inspections` / `inspection_items` hanging off a receipt, with
  PASS/FAIL/PARTIAL/HOLD and a **stored** discrepancy (generated column, never
  corrected away — spec §10) and a pass/fail split per line so 47 pass / 3 fail
  is expressible (§38 Scenario B).
- start_inspection (idempotent) / save_inspection_item / complete_inspection
  (refuses to close while lines are unchecked) / inspection_detail.
- `inspections` edge function + Flutter list & detail screens; the home menu's
  検品 entry now points here instead of the dead InventorOS screen.
- Renaming `delivery_plans`→`purchase_orders` and `delivery_reconciliations`→
  `receipts` was deliberately NOT done: the existing names already carry the
  same meaning, and renaming live tables the whole app reads would be churn
  with no behavioural gain. Generalisation can happen if a second inbound
  document type ever appears.

### 0016 — Locations & put-away, opt-in (Step 6) ✅
- `warehouses.uses_locations` (**default false**) is the switch. The operator
  does not use shelf locations, so nothing is created by default and the system
  behaves exactly as before; the capability is designed in for when they adopt
  it. Spec §7 (don't force the hierarchy) and §49 (auto-creation is a toggle).
- The four bins 0010 seeded were removed for warehouses that have not opted in,
  guarded on the ledger so a bin that was ever used is never dropped.
- `bin_stock` per-bin balances + `apply_bin_movement` (the bin analogue of
  apply_stock_movement) + `putaway()`, which refuses when locations are off,
  when bins span warehouses, or when the source does not hold enough.
- `stock_movements.balance_scope` says whether a row's before/after describe the
  warehouse or a bin balance; a put-away redistributes stock, so the warehouse
  total is untouched. `stock_ledger` gained a scope filter defaulting to
  WAREHOUSE, so existing callers see exactly what they saw before.
- Wizard: locations off by default, bin seeding only offered once it is on.

### 0017 — Cycle count + adjustment (Step 10) ✅
- `stock_adjustments`: reason-coded corrections (DAMAGE/LOSS/FOUND/CORRECTION/
  RETURN/OTHER). The movement carries the arithmetic, this table carries *why*.
- `stock_counts` / `stock_count_lines`: a session freezes the current balance
  into its lines, so a later receipt cannot rewrite what the counter measured
  against. `variance` is a generated column.
- Blind counting (spec §40): while the session is open, `stock_count_detail`
  withholds the system quantity and the variance, so the counter cannot anchor
  on them. Both appear once the count is completed. `stock_count_lines` has RLS
  on with **no** read policy, so the masking cannot be bypassed by reading the
  table directly — the RPC is the only way in.
- `complete_stock_count` posts one COUNT movement per non-zero variance and
  leaves uncounted lines alone: not counting something is not the same as
  counting it as zero.
- Everything posts through `apply_stock_movement`, so before + quantity = after
  still holds and each correction lands in the audit log.
- Edge function `stock-ops` (adjustments + count sessions), service role only.
- Works with or without locations, since both are per-warehouse.
- Flutter client `features/stock_ops`: an adjustment screen (direction toggle +
  magnitude + reason chips — a single signed field invites a missing minus, and
  a missing minus doubles stock) and the count list/detail pair. The detail
  screen honours `hide_system`: while a blind session is open it prints
  「確定まで非表示」 instead of a number, and the confirm dialog spells out how
  many uncounted lines will be left alone.
- The home menu's 在庫調整 and 棚卸 now open these Supabase screens. The older
  `features/stock_adjustment` and `features/stock_count` modules stay in the
  tree unreferenced: they are InventorOS clients and belong to the Connector
  work (0022+), not to this step.
- A write needs one warehouse. `writeWarehouseIdProvider` resolves the active
  one, falls back to the sole warehouse when there is exactly one, and returns
  null otherwise — the UI then asks rather than guessing a building.

### 0018 — Picking (Step 7) ✅ · Packing/Shipping (Steps 8–9) unchanged
- `pick_lists`/`pick_tasks`: opening a list snapshots the shipment plan's lines
  into tasks; recording a pick never round-trips through the order, so a short
  or over pick is its own status (`SHORT`/`OVER`, a generated `variance`
  column) rather than being corrected to plan (spec §10).
- Completing a list refuses while any task is untouched — not picking a line
  is not the same as picking it as zero (spec §40) — then moves the shipment
  plan to `packing`, which is exactly the status the existing carton-splitting
  UI already understands. A plan that skips picking entirely (the pre-existing
  flow) still ships fine; picking is additive, not a new gate.
- `bin_id` on a task is accepted only where the warehouse actually uses
  locations (0016) and the bin belongs to it — picking works with or without
  locations, same as the rest of the ledger.
- `ship_plan`/`cancel_shipment` are rewritten to prefer a completed pick
  list's picked quantities over the order lines, and `cancel_shipment` now
  reverses the ledger's own net (`shipped_net`, reading `stock_movements`)
  instead of recomputing from the order lines — so a plan whose lines changed
  after shipping still reverses the exact amount that actually left.
- `stock_availability`: on-hand minus everything reserved by an *open* pick
  list, so a picker's promise reflects what has not already been claimed.
- Edge function `picking` (lists, tasks, availability), service role only.
  `stock_ops`-style grant discipline: every mutating RPC is revoked from
  PUBLIC/anon/authenticated and granted only to service_role (Postgres grants
  EXECUTE to PUBLIC by default, so this has to be explicit every time).
- Flutter client `features/picking_ops`: a pick-list index (start one by
  choosing an open shipment) and a detail screen — each task shows
  planned/picked/variance, tapping one opens quantity + (when the warehouse
  uses locations) a bin dropdown, and the sticky complete action explains a
  pending-task refusal instead of letting the tap silently fail. The home
  menu's ピッキング now opens this instead of the old sales-order checklist
  (`features/picking`, which had no backend of its own — it just filtered
  sales orders client-side with nothing persisted). That module stays in the
  tree unreferenced, same treatment as 0017's stock_adjustment/stock_count.
- Packing and shipping themselves are untouched: cartons, JAN print, 送り状
  and the sender profile still work exactly as before. Packing UI is Step 8
  and shipping-detail polish is Step 9; both are already served by the
  existing shipment screens, so nothing new was required there for this pass.

### 0019 — Inter-warehouse transfer (Step 11) ✅
- `transfer_orders`/`transfer_order_lines`, following the spec's state
  machine verbatim: DRAFT → PENDING_APPROVAL → APPROVED → PICKING →
  IN_TRANSIT → RECEIVING → COMPLETED, with REJECTED off PENDING_APPROVAL and
  CANCELLED off anything before stock has actually left (DRAFT/
  PENDING_APPROVAL/APPROVED/PICKING).
- Picking a line and receiving one both use the nullable-quantity +
  generated-variance shape already established by pick_tasks (0018),
  inspection items (0015) and count lines (0017): a short pick or a transit
  loss is its own recorded number, never silently corrected to plan
  (spec §10). `receive_variance` catches transit loss specifically.
- Stock moves exactly twice: `TRANSFER_OUT` at the source when picking
  completes, `TRANSFER_IN` at the destination when receiving completes —
  both movement types were already anticipated in `stock_movements`' check
  constraint back in 0013.
- Self-approval is refused once both requester and approver are known
  (spec §16 "自己承認禁止"): `requested_by`/`approved_by` are captured from
  `auth.uid()` inside the RPCs, never taken as a parameter. Inactive today —
  same transitional gate as 0012's `has_permission`, since the app still has
  no sign-in — and starts enforcing the moment auth ships.
- Edge function `transfers`, service role only, same grant discipline as
  every ledger-touching function before it (PUBLIC's default EXECUTE grant
  revoked, service_role only).
- Verified live via an aborted transaction: created a throwaway second
  warehouse and a transfer, refused a same-warehouse transfer and an
  out-of-order pick, ran it through a **short pick** (30 requested → 27
  picked) and a **transit loss** (27 shipped → 25 received) to COMPLETED,
  confirmed the source/destination stock levels matched exactly, then let
  the deliberate exception roll all of it back — nothing persisted.
- Flutter client `features/transfers`: a list (create by choosing source +
  destination + line items) and a detail screen that drives the state
  machine one step at a time, with the primary action changing per status
  and a cancel/reject action alongside it while applicable. Completing
  picking or receiving explains a not-all-lines-touched refusal instead of
  letting the tap fail silently, matching 0018's pick-list detail screen.
  Home menu gets a new 倉庫間移動 entry (`field_operations` group).

### 0020 — Audit trail surfacing (Step 12) ✅
- The stock ledger already answered "why did this JAN's quantity change"
  (`stock_ledger`, since 0013/0014 — callable with `jan_code=null` for a
  whole warehouse). What was missing was "who did what" beyond stock:
  approvals, rejections, cancellations, count/inspection completions — all
  already written to `audit_log` by `log_audit` since 0012, nothing ever
  read it back.
- `audit_log` has RLS restricted to `authenticated` only (0012), which the
  still-login-free app never satisfies as `anon` — direct REST reads return
  nothing. `audit_log_query` and `audit_event_types` are SECURITY DEFINER
  RPCs that read through that gate deliberately, the same pattern
  `stock_count_lines`' masking already established: RLS stays closed, the
  RPC is the only way in. Granted broadly (anon/authenticated/service_role),
  same visibility posture as `stock_ledger` — this is a read surface, not a
  mutation.
- Edge function `audit-log`: the query plus a distinct-event-types endpoint,
  so a filter chip row never offers a choice nothing has actually logged.
- CSV export (the other half of the "stock alerts + CSV" workstream picked
  at the start of this pass, not yet delivered): `core/export/csv_export.dart`
  builds an RFC 4180 CSV (quotes only where needed, doubles embedded quotes,
  UTF-8 BOM so Excel on Windows doesn't mis-guess Japanese text) and hands it
  to `file_picker`'s `saveFile` — already a dependency for plan import, so no
  new native permissions. Wired into three places: the new Audit Log screen,
  the per-JAN Stock Ledger screen, and the dashboard's low-stock watch card.
- Flutter client `features/audit`: a list with event-type filter chips and a
  CSV export action. New 監査ログ entry on the home menu (`management` group).

### Step 13 (seed / demo) — deliberately skipped
- Populating "Demo Trading Co." (神戸/大阪 warehouses, demo users, POs/SOs,
  inspections, a sample transfer) means writing fictitious company/product/
  order records into this **live** Supabase project — the one holding the
  operator's real delivery plans and stock. Asked explicitly; the answer was
  to skip it rather than mix demo rows into production data. If a real demo
  is wanted later, it belongs in a separate project (or branch), not here —
  the migrations up to this point apply cleanly to a fresh project with no
  seed step required.

### 0021 — Dashboard task counts (Step 14, partial) ✅
- §23's admin dashboard sketch lists six "today" counts — 入荷予定・検品待ち・
  棚入れ待ち・ピッキング・梱包待ち・出荷待ち — but `dashboard_metrics` had
  never been extended as each flow landed, so inspection/picking/transfer/
  count activity was invisible on the dashboard even though the backends
  existed. Added the missing counts as more keys on the same jsonb response
  (`pending_inspection_count`, `open_picking_count`, `packing_wait_count`,
  `shipping_wait_count`, `open_count_count`, `open_transfer_count`) — no
  signature change, so none of the overload-ambiguity risk 0011/0016 hit.
- Flutter: `TodayTasksRow` — the §24 mobile task-first strip
  ("📥入荷12 📦棚入れ8 🛒ピッキング23…") — now sits above the KPI section on
  the dashboard, each tile a live count that opens its feature. Shown even at
  zero, so "nothing pending" is a visible state rather than an absent one.
- The rest of Step 14 (a management-surface pass: global search, filterable
  tables with a detail drawer, activity timelines) is unstarted — this pass
  only closed the "dashboard doesn't know about half the app" gap.

### 0022 — Global search (Step 14, continued) ✅
- §23's "Global search over items/bins/POs/SOs/customers" — of those, only
  items (stock_levels), inbound plans (delivery_plans, this app's stand-in
  for a PO) and outbound plans (shipment_plans, its SO stand-in) actually
  live in Supabase; suppliers/customers/PO/SO themselves are still
  InventorOS records (a future Connector) and aren't searchable from here.
  Picking and transfer are included too, since both now have their own
  numbers worth finding directly.
- `global_search(p_query, p_warehouse_id, p_limit)`: one UNION ALL across
  stock/delivery/shipment/pick_list/transfer, each capped at `p_limit`
  independently so one category can't crowd out the others. Read-only,
  called directly over PostgREST like `dashboard_metrics`/`stock_ledger` —
  no edge function needed for a read anon is already granted.
- Verified live (read-only call, real data): searching "0901" correctly
  found the matching delivery plan.
- Flutter: `features/search` — a full-screen search reachable from a new
  icon in the top bar, kept deliberately separate from the top bar's
  existing scan box (that field is tuned for one fast job, JAN → Product
  Lookup, and mixing in general search would slow it down). Each result
  opens the real detail screen for its kind (ledger / reconciliation /
  shipment / pick list / transfer detail) rather than a generic viewer.

### 0023 — Per-document activity timeline (Step 14, continued) ✅
- §40: "state machines... are surfaced so an operator sees where a job is."
  `audit_log_query` (0020) could filter by entity_type/event_type but had no
  entity_id filter, so nothing could show "everything that happened to
  *this* transfer" on the transfer's own screen — only the company-wide
  Audit Log list existed.
- `audit_log_for_entity(p_entity_type, p_entity_id, p_limit)`: a separate
  function rather than adding a parameter to the already-shipped
  `audit_log_query` — that RPC is called from the Audit Log screen and
  adding an unrelated filter to it wasn't worth the signature risk for a
  different use case. Read-only, called directly over PostgREST.
- Verified live (aborted transaction): logged three entries across two
  entity ids, confirmed the filtered read returned only the two that
  actually belonged to the entity asked for.
- Flutter: `EntityAuditTimeline`, a compact "what happened to this record"
  card — embedded at the bottom of Transfer Detail and Pick List Detail's
  line list. Renders nothing while loading or on a record with no history,
  so it never displaces the screen's primary content.
- Caught during testing, not in the review: the timeline's connector line
  used `Expanded` inside a `Column` with no bounded height, which crashes
  on real layout (`RenderFlex children have non-zero flex but incoming
  height constraints are unbounded`) — wrapping the row in `IntrinsicHeight`
  fixed it. The widget test that exercises real data is what caught this;
  `flutter analyze` had nothing to say about it.

### 0024 — Real sign-in: Supabase Auth replaces InventorOS login ✅
- The login screen actually pointed at a dead InventorOS (Laravel Sanctum)
  backend the whole time — a separate identity system that never populated
  `auth.uid()`, so every RBAC/self-approval check built since 0010 (`has_permission`,
  `assign_user_role`, etc.) stayed in its "transitional gate" (`auth.uid() is
  null` → allow everything) no matter who was "logged in" in the app. Confirmed
  with the user that login had never really worked, and that Supabase Auth
  should replace it outright rather than run alongside it.
- `bootstrap_first_admin()`: SECURITY DEFINER RPC, solves the chicken-and-egg
  problem of "the first user needs a role but assigning roles requires an
  existing admin" — it assigns `system_admin` to `auth.uid()` exactly once
  (`if not exists (select 1 from public.user_roles)`), a no-op for every sign-in
  after the first. `assign_user_role` / `revoke_user_role` (both gated on
  `user.manage`) and `my_roles()` (the caller's own roles) round out the surface
  an admin needs to manage teammates after their first sign-in. Grants verified
  live via `has_function_privilege`: `anon` denied on all four, `authenticated`
  allowed.
- No self-service sign-up (asked explicitly — small internal team, the admin
  creates each account by hand in the Supabase dashboard).
- Flutter: `SupabaseSessionStorage` (secure-storage-backed access/refresh/expiry),
  `SupabaseAuthInterceptor` + `SupabaseTokenRefresher` attached to every
  Supabase-facing Dio client (`deliveryDioProvider`, `restDioProvider`, the new
  `authDioProvider`) — one shared refresher so a near-expiry token is refreshed
  once, not once per client racing the same (rotatable) refresh token.
  `AuthRepository`/`AuthUser` rewritten against GoTrue (`id` is now the real
  `uuid` string `auth.uid()` resolves to, not an InventorOS integer). Removed
  the `kDebugMode` "skip login" shortcut on the login screen now that signing
  in actually works.
- Caught during implementation, not in review: the real keychain/keystore
  plugin has no test-harness backend, so any screen test that reached a
  Supabase Dio client through the new interceptor would hang forever on the
  session read. Fixed by extracting `SecureKeyValueStore` (an interface
  `SupabaseSessionStorage` depends on instead of `FlutterSecureStorage`
  directly) and giving the test harness's `pumpApp`/`pumpAppWith` a default
  in-memory fake — also added a bounded timeout around every real read/write/
  clear so a genuinely unreachable keyring degrades to "signed out" instead of
  hanging a real device.
- Not yet built: an in-app screen for `assign_user_role`/`revoke_user_role` —
  an admin manages teammates' roles via the RPCs directly (e.g. through the
  Supabase dashboard's SQL editor) until that lands.

### 0025 — Admin: list users with their roles (Step 3, completing 0024) ✅
- 0024 gave an admin `assign_user_role`/`revoke_user_role` but nothing to see
  *who* to assign roles to: `app_users` and `user_roles` both carry a single
  RLS policy ("read own row only"), so even an admin querying them directly
  saw just themselves. `list_app_users()`: SECURITY DEFINER, same
  `user.manage` gate as the writes, returns every user who has ever signed
  in (has an `app_users` row) with their current roles as a nested jsonb
  array. Grants verified live: `anon` denied, `authenticated` allowed.
- Flutter: `features/admin` — `UserManagementScreen`, reachable from the
  Management group. Lists users, an "add role" bottom sheet excludes roles
  already held, removing a role asks for confirmation first. No client-side
  admin check gates the screen itself — consistent with how every other
  feature in this app works (the server's `has_permission` call is the real
  boundary; a non-admin just sees the RPC's own permission error here,
  the same way an unpermitted action anywhere else in the app surfaces).
- 6 widget tests (roster render, no-roles state, empty state, permission-
  denied state, add role, remove role). Caught while writing the "remove
  role" test, not in review: Material 3's default `InputChip` delete
  affordance renders `Icons.clear`, not the pre-M3 `Icons.cancel` — found by
  dumping the screen's actual `Icon` widgets rather than guessing.

### 0026/0027 — AI result store + provider abstraction (Steps 15–16) ✅
- docs/ai_architecture.md §1: AI results never reach WMS data directly — they
  land in a separate store with a confidence and a PENDING_REVIEW state until
  a human acts. Before this, the OCR edge function called Gemini and handed
  the result straight to the client with no record kept of what was asked,
  what came back, or whether it was ever reviewed.
- `ai_analysis` table (id, company/warehouse/delivery_plan/inspection scoping,
  provider, model, task_type, input_hash, output_json, confidence, status
  `PENDING_REVIEW|CONFIRMED|REJECTED`, reviewed_by/at). `product_id`/
  `attachment_id` are plain nullable columns, not FKs — neither table exists
  yet; shaped to fit them later rather than redesigning then. RLS: readable
  only to `ai.review` holders; every write goes through a function, never a
  client insert.
- `find_ai_analysis_reuse`/`record_ai_analysis` (service_role-only — called
  by the OCR edge function, which holds that key server-side) give idempotent
  reuse: the same delivery-note photo resubmitted (a retry, a second crop)
  skips a second Gemini call. `confirm_ai_analysis`/`reject_ai_analysis`
  (`ai.review`-gated) round out the store even though no screen calls them
  yet — spec §31's candidate-review UI is separate, larger future work.
  0027 fixed `record_ai_analysis` to default `company_id` to the single
  seeded company when the caller (today: always) has no company context.
- Verified live (aborted transaction): a fresh hash misses reuse, records a
  row, then the same hash hits reuse and returns the recorded output —
  confirming the idempotency path end-to-end.
- `supabase/functions/ocr-delivery-note`: refactored behind an `AIProvider`
  interface (spec §27) — `GeminiProvider` is the only implementation
  (`qwen` stays a reserved, not-yet-implemented slot, as before); the
  handler no longer talks to Gemini's REST shape directly. Every call now
  hashes the image, checks for reuse, and records the result — the response
  shape is unchanged (`{ data: { provider, lines } }` plus two new additive
  fields, `analysis_id`/`reused`, that the existing Flutter parser already
  ignores), so no mobile client change was needed and today's header/line
  extraction behavior is preserved exactly, per this step's own scope note.

### 0028 — Connector/adapter skeleton (Step 17) ✅
- architecture_target.md §4: external systems (Shopify, carriers, freee,
  InventorOS…) belong behind adapters, never embedded in core logic. Asked
  for explicitly as a **skeleton only** — no adapter talks to an external
  system yet.
- `connectors` (registry: code, name, kind, config, enabled) and
  `connector_runs` (per-sync history: direction, status, summary, error) —
  the same registry-plus-run-log shape `ai_analysis` already established for
  AI calls. RLS: readable only to a new `connector.manage` permission (22nd
  permission, company_admin/system_admin only — same restriction as
  `user.manage`). `list_connectors()`/`set_connector_enabled()` are the only
  writes; both gated and audit-logged.
- Seeded one row: `inventoros` (kind `wms`), registered and disabled, config
  noting it isn't currently reachable and has no adapter — literally the
  position architecture_target.md describes for it ("can later become one
  Connector among others, not the core"), not a working sync.
- Verified live: grants (`anon` denied, `authenticated` allowed),
  `list_connectors()` returns the seeded row with `last_run: null`.
- Flutter: `features/connectors` — a read-only-plus-toggle list screen
  (Management group). Each card states plainly that no adapter is
  implemented yet, so enabling a connector here is understood as registering
  intent, never mistaken for triggering a sync.
- Also removed while investigating this: `features/picking` (application +
  presentation), a fully orphaned InventorOS-era duplicate of `picking_ops`
  with zero references anywhere in the app — dead code, not part of this
  step's scope but found and cleaned up alongside it.

### Post-0028 — InventorOS removed entirely (no new migration; client-only)
- Investigating Step 17 surfaced that InventorOS was never actually
  reachable in this deployment (`apiBaseUrl` defaults to unreachable
  `http://localhost/api/v1`) and nobody runs it — confirmed with the user,
  who decided not to stand it up and to remove the dependency rather than
  leave broken menu entries in the app.
- Deleted entirely: 11 InventorOS-routed feature folders (inspection,
  locations, products, purchase_orders, receiving, reports, sales_orders,
  stock_adjustment, stock_count, suppliers, tracking, warehouses,
  work_orders — `stock_adjustment`/`stock_count` were already fully
  orphaned duplicates of the Supabase `stock_ops` screens, unreachable from
  any menu) and their tests, plus the offline-mutation-queue subsystem
  (`core/offline/*`) — it existed solely to retry the old InventorOS
  inspection screen's mutations and had no other consumer.
- Preserved: `barcode_scan_screen.dart` (a plain camera-scanner widget with
  no backend coupling, still used by the home screen's camera-scan button)
  moved to `core/scan/`.
- Fixed two call sites the deletions broke that weren't reachable only
  through the feature menu: the home screen's top-bar scan box routed any
  scanned JAN straight to the deleted product-lookup screen — repointed to
  `StockLedgerScreen` (Supabase, already exists) since this app has no
  product-master table to look up against. The dashboard's "ready to scan"
  hero card opened the same deleted screen — repointed to
  `GlobalSearchScreen`.
- Removed now-unused dependencies (`drift`, `drift_flutter`, `sqlite3`,
  `sqlite3_flutter_libs`, `path_provider`, `path`, `connectivity_plus`,
  `build_runner`, `drift_dev`, `mocktail`) and 241 orphaned localization
  keys (computed by diffing every `l10n.*` key actually referenced in code
  against every key defined in the ARB files, not by guessing which ones
  belonged to the deleted screens).
- `flutter analyze`: clean. `flutter test`: 134/134 passing (down from 226 —
  the removed screens' own tests went with them).

### 0029 — Per-user warehouse scope management (spec §22) ✅
- `can_access_warehouse()` (0012) has checked `user_warehouses` since real
  sign-in went live, but nothing ever wrote to that table — no admin could
  actually restrict a non-admin user to specific warehouses.
- `assign_user_warehouse`/`revoke_user_warehouse`, same `user.manage` gate
  and audit logging as `assign_user_role`/`revoke_user_role`. `list_app_users`
  extended (additively — a new jsonb key, not a signature change) to include
  each user's `warehouse_ids`.
- Verified live (aborted transaction): assigned a warehouse to a fresh test
  user, confirmed `list_app_users()` returned it in `warehouse_ids`.
- Flutter: `UserManagementScreen` gained a warehouse-access section per user
  card (add via picker, remove via chip + confirm), reusing the same
  `warehouseOverviewProvider` the top-bar picker already uses. 4 new widget
  tests.
- `flutter analyze`: clean. `flutter test`: 179/179 passing.

### 0030 — AI human-review screen (spec §31, completing 0026) ✅
- `confirm_ai_analysis`/`reject_ai_analysis` (0026) let an `ai.review` holder
  act on one result, but nothing let them see which results were waiting —
  same gap pattern as 0025/0029 for users, this time for AI results.
- `list_ai_analysis(p_status, p_limit)`: `ai.review`-gated, defaults to
  `PENDING_REVIEW`, newest first.
- Verified live (aborted transaction): recorded an analysis, listed it as
  pending, confirmed it, and confirmed the status flipped to CONFIRMED.
- Flutter: `features/ai_review` — a list screen showing each result's
  provider/model/extracted lines with confirm/reject actions (reject prompts
  for an optional reason). A flat confirm/reject per result, not spec §5's
  per-field `[確定][要確認][NG]` UI — that needs candidate-level structure
  nothing produces yet, since OCR is still the only task type. 4 new widget
  tests.
- `flutter analyze`: clean. `flutter test`: 183/183 passing.

### 0031 — Image/attachment storage (spec §32) ✅
- Nothing in this app had ever stored a file: `storage.buckets` was empty in
  the live project, and the OCR flow only ever sends image bytes transiently
  to an edge function. First real attachment capability.
- A private `inspection-attachments` Storage bucket; a polymorphic
  `attachments` table (`entity_type`/`entity_id`, not an FK — matches
  `domain_model.md`'s own "attachments (→ any)" reference, so other entities
  can attach files later without a redesign) with RLS (read gated on
  `inspection.view`, no insert/update/delete policy — every write goes
  through `record_attachment`); `record_attachment(p_entity_type, p_entity_id,
  p_storage_path, p_content_type)`, gated on `inspection.confirm`, audit-logs
  `attachment.uploaded`; two `storage.objects` RLS policies (insert gated on
  `inspection.confirm`, select on `inspection.view`) scoped to the bucket.
- Verified live: `has_function_privilege` confirmed `anon`/`public` refused,
  `authenticated` allowed; an aborted transaction called `record_attachment`,
  confirmed the row's `entity_type`/`entity_id`/`storage_path`/`content_type`/
  `company_id`, then rolled back (0 leftover rows).
- Flutter: `features/qc` gained an `Attachment` domain model, an
  `AttachmentRepository` (upload bytes straight to Storage via a new
  `storageDioProvider`, then `record_attachment` via `restDioProvider`; list
  via a PostgREST filter; a signed URL per file since the bucket is private).
  `InspectionDetailScreen` gained a photo strip: add via camera or gallery
  while the inspection is open, thumbnails render off a time-limited signed
  URL. 3 new repository tests (`FakeHttpClientAdapter`-based, covering list/
  upload/signedUrl) plus a `FakeAttachmentRepository` added to the shared
  harness so no unrelated screen test reaches a real Storage/PostgREST call.
- `flutter analyze`: clean. `flutter test`: 186/186 passing.

### 0032 — Product master (spec §19, checklist item 5) ✅
- No `products` table had ever existed: every JAN is a bare text column
  repeated across `stock_levels`/`stock_movements`/`bin_stock`/
  `inspection_items`, each with its own denormalized `product_name`.
  Deliberately narrow master data (name, category, price — the JAN itself is
  the barcode already used everywhere) keyed by `jan_code`, not a new
  `product_id` foreign key threaded through the existing stock tables — a
  much larger, riskier migration for a want that's really "look up and price
  a JAN".
- `products` (RLS: read on `product.view`, no direct insert/update/delete —
  writes only via the RPCs below); two new permissions, `product.view`
  (mirrors `inventory.view`'s role set) and `product.manage` (mirrors
  `inventory.adjust`'s); `list_products(p_search, p_status)`,
  `create_product`, `update_product`, `set_product_status` (soft
  activate/deactivate, matching "inactivate, never hard-delete").
- Verified live: grants (`anon`/`public` refused, `authenticated` allowed)
  for all four RPCs; an aborted transaction created a product, listed it by
  search, updated it, deactivated it, and confirmed a duplicate `jan_code`
  is rejected — then rolled back (0 leftover rows).
- Flutter: `features/product` — `Product` domain model, `ProductRepository`,
  a `ProductListScreen` (search, show/hide inactive, add/edit via a bottom
  sheet, tap the status pill to activate/deactivate) added to the home menu.
  4 screen tests + 3 repository tests (`FakeHttpClientAdapter`-based) plus a
  `FakeProductRepository` added to the shared harness.
- `flutter analyze`: clean. `flutter test`: 193/193 passing.

### 0033 — Purchase orders (checklist item 6) ✅
- "Purchase orders" were removed with InventorOS and never rebuilt.
  `delivery_plans` is a related but distinct concept — an already-shipped
  delivery used for QC reconciliation; a purchase order is the earlier-stage
  document, what was ordered before it ships. Deliberately self-contained:
  draft → submit → approve/reject → cancel/complete, never moves stock,
  not wired into delivery_plans/reconciliation — "complete" is a bookkeeping
  close, not a receiving event.
- `purchase_orders`/`purchase_order_lines` (RLS: read on `purchase_order.view`,
  no direct writes); three new permissions (`purchase_order.view`/`.manage`/
  `.approve`); `create_purchase_order` (order + lines in one call, like
  `create_transfer_order`), `submit_purchase_order`, `approve_purchase_order`
  (self-approval refused once both requester and approver are known — same
  guard as `approve_transfer_order`), `reject_purchase_order`,
  `cancel_purchase_order`, `complete_purchase_order`, `purchase_order_detail`,
  `purchase_order_index`. Grants go directly to `authenticated` with
  `has_permission()` checks inside — the pattern every RPC since 0024 uses,
  not 0019's now-superseded service_role-only grants.
- Verified live: grants (`anon` refused, `authenticated` allowed) for all 8
  RPCs; two aborted transactions — one drove a full create → list → detail →
  submit → (re-submit refused) → approve → complete lifecycle, the other
  covered reject and cancel-from-draft — both rolled back (0 leftover rows).
- Flutter: `features/purchasing` — `PurchaseOrder`/`PurchaseOrderLine` domain
  models, `PurchaseOrderRepository`, a list screen (create via a bottom sheet
  with dynamic lines, mirroring `TransferListScreen`'s shape) and a detail
  screen driving the state machine one step at a time, added to the home
  menu. 4 screen tests + 3 repository tests plus a `FakePurchaseOrderRepository`
  added to the shared harness.
- `flutter analyze`: clean. `flutter test`: 200/200 passing.

### 0034 — Sales orders (checklist item 7) ✅
- The outbound counterpart to 0033. `shipment_plans` is a related but
  distinct concept — an already-committed shipment feeding picking/packing/
  shipping; a sales order is the earlier-stage document, what a customer
  ordered before fulfillment starts. Same self-contained shape as purchase
  orders: draft → submit → approve/reject → cancel/complete, never moves
  stock, not wired into shipment_plans/picking.
- `sales_orders`/`sales_order_lines` (RLS: read on `sales_order.view`, no
  direct writes); three new permissions (`sales_order.view`/`.manage`/
  `.approve`); `create_sales_order`, `submit_sales_order`,
  `approve_sales_order` (self-approval refused, same guard as
  `approve_purchase_order`), `reject_sales_order`, `cancel_sales_order`,
  `complete_sales_order`, `sales_order_detail`, `sales_order_index`.
  `customer_id` reuses `delivery_suppliers` rather than a new table —
  `shipment_plans.party_id` already references it as a generic trading-
  partner master for the outbound side.
- Verified live: grants (`anon` refused, `authenticated` allowed) for all 8
  RPCs; an aborted transaction drove a full create → list → detail → submit
  → (re-submit refused) → approve → complete lifecycle plus a second
  order's reject path and a cancel-after-complete refusal — rolled back
  (0 leftover rows in both tables).
- Flutter: `features/sales` — mirrors `features/purchasing`'s shape exactly
  (`SalesOrder`/`SalesOrderLine` domain models, `SalesOrderRepository`, a
  list screen with a create bottom sheet, a detail screen driving the state
  machine), added to the home menu. 4 screen tests + 3 repository tests
  plus a `FakeSalesOrderRepository` added to the shared harness.
- `flutter analyze`: clean. `flutter test`: 207/207 passing.

### 0035 — Supplier/customer CRM (checklist item 8) ✅
- "Full supplier management" and "customer management" were two separate
  checklist gaps, but this project already has one table serving both
  roles: `delivery_suppliers` is referenced by `delivery_plans.supplier_id`
  (inbound) *and* `shipment_plans.party_id` (outbound) — a generic trading-
  partner reference in practice. domain_model.md §2 already called for
  reconciling it into a general supplier master while keeping delivery
  references working — this does exactly that, additively (new columns
  only), instead of a second `customers` table forking the two FKs apart.
- Added columns: `kind` (supplier/customer/both — a company can be either),
  `contact_name`, `phone`, `email`, `address`, `payment_terms`, `notes`,
  `status`, `updated_at`. Two new permissions (`partner.view`/`.manage`);
  `list_trading_partners` (filters by kind — `both` matches either filter —
  search, status), `create_trading_partner`, `update_trading_partner`,
  `set_trading_partner_status`. The pre-existing `using (true)` read policy
  (0003) is untouched — delivery-note import and shipment lookups keep
  reading unconditionally; the new CRUD surface gates itself inside the
  RPCs instead.
- Verified live: grants (`anon` refused, `authenticated` allowed) for all 4
  RPCs; an aborted transaction created a partner, confirmed `kind='both'`
  matches both a supplier-scoped and a customer-scoped list, updated it to
  `kind='customer'` and confirmed a supplier-scoped list no longer finds it,
  then deactivated it — rolled back (0 leftover rows).
- Flutter: `features/partners` — `TradingPartner`/`PartnerKind` domain
  model, `TradingPartnerRepository`, a `TradingPartnerListScreen` (search,
  kind filter chips, add/edit via a form sheet, tap the status pill to
  activate/deactivate) added to the home menu. 3 repository tests + 8
  screen tests plus a `FakeTradingPartnerRepository` added to the shared
  harness.
- `flutter analyze`: clean. `flutter test`: 215/215 passing.

### 0036 — Work orders / kitting / assembly (checklist item 9) ✅
- Unlike purchase/sales orders (0033/0034), which are deliberately external
  documents that never move stock, a work order IS a stock-moving
  operation — the internal counterpart: consume a set of component JANs,
  produce one output JAN, inside one warehouse. Scoped to assembly/kitting
  only (many components → one output); disassembly would reuse this same
  shape and is a natural follow-up.
- Extended `stock_movements`' movement_type check constraint with
  `WORK_ORDER_CONSUME`/`WORK_ORDER_PRODUCE` (additive, same pattern 0019
  used for `TRANSFER_IN`/`TRANSFER_OUT`). `work_orders`/
  `work_order_components` (RLS: read on `work_order.view`, no direct
  writes); two new permissions (`work_order.view`/`.manage`);
  `create_work_order` (order + components in one call), `start_work_order`,
  `cancel_work_order`, `complete_work_order` (the only step that moves
  stock — posts through the existing `apply_stock_movement` for every
  component and the output, same function every other ledger-writing RPC
  already uses), `work_order_detail`, `work_order_index`.
- Verified live: grants (`anon` refused, `authenticated` allowed) for all 6
  RPCs; an aborted transaction seeded known stock levels, created →
  started → completed a work order, and confirmed the exact before/after
  on-hand quantities (component −20, output +5) plus the corresponding
  `WORK_ORDER_CONSUME`/`WORK_ORDER_PRODUCE` ledger rows, then confirmed
  starting an already-completed order is refused — rolled back (0 leftover
  rows across orders, components, stock levels and movements).
- Flutter: `features/work_orders` — mirrors `features/purchasing`'s shape
  (`WorkOrder`/`WorkOrderComponent` domain models, `WorkOrderRepository`, a
  list screen with a create bottom sheet, a detail screen driving the
  state machine), added to the home menu. 3 repository tests + 4 screen
  tests plus a `FakeWorkOrderRepository` added to the shared harness.
- `flutter analyze`: clean. `flutter test`: 222/222 passing.

### 0037 — Custom/saved report builder (checklist item 10, final item) ✅
- `report.view` has existed since 0012 (one of the original 22 permissions,
  already granted to company_admin/system_admin/warehouse_manager/viewer)
  but nothing ever implemented it — the actual gap the checklist called
  out, not a missing permission.
- `report_definitions` (RLS: read on `report.view`, no direct writes); one
  new permission (`report.manage`); `run_report(p_source, p_filters,
  p_limit)` — a fixed set of six safe, server-defined sources
  (`stock_movements`, `purchase_orders`, `sales_orders`, `work_orders`,
  `audit_log`, `products`), never arbitrary user SQL, each with a small
  structured filter set read defensively from the jsonb (missing/wrong-
  typed keys are just treated as unset); `save_report_definition`,
  `list_report_definitions`, `delete_report_definition` for the
  "custom/saved" half of the ask.
- Verified live: grants (`anon` refused, `authenticated` allowed) for all 4
  RPCs; an aborted transaction seeded one real stock movement and
  confirmed `run_report` finds it with a matching filter and returns an
  empty array (not an error) for a non-matching one, confirmed all six
  sources run without error, confirmed an unknown source is rejected, and
  ran the full saved-definition CRUD cycle — rolled back (0 leftover rows).
- Flutter: `features/reports` — `ReportSource`/`ReportResult`/
  `ReportDefinition` domain models, `ReportRepository`, a
  `ReportBuilderScreen` (source picker, a generic filter panel, a generic
  results `DataTable`, save/load/delete for saved definitions) added to
  the home menu. 3 repository tests + 3 screen tests plus a
  `FakeReportRepository` added to the shared harness.
- `flutter analyze`: clean. `flutter test`: 228/228 passing.

This closes the user's 10-item completion-pass plan (product master →
purchase orders → sales orders → supplier/customer CRM → work orders →
report builder, following image/attachment storage). Remaining gaps are
documented in `feature_checklist.md` §3 and were explicitly deprioritized
earlier in the pass (2FA/webhooks/GraphQL, further AI modules, real
connector adapters) or are new, smaller items surfaced along the way
(returns/RMA, additional report sources).

### 0038 — Put-away queue & confirmation (UI spec §13) ✅
- The gap `feature_checklist.md` had flagged since 0016: locations and a
  `putaway()` RPC existed, but nothing told an operator *what* still needed
  shelving. 0016's `putaway()` is bin→bin, `service_role`-only and does no
  permission check, so it cannot serve the real receiving→shelf flow; 0038
  adds alongside it rather than rewriting it (spec §53 forbids rewriting an
  applied migration).
- `putaway.confirm` has existed since 0012 (one of the original 22
  permissions) with nothing implementing it — the same dormant-permission
  pattern as `report.view` in 0037.
- `putaway_confirmations` (an idempotency ledger, unique on
  `idempotency_key` where not null); `putaway_queue(p_warehouse_id)` —
  **derived**, not a work table: per JAN it is `stock_levels.on_hand` minus
  the sum of that JAN's `bin_stock`, so anything that raises warehouse stock
  (receiving, an adjustment, a transfer-in) appears automatically and
  nothing can drift out of sync. Returns `'[]'` when the warehouse does not
  use locations. `bin_by_code(p_warehouse_id, p_code)` resolves a scanned
  shelf label (case/whitespace-insensitive, returns null for an unknown
  code, includes what the bin currently holds). `confirm_putaway(...)` is
  `putaway.confirm`-gated, replays a known idempotency key instead of
  double-posting, refuses more than is pending, and moves stock only via
  `apply_bin_movement(..., 'PUTAWAY', ...)` — BIN-scoped, so the warehouse
  total is never touched, only *where* the stock sits (§48).
- `dashboard_metrics` gained `putaway_pending_count` / `putaway_pending_units`.
- Verified live: grants (`anon` refused, `authenticated` allowed) for all 3
  RPCs; an 8-part aborted transaction confirmed the queue shows the pending
  quantity with a suggested bin, `bin_by_code` resolves `'  pa-test-a '` and
  returns null for an unknown code, a partial confirm gives the right
  `pending_after`/`bin_on_hand` with the warehouse total unchanged, a
  repeated idempotency key sets `replayed: true` without double-posting,
  over-put-away is refused, finishing the remainder clears the queue entry,
  and the dashboard counters track the queue — rolled back (0 leftover rows).
- Flutter: `features/putaway` — `PutawayTask`/`BinLocation`/`BinStockLine`/
  `PutawayResult` domain models, `PutawayRepository`, a `PutawayQueueScreen`
  (pending quantity big and monospaced, suggested bin, and two distinct
  empty states so "locations are off" never reads as "all done") and a
  `PutawayConfirmSheet` (scan the shelf → see what is already on it →
  confirm how many go in, with the idempotency key generated once per
  resolved bin so a double tap replays). Added to the home menu right after
  受入/検品 and to the today's-tasks strip as 棚入れ待ち. 7 repository tests +
  7 screen tests plus a `FakePutawayRepository` added to the shared harness.
- `flutter analyze`: clean. `flutter test`: 242/242 passing.

### 0039 — Packing: auto carton split + shipping logistics (UI spec §17–§21) ✅
- `pack.complete` has existed since 0012 (warehouse_manager, packer) with
  nothing implementing it — the third dormant permission activated in this
  pass, after `report.view` (0037) and `putaway.confirm` (0038).
- `shipment_plans` gained `weight_kg` / `carrier` / `tracking_number` for
  §21's shipping block; `set_shipment_logistics(...)` writes them and a null
  clears a field, so a mistyped tracking number can be taken back out.
- `autopack_shipment(p_plan_id, p_units_per_carton)` is §18's 箱数自動計算:
  it fills cartons sequentially (a box takes what fits of the current line,
  the next line continues in the same box), moves the order to `packing`,
  and refuses to merge into cartons that already exist — silently re-packing
  a half-packed shipment is the sort of quiet data change §48 warns about.
- Neither RPC moves stock: cartons record *how* the picked quantity is boxed,
  and `ship_plan` (0008/0014) stays the only thing that deducts it.
- Verified live: grants (`anon` refused after an explicit revoke — Supabase's
  default privileges grant execute to `anon` on every new function and
  "revoke from public" does not remove that, so the revoke has to name
  `anon`); an aborted transaction confirmed the spec's own example (237 @ 24
  → 10 boxes, 24 in the first, 21 in the last), status moving to `packing`,
  a mixed-SKU order boxing as [A6][A4+B2][B3], and refusals for a re-pack,
  a zero box size and a negative weight — rolled back, 0 leftover rows.
- Flutter: `LabelTemplate` (§20's `{{variable}}` substitution, framework-free
  and unit-tested) + the 標準箱ラベル; `ShipmentPrinter.cartonLabelHtml` /
  `allCartonLabelsHtml` render §17's per-carton label with the box's own QR
  (`SHP:<no>|BOX:n/total`, so a dock scan works with no network) and a JAN
  barcode; an autopack dialog that shows the resulting box count *before*
  creating anything; a 配送情報 card + edit sheet for weight/carrier/tracking.
  10 label tests + 4 screen tests.
- `flutter analyze`: clean. `flutter test`: 278/278 passing.

### Edge-function changes (no migration)

Two list endpoints gained an optional `warehouse_id` query parameter so the
current-warehouse context reaches Receiving and Shipping (UI spec §4):
`delivery-plans` (now v4) and `shipments` (now v2), both redeployed with
`verify_jwt` unchanged. The parameter is optional and ignored when absent, so
the "all warehouses" scope and any older client keep the previous behaviour.

Verified: the deploys returned ACTIVE with bumped versions, and the predicate
each handler now applies was checked against live data (no filter → 2 plans,
`warehouse_id=1` → 2, an unknown warehouse → 0). An HTTP round-trip against
the function could not be made from this environment — the network policy
denies the project host — so that part is verified by the deployed source and
the SQL predicate, not by calling the endpoint.

### 0040 — Audit trail: resolve the actor's name (UI spec §29) ✅
- `audit_log.actor_user_id` has been a bare uuid since 0012; both read RPCs
  (`audit_log_query` 0020, `audit_log_for_entity` 0023) selected it but
  nothing ever resolved it, so every screen's "who" was really a uuid.
  `app_users` (0012) already mirrors `auth.users`' name/email for exactly
  this — `create or replace` on both functions adds a left join, returning
  `actor_name`/`actor_email` alongside the existing `actor_user_id`. A null
  actor (bootstrap, a cron-driven job) stays null.
- Signatures unchanged, so the existing `anon`/`authenticated`/`service_role`
  grants (this app is still login-free, per 0020's own note) needed no
  change — re-stated in the migration for clarity, not because anything
  actually changed.
- Verified live: grants confirmed unchanged; an aborted transaction seeded
  an `app_users` row and two `audit_log` rows (one with that actor, one with
  none), called both RPCs, and confirmed the actor's row resolves to its
  name while the actor-less row's `actor_name` stays null — rolled back,
  0 leftover rows in either table.
- Flutter: `AuditEntry` gained `actorName`/`actorEmail`/`actorDisplay` (name,
  then email, then null — never a fabricated one for a genuinely actor-less
  entry). `AuditEventLabels` maps all 55 `log_audit(...)` event codes in the
  schema to a human phrase per language, with an unrecognised code falling
  back to a humanized version of the raw string rather than disappearing or
  crashing — a regression test asserts every currently-known code resolves
  to a real phrase, not the fallback. `EntityAuditTimeline` and
  `AuditLogScreen` (headline, filter chips, CSV export) all switched from
  the raw code/uuid to the humanized label/resolved name; the raw code stays
  as a small monospace caption on the full Audit Log screen for anyone
  cross-referencing it against something else.
- `flutter analyze`: clean. `flutter test`: 291 → 300 passing.

### 0041 — Notifications: the one missing dashboard metric (UI spec §30) ✅
- §30's alert row (🔴検品NG／🟠入荷待ち／🟡棚入れ待ち／🔵ピック待ち, click-through
  to the relevant work) needed only one new number: `failed_inspection_count`
  (inspections with `status = 'FAIL'`). The other three already existed —
  `outstanding_plan_count`, `putaway_pending_count`, `open_picking_count` —
  so this migration is `create or replace function dashboard_metrics(...)`
  with one new CTE and one new key in the returned jsonb, otherwise a
  byte-for-byte copy of the live definition (fetched from the database
  before editing, not reconstructed from memory, to guarantee nothing else
  moved).
- Kept separate from `pending_inspection_count` on purpose: FAIL is a
  problem to act on, PENDING is a queue to work through, and folding a
  failure into an ordinary backlog number would hide it.
- Signature unchanged, so the existing grants needed no change — confirmed
  identical before and after (`anon`/`authenticated`/`service_role`, all
  true).
- Verified live: an aborted transaction called `dashboard_metrics` before
  and after inserting one FAIL inspection with no delivery plan / inspector
  (both nullable) — `failed_inspection_count` went 0 → 1 and
  `pending_inspection_count` was unaffected by it. Rolled back, 0 leftover
  rows.
- Flutter: `DashboardMetrics.failedInspectionCount`; `dashboardNotifications()`
  builds §30's list from the metrics already on hand, filtering out any row
  with nothing to report rather than repeating [TodayTasksRow]'s full count
  strip a second time — an all-clear state is shown as an explicit "nothing
  needs attention" line. `DashboardNotificationsPanel` renders it between
  the today's-tasks strip and the KPI section, sharing the same permission-
  filtered `entryById` lookup as every other dashboard shortcut, so a
  notification cannot open a screen its own menu entry would have hidden
  (§37). Titled 通知 rather than reusing the mockup's own "今日の作業" label,
  which the existing task-count strip already carries.
- `flutter analyze`: clean. `flutter test`: 300 → 308 passing.

### Client-only change: permission-aware menu (UI spec §37, no migration)

No schema change — `my_access()` (roles + permissions + warehouse_ids, one
round trip) has existed since 0012 and was already granted to
`anon`/`authenticated`; the client simply never called it, using the
roles-only `my_roles()` in login/`currentUser` instead. Switched the client
to `my_access()`, added `permissions` to `AuthUser`, and gated every
`FeatureEntry` in the catalog on the permission(s) that unlock it (any-of, so
a view/manage pair on the same screen both work). The sidebar, dashboard
feature grid, and the today's-tasks/outstanding shortcuts now hide anything
the signed-in user holds nothing for, and a whole group hides when every
entry in it does — previously every screen was listed for every signed-in
user regardless of role, discoverable as a restriction only via a server
refusal or an RLS-emptied screen.

Verified: `my_access()` still returns the expected shape and grants are
unchanged (checked live — no session context in a SQL-editor call correctly
comes back `authenticated: false` with empty arrays, matching an
unauthenticated caller). A test (`feature_entry_test.dart`) asserts every
catalog entry declares a non-empty `requiredAnyOf`, so a newly added feature
that forgets to gate itself fails the suite rather than silently shipping
unrestricted. This is a UI convenience only: every RPC and RLS policy still
re-checks `has_permission()` itself, unchanged.

Deliberately not done in this pass: surfacing per-warehouse scope
(`user_warehouses`) the same way — RLS already enforces it on every table,
but the warehouse picker still lists every warehouse the company has rather
than just the ones this user is scoped to. No real user has a restricted
`user_warehouses` row yet to make the gap visible, and fixing it properly
means changing the picker's own list query, not gating a menu entry — noted
in `feature_checklist.md` instead of built speculatively.

`flutter analyze`: clean. `flutter test`: 278 → 291 passing.

### Client-only change: confirm dangerous operations (UI spec §36, no migration)

No schema change. Audited every `showDialog` call in the app against the
spec's own list of 8 operations that must ask before acting, plus its other
side ("don't overuse confirmation dialogs" — every non-destructive dialog,
picker, and form sheet was left exactly as it was). 6 of the 8 already had a
real confirmation (出荷確定, 棚卸確定, Transfer完了, POキャンセル, SOキャンセル, and
implicitly the shared `_confirm` helpers behind them); 倉庫削除 doesn't exist
as a feature anywhere in the app, so there's nothing to gate. Two real gaps:

- 在庫調整 (`StockAdjustmentScreen._newAdjustment`) applied the adjustment
  form's draft straight to the ledger on submit. Added a confirm dialog
  between the form and the write, showing the JAN and signed delta and
  stating the change can't be undone.
- 商品無効化 (`ProductListScreen._toggleStatus`) flipped `status` on a single
  tap of the status pill either direction. Added a confirm dialog, but only
  when going active → inactive; reactivating stays a single tap since it
  isn't destructive — matching the spec's "don't overuse" side rather than
  gating both directions symmetrically.

Existing tests for both screens updated to tap through the new dialog; added
a cancel-path test for each (confirming nothing is written when the dialog
is dismissed) and a no-dialog-on-reactivate test for products.

`flutter analyze`: clean. `flutter test`: 308 → 311 passing.

### Client-only change: no more raw RPC text on screen (UI spec §34, no migration)

No schema change. While auditing §33/§34 (empty/loading/error consistency)
found that every screen already routes async loads through the shared
`LoadingView`/`ErrorStateView`, one real gap turned up in what those screens
render: every `has_permission()` guard across the RPC layer raises the exact
same shape, `raise exception 'not permitted: <code> required'`, and that raw
Postgres text was reaching `ErrorStateView` verbatim — exactly the "悪い:
`PostgrestException`" example the spec itself calls out. Not a theoretical
gap either: most `FeatureEntry`s gate their menu on a "view OR manage" pair
(§37), so a view-only user regularly opens a screen whose write action needs
the stronger permission, and the RPC's own check is the first place that
becomes visible — confirmed by an existing test
(`user_management_screen_test.dart`) that had baked in the raw
`not permitted: user.manage required` text as its expected output.

Added `humanizeApiErrorMessage()` (`core/api/api_error_text.dart`): matches
that one consistent RPC error shape and swaps in a localized "この操作を行う
権限がありません。", passing anything else through unchanged rather than
guessing at a translation for messages it doesn't recognise. Wired into
`ErrorStateView` itself (one file) rather than each of the ~30 screens that
use it, so every one of them picked up the fix at once. The test with the
stale expectation was corrected to assert the friendly text instead.

Deliberately not done in this pass: the write-side equivalent, where a
failed action's message reaches a SnackBar via each screen's own local
`_snack(f.message, ...)` — there's no shared helper behind those calls the
way `ErrorStateView` is shared for reads, so covering it means ~20
individual screen edits rather than one. Noted in `feature_checklist.md`
rather than done partially.

`flutter analyze`: clean. `flutter test`: 311 → 317 passing.

### Client-only change: Form UX (UI spec §35, no migration)

No schema change. Audited the spec's 5 Form UX bullets. Two were already
true everywhere (required fields first; nothing complex enough to warrant a
collapsible "advanced" section) and one is a real but non-mechanical gap
left open (post-save transition to the next task — see
`feature_checklist.md` for why it needs a workflow-by-workflow decision
rather than one shared fix). Two were real, fixable gaps:

- Barcode input before manual keying: the product form and stock adjustment
  form both had a plain numeric `TextField` for JAN, unlike every other
  barcode-driven screen in the app. Added a scan icon that pushes the shared
  `BarcodeScanScreen` and fills the field with the result, matching the
  existing `ScanField` + camera-button pattern used elsewhere — hidden on
  the product form once editing (the JAN is fixed after creation).
- Large-number UI for quantity entry: the transfer pick/receive dialog and
  the stock count line dialog both rendered their one number in ordinary
  body text. Both now use `textTheme.displaySmall`, centered — a number
  pad's display, not a line of text. The stock adjustment form's quantity
  field was left alone on purpose: it's one field among several there, not
  a single-purpose dialog, so enlarging it would look inconsistent with the
  rest of that form.

Existing tests for both forms updated/added to assert the scan button's
presence (and its absence once a product's JAN is fixed); no behavioral
test needed for the font-size change itself.

`flutter analyze`: clean. `flutter test`: 317 → 320 passing.

### Edge function fix: enforce permissions in `stock-ops` (UI spec §22/§23, no schema migration)

While auditing §22 (Transfer state visibility — already fine, same
`StatusPill`-per-status pattern used everywhere else in the app) and §23
(stock count), found a real, live security gap while checking §23's
"承認権限を分離する" (separate the approval permission): the `stock-ops` edge
function backing every stock-count and stock-adjustment mutation ran
entirely as service role with no permission check at all — three
`// TODO(auth): require ... for the caller.` comments were left in the code
where the checks should have been. Concretely, before this fix, any
signed-in user — regardless of role or permissions — could start, record,
complete (posting real variance adjustments to the ledger), or cancel any
company's cycle count, and could post arbitrary stock adjustments.

This is architecturally different from the client-only fixes elsewhere in
this file: `stock-ops` predates the app's has_permission()-in-every-RPC
convention and is one of the handful of edge functions (not a PostgREST
RPC) still running purely on the service-role client, which has no user
JWT context at all (`auth.uid()` is null there). Fixed by having the edge
function build a second, per-request client carrying the caller's own
`Authorization` header, calling `has_permission()` under that identity:
`count.perform` now gates start/record/cancel, `count.approve` gates
complete (the one action that actually moves stock), and `inventory.adjust`
gates the adjustment endpoint.

One subtlety caught before deploying: `has_permission()` itself resolves to
`true` when `auth.uid()` is null — by design, for SECURITY DEFINER calls
made from trusted server-side code with no user at all, not for "nobody
sent a valid token." Calling it naively from the edge function would have
reproduced the exact bug being fixed (a missing/garbage Authorization
header would silently pass). The fix calls `client.auth.getUser()` first to
confirm a genuine signed-in user before trusting `has_permission()`'s
answer at all.

Deployed as `stock-ops` v3. Not independently verified via a live HTTP call
— this session's network proxy doesn't reach `*.supabase.co` directly — so
correctness rests on code review (`auth.getUser()` is supabase-js's
documented pattern for this) and on confirming the Flutter client already
attaches a real bearer token to every `stock-ops` request today
(`dio_client.dart`'s interceptor), so no legitimate call breaks.

The resulting `not permitted: <code> required` message is the same shape
already handled by §34's `humanizeApiErrorMessage()`; wired it into the
stock-ops screens' three `_snack(f.message, ...)` call sites (previously
raw), since this fix is what makes that error newly reachable from them.

`flutter analyze`: clean. `flutter test`: 320 → 322 passing.

### Edge function fix: real OCR confidence, not a hardcoded null (UI spec §31, no schema migration)

No schema migration — `ai_analysis.confidence` (numeric) has existed since
0026. Auditing §31 (AI UI) against the spec's mockup — 納品書番号/商品/数量/
信頼度 with [確認して登録]/[修正]/[却下] — and against `ai_architecture.md`'s
own design notes turned up one real, two-layer gap and confirmed several
things already correctly built:

- Already correct: AI never writes WMS data directly. `PlanImportScreen`
  (the actual point an OCR read becomes a committed delivery plan) presents
  every header field as an editable, pre-filled `TextField` before
  `commitPlan()` runs; `AiReviewListScreen`'s confirm/reject only touch the
  `ai_analysis` row's own status, exactly as its header comment already
  documented. The flat confirm/reject (vs. the mockup's per-field
  `[確定][要確認][NG]`) is a deliberate, already-documented scope cut in
  `ai_architecture.md` §8, not something to build now — per-field
  candidate structure doesn't exist yet since OCR is the only task type.
- Real gap: 信頼度 was never shown in `AiReviewListScreen`, and separately,
  `ocr-delivery-note` hardcoded `p_confidence: null` on every recorded
  analysis — Gemini was never asked for a confidence score, so even
  rendering the (already-parsed, already-in-the-domain-model) field would
  have shown nothing for every row that exists. Fixed both ends: extended
  `OCR_SCHEMA` and the prompt to ask Gemini for a 0–1 self-assessment of
  its own read quality alongside the lines, parsed defensively (clamped to
  [0,1], null if the model omits it or returns something non-numeric —
  never fabricated), and threaded through to `record_ai_analysis`'s
  existing `p_confidence` parameter (unchanged signature). Deployed as
  `ocr-delivery-note` v8. `AiReviewListScreen` now renders "信頼度 NN%" per
  result when present, in the error colour under 60%.

Left open at the time, later closed (see 0042 below): `PlanImportScreen`'s
line-item preview was read-only with no documented reason, and 納品書番号 on
the review screen didn't exist. The spec's own "future" list (product-photo
ID, damage detection, auto-registration, put-away suggestions, inventory
analysis) stays unbuilt, matching `ai_architecture.md`'s own "still open"
section — not attempted here either.

`flutter analyze`: clean. `flutter test`: 322 → 324 passing.

### 0042 — `list_ai_analysis` joins delivery_plans (UI spec §31, closing both deferred gaps)

Went back for the two gaps deliberately left open above, at the user's
request ("見送った項目を何とか解決して").

**納品書番号 on the review screen.** Root cause: `ai_analysis.delivery_plan_id`
existed since 0026 but nothing had ever populated it for an
`ocr-delivery-note` call — not a schema gap, a wiring gap. Its only real
caller, `ReconciliationScreen._runOcr`, already had `_plan.id` in scope the
whole time. Threaded it through the whole path: `DeliveryNoteScanner.scan()`
gained an optional `deliveryPlanId` parameter (all four implementations —
remote, fallback, ML Kit native, ML Kit web stub — updated to match, only
the remote one actually uses it), `RemoteDeliveryNoteScanner` sends it as
`plan_id` in the multipart form (a field name the edge function's own doc
comment had anticipated since it was first written), and
`ocr-delivery-note` reads it and passes it to `record_ai_analysis` — a
`create or replace` of the same function, no signature change, deployed as
v9. `list_ai_analysis` (this migration) left-joins `delivery_plans` on that
id and adds `delivery_plan_id`/`delivery_number` to the returned jsonb —
fetched the live definition first, changed only the join and two new keys,
verified live in an aborted transaction (inserted a linked plan +
analysis row, confirmed the joined `delivery_number` came back, rolled
back, 0 leftover rows), confirmed `anon`/`authenticated`/`service_role`
grants unchanged. `AiAnalysisEntry` gained `deliveryNumber`;
`AiReviewListScreen` shows it at the top of the card when present, nothing
when the call was standalone (before any plan existed, say).

**Line items in `PlanImportScreen` were read-only.** Fixed by lifting
`ImportPreview.lines` into mutable state (`_lines`) the moment a read
succeeds, making `_LinesPreview` interactive (tap a row to edit JAN/product/
quantity in a dialog — reusing §35's scan-button and large-number-quantity
patterns — plus a delete icon per row and an "add line" button), and
sending `_lines` instead of the original preview on commit. Also added the
two operations the user's own follow-up explicitly permitted ("分解と結合表記
も可能です"): 分割 (split) halves a line's quantity into a second row with
the same JAN, letting the operator fine-tune either half afterward through
the same edit dialog rather than prompting for an exact split amount up
front; 結合 (merge, surfaced as "同じJANをまとめる") sums every group of
duplicate JANs into one row, shown only when a duplicate actually exists.
`FilePicker`'s platform channel can't be driven from a widget test, so
`PlanImportScreen` gained an injectable `pickFile` parameter — the same
seam `BarcodeScanScreen` already uses for its camera — enabling the first
test file this screen has ever had.

`flutter analyze`: clean. `flutter test`: 324 → 334 passing.

### Edge function audit: the same missing-permission-check gap, across every other edge function (no schema migration)

The `stock-ops` fix earlier in this document was one instance of a
systemic pattern, not an isolated bug: any edge function that predates the
app's has_permission()-in-every-RPC convention runs purely on the
service-role client and could have a mutation with no real permission
check. Audited every function under `supabase/functions` for the same gap
and found it, in two shapes, in seven more:

- `inspections` — POST start, PATCH item, POST complete: zero checks, no
  TODO even acknowledging the gap. Any signed-in user could confirm a QC
  pass/fail on any delivery.
- `picking` — start/record/complete/cancel: one TODO referenced
  `picking.perform`, a permission code that **does not exist** in the live
  `permissions` table; the other three endpoints had zero checks.
- `transfers` — the full 8-endpoint lifecycle (create through
  complete-receiving) had TODOs referencing `transfer.request`, which
  likewise does not exist. Any signed-in user could create, approve/reject,
  pick, or receive any inter-warehouse transfer.
- `delivery-plans` — POST reconcile, POST receipt-cancel: zero checks. Any
  signed-in user could post a receiving reconciliation (which adjusts
  stock) or void one.
- `shipments` — POST ship, POST cancel, and all three carton endpoints:
  zero checks. Any signed-in user could confirm/cancel a shipment
  (deducting/restoring stock) or edit its cartons.
- `warehouses` — POST create, PATCH update: TODOs referencing
  `warehouse.manage` left unimplemented.
- `import-plan` — the shared `commit()` helper behind both the multipart
  one-shot save and the reviewed-JSON commit path: zero checks. Any
  signed-in user could register an inbound delivery or outbound shipment
  plan.

Every TODO-referenced permission code was checked against the live
`permissions` table before use rather than trusted verbatim — that's how
the two nonexistent codes above (`picking.perform`, `transfer.request`)
were caught before they could be baked into a fix that still wouldn't work.

Fixed all seven the same way as `stock-ops`, this time factored into a
shared `supabase/functions/_shared/require_permission.ts` (`callerPermitted()`
builds the per-request client, calls `auth.getUser()` to confirm a genuine
signed-in user, then trusts `has_permission()` under that identity — the
same null-`auth.uid()` footgun from the stock-ops fix applies here too, so
every one of these follows the same "confirm the user first" rule).
Supabase's `deploy_edge_function` bundles each function independently, so
the shared file's content had to be included in every deploy call, not
committed once and assumed shared.

Permission mapping: `inspection.confirm` (inspections); `pick.confirm`
(picking); `transfer.create`/`transfer.approve`/`transfer.receive`
(transfers — `create` covers the whole source/requesting-side lifecycle,
`approve` gates the approve/reject decision, `receive` covers the
destination side); `receiving.confirm` (delivery-plans, and import-plan's
delivery-plan target); `ship.complete`/`pack.complete` (shipments —
`complete` gates ship/cancel, `pack` gates the carton edits leading up to
it; `pack.complete` also gates import-plan's shipment target);
`warehouse.manage` (warehouses). Deployed as `inspections` v2, `picking`
v2, `transfers` v2, `delivery-plans` v5, `shipments` v3, `warehouses` v4,
`import-plan` v6.

Same verification limitation as `stock-ops`: not exercised over a live
HTTP call (this session's network proxy doesn't reach `*.supabase.co`
directly), so correctness rests on code review plus `flutter analyze`/
`flutter test` passing against the client side.

`humanizeApiErrorMessage()` wired into every screen whose action is newly
gated by one of these checks and whose SnackBar previously showed
`f.message` raw: `InspectionDetailScreen`, `PickListDetailScreen`,
`PickListIndexScreen`, `TransferDetailScreen`, `TransferListScreen`,
`ReconciliationScreen`, `ReceiptHistoryScreen`, `ShipmentDetailScreen`,
`CartonEditScreen`, `AddWarehouseScreen`, `PlanImportScreen`. Added one
permission-denied widget test per newly-fixed function, exercising a
representative mutation, following the same `failWith`-on-a-fake-repository
pattern the stock-ops tests already used — extended `test/support/harness.dart`
with a `failWith` field on `FakeInspectionRepository`, `FakePickingRepository`,
`FakeTransferRepository`, `FakeDeliveryRepository`, `FakeShipmentRepository`,
and `FakeWarehouseRepository`.

Found and deliberately not fixed in this round: `audit_log_query`,
`audit_log_for_entity`, and `audit_event_types` (the RPCs behind the
`audit-log` edge function, itself a thin read-only proxy) have no
`has_permission('audit.view')` check in their SQL bodies at all — any
signed-in user can read the full audit trail regardless of that
permission. That's a read-side information-disclosure gap, architecturally
different from everything above (it needs a migration fixing the RPCs, not
an edge-function-level fix), and is flagged here for follow-up rather than
folded into this round.

`flutter analyze`: clean. `flutter test`: 334 → 342 passing.

### Client-only change: §34's write-side SnackBar, the deferred half (no migration)

The original §34 fix above deliberately left one thing undone: a failed
*write* still showed its raw RPC message in a SnackBar, since each screen
builds its own SnackBar locally rather than through a shared widget the way
`ErrorStateView` centralizes reads. That gap became load-bearing the moment
the edge-function audit above turned on real permission checks across seven
more functions — every one of those screens could now surface a genuine
`not permitted: ... required` error where none was reachable before.

Closed it in two passes: the 11 screens whose write action gained a new
permission check in the edge-function audit (done as part of that same
commit), then a final pass across the 13 remaining screens with a write
action anywhere in the app that still showed `f.message` raw — purchase
orders, sales orders, work orders, the report builder, put-away confirm,
the product master, trading partners, user management, AI review, and the
connector registry. Two call shapes needed the fix: the common
`_snack(f.message, ...)` SnackBar, and a `setState(() => _error =
f.message)` inline error rendered via `Text` in a handful of form sheets
(`putaway_confirm_sheet.dart`, and the product/trading-partner add/edit
sheets) — both now go through `humanizeApiErrorMessage()` first. Combined
with the 3 `stock-ops` screens from the earlier fix, that's 27 files total,
every write-side failure path in the app.

Added one permission-denied widget test per call shape rather than per
file — `purchase_order_list_screen_test.dart` for the SnackBar shape,
`product_list_screen_test.dart` for the inline-`_error` shape — since the
wiring is identical everywhere and the humanizer's own logic already has
dedicated unit tests (`api_error_text_test.dart`). `FakePurchaseOrderRepository`
gained a `failWith` field to support it, matching the pattern already used
by the fakes from the edge-function audit.

`flutter analyze`: clean. `flutter test`: 342 → 344 passing.

### 0043 — Enforce audit.view on the audit-log read RPCs (closing the audit-function follow-up)

The edge-function audit above deliberately left one thing open:
`audit_log_query`, `audit_log_for_entity`, and `audit_event_types` (the
RPCs behind the `audit-log` edge function, itself a thin read-only proxy)
had no `has_permission('audit.view')` check in their bodies at all — a
read-side gap, architecturally different from the write-side gaps fixed
there, since these are plain `SECURITY DEFINER` RPCs rather than an edge
function, so the fix belongs in a migration, not `_shared/require_permission.ts`.

Checking the live grants turned up something worse than "any signed-in
user": all three were also granted to `anon`. RLS never runs for these
calls — `SECURITY DEFINER` executes as the function owner, bypassing
`audit_log`'s own `audit.view`-gated policy from 0012 entirely — so an
unauthenticated caller with nothing but the anon key could read the full
audit trail (actor names, emails, every event) today.

Fixed both problems together. Converted all three from `language sql` to
`language plpgsql` (needed for `raise exception`) and added `if not
public.has_permission('audit.view') then raise exception 'not permitted:
audit.view required'; end if;` at the top of each, matching the exact
idiom `list_ai_analysis` (0030) already established for this shape of
check. Then `revoke all ... from public, anon` and re-granted to
`authenticated, service_role` only, matching the grant shape every other
read RPC in this app already uses.

The `anon` revoke isn't redundant with the permission check — it's the
part that actually closes the anon hole. `has_permission()` treats a null
`auth.uid()` as "allow", by design, for trusted server-side calls with no
user context at all (the same rule documented in
`supabase/functions/_shared/require_permission.ts`); an anon-key call also
has a null `auth.uid()`, for the opposite reason (no user ever
authenticated). Adding the check alone would have let anon straight
through unchanged. Revoking the grant is what actually stops it, and
matches how the anon role can't reach `audit_log_query` at all now
regardless of what the function body does.

Verified live end to end: `has_function_privilege` confirms `anon` can no
longer execute any of the three while `authenticated`/`service_role`
still can, and `pg_get_functiondef` confirms the live function bodies
carry the new check. No client change needed — `ErrorStateView` already
routes every read failure through `humanizeApiErrorMessage()` (the §34
fix), which already recognizes this exact `not permitted: ... required`
shape, and the "Audit" menu entry already gates on `audit.view` (§37's
existing menu-permission wiring), so a user without the permission now
sees a menu that was already hidden from them plus, if they somehow
reached the screen directly, the same friendly permission-denied message
every other screen shows.

No client code changed, so no test count change.

### 0044 — Per-user warehouse scope, batch 1: actually enforce it (UI spec §37)

The §37 checklist item asked for one thing ("the warehouse picker still
lists every warehouse the company has, not just the ones this user is
scoped to") on the stated basis that the scope was already "enforced
server-side by RLS on every table." Checking that premise against the live
database rather than the note found it false, and the correction is the
whole point of this migration: **`can_access_warehouse()` (0012) had never
been called from anywhere.** Zero RLS policies reference `user_warehouses`
or `can_access_warehouse` (`pg_policies`), and zero RPCs or edge functions
did either (`pg_get_functiondef` across all 26 functions taking a
`p_warehouse_id`). The table, the helper, the assign/revoke RPCs (0029) and
the admin UI to drive them all existed; nothing consumed them. A user
restricted to one warehouse was not restricted at all.

Two things make this not fixable the obvious ways:

- **RLS is the wrong layer here.** Every one of these tables is read and
  written through `SECURITY DEFINER` RPCs, which run as the function owner
  and bypass RLS entirely — the same structural gap as the audit-log RPCs in
  0043. A policy on `stock_levels` would not fire for `adjust_stock`.
- **A bolt-on guard would not have worked.** Most of these RPCs treat
  `p_warehouse_id IS NULL` as "every warehouse," a deliberate
  all-warehouses view, so `if not can_access_warehouse(p_warehouse_id)`
  leaves a restricted caller free to just omit the filter and get
  everything. Read paths have to fall back to the caller's scoped set.

Added `accessible_warehouse_ids()`: the caller's warehouse ids, or `null`
meaning unrestricted (system_admin/company_admin, or a trusted server-side
caller with no user context — the same null-`auth.uid()` convention
`has_permission()` uses). A non-null array, possibly empty, is a real
restriction. Read paths fall back to this instead of to everything.

Batch 1 targets the choke points rather than all 26 call sites, because
there are only two: **every** warehouse-level stock quantity change in the
app funnels through `apply_stock_movement`, and every bin-level one through
`apply_bin_movement`. One check in each reaches adjustments, counts,
transfers, shipments, receiving and work orders together, because
`SECURITY DEFINER` does not reset `auth.uid()` across nested calls — the
original caller's identity is still what gets checked at the bottom of the
stack. `apply_bin_movement` derives the warehouse from the bin itself rather
than a parameter, so it cannot be bypassed by misdeclaring which warehouse a
bin is in. Added explicit checks to the two entry points that route through
neither (`confirm_putaway`, which only moves stock between unbinned and
binned within one warehouse, and `start_stock_count`), and rewrote
`warehouse_overview()` to filter its list and totals to the caller's scope —
that last one is the RPC the picker reads, so it is what turns the original
ask into a real restriction instead of a client-side cosmetic filter.

Error message is `not permitted: warehouse.scope required`, deliberately
shaped to match the `not permitted: <code> required` pattern every
`has_permission()` guard raises, so §34's existing
`humanizeApiErrorMessage()` already turns it into the friendly
permission-denied text with no client change. `warehouse.scope` is not a
row in `permissions` — it is not an assignable permission, just the same
error shape so the client buckets it correctly.

Grants deliberately untouched (`create or replace function` preserves
them): verified live that `apply_stock_movement`, `apply_bin_movement` and
`start_stock_count` remain service_role-only internal helpers,
`confirm_putaway`/`warehouse_overview` remain authenticated+service_role,
and the new `accessible_warehouse_ids()` is authenticated+service_role, not
anon.

Timing matters here and it is good: `app_users` is **empty** — nobody has
ever signed in — so switching deny-by-default on cannot lock out a live
user. The first sign-in is safe by construction, since
`bootstrap_first_admin()` (0024) makes user #1 `system_admin` and admins
resolve to unrestricted. From user #2 on, a role alone stops being enough:
a non-admin with no `user_warehouses` rows now resolves to zero warehouses
(empty picker; writes refused). That is precisely the semantics
`can_access_warehouse()` was always written to have — it just never ran —
so admins now have to assign warehouses as well as a role, which the
user-management screen already supports.

Still open, deliberately and explicitly rather than quietly: the read-side
list/index RPCs (`pick_list_index`, the three `*_order_index`,
`work_order_index`, `dashboard_metrics`, `global_search`, `stock_ledger`,
`stock_availability`, `bin_by_code`, `bin_stock_overview`, `putaway_queue`,
`default_staging_bin`, `warehouse_uses_locations`), the `create_*_order`
entry points, and the edge functions' own `warehouse_id` filters. Those
leak reads across warehouses rather than permitting writes, which is why
they sort after batch 1. Also noticed and not changed: `warehouse_overview()`
is granted to `anon` (so an anon-key caller reads it unrestricted, since a
null `auth.uid()` resolves to unrestricted) — the same class of stale grant
0043 fixed, but revoking it could break a pre-login screen, so it wants a
look at the sign-in flow rather than a silent revoke.

Verified by aborted transaction before applying, then live afterwards
(function bodies carry the checks; grants unchanged). `flutter analyze`:
clean. `flutter test`: 344 passing, unchanged — no client code changed.

### Client-only change: §35's post-save hand-off, the deferred judgment call (no migration)

The §35 pass left one item open on purpose, and the reason it was left open
turned out to contain the fix. The objection on file was that deciding "the
next task" per save is a workflow-by-workflow judgment, and that
auto-navigating away can be unwanted — an operator may want to re-read what
they just recorded (a short pick, a QC finding) before moving on.

Resolved by not auto-navigating at all: the success SnackBar these screens
already showed now carries a `SnackBarAction` for the next step. The next
task is one tap away, the screen the operator just finished on stays where
it is, and it collapses into one shared pattern instead of three bespoke
navigation decisions. `_snack` on each of the three screens gained an
optional `action` parameter; nothing else about them changed.

The three hand-offs are the ones where the physical work actually continues:

- 検品確定 → 棚入れ (`PutawayQueueScreen`). Goods that just passed QC are
  precisely what put-away draws from.
- ピッキング完了 → 梱包 (`ShipmentDetailScreen`), for *that* pick list's own
  shipment rather than the shipping list — `PickList.shipmentPlanId` is
  already in scope, so the operator lands on the right record.
- 照合完了 → 検品 (`ReceiptHistoryScreen`), since QC is per receipt and that
  screen is where a pass is started. This one captures its `Navigator`
  before the screen pops, because its own context is gone by the time the
  action can be tapped, and is offered on a partial save too — a partial
  reconciliation posts a receipt just the same.

Deliberately given no next step: the purchase/sales/work-order approval
screens, whose state machines are bookkeeping closes that move no stock and
start no physical task (their own header comments say as much), so a
hand-off there would be invented rather than observed. 棚入れ確定 also stays
as it is — it already pops back to the queue, which is where the operator
wants to be when more is waiting.

Three l10n keys added across ja/en/zh (`nextStepPutaway`,
`nextStepPacking`, `nextStepInspection`). Two widget tests assert both
halves of the design: the action is offered, *and* the screen did not
navigate away by itself.

`flutter analyze`: clean. `flutter test`: 344 → 345 passing.

### 0045 / 0046 — Per-user warehouse scope, batches 2 and 3 (UI spec §37)

0044 covered the stock-moving core and the picker's own feed. These finish
the surface it flagged as open.

**0045, the list/index reads.** `pick_list_index`, `purchase_order_index`,
`sales_order_index`, `work_order_index`, `transfer_order_index` and
`putaway_queue`. These leaked *reads* rather than permitting writes — a
user restricted to one warehouse could still list every other warehouse's
picks, orders and transfers.

The fix lives in the WHERE clause, not in a guard, for the reason 0044
documented: all of these treat `p_warehouse_id IS NULL` as "every
warehouse", so validating only an explicitly passed id would leave a
restricted caller free to omit the filter and get everything. The no-filter
case now falls back to `accessible_warehouse_ids()` instead of to
everything; unrestricted callers still get null from that helper and so see
all warehouses exactly as before.

Reads filter rather than raise — an out-of-scope warehouse simply yields
nothing. That keeps every "all warehouses" call working unchanged, and
since 0044 narrowed the picker itself the case can only arise from a
crafted request, where returning nothing beats confirming the record
exists. `transfer_order_index` matches on *either* end of the transfer, so
a user scoped to just the destination still sees what is arriving —
mirroring how 0044 gates the two halves of the lifecycle separately.
`putaway_queue` is the exception that raises: its warehouse is a required
argument, so there is no all-warehouses fallback to repair, and an
out-of-scope request should not be mistaken for "nothing to put away".

**0046, the order-creation writes.** `create_purchase_order`,
`create_sales_order`, `create_work_order`. Each already checked that the
warehouse *exists*; the added `can_access_warehouse()` check asks whether
this caller may use it, placed directly after the existing
`has_permission()` guard so the two authorization questions — may you do
this kind of thing, and may you do it here — read together. None of these
moves stock (completing a work order does, and that already routes through
0044's `apply_stock_movement`), which is why they sorted after the core.

Verified live: all nine functions carry the check, and each still returns
correctly against the current data (`pick_list_index`,
`transfer_order_index`, the three `*_index` order RPCs and
`warehouse_overview` all execute and return the expected shape). Grants
untouched throughout — `create or replace function` preserves them.
No client code changed, so no test count change.

Still open after this, and smaller than what is now covered: the remaining
read helpers that take a required warehouse (`dashboard_metrics`,
`global_search`, `stock_ledger`, `stock_availability`, `bin_by_code`,
`bin_stock_overview`, `default_staging_bin`, `warehouse_uses_locations`)
and the edge functions' own `warehouse_id` query filters. Also still open:
the pre-existing `anon` grant on `warehouse_overview()`, which wants a look
at the sign-in flow rather than a silent revoke.

_(Both of those are now closed — the `anon` grants by 0048/0050, and the
read helpers by 0051's permission checks plus 0052's table-layer scope.
The edge functions' own `warehouse_id` query filters remain open, and are
now the last piece of §37.)_

### 0047 — Inspection / transfer / shipment report sources (UI spec §46 item 10)

`run_report(p_source, p_filters, p_limit)` offered six sources. The custom
report builder could reach stock movements, the three order kinds, the audit
log and the product master, but nothing about the middle of the warehouse
day: what was inspected, what moved between warehouses, what shipped. This
migration replaces the function, adding three sources and — separately —
the warehouse-scope fallback 0044-0046 had not yet reached.

**The three sources.**

- `inspections` rolls up `passed_quantity`, `failed_quantity` and
  `failed_lines` from `inspection_items` per inspection, joining
  `delivery_plans` for the delivery number and `app_users` for the
  inspector. A failed-line count is what makes the report answer "which
  suppliers keep sending bad stock", which a per-item dump does not.
- `transfers` reports both ends of the move (from/to warehouse names), the
  three lifecycle timestamps (`approved_at`, `shipped_at`, `received_at`)
  and the `requested_quantity` / `received_quantity` sums, so a shortfall
  in transit is visible as a difference between two columns.
- `shipments` reports line and carton counts alongside §21's `weight_kg`,
  `carrier` and `tracking_number`.

Each aggregate is computed in a subquery and then joined, not summed across
a multi-table join — a rolled-back data test confirmed the numbers
(transfers: 2 lines, requested 15, received 13; shipments: qty 7, carrier
ヤマト) specifically to rule out JOIN-induced row inflation.

**The scope fallback.** `run_report` is `security definer`, so RLS never
fires for it, and it had no `accessible_warehouse_ids()` fallback. A scoped
operator could report across every warehouse. Each source now declares
`v_scope bigint[] := public.accessible_warehouse_ids()` and filters on
`v_scope is null or <warehouse> = any(v_scope)`; `transfers` matches
*either* end, consistent with 0045's `transfer_order_index`.

Two judgment calls, both deliberate:

- `products` stays unscoped. It is company-wide master data with no
  warehouse column; scoping it would mean inventing a rule ("products that
  have stock in your warehouses") that no other screen applies.
- `audit_log` rows with a null `warehouse_id` are *excluded* for scoped
  callers. Company-level events (a role change, a partner edit) have no
  warehouse, so there is no way to decide whether a warehouse-scoped
  operator should see them; excluding is the safe reading, and an admin
  (null scope) still sees everything.

**Filter shape.** The warehouse filter lives inside `p_filters` as
`{"warehouse_id": N}` rather than becoming a fourth positional
`p_warehouse_id` argument. This was raised and decided explicitly: a
top-level argument reads as *the* scope of the report, but for `transfers`
it means "either end" and for `products` it means nothing at all, so it
belongs with the other per-source filters where its meaning is source-
dependent. Keeping the signature at three arguments also avoids a
breaking change for the saved `report_definitions` rows.

Client side: `ReportSource` gained the three wire values and
`report_builder_screen.dart` their labels, with l10n in ja/en/zh. Two tests
added — the dropdown offers all three and renders inspection rows, and
every `ReportSource.wire` round-trips through `parse` (a guard against
adding an enum case and forgetting the `parse` branch, which would silently
fall back to stock movements).

### 0048-0052 — The anon/permission/scope sweep

Five migrations from one thread: setting out to narrow §37's warehouse
scope, an audit of `pg_proc` and `pg_policies` turned up something larger
underneath it.

**0048 — revoke public/anon execute on 15 business-data RPCs.** The anon
key is embedded in the shipped app, so it is public by construction.
Anyone holding it could read the complete stock ledger, every on-hand and
reserved quantity, the dashboard KPIs, the search index, every bin's
contents, and any pick list / transfer / inspection / stock-count detail,
across every warehouse, without signing in.

A permission check would not have closed it, which is why the fix is a
revoke. `has_permission()` returns true when `auth.uid()` is null — the
deliberate branch that lets the service-role edge functions work without a
user — and an anon request has a null uid too. Worse,
`accessible_warehouse_ids()` returns null for a null uid, and null means
"every warehouse", so the entire §37 enforcement of 0044-0047 was a no-op
for an anon caller; it only ever bound signed-in users. Revoking is what
made that work load-bearing.

Revoking from `anon` alone would have done nothing: the live ACLs read
`{=X/postgres, ..., anon=X/postgres, ...}`, and that leading empty grantee
is a grant to PUBLIC — Postgres's default for a new function. Two
independent paths, so every statement revokes from `public, anon`.

**0049 — drop anon from 22 permissive table read policies.** 0048 was
necessary and not sufficient: PostgREST exposes tables directly, and
`GET /rest/v1/stock_movements` with the anon key returned the whole ledger
regardless of what the RPC layer allowed. Also reachable unauthenticated
were `roles`, `permissions` and `role_permissions` — a readable map of the
authorization model. RLS was enabled throughout (the `rls_auto_enable`
event trigger does its job); the policies were simply scaffolding that was
never tightened.

**0050 — the last four anon grants**, including `has_permission` itself,
which answered `true` to an unauthenticated probe for any permission code.
`my_access` / `my_roles` are deliberately left, both verified to return
nothing for a null uid; they are the sign-in bootstrap and sign-in is the
one flow never yet exercised live.

**0051 — the missing permission checks on 14 read RPCs.** Implemented as a
rename-plus-wrapper rather than by re-creating each body, so the diff shows
only the guard: `alter function ... rename` keeps the OID, making the body
provably byte-identical. That matters most for `dashboard_metrics`, ~200
lines of aggregate SQL where a mistyped `sum()` would be silent. The
`_impl` functions are stripped to `{postgres=X}` and are unreachable
through the API.

Two things the dry run caught. First, `create function` grants EXECUTE to
PUBLIC by default, so the initial attempt came back `anon: true` on all
fourteen wrappers — it would have re-opened the hole 0048 had just closed.
Second, checking callers changed the permission mapping: eight of the
fourteen are reached only from edge functions on the service-role client,
where the guard cannot lock anyone out, while the three client-called ones
sit behind controls every role has (dashboard, search button, scan box)
and so take `warehouse.view`, held by all 11 roles.

**0052 — warehouse-scope the table read policies.** The `USING (true)`
that 0049 left behind. RLS is the right instrument here, unlike 0044-0047:
these are direct reads by `authenticated`, so policies do fire. Reuses
`can_access_warehouse()` rather than inventing a second predicate. Five
tables stay unscoped for want of a warehouse dimension — `companies`, the
three authorization-model tables, and `delivery_suppliers`.

Verified with a three-way rolled-back control on two warehouses and a
picker assigned to one: unchanged policies 2/2/2/2, scoped policies 1/1/1/1,
system_admin 2/2/2/2 (warehouses / stock_levels / bins / bin_stock). The
admin case carries no `user_warehouses` row, so it also exercises the
unrestricted branch.

Two corrections to the record came out of this work. The project's own
checklist had claimed per-warehouse scope was "enforced server-side by RLS
on every table already"; it was not, and `can_access_warehouse()` had never
been called from anywhere until 0044. And the production database is not
empty as an earlier status said — `products`, `stock_movements` and
`stock_levels` are, but 2 delivery plans and 69 delivery plan lines were
already stored.

Still open at that point, and framed as the last piece of §37: the edge
functions' own `warehouse_id` query filters. Finishing them turned up two
mistakes in the paragraphs above — see 0053-0055 below.

### 0053-0055 — Finishing §37, and two corrections to the record

**Correction 1: the mutation RPCs check nothing, and are not client-callable.**
The 0048-0052 write-up said edge functions should run RPC writes on the caller's
client so "the RPC's own has_permission() and can_access_warehouse() bind on a
real uid." Both halves were wrong, measured against `pg_proc` on the live
database:

- `ship_plan`, `cancel_shipment`, `adjust_stock`, `record_pick`, the pick-list /
  inspection / stock-count / transfer families, `reconcile_delivery_plan`,
  `cancel_reconciliation` and `log_audit` contain **no** `has_permission()` and
  **no** `can_access_warehouse()` call at all, and
- every one of them is granted to `service_role` only. `authenticated` has no
  EXECUTE, so calling one on the caller's client fails outright with "permission
  denied for function".

The second point meant the change actually shipped a regression: picking,
stock-ops, transfers, inspections and delivery-plans writes were failing in
production until this was fixed. The first means there is **no warehouse check
anywhere on a write path** unless the edge function performs one — RLS cannot
help, because the RPC is SECURITY DEFINER and runs as its owner.

The corrected rule now lives in `_shared/require_permission.ts` and is followed
by all nine functions:

```
reads            -> caller's client, so 0052/0053's policies scope them
permission check -> caller's client (has_permission needs a real uid)
scope check      -> caller's client, EXPLICIT, at the call site, before the write
writes           -> service role, RPC and direct alike
```

`callerCanSee(client, table, id)` is the usual gate: one lookup on the caller's
client answers both "does this row exist" and "is it in my warehouses", because
the policy already reaches through a child row to its parent's warehouse. It
answers 404 rather than 403, so it cannot be used to probe for rows in another
warehouse.

**Correction 2: only 3 of the 14 read wrappers scope themselves.** 0044-0047
scoped the *index* functions (`pick_list_index`, `transfer_order_index`,
`warehouse_overview`). The eleven detail/search wrappers — `pick_list_detail`,
`transfer_order_detail`, `inspection_detail`, `stock_count_detail`,
`stock_ledger`, `stock_availability`, `dashboard_metrics`, `bin_stock_overview`,
`global_search`, `default_staging_bin`, `warehouse_uses_locations` — are
SECURITY DEFINER with no scope predicate, so they return whatever id they are
given. The edge functions now gate each one; they remain reachable directly over
PostgREST by any signed-in user, which is the next tranche of work.

**0053** — a scoped SELECT policy for `stock_count_lines`, which had none. It
did not matter while reads ran as service role; it did the moment they moved to
the caller's client.

**0054** — the three write policies 0052 missed, because 0052 only touched
SELECT. `delivery_plans` UPDATE and the `delivery_reconciliations` /
`reconciliation_lines` INSERTs were `true` for `authenticated`: any signed-in
user could edit any warehouse's delivery plans and post receipts against them,
straight over PostgREST with no edge function involved. Nothing in the app
depended on that — the real paths go through SECURITY DEFINER RPCs, which these
policies never governed.

**0055** — `audit_log_query` and `audit_event_types` had no warehouse predicate
at all. Being SECURITY DEFINER, `audit_log`'s own policy never applied to them
either, so anyone holding `audit.view` read every warehouse's trail, including
actor names, emails and each operation's `details` payload. Scoped in the body,
where a list can be filtered row by row. `can_access_warehouse(a.warehouse_id)`
is exactly the rule wanted because of its branch order: an admin
short-circuits to true before the null check, so admins keep seeing entries with
no warehouse (global events such as a role change) while a scoped operator does
not.

**Edge functions.** All nine now follow the rule above. Beyond the client split:
`shipments` had run every read as service role (a warehouse-1 packer could list
and open any warehouse's shipments) and took a carton id on PUT/DELETE with no
check that it belonged to the plan in the URL; `warehouses` ran overview and
bins unscoped and let anyone with `warehouse.manage` rename a warehouse outside
their scope; `import-plan` never set `warehouse_id` at all, so
`fill_default_warehouse()` filed every import into the default warehouse — a
plain bug as much as a scope hole, since a Kobe operator's delivery note landed
in Osaka's receiving list. It now resolves the warehouse from the caller's scope,
or refuses with a 422 when the caller has access to several and named none.

`supabase/checks/verify_security.sql` asserts all seven invariants read-only; all
seven pass against the live database.

### 0057 — Phase A steps 1-2: product identity and barcode aliases

The InvenTree-maturation spec's §3 and §37-8 are the same instruction from two
directions: JAN must stop being the product's key. Today it effectively is.
`products` has an `id`, but **nothing references it** — `stock_levels`,
`bin_stock`, `stock_movements`, `pick_tasks`, `shipment_carton_items` and
`work_order_components` all key on `jan_code` text, and so do the RPC
signatures (`p_jan_code`) and the Flutter model, whose own doc comment says so.

This migration changes none of that. It is deliberately additive (§2, §38):
it builds the identity and the alias table the later steps need, and every
existing column, RPC signature and client call behaves exactly as before.
Repointing the stock tables at `product_id` is a later step and needs this
mapping to exist first.

- **`products.sku`** — the internal code §3 asks for. Unique per company *only
  where assigned*, via a partial index: a product with no code yet is not in
  conflict with every other product that also has none.
- **`products.tracking_mode`** — §4's UNTRACKED / LOT / SERIAL /
  LOT_AND_SERIAL / EXPIRY. Defaults to UNTRACKED, so nothing changes until
  steps 4-6 give lots and serials somewhere to live.
- **`product_barcodes`** — many codes per product: JAN, EAN/UPC, an internal
  SKU, a case code, a QR, a logistics label. `quantity_per_scan` is §21's
  "scan one case, get twelve".
- **`normalize_barcode()`** — one definition of two scans being the same code,
  mirroring `normalizeJan` in the import-plan function: full-width digits
  folded, separators dropped, alphanumerics upper-cased (CODE128 and internal
  SKUs are not digits), and a 12-digit UPC-A padded to the EAN-13 form of the
  same article.
- **`resolve_barcode()`** — §26's resolver. Returns a tagged object
  (`{kind: 'product' | 'unknown', ...}`) rather than a product row, so steps
  4-9 can add `lot`, `serial`, `location` and `carton` kinds without any caller
  changing the shape it expects. An unregistered code is a normal answer, not
  an error: the operator scanned something and the screen needs to say "not
  registered".

Two design points worth keeping:

**Barcode uniqueness is per company, enforced structurally rather than by a
trigger.** `product_barcodes` carries `company_id` and reaches its product
through a composite foreign key to `products (company_id, id)`, so the child
cannot disagree with the parent about which company it belongs to, and
`unique (company_id, barcode)` then means exactly what it says. There is one
company today; this costs nothing now and is not a migration later.

**The primary barcode is a trigger, not a line in `create_product`.** Every
product gets its JAN as a primary alias whatever created it — the RPC, a future
importer, a seed script. The trigger deliberately *fails* the product insert
when two JANs normalize to the same code (`4901-234-567890` and
`４９０１２３４５６７８９０` are the same barcode), because a code that resolves
to two products is worse than a refused product, and the operator can see why.

`list_products` gains `sku`, `tracking_mode` and a `barcodes` array, and its
search now matches sku and any registered alias. Additive to the JSON only —
every existing key keeps its name, and the Dart model ignores keys it does not
know, so the client keeps working untouched. Existing signatures were left
alone; the new data is written through new entry points
(`add_product_barcode`, `remove_product_barcode`, `set_product_identity`).

Verified against the live database with a self-rolling-back test block: the
normalizer on five input forms; the trigger producing exactly one primary; the
same product resolving from `4901234567890` and from
`４９０１－２３４－５６７８９０`; an unregistered code answering `unknown`; a CASE
alias resolving to the same product with `quantity_per_scan` 12; a duplicate
barcode refused; removing the primary refused; `tracking_mode` normalised from
lowercase and a nonsense value refused; `list_products` carrying the new keys
and finding the product by sku; and the barcodes cascading away with the
product. Afterwards: 0 products, 0 barcodes, 0 audit rows — the block rolled
itself back.

verify_security.sql gains **check 9** — no table with RLS off or with RLS on
but no policy. Supabase grants `anon` and `authenticated` full table privileges
by default, so RLS is the only thing in front of every table; one table created
without it is open to anyone holding the anon key. Phase A adds tables steadily,
which is exactly when that slips. All nine invariants pass.

Still keyed on `jan_code`, unchanged by this migration and next in line:
`stock_levels`, `bin_stock`, `stock_movements`, `pick_tasks`,
`shipment_carton_items`, `work_order_components`.

### 0058 — Phase A step 3: `product_id` alongside `jan_code` (併走)

0057 built the identity; nothing used it. This puts the column that will
eventually replace `jan_code` as the join key on all **sixteen** tables that
carry one — `stock_levels`, `bin_stock`, `stock_movements`,
`stock_adjustments`, `pick_tasks`, `inspection_items`, `reconciliation_lines`,
`stock_count_lines`, `transfer_order_lines`, `shipment_lines`,
`shipment_carton_items`, `delivery_plan_lines`, `purchase_order_lines`,
`sales_order_lines`, `work_order_components`, `putaway_confirmations`.

This is the run-in-parallel step, **not** the switch-over. `jan_code` keeps its
name, its type, its place in two primary keys (`stock_levels (warehouse_id,
jan_code)`, `bin_stock (bin_id, jan_code)`) and every RPC signature. Nothing
reads `product_id` yet. It was the cheapest possible moment to do this:
`delivery_plan_lines` holds 69 rows and the other fifteen tables are empty.

**Nullable, and nothing is auto-created.** `products` is empty and today's
write paths do not need a product to exist — `adjust_stock(p_jan_code,
p_product_name)` will make a stock level for a JAN nobody registered, carrying a
free-text name. That is the "stock CRUD" shape §3/§11 move away from, but it is
how the app works now, so NOT NULL would break every one of those paths. What
the migration deliberately does *not* do is invent a product when a scan
presents an unknown JAN: that is how a product table fills with
"4901234567890 / (unnamed)", and §30's rule — scans and AI produce candidates,
humans confirm domain data — applies to a barcode as much as to OCR.

Instead the gap is made visible and closable:

- `product_for_jan(text)` resolves through `product_barcodes` **first**, so an
  EAN, a case code or an internal SKU resolves as readily as the JAN. That is
  0057 paying off.
- `fill_product_id()` — a BEFORE INSERT/UPDATE trigger on all sixteen tables,
  filling the column from `jan_code` only when the caller supplied nothing, so a
  future caller that knows the product is never second-guessed by a text lookup.
- `link_products_by_jan()` — re-resolves rows that have no product yet. Safe to
  re-run; it can only link, never unlink.
- **A products INSERT fires it for that product's own codes.** This is what
  makes "register the master data later" a real answer rather than a permanent
  gap: receive stock today under a bare JAN, register the product next week, and
  the movements, plan lines and counts link themselves.
- `unlinked_jan_codes()` — the worklist: codes in use that no product accounts
  for, with the row counts and which tables they appear in.
- `product_id_coverage()` — per-table linked/unlinked, and `ready_to_switch`,
  which is the criterion for when reads may start moving over.

`on delete restrict` on every foreign key, not `cascade` or `set null`: §37-4
says history is not balanced by deleting it, and quietly detaching a movement
from its product is a softer version of the same thing.

The sixteen tables are handled by one loop over an explicit list rather than
sixty-four hand-written statements — a loop cannot apply the treatment to
fifteen tables and silently skip the sixteenth — and the loop refuses to touch a
table whose `jan_code` it cannot find.

Verified against **real production rows** with a self-rolling-back block:
16 columns / 16 FKs / 16 triggers / 16 indexes created; stock written for an
unregistered JAN left `product_id` null with `products` still empty (nothing
invented); `unlinked_jan_codes()` listed that code first at 2 rows, correctly
aggregating the new stock row with the delivery plan line that already existed;
coverage read 70 rows / 0 linked / not ready; then registering
`4901427333022` ("くれ竹 LP-F-010S", a real line from the seeded delivery plan)
**linked both the stock row and the pre-existing plan line by itself**; a write
quoting a CASE alias resolved to the same product; and deleting a product with
history was refused by the foreign key. Rolled back to 69 plan lines with 0
linked.

Two housekeeping items came out of it. verify_security.sql gains **check 10** —
no trigger function is executable by a client role. Postgres refuses a direct
call to one, so such a grant is inert, but inert in a way a reviewer has to stop
and rule out, and `create function` hands out the PUBLIC grant every time. The
migration makes the whole set uniform, including `fill_default_warehouse` from
0050, which still carried it. All ten invariants pass.

### 0059 — units of measure (Phase A step 4, §21)

0057 gave `product_barcodes` a `quantity_per_scan`, which is §21's whole feature
in miniature: scan the case once, get twelve pieces. What it could not say was
what the twelve were twelve *of*, nor let an operator define a pack size without
inventing a barcode for it. 0059 adds the vocabulary and the conversions, and
then makes the conversions authoritative so the two numbers cannot drift.

The split is §21's, and it matters:

- `uoms` — the vocabulary. Global, because 箱 means the same word everywhere.
  Sixteen rows seeded for a Japanese warehouse: PCS 個, SET, PACK, BOX 箱,
  CASE ケース, BAG 袋, ROLL 巻, SHEET 枚, DOZEN, PALLET, plus KG/G, L/ML, M/CM.
  Names in Japanese, because this is the text an operator reads on a picking
  screen; `code` is the stable key.
- `product_uoms` — the conversions. **Per product**, because a box of pens and a
  box of copier paper are not the same number of pieces, and a global
  "1 BOX = 12" would be wrong for almost everything.

`products.base_uom_id` is NOT NULL and says which unit `on_hand` counts. It is
backfilled to PCS and a BEFORE INSERT trigger defaults new products the same
way — every quantity already in this database is a count of pieces, so declaring
PCS states what was already true rather than changing anything. The base unit
also gets an explicit factor-1 row in `product_uoms` (an AFTER INSERT trigger),
so `product_uoms` answers every conversion question on its own and no caller has
to special-case the base.

**§5, in one trigger.** `quantity_per_scan` and a `product_uoms` factor are the
same number said two ways, which is exactly the double-count §5 warns about. So
when a barcode names a unit, `derive_barcode_quantity()` takes the multiplier
*from* the conversion and ignores what the caller passed; correcting "a case is
144, not 120" therefore fixes every case barcode at once instead of leaving
stale multipliers behind. A barcode with no unit keeps its own number, which is
how a plain JAN (one scan, one piece) still works.

What this deliberately does **not** do:

- **Widen the ledger.** `stock_levels.on_hand`, `stock_movements.quantity` and
  every line quantity are `integer`. `conversion_factor` is numeric so master
  data can express a 500 g bag as 0.5, but a barcode whose scan would produce a
  fractional quantity is *refused* rather than rounded somewhere downstream.
  Going numeric end-to-end is its own migration with its own risks (rounding,
  the existing arithmetic, the report SQL) and does not belong in the change
  that introduces the vocabulary.
- **Enforce matching `uom_type`.** It looks like an invariant and is not: a
  product based in KG legitimately comes in a BAG (a COUNT unit) of 5. The
  factor carries the meaning and is type-agnostic by design.
- **Create units on demand.** `set_product_uom` rejects a code that is not in
  `uoms`. A typo would otherwise become a new unit, and a vocabulary nobody
  curates stops meaning anything.

`set_product_base_uom` refuses once the product has any `stock_movements`: that
is §37-15 directly — a past transaction must not change meaning because master
data changed. `remove_product_uom` refuses the base unit, and refuses a unit a
barcode still uses. `add_product_barcode` was **dropped and recreated** with a
7th parameter `p_uom_code` rather than gaining a defaulted one, because an added
default is a second overload PostgREST would have to guess at; nothing calls it
yet, so there was no call to break.

Reads gain it additively: `list_products` carries `base_uom`, `uoms` and a `uom`
per barcode; `resolve_barcode` carries `uom` and `base_uom`, so a scanning
screen gets "one scan = 24 個" without a second round trip. `to_base_quantity()`
is the function every later step will use, and returns NULL rather than a
silently wrong number when the product has no conversion for the unit.

Verified with a self-rolling-back block, **26 checks, all OK**: the 16 units
seed and `list_uoms()` returns them; a new product gets PCS and its factor-1 row
from the two triggers; `set_product_uom(BOX,12)` then a barcode registered with
`p_uom_code => 'BOX'` and `p_quantity_per_scan => 1` stores **12**, derived, not
passed; re-setting BOX to 24 re-derives that barcode to **24**; `to_base` reads
48 for 2 BOX, 7 for a null unit and NULL for an undefined one; a fractional
factor on a unit a barcode uses is refused with the integer-ledger message and
leaves the factor at 24; the base factor is locked at 1; removing the base or an
in-use unit is refused; a barcode naming a unit with no conversion is refused, as
is an unknown unit code; the base unit can be changed while there is no history
and is refused the moment a `stock_movements` row exists; both reads carry the
new keys; the plain JAN barcode keeps `quantity_per_scan` 1 with a null unit; and
none of the eight functions is anon-executable. All ten security invariants pass,
including check 9 against the two new tables.

### 0060 — Lot / Serial / Expiry (Phase A steps 4-6, §4)

Three free-text columns on `inspection_items` — `lot`, `serial`, `expiry` — are
where this data goes today. They are written once at inspection and never read
again, because there is nothing to read them *from*: no row says "this lot
expires on the 31st", so no screen can warn about it and no picker can be told
to take the older one first.

The three spec steps are one migration because they are one shape: expiry lives
on the lot, and a serial points at the lot it came in. Splitting them would mean
a `lots` table with no date column and a `serial_numbers` table with nothing to
point at.

- `lots` — product, lot code, manufacture/expiry dates, supplier, received_at.
  Codes are uppercased and trimmed but keep their separators: "A-2024/05" is
  what an operator reads back off a carton, and unlike a barcode no standard
  says the punctuation is noise.
- `serial_numbers` — product, serial, optional lot, status (IN_STOCK / SHIPPED /
  RETURNED / SCRAPPED / HOLD).

**0057's `tracking_mode` stops being decoration.** It is the whole point of this
migration, and triggers — not the RPCs — enforce it, so a future caller (a
receiving flow, an import, another trigger) cannot get it wrong by forgetting to
ask:

| mode | means |
| --- | --- |
| `UNTRACKED` | no lots, no serials. The default, and every existing product. |
| `LOT` | lots allowed, expiry optional. |
| `EXPIRY` | lots allowed and **every lot must carry an expiry date** — the food/medical case, where the date is the thing being tracked. |
| `SERIAL` | serials allowed, lots are not. |
| `LOT_AND_SERIAL` | both, and **every serial must name its lot**, or the mode claims to track two things while recording one. |

And the §37-15 half, in the other direction: the mode cannot be changed into one
that contradicts data already recorded under it. Dropping to `UNTRACKED` with
lots on file would not delete them — it would leave them unreachable and make
every past inspection that cited one mean something else. Tightening is refused
just as firmly when the existing rows would not satisfy the stricter mode (lots
with no date before switching to `EXPIRY`; serials with no lot before switching
to `LOT_AND_SERIAL`), because the row triggers only ever see rows being written.

**A table nothing writes to is worse than no table: it looks like a feature.**
So the existing inspection path feeds these. `inspection_items` gains `lot_id`
and `serial_id` behind *composite* FKs — `(product_id, lot_id) → lots
(product_id, id)` — so a line cannot cite a lot belonging to a different
product, and MATCH SIMPLE leaves rows whose `product_id` is still null (0058)
alone. A trigger then resolves the ids from the text columns the inspection
screen is already filling in: the same 併走 pattern as 0058, for the same
reason — the new column becomes correct on live data before any screen changes.
An UNTRACKED product keeps its text and gets no lot, because a lot the product
does not track is a row nothing will ever look up.

This is not §30 being bent. §30 says a scan or an AI produces a *candidate* and
a human confirms domain data — which is why 0058 refuses to invent a product
from an unknown JAN. A lot is not master data somebody curates; it is an
observation of what physically arrived, typed by the inspector holding the box.
Recording it *is* the confirmation.

Two deliberate calls worth stating:

- **A serial is unique company-wide, not per product.** Two manufacturers can
  legitimately stamp the same serial on different goods, so this refuses
  something the world allows. But a serial that resolves to two rows is useless
  at a scan gun, and resolving a bare serial is the entire reason for recording
  it; a genuine collision is fixed by prefixing one, which is a cheaper problem
  than an ambiguous scan.
- **`expiring_lots()` is not warehouse-scoped.** A lot belongs to a product, not
  to a building, and `lots` carries no warehouse — the same reason
  `list_products` is not scoped. It becomes a per-warehouse number in step 8,
  when stock rows start carrying `lot_id` and the question turns from "which
  lots expire" into "how many of them are in bin A-01".

`resolve_barcode` now answers for a serial too, after the barcode tables have
had their say (a serial that looks like a product barcode still resolves as the
product). §26 wants one resolver: a serial label and a product barcode are the
same physical gesture at the same scan gun, and making the operator pick the
right screen first is exactly what gets skipped on the floor. `inspection_detail`
gains `lot_id` / `lot_code` / `lot_expiry_date` / `serial_id` / `serial_status`
by the same asserted `pg_get_functiondef` transform 0056 used, so a drifted body
fails the migration instead of being silently missed.

Writes go through `register_lot` / `register_serial` / `set_serial_status`
(`inventory.adjust` or `product.manage` — a lot is recorded by whoever receives
the stock, not only by whoever curates the product master). The internal
`upsert_lot` / `upsert_serial` are granted to **nothing**: only SECURITY DEFINER
callers reach them, which keeps the tracking-mode rules the single gate rather
than something a direct PostgREST insert can walk around. Neither table has a
write policy for the same reason.

Verified with a self-rolling-back block, **32 checks, all OK**: every mode
accepts what it should and refuses what it should (11 distinct refusals, each
matched on its own message); a lot code normalizes to `A-2024/05`; re-registering
it is the same row and a later receipt cannot erase the expiry it already knew;
an EXPIRY product with no printed code gets `EXP-20261001` derived from the date;
a serial cannot be claimed by a second product; a lot with serials against it
cannot be deleted; an inspection line quoting a bare JAN resolved its product
(0058), then its lot, and the lot learned the expiry from the same line; an
UNTRACKED line kept its text and got no lot; a typed serial became a
`serial_numbers` row; all five new keys appear in `inspection_detail`;
`expiring_lots(4000)` returned the three dated lots soonest-first and
`expiring_lots(0)` none; `resolve_barcode` answered `kind=serial` with the
product, its lot and its base unit, while a product barcode still won; and none
of the writes is reachable by a client role. All ten security invariants pass.

### 0061 — Stock Status and the Stock Unit (Phase A steps 7-8, §5)

`on_hand = 100` is too weak a sentence. It cannot say that twenty of those
hundred are quarantined, or that the oldest lot expires on Friday, and so it
cannot answer the only question an outbound flow asks: how many can ship today.
§5 wants `available ≠ on_hand`, and attaches the rule that decides the whole
design — 二重計上しないよう、実装上の正規ソースを決める, pick the canonical
source so nothing is counted twice.

**Which source is canonical.** `stock_movements` is the ledger and stays the
record of what happened (§37-4). Two projections of it already exist:
`stock_levels` (warehouse × JAN), written by `apply_stock_movement`, and
`bin_stock` (bin × JAN), written by `apply_bin_movement`. They are *not* two
copies of one number: a WAREHOUSE-scope movement changes what the warehouse
holds, while a BIN-scope movement (put-away) only moves stock inside it and
leaves the total alone. `balance_scope` is what keeps them apart, and — verified
against `pg_proc` — no function writes both for one event.

`stock_units` joins as a **third projection of the same ledger, never as a
second writer**. One trigger, on WAREHOUSE-scope movements only, keeps it in
step, so for every warehouse:

```
sum(stock_units.quantity) == stock_levels.on_hand
```

That equality is the safety property, and `stock_reconciliation()` checks it on
demand. Everything else is arranged so it cannot quietly stop holding.

Three deliberate exclusions, each one a double-count avoided:

- **Bins stay out.** `stock_units.bin_id` exists and is always null. Bin
  granularity would mean modelling put-away as a transfer between parcels, and a
  put-away that outran its receipt would either drive a parcel negative or break
  the equality. Bins are step 9's subject; `bin_stock` remains the bin-level
  answer until then.
- **RESERVED and ALLOCATED are not statuses**, though §5 lists them beside the
  others. A reserved unit is still physically on hand and still in its own
  condition; making RESERVED a bucket would move the quantity out of OK and count
  the reservation twice — once as a missing unit, once as a claim. They become
  rows in their own table in step 12, and `stock_available()` subtracts them
  there, which is why the subtraction belongs in that one function rather than in
  each caller.
- **Every status counts toward on-hand**, so there is no `counts_on_hand`
  column — only `counts_available`. Scrapping is not a status change but a stock
  movement that reduces the total and leaves a ledger entry, per §37-4. This is
  what makes a status change always conserve the warehouse total, and therefore
  what keeps the equality true without a second ledger.

Seven statuses: OK 良品 (the only available one), QC_PENDING 検品待ち, HOLD 保留,
QUARANTINE 隔離, DAMAGED 破損, EXPIRED 期限切れ, BLOCKED 出荷停止.

`apply_stock_unit_delta()` takes the signed effect from the balance the movement
recorded (`quantity_after - quantity_before`) rather than from `quantity` plus a
sign convention per `movement_type`. On the way out it draws from the most
available, soonest-expiring parcel first — an outbound should consume usable
stock closest to its date and only reach into held or damaged stock when there
is nothing else, which in practice means the parcels and the ledger have
drifted. It returns that shortfall rather than going negative, and
`stock_reconciliation()` is where it surfaces.

`backfill_stock_units()` brings the parcels to what `stock_levels` says for
every row that has a product, and reports how many it skipped for want of one.
It computes the difference and applies only that, so it is safe to re-run — it
is the function to run after `link_products_by_jan()` links a JAN that had stock
before its product existed.

Verified with two self-rolling-back blocks against the live schema, **27 checks,
all OK**: a real receipt through `apply_stock_movement` projected to one OK
parcel of 100 with `stock_levels` agreeing and reconciliation empty; quarantining
20 left on_hand at 100 and dropped available to 80, still reconciled; moving
more than a status holds, and an unknown status, were both refused; shipping 50
took it all from the available parcel and left the quarantine at 20; shipping 40
more drew 10 out of quarantine only once nothing else remained, emptied parcels
were removed, and reconciliation stayed clean throughout; a put-away filled
`bin_stock` to 30 without touching the 40 on hand (the no-double-count rule,
proven rather than asserted); a receipt for an unlinked JAN created no parcel and
was reported as `unlinked jan_code` with its quantity; registering that product
late, linking the history and running the backfill adjusted exactly one row,
reconciled, and adjusted nothing on a second run; the breakdown returned the
per-status parcels with their lots; releasing the quarantine restored
availability; and none of the new functions is reachable by a client role. All
ten security invariants pass, including check 9 against both new tables.

### 0062 — the location tree (Phase A step 9, §7 §8)

The current shape is exactly two levels deep — Warehouse → Zone → Bin — so a
warehouse actually laid out as Zone → Aisle → Rack → Shelf → Bin has to flatten
three of those levels into a bin code and trust everyone to read it the same
way. §7 asks for a general tree; §8 adds the half that makes it useful, a
location *type*, so "can this shelf hold ordinary stock?" is a column instead of
a convention, and RECEIVING / QC / SHIPPING / TRANSIT / DAMAGED become real
places stock can sit rather than states invented per screen.

**`bins` is not touched.** It is what `bin_stock` keys on and what every put-away
RPC references, so rewriting those onto a new table would be a large change to
working code for no gain today. Instead the responsibilities are split and
written down: `locations` is canonical for **structure**, `bins` stays canonical
for **bin-level quantity**. Every zone and every bin gets a location row, kept in
step by triggers, with a back-pointer (`zone_id` / `bin_id`) so the two can
always be lined up; a rack or a virtual RECEIVING area simply has neither. The
sync is one-way on purpose — bins and zones are what the running system writes,
so they lead and the tree follows. When Phase B moves put-away onto locations,
that migration flips the direction and says so.

`location_types` is a table, not a check constraint, because §8's point is that a
type's *behaviour* is data: eleven types each carrying the defaults a new
location of that type starts with (`default_pickable`, `default_receivable`,
`default_shipping`, `default_quarantine`, `default_virtual`). `create_location`
takes the flags nullable and falls back to the type's defaults, so "a RECEIVING
area" is one argument rather than five, while a particular shelf can still be
marked unpickable without inventing a type for it.

Three things the constraints alone could not do:

- **A cycle.** The composite FK `(warehouse_id, parent_id) → (warehouse_id, id)`
  keeps a parent in the same warehouse and a check stops a row being its own
  parent, but A → B → A satisfies both. Walking up on every `parent_id` write is
  the only way to know, and the 32-level limit doubles as a guard against a tree
  nested absurdly.
- **A code collision.** A code is unique within a warehouse so that scanning one,
  or naming a parent by it, has exactly one answer — which makes a zone and a bin
  both called "A" possible in principle. This sync must never be the reason a
  warehouse edit fails, so `location_code_for()` disambiguates (`A#17`) instead
  of raising. In a sensibly named warehouse it never fires.
- **Nesting the JSON.** `location_subtree()` recurses rather than using a
  recursive CTE: a CTE walks *down* a tree easily but has to be turned inside out
  to build JSON *up* from the leaves, and the inside-out version is exactly the
  query that silently loses grandchildren — which is what the first draft of this
  did, and what the test caught.

`resolve_barcode` now also answers for a location, after products and serials,
because a location barcode is the rarer scan and an overlap should favour the
goods. Unlike those two it is **warehouse-scoped**: a product is master data any
operator may look up, but a location belongs to a building, and which buildings
this operator may see is the §37 rule every other warehouse read follows.

It does not move quantity. `stock_units.bin_id` stays null (0061) and `bin_stock`
stays the bin-level answer — a tree is what makes put-away suggestion, pick paths
and zone-level counting possible later, but pretending the quantity moved with it
would be the double count §5 warns about.

Verified with self-rolling-back blocks, **26 checks, all OK** (three assertions
in the first run were wrong about the test's own expectations — booleans render
as `t`/`f`, and roots come back sorted by code so `Z1` is the third, not the
first — and were re-run correctly rather than left as failures): the eleven types
seed and list; a zone becomes a location and a bin becomes its child; renaming
the bin moves its location instead of leaving a stale one; deleting the bin
cascades the location away; a four-level tree builds through `create_location`
and comes back nested to full depth with the leaf's type, flags and normalized
barcode intact; flags default from the type and yield to a caller who names one;
an unknown type, a missing parent, a duplicate code and a cycle are each refused
with their own message; deactivating a rack hides its whole branch until
`include_inactive` asks for it; a shelf resolves by barcode and an aisle by code
through the one resolver, while nonsense still comes back `unknown`; a bin whose
code collides with a zone's is disambiguated rather than rejected; and neither
`location_subtree` nor `location_code_for` is reachable by a client role. All ten
security invariants pass.

### 0063 — warehouse products (Phase A step 10, §22 §31)

§22's example is the whole feature: the same product lives at A-01 in Osaka, B-03
in Kobe and C-10 in Tokyo, and "where does this go" has three different right
answers. There was nowhere to put any of them, so a put-away decision had to come
from memory every time, and a reorder point could not exist at all — it would
have had to mean the same number in every building.

`warehouse_products` is that split: `products` keeps what is true of the goods
everywhere, this keeps what is true of them *here* — default location, min/max,
reorder point, pick priority, put-away rule, preferred supplier, lead time. A row
is optional, and no row means no special settings: seeding one per product ×
warehouse would fill the table with nulls and make "has anyone thought about this
product here?" unanswerable.

**The default target points at `locations`, not `bins`** — 0062 made the tree
canonical for structure, and this also lets the target be a rack or a zone rather
than only a leaf bin, which is what "put this in aisle 3, anywhere" needs. The
read hands back `default_bin_id` from `locations.bin_id` beside it, so the
put-away RPCs that still work in bins need no translation layer. The composite FK
keeps a warehouse from naming another warehouse's location, and its `ON DELETE
SET NULL` carries a **column list** — without one, Postgres would null every
referencing column when a location is deleted, and `warehouse_id` is half the
primary key, so the delete would fail instead of clearing the setting.

**§31 is where step 7 pays for itself.** A reorder point compared against
`on_hand` is the wrong comparison: quarantined or damaged stock is on hand and
cannot cover an order. `replenishment_suggestions()` compares against
`stock_available()` (0061), so a warehouse holding 100 units of which 90 are
blocked correctly reads as needing to reorder — which the test proves directly.
Without step 7 this read would have been confidently wrong. It suggests ordering
up to `max_stock` rather than to the reorder point, because ordering exactly to
the line puts the product straight back on the list. The suggestion is a read,
not a row: computed from current numbers each time, so it cannot go stale and
nothing has to decide when to invalidate it.

`set_warehouse_product` takes a location *code*, because the person setting this
up is reading the rack label. Null means "leave this field alone" for every
field, so one flag can be changed without restating the row — and an empty string
is how a location is cleared, which a null cannot express.

Verified with a self-rolling-back block, **20 checks, all OK**: no row reads as
null rather than an invented default; a full set round-trips with the location,
its bin, the levels, the rule, the supplier and the live stock numbers; a
one-field call leaves the rest alone and an empty string clears the location; an
unknown location, an unknown rule and `max < min` are each refused; with no stock
the product is suggested with shortfall 60 and an order of 200; at 100 on hand it
drops off the list; **quarantining 90 of those 100 brings it back with on_hand
100, available 10, shortfall 50 and a suggested 190**; an inactive row is not
listed; deleting the location clears the setting instead of failing the delete;
the list form and `clear_warehouse_product` behave, the second clear returning
false; and nothing is anon-executable. All ten security invariants pass.

### 0064 — reservations and allocations (Phase A steps 11-12, §5 §6)

§6's flow — Sales Order → Reservation → Allocation → Pick → Pack → Ship — with
the line that decides the design: **Allocationしただけでは在庫を減らさない.**

That is why these are rows and not a status. 0061 already refused to make RESERVED
a stock status, because a reserved unit is still physically on hand and still in
its own condition; moving the quantity into a RESERVED bucket would count the
promise twice, once as a missing unit and once as a claim. So the promise lives
beside the stock instead of inside it, and this is where 0061's own comment —
"step 12 subtracts reservations here, so there is one definition of available" —
comes true.

Two levels, because they answer different questions:

- `stock_reservations` — the promise. 30 of this product, in this warehouse, for
  this order. Says nothing about which 30.
- `stock_allocations` — the plan. These particular parcels will supply it, this
  lot, in this condition. Says nothing about anything having moved.

A reservation with no allocation is a perfectly good state (the promise is made,
the picker has not been told which shelf). An allocation without a reservation is
not, which is why it hangs off one.

`stock_available()` is **redefined, not wrapped**, so there stays exactly one
definition and every existing caller — `warehouse_product_settings`,
`replenishment_suggestions`, `move_stock_status` — gets the complete answer
untouched:

```
available = on-hand in a usable condition  -  reserved
```

It is deliberately **not floored at zero**: a negative means more has been
promised than can ship, which is worth seeing rather than rounding away, and
callers asking "is there enough for N" compare against N and are unaffected.

Four rules the code makes explicit:

- **Neither one moves stock.** No ledger entry, no change to `stock_units`. The
  quantity moves when a pick and a ship say so, which is the only place §37-4's
  record of what happened can come from — the test asserts that the movement
  count does not change.
- **An allocation never blocks a stock movement.** If a shipment consumes stock
  someone else had allocated, the shipment wins: it is what physically happened.
  The allocation becomes over-committed, and `over_allocated_stock()` is the read
  that says so. Same reason `stock_allocations` cascades when a parcel is deleted:
  an allocation is a plan against a parcel, and the promise outlives the plan.
- **Nothing can be promised twice.** A `BEFORE` trigger checks three things no
  constraint can see — that the parcel is the reservation's own product and
  warehouse, that a parcel is not allocated beyond what it holds, and that a
  reservation is not over-supplied. Being a `BEFORE` trigger, it fires before
  conflict resolution, so `ON CONFLICT DO NOTHING` is not an escape hatch.
- **Expiry is honoured by the read, not by a job.** A reservation past its
  `expires_at` stops counting immediately, because `stock_reserved()` looks at the
  clock. `expire_stale_reservations()` tidies the status afterwards and nothing
  depends on it having run — a correctness property that needs a cron to hold is
  not a correctness property.

`allocate_stock()` fills soonest-expiry-first, then from the parcel with least
left so a part-used lot is finished before another is opened, and **reports a
shortfall rather than raising on it**: "I could only find 20 of the 30" is an
answer a picking screen can act on, and rolling the 20 back would help nobody.
`stock_position()` returns the four numbers §5 asks to keep apart — on_hand,
reserved, available, allocated — plus the per-status breakdown.

Verified with self-rolling-back blocks, **30 checks, all OK** (two assertions in
the first run were the test's own mistakes — expecting `ON CONFLICT` to bypass a
BEFORE trigger, and reading a status in the same `format()` call that changed it,
where argument evaluation order is undefined — and were re-run correctly):
reserving 30 of 100 left on_hand at 100, available at 70 and the ledger untouched;
reserving 80 was refused against *available*, not on-hand; quarantining 50 on top
took available to 20; auto-allocation named one parcel for all 30 and still moved
nothing; a second order took the remaining 70 and a direct over-allocating insert
was refused even with `ON CONFLICT DO NOTHING`, while `allocate_stock` itself
returned `allocated 0, short 10` instead of tripping it; releasing freed the
quantity, kept the row as RELEASED and dropped its allocations, and a second
release was refused; a lapsed reservation held nothing while still reading ACTIVE,
and `expire_stale_reservations()` then tidied exactly one row and nothing on a
second run; partial fulfilment left 20 held and the rest closed it as FULFILLED;
shipping 80 out from under a 40-unit allocation left `over_allocated_stock()`
reporting quantity 20 / allocated 40 / over 20 with available at −20;
`stock_position` agreed on all four numbers; and deleting the parcel took the
plan while the promise stayed ACTIVE. All ten security invariants pass.

**Phase A is complete.** All twelve items of §36's Inventory Core list are in
place: product internal id and barcodes (0057), UOM (0059), lot / serial / expiry
(0060), stock status and the stock unit (0061), the location tree (0062),
warehouse products (0063), and available / reserved / reservation / allocation
(0064) — with `product_id` running alongside `jan_code` (0058) as the bridge
between the old shape and the new one.

### 0065 — a SKU can be cleared

0057 wrote `set_product_identity` with `coalesce(v_sku, sku)` so that passing one
field left the other alone. The cost was that a SKU could be set and never
removed: null meant "leave it", and there was no way to say "make it empty".
0063 had already settled the convention — null leaves a field alone, an empty
string clears it — so this brings the older function into line with it, and with
the client, which now offers a SKU field an operator can empty. A field that
silently refuses to clear reads as a bug, and is one.

The fix is to separate the two cases *before* `nullif(btrim(...), '')` collapses
them. Verified with a self-rolling-back block, 6 checks, all OK: a SKU is set;
null leaves it while still changing the tracking mode; `''` clears it;
whitespace clears it too rather than storing spaces; the §37-15 tracking-mode
guard still refuses UNTRACKED once lots exist; and the audit entry records which
of the two happened (`sku_cleared`).

## Client (Flutter) — following Phase A

The database work above added tables and RPCs the client could not see. This pass
made the client speak the new model, with `flutter analyze` clean and **424 tests
passing** (389 before, +35 for the new code).

**Product identity (0057, 0059).** `Product` gained `sku`, `trackingMode`,
`baseUom`, `uoms` and `barcodes`, each as a typed value rather than a loose map,
and the model's own doc comment was corrected — it claimed the JAN was the key
and that no `product_id` was wired into the stock tables, which 0058 made false.
The card now shows the SKU beside the JAN (one is the supplier's, the other is
this warehouse's, and both get scanned), the base unit, each pack unit with what
it converts to, the tracking mode when it is not the default, and the code count
when more than one barcode reaches the product. A product with nothing to say
shows no chips at all.

The form can now set the SKU and the tracking mode, through
`set_product_identity` rather than `update_product` — a second call because it is
a second decision, and the one the server refuses when lots or serials already
contradict the new mode. A rename therefore never risks that refusal: the
identity call is only made when the identity actually changed, which a test
asserts.

**One scan resolver (§26).** `ScanResolution` and `BarcodeResolver` wrap
`resolve_barcode`, so one call answers for a product barcode, a case code, an
internal SKU alias, a serial number or a shelf label. `countedQuantity` is the
number a counting screen adds per scan — 12 for a case code, 1 for a serial, 0
for a location — so no screen re-derives it. An unrecognised code is a *kind*,
not an error, and a kind this build does not know degrades to `unknown` rather
than throwing, which is what lets a later migration add one. The product form
uses it immediately: scanning a code already registered to another product says
so at the point of scanning instead of failing at save.

**§5's four numbers (0061, 0064).** `StockPosition` carries on-hand, available,
reserved and allocated with the per-status, per-lot parcels behind them, and the
ledger screen now opens with them — the two answer different questions and belong
together, since a number that looks wrong is explained either by a movement or by
a hold. `available` is shown as the emphasised figure because it is the one an
outbound decision is made on, and a negative one is called out in the error
colour rather than clamped to zero. A `stock_levels` row whose `product_id` is
still null (0058's honest case) says so instead of showing four zeroes, and does
not call the RPC at all.

### The screens for the rest of it

The pass above left six reads with a data layer and no UI. All six now have one,
in three batches, each verified before the next started. `flutter analyze` clean
throughout; **479 tests passing** (424 at the start of this work).

**Product detail** — `product_lots`, `product_serials`, `add_product_barcode`,
`remove_product_barcode`, `set_product_uom`, `list_uoms`,
`warehouse_product_settings`, `set_warehouse_product`,
`clear_warehouse_product`. The product list was a master with no detail, so nine
RPCs had nowhere to be called from. Tapping a product now opens it and editing
became an action on the detail; sections rather than tabs, because an operator
opening this is checking one thing and scrolling beats guessing which tab holds
it. The lot and serial sections appear only when `tracking_mode` says they can
exist — an empty "Lots" card would invite someone to look for a button that is
not there. Only the units the product actually has a conversion for are offered
when adding a barcode, because naming any other is refused by the derive trigger.
The per-warehouse settings follow the active warehouse (§22's point is that the
answer differs per building) and show the policy beside the live
on-hand/available, because a reorder point only means something next to what is
on the shelf.

**期限管理 and 予約・引当** — `expiring_lots`, `list_reservations`,
`over_allocated_stock`, `release_reservation`. The expiry horizon is a choice
(7/30/90/180 days) refetched from the server rather than filtered locally,
because the server owns today's date and a tablet with a wrong clock must not be
able to hide an expired lot; expired rows stay in the list with their own pill,
since an expired lot is a decision someone owes. On the reservations screen each
promise shows what is pinned to parcels, what has shipped, and what still has no
shelf behind it — that last number matters because no picker can be sent for it —
and a lapsed reservation shows both facts, ACTIVE *and* lapsed, rather than one
overwriting the other. Over-allocated parcels lead the screen with the reason
spelled out: a shipment took the stock first, which is the deliberate trade-off,
not a defect.

**ロケーション and 補充提案** — `location_tree`, `list_location_types`,
`create_location`, `update_location`, `replenishment_suggestions`. The tree
arrives nested from the server and is rendered as nested `ExpansionTile`s, so
collapsing a zone collapses the zone; a bin shows its quantity and a rack shows
nothing rather than a zero, because "no stock here" and "not somewhere stock is
counted" are different answers. Adding under a node pre-fills that node as the
parent *by code*, which is what is printed on the rack. A location's code is
read-only once created, since every scan and every parent reference uses it.
Switching a node off sends only `is_active`, so it cannot accidentally rewrite
the type or the parent. The replenishment list shows available against the line
(not on-hand against the line) and names the blocked quantity, which is the
explanation for a product that has stock and is on the list anyway.

Menu placement follows where the work happens: 期限管理 with the floor tasks,
補充提案 next to purchase orders (its next step is an order), ロケーション and
予約・引当 with the management group. Each entry is gated on the permission its
own RPC checks, and the server remains the real boundary (§37).

## Phase B — Inbound (§11–§14, §26, §29)

Phase A made the stock model expressive: units of measure, lots, serials,
statuses, a location tree, per-warehouse settings, reservations. Phase B is the
inbound half of the floor — §11's boundary chain, which the spec is explicit
should not be collapsed into one step:

    Purchase Order → Inbound/Delivery → Receiving → QC → Put-away → Available Stock

What was already there: `delivery_plans` / `delivery_plan_lines` play the
document, and `delivery_reconciliations` / `reconciliation_lines` play Receipt
and Receipt Line. What was missing is what the rest of Phase B needs:

- **§12's Item level.** A receipt line said "40 of this JAN arrived". It could
  not say "20 on lot A expiring in March, 20 on lot B expiring in June, into
  RECV-01" — and §12 asks for exactly that, because lot / serial / expiry /
  location / quantity is what a parcel *is*.
- **§13's guarantee.** QC existed as `inspections` / `inspection_items`, but
  completing an inspection only wrote a status onto a document. Receiving had
  already made the goods available, so failed goods were shippable. The spec
  does not leave this to the UI: 「QC FAIL / HOLDの商品が誤って出荷されないことを、
  Flutter UIだけでなくRPC/DB側でも保証する」.

### 0066 — the ledger records what moved, not only how much

§5 made `stock_movements` the canonical source and `stock_levels`, `bin_stock`
and `stock_units` three projections of it. But a ledger row carried only a
quantity, so the projection had to invent the rest: every receipt landed as
`(bin null, lot null, serial null, status OK)`, and every issue drew from
whichever parcel sorted first. Phase A could live with that because nothing
posted a movement that *meant* a particular parcel. Phase B cannot: a parcel
that arrives on lot A has to be on lot A in stock, and goods held for QC have to
land as QC_PENDING rather than be moved out of OK afterwards.

So the identity moves onto the ledger row, beside the rest of the movement, and
the projection stops guessing — it applies what the row says:

- `stock_movements` gains `lot_id`, `serial_id`, `status_id`. The first two use
  the composite foreign keys Phase A established (`(product_id, lot_id) →
  lots(product_id, id)`), so a lot can never be attached to the wrong product,
  and MATCH SIMPLE means a null column still satisfies the constraint — which is
  what lets them sit on a table whose own `product_id` is nullable.
- `apply_stock_unit_delta` gains `bin`, `lot`, `serial` and `status` parameters,
  each defaulting to null. Null means "leave that dimension open": on the way in
  that is OK and no lot; on the way out it is "any matching parcel, available
  first" — the behaviour every pre-Phase-B caller already relies on. The
  three-argument form is dropped rather than kept as a wrapper, because leaving
  it beside a version whose extra parameters all default would make every
  three-argument call ambiguous; a three-argument call now resolves to the new
  function with the identity left open, which is what the old one meant.
- `apply_stock_movement_detail` is the whole posting path — stock level, ledger
  row, identity — and `apply_stock_movement` keeps its old signature and
  delegates, so no existing caller had to change. It takes either handle for the
  product: a caller holding a `product_id` never has to look a barcode up.
- `stock_ledger` shows what the ledger now records: lot code, expiry, serial and
  status code per row.

Two things deliberately left alone. The movement's `bin_id` still does not reach
`stock_units`: at warehouse scope a received unit has no bin, which is precisely
what "arrived but not yet put away" means (§14's pending = on_hand − binned), and
`bin_stock` remains the bin-level projection. And an identity-narrowed issue that
cannot be satisfied still *reports* the shortfall rather than refusing — turning
that into a refusal is §13's job, and it lands in 0068.

Proved on the live schema, all of it rolled back afterwards:

| what | result |
| --- | --- |
| receipt of 10 naming LOT-A | the unit is on LOT-A, and the ledger row carries the lot |
| +5 as QC_PENDING on LOT-B | on hand 15, available 10 — held stock is on hand, not available |
| ship 3 naming LOT-A | LOT-A 7, LOT-B 5 — although LOT-B expires sooner and would otherwise have gone first |
| §5's invariant after all three | `stock_levels.on_hand` 12 = `sum(stock_units)` 12 |
| draw 9 from LOT-A when 7 are there | shortfall −2 reported, LOT-B untouched |
| draw 5 of OK when only QC_PENDING remains | shortfall −5, and the held parcel is still whole |
| receive a serial twice | refused: `serial SN-… is already in stock` |
| post another product's lot | refused: `lot 21 does not belong to product …` |

The third and fifth rows are the ones worth keeping: naming a lot redirects the
draw away from the parcel the default ordering would have taken, and a narrowed
draw that cannot be satisfied leaves everyone else's stock alone instead of
quietly eating it.

All ten security invariants pass.

### 0067 — §12's Item level: what actually came off the pallet

§12 asks for receiving at three levels: Receipt (the delivery), Receipt Line
(the ordered line it answers) and Receipt Item (the parcel). The first two
already existed as `delivery_reconciliations` and `reconciliation_lines`. The
third did not, so a line could only say "40 of this JAN arrived". It could not
say "20 on lot A expiring in March, 20 on lot B expiring in June, into RECV-01"
— which is what a pallet actually is, and what every later step needs: QC
inspects a parcel, put-away moves a parcel, a recall traces a parcel.

The thing to be careful about is §5's rule against counting the same stock
twice. `receipt_items` is therefore **not** a fourth stock projection. It is a
document — the record of what the receiver saw and keyed — and each row carries
`movement_id`, the ledger row it posted. The stock came from the movement; the
item says where that movement came from. Deleting every receipt item would lose
the provenance and change no balance.

What the table carries, and why each part is there:

- `lot_id` / `serial_id`, resolved from the **text** the operator keyed. A lot
  is born when goods bearing it arrive, which is here, so the code goes through
  `upsert_lot` rather than being looked up and rejected.
- `expiry`, kept beside `lot_id` on purpose. The lot record may be corrected
  later; this is the date the receiver read off the carton, which is the number
  an argument with a supplier turns on.
- `location_id` / `bin_id`, resolved from the location **code** — what is
  printed on the rack the operator is standing at.
- `status_id`, so a parcel can arrive already held for QC. 0068 is what makes
  that the default for goods that need inspecting; the column is what makes it
  possible at all.
- Composite foreign keys throughout — `(product_id, lot_id) → lots`,
  `(warehouse_id, location_id) → locations`, and a new
  `bins UNIQUE (warehouse_id, id)` so a parcel's bin is tied to the same
  warehouse as the parcel by the schema rather than by a check in every
  function. `ON DELETE SET NULL (location_id)` names the single column, because
  `warehouse_id` is part of the key and must not be nulled with it.
- `check (serial_id is null or quantity = 1)` — a serialised unit is one thing,
  so a parcel that names one is a parcel of one.

Three functions, and one rule about which gate each goes through. The work lives
in `record_receipt_item_impl`, which checks no permission, because its two
callers arrive through different gates: an operator adding a parcel by hand
comes through `record_receipt_item` (`receiving.confirm` + warehouse scope),
while receiving itself comes through `reconcile_delivery_plan`, which the edge
function has already gated and which therefore must not re-check inside the
database.

`reconcile_delivery_plan` gains an optional `items` array per line, and two
things about it changed:

- **A line with no parcels still gets an item level** — one implicit parcel
  covering the whole line. Without that, every existing caller's receipts would
  be invisible to QC, put-away and traceback.
- **Lines are now created one at a time inside the loop** rather than by a
  single set-based insert. That is not a style preference: each entry's parcels
  have to attach to *that* entry's line, and pairing a line row back to the
  array element it came from afterwards depends on an insert order nothing
  promises. Creating the line and its parcels together removes the question.
  Stock is likewise posted per line rather than aggregated by JAN across the
  delivery, which is what §12's Line level means and what makes a movement's
  reference specific enough to trace back to.

Reads: `receipt_detail` returns the receipt at all three levels (with an
`unlinked_items` bucket, so a parcel of an unexpected JAN that belongs to no
line does not silently vanish from the read), and `lot_provenance` answers the
traceability question directly — given a lot, which delivery brought it in, from
which supplier, to which location.

Proved on the live schema, rolled back afterwards:

| what | result |
| --- | --- |
| a line of 40 sent as two lots (20 + 15) | 3 parcels totalling 40 — the 5 nobody attributed became its own parcel |
| each parcel | points at the ledger row it posted, and at its line |
| §5's invariant | on_hand 40 = sum(stock_units) 40 = sum(parcels) 40 |
| where the stock landed | L-A 20, L-B 15, unattributed 5 — on the lots it arrived on |
| the expiry | on the lot and on the parcel, same date; location recorded as T0067-RECV |
| `receipt_detail` | 1 line, 3 parcels, lots L-A/L-B/(none), status `matched` |
| `lot_provenance('L-A')` | T0067-PLAN / Test supplier / qty 20 / at T0067-RECV |
| a later parcel of 6 held for QC | on hand 46, available 40 |
| parcels adding to 12 against a line of 10 | refused — the disagreement is the operator's to resolve |
| a parcel of 2 carrying one serial | refused |
| a line sent with no parcels | one implicit parcel of 2, status OK |

All ten security invariants pass; the guarded-wrapper count goes from 14 to 16.

### 0068 — §13: QC is a real gate, and the database is where it holds

The spec does not leave this one to the interface:

> QC FAIL / HOLDの商品が誤って出荷されないことを、Flutter UIだけでなく
> RPC/DB側でも保証する。

Before this migration QC was a document. `inspections` and `inspection_items`
recorded what an inspector found, and `complete_inspection` wrote a status onto
the inspection — and that was all it did. Receiving had already made the goods
available the moment they were counted, so a carton that failed inspection was
pickable, shippable and indistinguishable from good stock. Every guard was in
the UI, which means every guard was advisory.

Three changes make it real, and it has to be all three: holding goods on arrival
is pointless if nothing releases them, releasing them is pointless if nothing was
held, and both are pointless if shipping can reach into held stock anyway.

**1. Goods that need inspecting arrive as QC_PENDING.** `products.requires_inspection`,
with a nullable `warehouse_products.requires_inspection` override, because the
answer genuinely differs by both: a product may always need checking (regulated
goods) and a warehouse may check a product the others take on trust (a site with
no QC bench cannot hold stock it will never inspect). Null at the warehouse level
means "follow the product". `receiving_status_for()` resolves the two, and
`record_receipt_item_impl` uses it *as the default only* — a receiver who can see
the carton is wet knows more than a flag does, so a named status still wins.

Setting the flag gets its own call, `set_inspection_requirement`, rather than
another optional parameter on `set_warehouse_product`. There, null already means
"leave this alone", and a three-valued flag whose third value is *also* null
("follow the product") cannot be expressed that way. In a call whose parameter is
the whole point, null is unambiguous.

**2. Completing an inspection is what moves the stock.** `complete_inspection`
now walks the items, and since 0060 each one carries the lot or serial the
inspector was holding — so the release lands on the parcel that was actually
checked rather than on whatever sorts first. Passed goes to OK, failed to
DAMAGED (or `p_fail_status`, or HOLD when the item result is HOLD), and a failed
serial has its own `serial_numbers.status` set to HOLD too. Its return type
changes from the old status text to a report of what moved, because "PARTIAL" on
its own does not tell an inspector whether the thirty they passed are sellable;
the edge function re-reads the inspection afterwards and never looked at the old
value, so nothing downstream breaks.

Two judgement calls inside it. An item that records only a result and a count,
without splitting it, is read as "all of it passed" or "all of it failed" —
unambiguous, and better than moving nothing. And quantity the inspection judged
that was *not* sitting in QC_PENDING is reported as `not_in_qc_pending` rather
than refused: inspecting stock that was never held is a legitimate thing to do,
and blocking the QC bench over a bookkeeping gap it cannot fix from there would
be the wrong trade.

**3. Outbound may only draw available stock.** This is the guarantee itself, and
it lives in `project_stock_movement` rather than in `ship_plan` so that the rule
is derived from the ledger row: `quantity` negative, no status named,
`is_outbound_movement(movement_type)`. Every path that posts an outbound movement
is gated, including one written next year by someone who never read this file.
`apply_stock_unit_delta` gains `p_available_only`, and when it is set the check
runs *before* anything is drawn, so a shipment that cannot be satisfied leaves
the stock exactly as it was rather than half-picked.

Three deliberate exemptions. `ADJUST`, `COUNT` and `RECEIPT_CANCEL` are not
outbound types: writing off damaged goods, correcting a count and undoing a
receipt all *need* to reach non-available parcels, and gating them would leave
held stock impossible to dispose of. And a movement that names a status is exempt
whatever its type, because naming QUARANTINE means "I am moving the quarantined
stock on purpose" — that is how disposal works.

`move_stock_status` gets an `_impl` that takes a lot and serial and returns how
much it managed to move rather than raising. Its two callers want different
things from a shortfall: an operator moving 50 by hand should be told there are
not 50; an inspection being closed should move what is there and report the rest.

Reads: `qc_pending_stock` lists what is waiting, newest expiry first, with the
receipt date beside it so the floor can go from "this is held" to "who sent it"
in one tap.

Proved end to end on the live schema, rolled back afterwards:

| what | result |
| --- | --- |
| receive 40 of a flagged product | on hand 40, **available 0** |
| receive 10 of an unflagged one | on hand 10, available 10 |
| `qc_pending_stock` after receiving | the lot ×40 and the serial ×1 |
| **ship 10 of the held stock** | **refused**: `only 0 of … can be shipped (40 on hand, the rest is held or failed)` |
| after that refusal | on hand still 40, available still 0 — nothing half-picked |
| write off 2 by ADJUST | allowed → 38, because disposal is not shipping |
| complete the inspection (28 pass, 10 fail, 1 serial fail) | released 28, failed 11 to DAMAGED, 10 reported as never held |
| the parcels afterwards | OK 28 (lot QC-L1) + DAMAGED 10 (lot QC-L1) — the lot survived the status change |
| the failed serial | its own record reads HOLD, and shipping it is refused |
| ship the 28 released | fine → on hand 10, available 0 |
| ship one more | refused — the remaining 10 are the damaged ones |
| warehouse override on the unflagged product | arrives QC_PENDING here while the product itself still says not required |
| §5's invariant across all three products | holds |

All ten security invariants pass; 17 guarded wrappers.

### 0069 — §14: put-away off the ledger, with a suggestion worth taking

§14 is mostly a warning about what *not* to build:

> 在庫との二重管理を避けるため、queueの数量を独立した在庫として持たない こと。

and `putaway_tasks` only 「将来必要なら」. The existing `putaway_queue` obeyed the
letter of that — pending was `stock_levels.on_hand` minus the sum of `bin_stock`,
so no second quantity was stored. But a subtraction of two aggregates can only
ever answer "how many", and by Phase B the question has become "which parcel".
A queue that cannot say "the forty on lot QC-L1 that are still held for
inspection" cannot route them anywhere sensible.

0066 had already made the answer available: a unit received at warehouse scope
has `bin_id` null, which *is* "arrived but not yet put away". So the queue stops
subtracting and simply reads the parcels that have no bin yet — a stronger form
of §14's rule, not a weaker one. The queue no longer holds a quantity at all,
derived or otherwise; it is a filter over the stock itself. The corollary is that
put-away has to actually move the parcel, so `confirm_putaway` now sets the
unit's `bin_id` as well as writing `bin_stock` (which keeps being written exactly
as before, so every existing reader still works).

**§13, one step earlier.** `bin_accepts_status` says which bin types may hold
stock that is not shippable, and `confirm_putaway` refuses the rest: held goods
in a pickable bin are held goods a picker will eventually pick. And with no
status named, put-away takes only the *shippable* parcels — held stock has to be
named to be moved. That is deliberate: a dock holding thirty good cartons and ten
failed ones has two destinations, not one, and picking the stricter rule for all
forty would strand the good stock while picking the looser would strand the bad.
Naming it makes the operator say which pile is in their hands.

**The suggestion.** §14 orders the criteria — 同一商品が存在するBin → 同一Zone →
空き容量 → 保管条件 → 回転率 — but two of them are constraints rather than
preferences, and the difference is what makes the feature usable:

- **保管条件 is a hard constraint.** A bin that cannot hold this stock is not a
  worse answer, it is not an answer, so it is filtered out rather than
  down-ranked.
- **空き容量 is a constraint only where a capacity is recorded.** Most bins have
  none, and a suggestion engine that refuses to suggest anything until someone
  measures every shelf is one nobody switches on.

The rest are weighted in the spec's order, so a bin already holding this lot (140)
outranks one holding the product (100), which outranks one merely in the product's
home zone (50). 回転率 is the product's SHIP/PICK/TRANSFER_OUT count over 30 days:
a fast mover is nudged toward a PICKABLE bin, a slow one toward staging. Every
suggestion carries a `reason` string (`同一商品あり / 定位置ゾーン / 空き12`),
because that is the difference between a suggestion an operator follows and one
they tap past.

`backfill_stock_unit_bins` brings the two projections into step for stock already
in bins. It is safe to re-run — it only moves units that have no bin yet, and only
up to what `bin_stock` already says. On this database it was a no-op: no bins and
no stock units existed yet, which is also why the model could change without a
data migration.

Proved on the live schema, rolled back afterwards:

| what | result |
| --- | --- |
| receive 30 of a flagged product on lot P-L1 | one queue row: ×30, lot P-L1, QC_PENDING |
| suggestions for that held parcel | only `T69-QC (QC_HOLD)` — the three pickable bins are filtered out |
| put it in a PICKABLE bin | refused: `bin T69-PICK-A is a PICKABLE bin and cannot hold this stock (it is held or failed)` |
| put 30 into the QC bin | moved 30, pending after 0 |
| the queue afterwards | 0 rows — because the parcel moved, not because a counter was decremented |
| `bin_stock` vs `stock_units` in that bin | 30 and 30 |
| the warehouse total | on hand 30, available 0 — put-away relocates, it does not create or release |
| put away one more | refused: `only 0 … awaits put-away` |
| ranking for 10 shippable units | `T69-PICK-B 100 [同一商品あり]` then `T69-PICK-A 0` |
| a capacity-5 bin, parcel of 10 | not offered |
| the same bin, parcel of 3 | offered |

All ten security invariants pass.

### 0070 — §26's one resolver, with a scan context; §29's attachments

§26's complaint is short and specific: 「全画面が独自にJAN判定しない」. There was
already one resolver, and by 0062 it answered product, serial and location. What
it could not do is the second half of the section — 「Scan Contextを持たせ、…
文脈で判定する」 — and that half is where the value is.

A scanner hands over a string. What the string *means* depends on what the
operator is in the middle of: during picking it is probably a location then a
product; during QC it is probably a lot on a carton. Worse, some identifiers are
not globally unique at all — a lot code is unique only within its product — so
without a context there is no correct answer to give.

`scan_contexts` is the vocabulary: eight steps (入荷 / 検品 / 格納 / ピッキング /
梱包 / 出荷 / 棚卸 / 検索), each with an ordered `expects` array. The order does
three jobs:

1. **It resolves ambiguity.** The first kind that matches wins, so the same
   string is a location during put-away and a product during receiving.
2. **It enables branches that cannot work without it.** Given a product, a lot
   code is exact. Without one, the resolver answers only when exactly one lot in
   the company matches — and when several do it returns
   `kind: "ambiguous"` with the candidates and the reason, rather than picking
   one.
3. **It says whether the scan is what this step wanted.** A resolver that quietly
   accepts a product where a location was expected is how stock ends up in the
   wrong bin, and no amount of per-screen JAN-sniffing fixes that.

New branches: lot, receipt (by its reference), delivery (by its note number),
shipment (by number or tracking number), and task. The task branch reads the
labels this system prints — `PICK-12`, `QC-3`, `COUNT-4`, `TO-9` — a convention
this migration establishes rather than one it found, written down because a
printed task label has to say *something*.

**Carton and pallet are deliberately absent.** §26 lists them; Phase C is where
they get a table. A branch that resolves nothing is worse than no branch, because
it reads as though the feature exists.

**§29 — attachments.** The table was already polymorphic, which is the shape §29
asks for. What it lacked is everything that makes a polymorphic table safe:
`attachment_targets` as the vocabulary of what may be attached to (the eleven
§29 lists, plus `receipt_item`) enforced by a foreign key; a `warehouse_id` so
RLS can scope a row; a `kind` (PHOTO / DELIVERY_NOTE / QC_IMAGE / DAMAGE /
DOCUMENT / LABEL / OTHER), because a delivery note and a damage photo are not the
same evidence; and `deleted_at`, because attachments are *withdrawn*, not deleted
— a photo that settled a claim has to stay findable. `record_attachment` keeps
returning the id rather than a jsonb envelope, since the client reads it as an
int.

Proved on the live schema, rolled back afterwards:

| what | result |
| --- | --- |
| `T70-DOCK` during 格納 | location, expected, rank 1 |
| a JAN during 格納 | product, expected, rank 2 |
| the same JAN during 出荷 | product, expected, rank 3 |
| `SHARED-LOT` on two products, no product in hand | `ambiguous`, 2 candidates, with the reason |
| the same code with product B in hand | that product's lot, expiring on its date |
| the delivery note number | `delivery`, named supplier |
| the receipt reference `T70SUP-00001` | `receipt`, status completed |
| `QC-8` during 検品 | `inspection` |
| the same label during ピッキング | `task` at rank 5 — resolvable, just not what picking wants |
| `ABC123` | `unknown`, rather than raising on a failed cast |
| a delivery note attached to the receipt | recorded with kind DELIVERY_NOTE |
| attaching to `unicorn` | refused: `nothing can be attached to unicorn` |
| after withdrawal | 0 visible, 1 including withdrawn |

**0070b — a correction its own test caught.** 0070 computed `expected` as "is
this the *first* kind the context wants", which made a product scan during
receiving read as unexpected — and receiving very much expects product scans. The
`expects` array is a priority order for resolving ambiguity, not a list with one
legal answer. So `expected` became membership and `expected_rank` carries the
ordering, which is what lets a screen tell "exactly what I asked for" from "fair
enough, carry on". Both are recorded as separate migrations because that is the
order the database actually saw them.

All ten security invariants pass.

### 0071 — exception handling: the difference between recorded and dealt with

§36 lists "Exception handling" last in Phase B and §39 puts it in the Inbound
completion checklist, but no section defines it — so it had to be derived from
what inbound actually produces when things go wrong. Reading the pipeline built
in 0066–0070, the pieces were already there:

- receiving computes `shortfall` / `over` / `unexpected` per line, writes the word
  onto the line, and moves on;
- QC records FAIL and HOLD, and 0068 makes those move the stock;
- put-away can find no bin a parcel is allowed into.

Every one of those is a fact that nobody owns. A status on a row tells you what
happened; it does not tell you who noticed, what was decided, by whom, or whether
someone is still waiting for the supplier to answer. That gap is what "exception
handling" names: the difference between a discrepancy that has been *recorded* and
one that has been *dealt with*.

`exception_types` is the vocabulary (thirteen, across RECEIVING / QC / PUTAWAY /
STOCK / OTHER), each with a severity and a `requires_resolution` flag — false for
the ones worth knowing that need no decision, because making the floor close a
ticket saying "yes, four fewer arrived, and the purchase order already says so"
is how a queue stops being read. `exceptions` is the record: what, where (receipt,
line, parcel, inspection, product, lot — nullable individually, because otherwise
it would be a table per source), how much, who raised it, what was decided.

Two rules shape it.

**An exception never moves stock.** Resolving one may call an existing RPC —
`move_stock_status`, `adjust_stock` — and that RPC posts to the ledger as usual.
The exception records the decision; the ledger records the effect. That is the
same separation §5 draws between a document and a projection, and it is what keeps
§37-4 (「履歴削除で帳尻を合わせない」) true: a resolved shortfall leaves both the
original receipt and the correction visible. `resolve_exception` therefore writes
no movement at all — and the three resolutions that mean someone did something to
the goods (RETURNED / SCRAPPED / CORRECTED) require a note, because a resolution
that is only a word is not a resolution.

**Detection is idempotent.** Exceptions are raised at the moment of detection,
inside the operation that detected them, not by a nightly sweep. So each
automatically raised exception carries a `source_key` naming exactly what it was
raised for (`recon:12:line:34:shortfall`), and that key is unique with
`on conflict do nothing` — §37-12's idempotency rule applied to a derived record
rather than to a stock mutation. A person raising one gets no source key, because
the same concern raised twice is two concerns and swallowing the second would lose
a report.

**Wiring without restating.** `reconcile_delivery_plan` and `complete_inspection`
are long, and restating either to add one call would leave two copies of a
function whose behaviour this migration does not change. So the body is read back
from `pg_get_functiondef` and the call is spliced in at a marker, with an
assertion that the marker was there — if either function is ever rewritten in a
way that removes it, this migration fails loudly instead of silently not wiring
detection up. The same technique 0056 and 0060 used.

One documented guess: EXPIRY_TOO_SOON fires at 30 days. That is the only knob here
worth moving later, and it is deliberately not a per-product column yet, because
no such column exists and inventing one to hold a guess is worse than a documented
default.

Proved on the live schema with one deliberately messy delivery — 30 of 40 arrived,
part of it with no lot on a lot-tracked product, part on a lot expiring in a week,
plus three of a JAN nobody has registered:

| what | result |
| --- | --- |
| exceptions raised by that one receipt | 5 |
| | `LOT_MISSING` (BLOCKER) ×10 |
| | `UNREGISTERED_PRODUCT` (BLOCKER) ×3 |
| | `UNEXPECTED_ITEM` (BLOCKER) ×3 |
| | `SHORTFALL` (WARNING) ×10 — 予定 40 に対して 30 |
| | `EXPIRY_TOO_SOON` (WARNING) ×20 — 残り 7 日 |
| running detection again | 0 more raised; still 5 |
| closing an inspection with 4 failed | `QC_FAIL` ×4, carrying the inspector's note |
| `open_exceptions` order | all four blockers, then the two warnings |
| `exception_summary` | 6 open, 4 blockers |
| resolving as SCRAPPED with no note | refused |
| resolving as ACCEPTED | on hand 30 before, 30 after — the decision moved nothing |
| cancelling a resolved exception | refused |

All ten security invariants pass; 18 guarded wrappers.

### Phase B (Inbound) — done

All seven items of §36's Phase B list are in the database and exercised against
it: Receiving (§11/§12, 0066–0067), QC (§13, 0068), Put-away and its suggestion
(§14, 0069), Barcode flow (§26, 0070/0070b), Attachments (§29, 0070), Exception
handling (0071). §11's chain is now a chain rather than a single step:

    Purchase Order → Inbound/Delivery → Receiving → QC → Put-away → Available Stock

and each arrow is something the database enforces rather than something the UI is
trusted to do in order. The Flutter client is the next piece: nothing above is
reachable from the app yet.

### 0072 — a hole in 0068, found while wiring the receiving client

0068 let a named status override `receiving_status_for()`, on the reasoning that a
receiver who can see the carton is wet knows more than a flag does. That reasoning
is right, but "a named status wins" was too broad in one direction.

The receiving path runs through `reconcile_delivery_plan`, and the edge function
passes its `p_lines` payload through verbatim. So a client could send
`{"quantity": 40, "status": "OK"}` for a product whose flag says QC_PENDING and
receive it straight into shippable stock — which is precisely what §13 asks the
database to prevent. A guarantee a `receiving.confirm` holder can opt out of by
naming a status is a UI convention with extra steps.

The rule that keeps the useful half and closes the hole: **a named status may only
make a parcel more restricted, never less.** If the product requires inspection,
the receiver may name QC_PENDING, HOLD, DAMAGED or QUARANTINE, and is refused if
they name one that counts as available. Nothing is lost — the wet-carton case
names DAMAGED, which is more restrictive, not less.

| what | result |
| --- | --- |
| a client naming `OK` for goods that must be inspected | refused: `… must be inspected, so it cannot be received as OK — record it as QC_PENDING, or as DAMAGED/HOLD if it arrived bad` |
| the wet-carton case (4 DAMAGED + 6 default) | accepted — `DAMAGED x4 + QC_PENDING x6`, on hand 10, available 0 |
| naming `OK` for a product that needs no inspection | fine, available 10 |
| no status named | the flag still decides: OK |

All ten security invariants pass.

## Client (Flutter) — following Phase B

Phase B's database work is only worth having if the floor can reach it. Five
pieces, in the order they were built, because each depends on the one before.

### §26's scan contexts

`BarcodeResolver.resolve` takes the step it is being used in, and the resolution
says whether what came back is something that step expects. `ScanKind` gains lot,
receipt, delivery, shipment, task, inspection and `ambiguous`; `ScanResolution`
gains the document, task and lot fields, `expected` / `expectedRank`, and the
candidate list an ambiguous lot code comes back with.

The distinction worth naming is `isOutOfContext`: "I do not know this code" and
"this is not what you need right now" are different sentences to show an operator,
and only the second one can be answered helpfully. `scanResolutionProvider` is
keyed on the whole request rather than the code, because the same string resolves
two ways in two contexts and one cache key would serve the put-away answer to
receiving.

### The exception queue

A work queue, not a report. Blockers first in the server's order, so the two agree
when the list is long; finished work hidden unless asked for, because a queue that
keeps its finished work is a list nobody reaches the bottom of.

Three decisions worth keeping:

- The resolve sheet asks for the note the server requires on RETURNED / SCRAPPED /
  CORRECTED *before* sending, so an operator fixes a form rather than reading a
  400. And it says, in the sheet, that recording a decision moves no stock —
  because someone choosing 廃棄した will otherwise assume it did.
- An exception type the build has never heard of still displays, using the name
  the server sent. The vocabulary is data (`exception_types`), not a client
  constant.
- Filtering by stage and showing closed rows are questions put to the server, not
  local filters: the work queue and the history are different lists.

### §13's gate, made visible

The gate holds in the database whether or not the UI mentions it — but an operator
who does not know a failure will move the goods out of shippable stock will be
surprised by it, and surprise is how workarounds start. So:

- the inspection detail warns, before the tap, what completing will do;
- afterwards it reports what actually moved — released to OK, held and where, and
  how much was judged that was never in QC_PENDING. "PARTIAL" alone does not
  answer "are the 28 I passed sellable now", which is the question being asked;
- a new screen lists stock held for QC, because held stock is invisible in the
  numbers people normally read: it counts toward on-hand and not toward available,
  so a product can say "100 in stock" and ship nothing.

The edge function now returns `complete_inspection`'s report as `stock_effect`
alongside the inspection, and passes `fail_status` through so a workflow can
quarantine rather than damage without a migration. The inspection repository holds
two clients, because it spans two doors: writes go through the edge function (the
only gate in front of service_role RPCs), while `qc_pending_stock` is an ordinary
guarded read.

### Parcel-level put-away

0069 changed the queue's shape, so the client had to follow — the old model's
`binned_quantity` and `suggested_bin_*` fields no longer exist, and reading them
would have silently shown a zero where a figure used to be. `PutawayTask` is a
parcel now: lot, expiry, serial, stock status, and the ranked suggestions with the
server's reason for each. `confirm_putaway` names the lot and, for held stock, the
status — with no status the server moves only the shippable parcels, so held stock
has to say so to move at all.

`capacity == null` is kept distinct from zero, because that distinction is exactly
why §14's capacity criterion is a preference and not a hard rule.

### §12's parcels in receiving

`ReceivedParcel` is the client's Receipt Item: how many, on which lot, expiring
when, which serial, where it was put. Parcels are optional detail on top of the
line's total rather than a replacement for it, mirroring the server — so an
operator who just counts still gets a receipt, and one who records lots gets a
traceable one. The remainder is shown rather than hidden: it is the part that will
land as one unattributed parcel.

Two behaviours chosen deliberately in the controller:

- **A parcel raises the line to cover it.** A parcel in the operator's hands is
  stock that arrived, and the server refuses a line whose parcels exceed it.
  Lowering the total is left to the operator: silently dropping a parcel to make
  the arithmetic work would lose a record of something physically present.
- **Parcels survive a re-count.** Scanning one more carton of a line whose lots
  are already recorded must not throw the lots away.

The sheet offers exactly one status, DAMAGED, as a checkbox. 0072 refuses a status
that would make a parcel *less* restricted than its product requires, so a picker
would mostly offer choices the server rejects; the case that actually happens on a
dock is "this carton arrived wet".

### Reading a receipt back

`ReceiptDetailScreen` is the reason the Item level exists. A week after a
delivery, "which lot did that bring, and where did it go" is a question somebody
asks, and before parcels were recorded the only answer was to find whoever was on
the dock. The screen shows all three of §12's levels, reached by tapping a row in
the receipt history — a cancelled receipt opens too, because reading what a voided
receipt said is exactly when someone needs to.

Three details carried deliberately:

- **Each parcel shows the ledger row it posted.** That is §5's argument on screen:
  the stock came from the movement, and the parcel only records where the movement
  came from, so nothing is counted twice.
- **The unattributed remainder is named, not blank.** "5 of something" and "5 we
  cannot trace" are different facts.
- **Held units are called out on the receipt that created them** — the figure that
  explains a receipt whose goods are on hand and unusable.

Parcels belonging to no ordered line get their own section rather than vanishing
from the read: a carton nobody ordered is exactly the thing you want to see.
`lot_provenance` is wired in the repository and providers for the traceability
question ("which delivery brought this lot"), ready for the product detail to use.

Deliberately absent: a "this lot-tracked line has no parcels" warning. The plan
line does not carry the product's tracking mode, so the client cannot tell which
lines need one without another read — and 0071 already raises a LOT_MISSING
exception for exactly that case the moment the receipt is posted. A guess here
would be a worse version of a check that already exists.

### §29's attachments, made real

The last gap in Phase B's client surface: `attachment.dart` and
`attachment_repository.dart` only knew the plain table shape from 0031, not what
0070 actually built — a `kind` (photo/delivery note/QC image/damage/document/
label/other), a caption, a byte size, a building, and withdrawal instead of
deletion.

`list()` now reads through `attachments_for` instead of a raw `GET /attachments`
filter, because that is where 0070 put the warehouse scoping and the withdrawn
filter — reading the table directly would have shown withdrawn rows to a client
that has no way to know they should be hidden. `upload()` sends the kind, caption
and the byte size the client already has (no reason to make the server ask
Storage for it). `withdraw()` calls `withdraw_attachment` rather than deleting a
row, matching 0070's actual guarantee: a photo that settled a claim stays
findable.

On the inspection screen, a photo taken during QC is now tagged `QC_IMAGE` with
the building attached, not filed as an undifferentiated blob — §29 asks for the
kind precisely so a later claim can find the right file among everything attached
to a receipt. Tapping a thumbnail opens what it is and, while the inspection is
still open, offers to withdraw it, with the same "withdrawn, not deleted" wording
the confirmation promises actually being what happens server-side.

## Phase C — Outbound (§6, §15–§17, §36)

Phase A left the outbound half half-built on purpose. 0064's header said so
outright: `stock_reservations.reference_type` already accepts `'sales_order'`
and `'shipment'`, and its comment on the loose reference pair reads "the orders
these point at live in tables Phase C builds". What actually existed was two
disconnected halves — a complete Reservation/Allocation engine nothing called,
and a sales order (0034) that was pure bookkeeping, explicitly "not wired into
shipment_plans/picking".

Worth stating plainly, because it changes what Phase C has to build: the ledger
side of shipping is already identity-correct. `apply_stock_movement` delegates to
`apply_stock_movement_detail` (0066), whose insert fires `project_stock_movement`,
which calls `apply_stock_unit_delta` — and 0068 made that draw FEFO from
available-status parcels only, with the shortfall check before anything is taken.
Since the trigger fires on the row and not on the caller, the legacy `ship_plan`
has been drawing stock correctly, lot by lot, since 0068 was applied. Phase C
does not need to rewrite shipping to get that; what it needs is everything
upstream of it.

### 0073 — approving a sales order makes the promise real

The gap this closes: two approved sales orders for the last 10 units on hand
could both say yes, because "approved" promised nothing to inventory. §6's flow
starts `Sales Order -> Reservation`, and nothing was performing that arrow.

Approval now reserves, line by line, and the decisions worth recording are all
about what happens when it cannot:

- **Best-effort, not all-or-nothing.** A line can name a JAN with no product
  record yet — the same "unlinked" case 0067 tolerates on receiving — or ask for
  more than is available. Neither blocks approving the order. The commercial
  question (do we accept this order) and the inventory question (can we back it
  right now) are different, which is §34's own rule about keeping order and
  execution apart. Approval returns which lines got a reservation and which did
  not, with the reason and the numbers, so a shortfall is seen at approval
  rather than discovered at pick time.
- **`stock_available` is read per line inside the loop**, so two lines of the
  same product on one order cannot both be promised the same units. The second
  one sees what the first just took.
- **The reservation is inserted here, not through `reserve_stock`.** That RPC
  re-checks `sales_order.manage` or `inventory.adjust`; an approver holding only
  `sales_order.approve` — the role this function exists for — would be unable to
  finish approving. Approving *is* the authorization for the promise. Gating it
  twice would add no safety, only a trap for the correctly-scoped role.
- **`approve_sales_order` returns jsonb now, not boolean**, which needed a drop
  and recreate: a return type is not something `create or replace` can change.

`create_shipment_from_sales_order` turns an approved order into something the
floor can pick, and **re-keys the reservation from the order to the shipment
rather than creating a second one**. The promise was made once, at approval;
becoming a shipment moves where it is filed, not what it is — which the test
proves by asserting availability is unchanged across the move. A partial unique
index (`sales_order_id where status <> 'cancelled'`) allows at most one live
shipment per order, because a second would draw against reservations the first
already claimed. Every order line becomes a shipment line, including one whose
JAN never resolved: the shipment is what the customer ordered, and a line nobody
could reserve still has to be picked or explained.

Cancelling an approved order releases what it reserved, allocations included,
inlined for the same permission reason as above. A *rejected* order needs no
such logic and has none — rejection only follows SUBMITTED, which is before any
reservation exists.

Tested against live data in one rolled-back block: 100 received through the
ledger, an order for 30 plus a ghost JAN approved with one reservation and
`unlinked_jan_code` reported, availability 100 -> 70, a second order for 90
approved while reserving nothing (`insufficient_available`, available 70), the
shipment created with both lines and the reservation re-keyed to `shipment:12`
with availability unmoved, a second shipment for the same order refused by the
index, `sales_order_detail` showing both the shipment and the reservation, and a
third order approved then cancelled returning availability to 70. All 10
security invariants still pass (18 guarded wrappers).

### 0074 — §16's picking rule, and §15's pick detail

§15 says a pick task carries `stock/lot/serial` and a `source_bin`. Ours carried
a JAN and a quantity, so a picker was told "40 of this product" and the ledger
decided for itself which lot left — FEFO, via 0068's draw order. That is a good
default and the wrong answer whenever reality differs: if the front carton of the
soonest-expiring lot is crushed and the picker takes the next one, nothing
recorded it, and the lot the system believes it shipped is not the lot the
customer received. For a recall that difference is the entire reason to track
lots.

**The shape mirrors receiving, deliberately.** Phase B solved this problem
inbound: a delivery line said "40" and `receipt_items` (0067) recorded which
parcels those were. Outbound is the same table one door over:

    shipment_line  ->  pick_task    (how much to pick — the order)
    receipt_items  ->  pick_items   (which parcels it was — the fact)

`pick_items` is optional detail on top of the task's total, exactly as parcels
are on a receipt. A picker who keys 40 still closes the task; one who scans lots
gets a traceable pick. `picked_quantity` remains the task total — recomputed as
the sum of its parcels — so 0018's generated `variance` and `status` columns keep
working and no existing caller changes.

Three decisions worth keeping:

- **Nothing here moves stock.** 0018 was right that picking is a state of the
  order; the building's stock is unchanged until it ships. The test asserts
  `on_hand` is still 100 after a pick. Drawing the ledger against exactly these
  parcels is 0075's job.
- **Suggestions are not stored.** `pick_candidates` is a read, the same way
  `putaway_suggestions` (0069) is. A suggestion written onto the row would invite
  "was this what the system said or what the picker did", and there is no good
  answer to that. Reality lives in the row; advice lives in a function.
- **The parcel knows its own identity better than the caller.** Given a
  `stock_unit_id`, `record_pick_item` fills lot, serial and bin from it, so a
  scan of a shelf label cannot disagree with what is on that shelf.

§16's rule takes the same three-part shape as 0068's `requires_inspection`: a
product default, a nullable per-warehouse override where null means "follow the
product", and one resolver (`picking_rule_for`). **FEFO is the global default,
not FIFO** — §16 says food prefers it, and more importantly 0068's
`apply_stock_unit_delta` already draws expiry-first, so FEFO is the one setting
where the advice a picker is given matches what the ledger does if nobody names a
lot.

`pick_candidates` orders by the rule and reports what it cannot cover as `short`
rather than raising, because "I can only find 30 of the 40" is something a picker
can act on. It offers only `counts_available` parcels (0068's rule — advice the
ledger would refuse is not advice) and subtracts existing allocations, so two
pickers are not sent to the same box. `pick_task_candidates` asks for what is
still outstanding on the task, so re-opening a part-picked task advises the rest.

`start_pick_list` now fills `product_id` when it seeds tasks, rather than leaning
on 0058's backfill: a task should know its product from the moment it exists.

Tested against live data with a fixture built so **FEFO and FIFO disagree** — lot
A expires sooner but arrived later, lot B expires later but arrived first — which
is the only way to prove a rule is honoured rather than one accidental ordering
looking right. FEFO led with A (take 40, then 10 of B, short 0), FIFO with B,
LIFO with A; clearing the warehouse override fell back to the product's MANUAL
default; `start_pick_list` filled `product_id`; a pick of 30 from the
later-expiring lot recorded that lot; over-picking one parcel and an unknown lot
were both refused by name; `pick_list_detail` carried the rule and the parcel;
removing the last parcel returned the task to unpicked (null, not zero — "not
picked yet" and "picked zero" are different states); and `on_hand` never moved.

### 0075 — shipping draws on what was picked, and keeps the promise

§6's last two arrows, finally connected:

    Sales Order -> Reservation -> Allocation -> Pick -> Pack -> Ship
                   ^^^^^^^^^^^ 0073                            ^^^^ here

**A shipment now posts one movement per parcel**, carrying the lot and serial
`pick_items` recorded. Before this, `ship_plan` posted one JAN-level movement per
line and 0068's draw order chose a lot for itself — right by default, wrong in
exactly the case 0074 exists to capture. Quantity a task carries *without* parcel
detail still posts as before, JAN-level and FEFO-drawn, so a warehouse that never
scans a lot sees no change at all. `greatest(picked - detailed, 0)` splits the
two, per task rather than per JAN, so one line scanned and another keyed still add
up to what left the building.

**Shipping fulfils the reservations filed against it.** It moves no stock — the
movements above did that, and doing it twice is the double count §5 warns about.
What it records is that the promise was kept, so availability rises because the
stock left rather than because the promise was forgotten. How much to fulfil comes
from the ledger, not the order lines, so a plan edited after shipping cannot
credit the wrong amount; and what is already fulfilled is re-read on each pass, so
two reservations for one product on one shipment share it instead of both claiming
all of it.

`fulfil_reservation` is deliberately not called. It re-checks permission against
the caller, and `ship_plan` runs as service_role behind the shipments edge
function, where `auth.uid()` is null and the gate has already been passed — the
same reason 0073 inlined its own inserts.

**Cancelling reverses parcel by parcel.** This is the part worth pausing on: 0018
reversed `shipped_net`, which aggregates per JAN, and a reversal with no lot would
put the quantity back as a *lot-less* parcel. The warehouse total would be right
and the lot attribution silently wrong — the one thing this migration exists to
prevent. Grouping the movements by identity and negating each group's net also
makes cancel idempotent for a plan shipped, cancelled and shipped again. Status is
not restated (the SHIP row carries none, which is what arms 0068's gate), so stock
returns as OK — which is what it must have been, since `record_pick_item` only
accepts a parcel in a shippable condition.

`shipment_parcels` is the read a recall starts from: which lots went to this
customer, and when. SHIP_CANCEL rows are shown as they are, because a reversal is
part of the answer rather than noise.

**A known limit, stated rather than hidden.** `apply_stock_movement_detail` does
not pass `bin_id` down to `apply_stock_unit_delta` (0066: at warehouse scope a
unit is "in the building", and a receipt has no bin until put-away). So a movement
records the bin the picker took from, but the parcel the draw lands on is chosen
by product + lot + status. With one lot split across two bins, `stock_units` can
attribute the decrement to the wrong bin while warehouse and lot totals stay
exactly right. Fixing it means letting a negative movement with a bin draw from
that bin, which would also change transfers and adjustments that name one — a
separate concern for a separate migration.

Tested end to end against live data in one rolled-back block: 30 of lot A and 70
of lot B received plus 50 of an untracked product; a sales order for 40 + 20
approved into two reservations (availability 100 -> 60 and 50 -> 30); a shipment
created from it; **the picker recorded 40 from lot B, the one FEFO did not
suggest**, while the other line was keyed as a bare 20 the pre-0074 way; after
shipping, lot A was untouched at 30 and lot B was 30, the untracked product 30, no
lot-less parcel existed, `shipment_parcels` returned one row per identity, and
both reservations read FULFILLED at their full quantity. Cancelling restored lot B
to exactly 70 (not a nameless pile), the untracked product to 50, and both
reservations to ACTIVE with nothing fulfilled.

### 0076 — §17's cartons: weight, dimensions, status and the label

§17 asks "どの商品がどの箱に入ったか" and lists what a carton should carry.
`shipment_cartons` (0008) had a number and a free-text label; weight, carrier and
tracking lived on the *plan* (0039). That is fine for a single-box shipment and
wrong for three, because **a carrier prices each box** — so weight, dimensions,
type and tracking moved onto the carton. And a carton item with no lot cannot
answer §17's question at all: a recall needs "lot L-B went to this customer in
carton 2", not "something went in carton 2".

Decisions worth keeping:

- **Carton status is a lifecycle, and the plan drives its end.** OPEN while being
  filled, PACKED when the packer closes it, SHIPPED once the plan ships. That
  last transition is a **trigger on `shipment_plans.status`**, not a line in
  `ship_plan`, because the plan's status is reached from more than one place (the
  edge function, `ship_plan`) and a rule that lives on the column cannot be
  bypassed by whichever path is written next year. Un-shipping returns SHIPPED
  boxes to PACKED — closed, not re-opened: changing a box's contents is a thing
  someone says explicitly.
- **Nothing goes in a box that did not come off a shelf.** `packable_quantity` is
  what was picked when the shipment went through picking, and what was ordered
  when it did not. The ceiling is **per product, not per (product, lot)**: 0074
  deliberately keeps the bare-quantity pick path, so a lot picked without being
  scanned would otherwise be unpackable. A consequence worth stating: once
  picking has started, a task with nothing picked yet contributes zero, so
  packing that product waits for the pick to be recorded.
- **A lot code alone is not an identity.** `pack_carton_item` refuses a lot code
  with no JAN and no stock unit, because lot codes are per product — "L-A" names
  a product's lot, not a product. The test asserts that refusal, which is how the
  rule got written down: the first draft of the test made exactly that mistake.
- **A closed box's contents are frozen**; its weight and tracking are not. Those
  are facts about the box rather than about what is inside it, and correcting a
  mistyped tracking number should not require reopening anything.
- **The label is a read.** `carton_label` returns carton n of m, the customer,
  carrier, tracking (the box's own, falling back to the plan's), measurements and
  contents with lot codes. A label stored at pack time would be a copy that goes
  stale the moment a tracking number is corrected.

`autopack_shipment` (0039) split *order lines* into boxes. Once the picker has
recorded parcels the order lines are the wrong source — they cannot say which lot
went in which box — so it now fills from `pick_items` when they exist and falls
back to the lines exactly as before when they do not, the same two-source rule
`ship_plan` follows. Its result says `from_picked_parcels`, because "why does my
carton have no lot on it" should not be a mystery from the outside.

Tested against live data in one rolled-back block: 50 picked as 30 of L-A and 20
of L-B; `packable_quantity` = 50; an empty carton refused a close; a lot code
without a product refused; 30 of L-A packed leaving 20 unpacked; 25 more refused
by name with the numbers; a second carton took the remaining 20 and one more unit
was refused; measurements set and the box closed; a closed box refused an edit,
reopened, and closed again; the label read 1/2 with TRK-1, 12.5 kg and L-A in its
contents; `shipment_packing` showed 50/50/0 across two cartons; shipping flipped
both boxes to SHIPPED and cancelling returned them to PACKED; and autopacking a
second shipment of 10 at 4 per box produced 3 boxes, `from_picked_parcels` true,
with lot L-B on every item.

### 0077 — §15's wave, and the walk it exists to save

A wave that is only a folder holding several pick lists satisfies the word and
none of the point. The substance is `wave_pick_plan`, and the arithmetic it
exists for:

    Three orders, each wanting 10 of the same product from the same rack.
    Three pick lists  -> three walks to that rack, 30 units in three trips.
    One wave          -> one line on the sheet: "R-01-A, lot L-B, take 30",
                         knowing which of the three tasks each unit is for.

That aggregation is a read, the same choice 0074 made for `pick_candidates` and
0069 for `putaway_suggestions` — advice lives in a function you can call again;
what a picker actually took lives in `pick_items`, unchanged by any of this.

**The hard part**: aggregating suggestions across tasks cannot just call
`pick_candidates` per task and add the results — each call would offer the same
parcel to every task, telling one picker to take 30 from a box holding 10. So the
plan walks tasks in priority order carrying a map of what earlier tasks already
claimed, subtracting as it goes. A task that cannot be covered is reported short
rather than silently rounded, in its own list next to the sheet — a picker needs
the stops, a supervisor needs to know the wave cannot be filled before anyone
walks it.

**A wave does not move stock, reserve anything, or change what a pick list
means.** Its lists are ordinary pick lists — `record_pick_item` and
`complete_pick_list` work on them unchanged, and a list can finish on its own
whether or not its wave does. Cancelling a wave releases its lists (nothing
moved, nothing to reverse) and leaves any picking already recorded in place,
because that picking happened.

Tested against live data: 100 units of one product in a single lot (plentiful)
and only 20 of a second product split across two parcels (scarce, so three
orders of 10 cannot all be filled) with three shipments each wanting 10 of both.
The wave built three lists; the sheet aggregated the plentiful product into
**one stop of 30 naming all three tasks**; the scarce product produced two
stops summing to exactly 20 with neither parcel over-promised, and the third
order's 10 came back in `short` rather than silently promised. Assigning
started the wave; handing it back cleared the person without losing progress;
an unpicked wave refused to complete; picking everything and completing closed
every list; cancelling a fresh wave released its list without moving stock; and
an unknown shipment id in the batch was reported, not fatal.

### 0078 — a hole 0074 opened, found by the invariant check it was meant to catch

0074 rewrote `pick_list_detail` to add each task's parcels and picking rule, by
replacing the function wholesale. That function was not the reader, though — since
0051 it had been a **guarded wrapper**: `has_permission('pick.confirm')` plus
`can_access_warehouse` on the list's own warehouse, delegating to
`pick_list_detail_impl` for the actual read (0056 added the warehouse half
specifically because a wrapper with a permission check and no scope check was
exactly the gap found then). Replacing it with a plain body removed both checks
while the grant to `authenticated` stayed in place — a read, callable straight
over PostgREST, that would hand any signed-in user any warehouse's pick list.

`verify_security.sql` caught it on the next run: invariant 3 (guarded wrappers)
and invariant 8 (warehouse-scoped wrappers) both dropped from 18/18 to 17/18,
naming `pick_list_detail`. No functional test would have caught this — the
*behaviour* was right, 0074's own live-data test passed cleanly. Only the *reach*
was wrong, which is precisely what these ten checks exist to catch instead of a
behavioural test.

Fixed forward: 0074's enriched body becomes `pick_list_detail_impl`, and the
wrapper is restored to exactly 0056's shape. Not fixed by editing 0074 itself —
a migration that has run is history, the same rule §37-4 states for the ledger
applied here to schema.

**The lesson, stated so it needn't be re-learned**: before replacing a read
function, check whether a `<name>_impl` sibling exists. If it does, the thing to
edit is the `_impl`, never the wrapper.

### 0079 — a safe way to rename a carton

Found while starting the carton-packing client rewrite (below), not by a user
report. 0076 gave carton items real identity (`lot_id`/`serial_id`), but the
only way left to rename a carton's free-text `label` was the `shipments` edge
function's `PUT .../cartons/:cid` — which replaces the carton's *entire item
list*, and the payload shape it inserts from has no lot or serial columns at
all. Once a carton holds identified parcels, calling that route to rename the
box would silently discard the identity `pack_carton_item` recorded — the
exact traceability §17 exists for. A rename must not be able to do that.

`set_carton_label(p_carton_id, p_label)` touches the `label` column and
nothing else, guarded the same way `set_carton_measurements` already is
(`pack.complete` + warehouse scope, refused once a carton is CANCELLED).
Direct-`authenticated`, no `_impl` sibling — the same posture 0076's own
mutation RPCs use, so it does not appear in `verify_security.sql`'s wrapper
checks (3/8) or its curated edge-gated `mutation_rpcs` list (7); all ten
invariants held at 18/18 after applying it live.

## Client (Flutter) — following Phase C

### Sales order: approval made visible, and the order becomes a shipment

`SalesOrderRepositoryImpl.approve()` posted to `approve_sales_order` and checked
`response.data == true` — the boolean the RPC returned before 0073. Once 0073
changed it to return jsonb (reserved lines and why others were skipped), that
check could never be true again: **every approval on the live app was reporting
failure to the user, even though the database call succeeded and reserved
stock.** Nobody had reached this client since 0073 shipped, so nothing had
caught it. This is the first thing fixed, ahead of anything new: `approve()` now
returns `SalesOrderApprovalResult`, and the detail screen shows what was
actually reserved — a clean approval as a plain confirmation, a shortfall as a
SnackBar with a "詳細" action opening a dialog that names each skipped line and
why (unlinked JAN vs. insufficient available, with the numbers).

`create_shipment_from_sales_order` is now reachable: an approved order with no
shipment yet offers "出荷を作成" as its primary action instead of "完了にする" —
approving only reserves stock (0073), and turning that into something the floor
can pick is a separate, explicit act. Once a shipment exists, the primary action
reverts to closing the order's own bookkeeping, and a reservations card (§6,
made visible) shows each line's `fulfilled / quantity` with a link to open the
shipment. Completing without ever creating a shipment is still possible — 0073
places no such requirement — it is simply no longer the thing offered first.

Tested against the fake repository: a clean approval, a shortfall with its
detail dialog, an approved order with no shipment offering to create one and
navigating straight to it on success, and an approved order that already has
one offering both "出荷を開く" and "完了にする". The old lifecycle test (submit →
approve → complete) now runs submit → approve → **create shipment** → complete,
which is the flow 0073 actually built.

### §15's wave picking, reachable (0077)

New feature module (`lib/features/wave/`) rather than folded into the existing
picking feature: a wave groups pick lists but does not change what one is, and
`record_pick_item`/`complete_pick_list` (picking feature) work on its lists
completely unchanged — wiring it in as a sibling that links out to the existing
`PickListDetailScreen` for the actual recording keeps that boundary honest
instead of duplicating it.

**The sheet (`PickWaveSheetScreen`) is why a wave exists**, so it is built
first and tested hardest: the fixture asks three shipments for 10 of the same
parcel each, and asserts the sheet shows **one card reading "30", not three**,
with `waveSheetForOrders(3)` naming how many orders that card is for. A second
product split thin across two parcels and a third order's shortfall prove the
per-parcel claim-tracking and the shortfall list separately — both come
straight from `wave_pick_plan`'s own aggregation, the client only renders it.

The detail screen exposes the lifecycle 0077 built: assign / hand back (a
`FilledButton`'s enabled state is the refusal — completing is disabled, not
hidden, while `pickedCount < taskCount`, so the reason ("未ピックの明細が残っています")
reads on the button itself rather than in a dialog reached only after tapping
a dead action), complete, and cancel. Assignment needed "who am I" for the
first time in this codebase — `authControllerProvider`'s user id compared
against the wave's `assignedTo` — so `harness.dart` gained
`fakeAuthControllerFor`, a real `AuthController` backed by a repository that
always answers with one fixed user, because the provider's type
(`StateNotifierProvider<AuthController, AuthState>`) accepts nothing looser.

Creating a wave reuses `pickableShipmentsProvider` (already built for starting
a single pick list) behind a multi-select sheet — no new "which shipments are
open" query, just a different selection widget over the same list.

### §16's picking-rule advice, and §15's parcel recording (0074)

`PickListDetailScreen` recorded a pick by overwriting the task's total —
`recordPick(taskId, quantity:)` set what the task's picked quantity *was*, so a
second call after a short pick corrected the figure rather than adding to it.
0074's `pick_items`/`record_pick_item`/`remove_pick_item` are additive, the
same shape `receipt_items` already has on the inbound side: each call records
one more parcel, and the task's total is the sum of what is on it. Wiring
this in meant changing what "recording a pick" means on this screen, not just
adding a field.

`recordPickItem` replaces `recordPick` as the call the dialog makes. The
quantity field now prefills from `task.outstandingQuantity`
(`plannedQuantity - pickedQuantity`, clamped to zero) rather than the running
total, so reopening the dialog after a partial pick starts the operator at
what is still needed, not at the whole plan again. `_TaskCard` renders each
recorded parcel (`L:{lot}` / `S/N:{serial}` or `pickItemNoLot` when neither
was given, plus its quantity and a remove button) and, only when the recorded
sum falls short of the picked total, a `pickItemUnattributed` warning — the
same "recorded but not yet attributed to a lot" shape `parcelUnattributed`
already has for receiving.

Before the dialog opens, `PickingRepositoryImpl.candidatesFor(taskId)` asks
`pick_task_candidates` for §16's advice — which lot to take and why, in the
product's picking-rule order (FIFO/FEFO/LIFO/MANUAL) — but only when the task
resolves to a product; an unlinked JAN has nothing to advise on, and the call
is skipped rather than sent to fail. The dialog shows the top candidate's
server-composed Japanese `reason` string (e.g. "期限が近い順（FEFO）:
2027-01-01") next to a lightbulb icon, and pre-fills the lot code field from
that candidate — a suggestion the operator can overwrite, not a constraint
the dialog enforces; §16 is advisory, not a scan-time gate the way the JAN
check is.

`PickingRepositoryImpl` now carries a second Dio for these RPCs (`_rest`/
`_rpc`, from `restDioProvider`), the same two-Dio shape `ShipmentRepositoryImpl`
already uses for its own split between the edge-gated writes
(`start`/`complete`/`cancel`) and the directly-`authenticated` ones 0074 added.

Tested against the fake repository: recording two parcels for one task shows
both with their own remove button and no unattributed warning once they sum to
the total; the quantity field's prefill is asserted directly on the second
pass (outstanding, not the plan); removing a parcel takes it back off the task
and restores the full plan as the next prefill; and the advisory reason text
and lot pre-fill are asserted from a fixture `PickCandidates` before any
recording happens.

### A carton's own facts and lifecycle, made visible (0076)

The existing carton screens (`ShipmentDetailScreen`, `CartonEditScreen`) predate
0076 and already cover the everyday packing loop — add a box, fill it, print
it — through the `shipments` edge function. That function selects `*` on both
carton tables, so 0076's new columns (`weight_kg`, `length_cm`/`width_cm`/
`height_cm`, `carton_type`, `tracking_number`, `status`) were already arriving
in the response; nothing client-side was reading them. Rather than rebuild the
packing flow around `pack_carton_item`'s per-parcel, lot-aware writes — a
change of the same shape as 0074's on the picking side, but a materially
larger one here since `CartonEditScreen`'s whole-carton replace has no
equivalent to "add one more parcel" — this slice stays scoped to what was
purely missing: the box's own facts and its status.

`Carton` now parses the 0076 fields, with a `CartonStatus` enum (OPEN/PACKED/
SHIPPED/CANCELLED) mirroring `PickListStatus`'s shape. `ShipmentRepository`
gained `setCartonMeasurements`/`closeCarton`/`reopenCarton`, called through the
same PostgREST Dio `autopack`/`setLogistics` already use — no edge function
change required. `_CartonCard` shows a status pill, weight/dimensions/tracking
as chips when set, a "サイズ・重量" sheet (the same edit-sheet shape §21's
`_LogisticsSheet` already established, reused rather than reinvented) for
setting them, and lock/unlock icons for close/reopen.

**The client now enforces what the old edge-function path never checked**:
`onEdit` (which still routes to the old whole-replace `CartonEditScreen`) is
disabled once a carton is PACKED, with a "編集するには箱を開け直してください"
hint in its place — matching `pack_carton_item`'s own rule ("reopen it before
changing what is inside") even though the edit path this client still uses
does not itself enforce it. Closing is disabled on an empty box (the RPC
refuses it; the button says why before the tap). Reopening is offered only
while PACKED — a SHIPPED carton's status came from the plan's own shipping,
and 0076 refuses to reopen one until the shipment itself is undone.

Tested against the fake repository: an open, non-empty carton can be closed;
an empty one's close button stays disabled with its tooltip explaining why; a
packed carton shows its status, blocks the card's own tap from opening the
edit screen, and offers reopen; the measurements sheet pre-fills every field
from the carton and round-trips a changed value back through
`setCartonMeasurements`; clearing a field sends null rather than zero; and an
invalid dimension is refused client-side before any call is made.

### The carton-packing rewrite: additive, lot-aware, bounded by what was picked (0076/0079)

The previous slice deliberately left `CartonEditScreen` alone: it declared a
carton's *final* contents in one call (`updateCarton` — delete every item,
reinsert whatever quantities the operator typed per JAN), with no lot/serial
identity and no server-side ceiling beyond the shipment line's ordered
quantity. That model has no way to represent two lots of the same JAN in one
box, and it let a packer put in more than was actually picked whenever picking
ran short. This slice replaces it with the same additive shape 0074 already
proved out on the picking side: `pack_carton_item` records one parcel at a
time, `remove_carton_item` takes one back, and the ceiling — `packable_quantity`
— comes from `pick_items` when picking ran, falling back to the order only
when it did not.

**Renaming needed its own RPC first.** The only existing way to change a
carton's free-text `label` was still the old `PUT .../cartons/:cid` — full
item replace, no lot/serial columns in its payload. Once cartons carry
identified parcels, that route would silently discard them on every rename.
0079 (`set_carton_label`) closes this the same way 0076 closed the equivalent
gap for measurements: a one-column RPC, found and built *while starting this
client slice*, not by a separate request — the same "found while wiring the
client, fixed forward with its own migration" pattern 0072 and 0078 both
followed earlier in Phase B/C.

**The read changed too.** `Shipment.cartons` (from the `shipments` edge
function) has never joined lot codes or serial numbers — it selects `*` on
`shipment_carton_items`, which only carries the raw `lot_id`/`serial_id`.
`carton_detail`/`shipment_packing` (0076) do the join. `CartonEditScreen` now
reads through a new `shipmentPackingProvider`, which calls `shipment_packing`
directly rather than trying to enrich the edge function's response — text a
join produces is not text worth re-deriving client-side.

`ShipmentRepository` gained `packing(planId)`, `packCartonItem(...)`,
`removeCartonItem(itemId)`, and `setCartonLabel`; `updateCarton` — and
`CartonItem.toJson()`, which existed only to serialize its payload — are
deleted outright rather than left dead, since a future caller finding
`updateCarton` still on the interface would have no way to know it was a
correctness trap. `Carton`/`CartonItem` gained lot/serial/stock-unit fields,
populated only when the read joins them (0076's reads do; the edge function's
`show()` still does not, and callers relying on that path simply see them as
null — a fact about *which read they used*, not a bug).

The rewritten screen shows each product's global packed/packable/unpacked
(`_PackableLineCard`, "追加" opens `_PackDialog` prefilled with what is still
unpacked *for the whole shipment*, not this carton alone — packing more in
this box reduces the same pool any other box draws from) and this carton's
own recorded parcels with lot/serial and a remove button
(`_CartonItemRow`, the same shape `_TaskCard`'s items list already has on the
picking screen). Renaming got its own small dialog (`_RenameDialog`, a real
`StatefulWidget` owning its controller — an earlier draft disposed a bare
`TextEditingController` right after `showDialog` returned, which crashed
whenever the pop animation still referenced it; the fix is the same shape
every other edit dialog in this codebase already uses). A closed (PACKED)
carton disables both "追加" and the remove buttons, with the same
"編集するには箱を開け直してください" hint `_CartonCard` already shows.

Tested against a stateful fake (`FakeShipmentRepository.packingFixture`,
mutated by `packCartonItem`/`removeCartonItem`/`setCartonLabel` the way the
real RPCs would — a shallow "return show(id) unchanged" fake, the convention
the old carton CRUD used, cannot exercise additive semantics at all): packing
a parcel shows it with its lot and updates the line's progress; a second
parcel's dialog prefills from what the *whole shipment* still needs, not this
box; removing a parcel restores both the carton and the line; a fully packed
line shows done with no add button; renaming changes the label without
touching a recorded lot (the exact failure mode 0079 exists to prevent); and
a closed carton's add/remove controls are disabled, not hidden.

### Recall traceability, reachable (0075)

The last RPC from Phase C with no client anywhere: `shipment_parcels` — "which
lots and serials went to this customer, and when," the read a recall starts
from. 0075 built it the same day it built the movements it reads, but nothing
called it until now.

New `ShipmentParcel` domain type, one repository method
(`ShipmentRepository.parcels`), one provider (`shipmentParcelsProvider`), and
a new screen (`ShipmentParcelsScreen`) reached from a history icon on
`ShipmentDetailScreen`'s app bar — available on any shipment, not gated on
its status, since the honest answer for one that has not shipped yet is an
explained empty state rather than a hidden button.

**The response shape needed care.** `shipment_parcels` `returns jsonb`, not
`setof jsonb` — but the jsonb *value* is itself a `jsonb_agg()` array, so
PostgREST's body is that array directly, not a single-row wrapper around it.
The unwrap-if-wrapped pattern every other jsonb-returning RPC in this client
uses (`data is List && data.isNotEmpty ? data.first : data`) would have taken
`data.first` here — the *first parcel*, silently dropping the rest, or
crashing outright once cast back to a list. `lot_provenance` (0067) already
solved this exact shape on the receiving side; `parcels()` reuses its
disambiguation rather than repeating the mistake it exists to avoid:
`data.length == 1 && data.first is List` is the only case that means "wrapped,"
everything else is the array as it stands. A dedicated repository test pins
down a bare-array response specifically, not just the shape every other RPC
test in this codebase happens to use.

Each row renders with its signed quantity (`stock_ops_ui.signed`, the same
helper picking's variance display uses), lot code and expiry, serial number,
and bin — and a SHIP_CANCEL row is shown as it happened, tagged and in red,
rather than filtered out, because a reversal is part of the recall answer,
not noise the read should hide.

### A stale comment, found while closing out this phase

Checking every RPC 0073–0079 built against what the client actually calls
(the same completeness pass this "recall traceability" slice came out of)
turned up one more: the printed carton label template (`LabelTemplates.carton`)
has carried a `ロット {{lot}}` row since before this phase, but
`cartonLabelValues()` fed it a hardcoded `null` with a comment claiming lot
tracking was not modelled yet. It is now — `CartonItem.lotCode`, wired by the
carton-packing rewrite above. `cartonLabelValues()` now shows the lot when
every parcel in the box agrees on one (the same single-vs-ambiguous rule
`product_name`/`jan` already use for a mixed box), and drops the row —
`LabelTemplate.render()` already does this for any row whose variables all
resolve empty — when a box holds two lots of the same JAN rather than naming
only the first and mislabelling the rest. Two new tests in
`shipment_print_test.dart` pin both cases down directly.

### 0080 — the last one: a setting with no way to read what it currently is

Cross-checking every RPC 0073–0079 built against what the client calls (the
same pass that found 0079's and the label's gaps) turned up the last one:
`set_picking_rule` (0074, §16) has never had any client anywhere — not the
read side either. `list_products`, the one read the product screens use,
never learned to return `picking_rule`, so a settings form could not have
shown the current value even if it called the setter blindly.

0080 adds `'picking_rule', p.picking_rule` to `list_products`'s existing
`jsonb_build_object` — one field, no grant or policy change, so it touches
none of `verify_security.sql`'s ten checks (confirmed: 18/18 after applying
it live). Same shape as 0079: a migration written to unblock the client
slice it was found while building, not a separate ask.

`Product` gained `pickingRule` (defaulting to `'FEFO'`, same as the column
and `picking_rule_for`'s own fallback), and `ProductRepository.setPickingRule`
sets the product's own default — `p_warehouse_id` is always null from this
call, leaving a per-warehouse override for later, the same gap
`putawayRule`'s per-warehouse-only setting doesn't have to solve on day one
either. `ProductFormSheet` gained a `pickingRuleLabel`'d dropdown
(FIFO/FEFO/LIFO/MANUAL) next to tracking mode, saved through its own call
only when it actually changed — the same "identity is a second decision"
shape 0057's SKU/tracking-mode split already established, not a fourth
special case invented for this field.

Tested at both layers: `product_repository_test.dart` asserts `list()` reads
`picking_rule` (and still defaults a payload that predates it to `'FEFO'`),
and `set_picking_rule`'s call shape (`p_warehouse_id` null, no boolean
response assumed — the RPC returns jsonb); `product_form_sheet_test.dart`
asserts the rule is saved through its own RPC only when changed, mirroring
the existing identity tests exactly.

With this, every RPC Phase C (0073–0080) built is reachable from the UI.

### 0081 — the same gap, one phase earlier: QC requirement

Asked to keep going after 0080, the obvious next target was the sibling gap
already named while closing out Phase C: `set_inspection_requirement` (0068,
§13, Phase B) has never had a client anywhere, on either side — not even a
read. `list_products` never returned `requires_inspection`, so a settings
screen could not have shown the current value even if it called the setter
blindly, the identical shape 0080 found for the picking rule.

**This is narrower than it sounds.** §13's actual safety property — goods that
need inspecting arrive `QC_PENDING`, and `project_stock_movement` refuses an
outbound draw against anything but available stock — was never the gap.
`receiving_status_for` and `resolve_barcode` already read `requires_inspection`
live during receiving, and that path works correctly with zero client changes
here. The gap is purely administrative: nobody using the app could turn the
flag on or off for a product, because there was never a way to see or set it
outside raw SQL. Wiring it does not touch the gate; it makes the gate
configurable.

0081 repeats 0080's shape exactly: one field added to `list_products`'s
existing `jsonb_build_object`, no grant or policy change (18/18 invariants
held after applying it live). `Product` gained `requiresInspection` (default
`false`, matching the column); `ProductRepository.setInspectionRequirement`
sets the product's own default, `p_warehouse_id` left null for the same
later-override reason `setPickingRule` leaves it. `ProductFormSheet` gained a
`SwitchListTile` (the same widget `add_warehouse_screen.dart` already uses for
its own boolean settings) right below the picking-rule dropdown, saved
through its own call only when changed — a fourth "this is its own decision"
split, not a special case invented for this field.

Tested the same way as 0080: `product_repository_test.dart` asserts `list()`
reads `requires_inspection` (and still defaults an older payload to `false`)
and `set_inspection_requirement`'s call shape; `product_form_sheet_test.dart`
asserts the flag is saved through its own RPC only when toggled.

### Serial status: closing a gap a design comment had actually assumed shut

No migration this time — `product_serials` already returned everything
needed, and `set_serial_status` already existed and worked. The gap was
purely on the client, and it was explicit: `_SerialsCard`'s own comment read
*"Also read-only: a serial is recorded when a unit is received, and its
status changes when the unit ships."* That is true for IN_STOCK ↔ SHIPPED,
which the normal receiving/shipping flow does drive on its own. It is not
true for RETURNED, SCRAPPED or HOLD — `set_serial_status` accepts all five
states, and nothing in the ordinary flow ever produces those three. A
damaged unit, a customer return, or a unit pulled for a hold had no path to
being recorded, because the screen that lists serials was built assuming
that path would never be needed.

Each serial row gained an edit icon opening `_SerialStatusDialog` (status
dropdown + optional note), calling the now-added
`ProductRepository.setSerialStatus`. The dialog is its own `StatefulWidget`
owning its controller — the same shape `_RenameDialog` (shipment) already
uses, and for the same reason: a bare `TextEditingController` disposed by the
caller right after `showDialog` returns can still be referenced by the pop
transition. The stale comment is rewritten to say what is actually true now.

Tested against the fake repository (`serialsByProduct`, mutated by
`setSerialStatus` the same way the shipment/carton fakes mutate their own
state — a shallow fake cannot show the list reflecting the change):
changing a serial to HOLD goes through its own RPC and the pill on screen
updates to match; a permission-denied change shows the friendly message
(§34) and leaves the on-screen status untouched.

### Removing a pack size — the other half of `_UnitsCard`

Same pass, same shape, no migration: `_UnitsCard` could add a pack size
(`set_product_uom`, via `_UomSheet`) and correct its factor, but never remove
one — `remove_product_uom` (0059) had no caller anywhere. A pack size added
by mistake, or one a product no longer ships in, had no way back out except
raw SQL.

Adds `ProductRepository.removeUom` and a delete icon on each non-base unit
row (the base unit itself never gets one — removing it is a different,
already-separate decision `set_product_base_uom` exists for, not something
this button should also try to do), with the same confirm-then-call shape
`_BarcodesCard`'s own barcode removal already uses. The server's own refusals
carry the reason (a barcode still naming the unit, or the base unit itself)
straight through to the confirmation's failure path.

Tested against the fake repository: removing a pack size asks first and
posts the product/unit pair, and a refused removal shows the reason rather
than swallowing it — plus a repository-level test pinning down the RPC call
shape itself.

### Bin stock overview — the last unreachable RPC from this pass

`bin_stock_overview` (0016) has existed since Phase A: given a warehouse, it
returns every bin that uses the location tree and what is actually sitting in
each one, product by product. Nothing in the client ever called it. The
location tree screen's own `on_hand` figure is a per-location rollup — useful
for "how much is under this rack in total," useless for the question a picker
or a counter actually asks standing in front of a shelf: "what, specifically,
is in this bin."

`returns jsonb` here, and the value is itself a `jsonb_agg()` array — the same
response shape as `shipment_parcels` and `lot_provenance`, so PostgREST hands
back the bare array directly rather than a single-row wrapper around it. Built
`BinStock`/`BinStockLine` as the domain pair, a `LocationRepository.binStockOverview`
method reusing the file's existing `_rows()` disambiguation (already correct
for this shape, so no repeat of the bug `shipment_parcels` had), a
`binStockOverviewProvider` family keyed by warehouse id, and a new
`BinStockOverviewScreen` reachable from an app-bar icon on the location tree
screen. A bin with nothing in it is tagged "空" rather than shown a "0" that
would read as a real, counted zero.

No migration: the RPC and its grants were already correct, this is purely a
client gap. Tested with a repository test pinning down the bare-array
response shape, and three widget tests: a bin's lines and total render (and
the total is the sum across lines, not just the first one), an empty bin
shows the empty tag instead of a count, and a warehouse with no bins at all
shows the screen's own empty state.

### Stock reconciliation — the invariant, made checkable from the app

`stock_reconciliation` (0061) is the safety property the migration's own
comment describes: `stock_levels.on_hand`, the running total every stock
movement keeps in step, has to agree with what `stock_units` actually sums to
for the same product and warehouse. The RPC that checks it has existed since
Phase A. Nothing in the client ever called it, so the only way to see whether
the invariant was holding was a raw SQL query against the live database —
exactly the kind of check this whole pass exists to make routine instead.

Built as a sibling to the other inventory-control reads (`expiring_lots`,
`list_reservations`, `over_allocated_stock`, `replenishment_suggestions`):
a `StockDiscrepancy` domain class, `InventoryRepository.stockReconciliation`
on the same repository those already live on, a `stockReconciliationProvider`
scoped to the active warehouse, and a `StockReconciliationScreen` on the home
menu's management group, beside Reservations. Each row is one of the RPC's
own two reasons — `unlinked jan_code` (a movement recorded against a barcode
that never resolved to a product) or `quantity drift` (the ledger and the
units disagree for a real product, which taps through to that product) —
with the ledger's figure, the units' figure and the signed gap between them.
Empty is the healthy state, shown as its own message rather than a bare list
with nothing in it, because an empty result here is the property holding, not
an absence of data to load.

No migration: the RPC and its grants were already correct, this is purely a
client gap. Tested with a repository test covering both reasons in one
response, and three widget tests: a drift shows its levels, units and signed
diff; an unlinked JAN shows its own reason and has nothing to tap into; and
no discrepancies shows the healthy empty state instead of an empty list.

### Raising an exception by hand — the write half of §71 that had no form

Going back through the audit's remaining candidates (the "static vocabulary"
RPCs set aside earlier as lower priority) turned up something bigger than a
vocabulary gap: `raise_exception` (0071) — "the operator saw something the
system did not catch", per its own repository doc comment — had a full
repository method (`ExceptionRepository.raise`) and had since 0071 shipped,
but no screen ever called it. The exception queue could show what the system
detected on its own (receiving mismatches, QC failures) and record a
decision, but a person who spotted something the system had no rule for —
water damage on a pallet, a label that does not match the carton — had no way
to report it at all. `cancel_exception`, the undo for a report raised in
error, was in the same state: implemented, tested at the repository level,
never reachable.

Both need `list_exception_types` (also flagged, also unreached) as their
vocabulary: the type a report is filed under is data (`exception_types`),
carrying its own name, category, severity and whether it needs a resolution
— not a set the client should guess and hard-code, for the same reason
`ScanContext` deliberately *is* a client-side enum right next to it (the
comment on that one says why: a screen names its own step, an operator never
picks it from a list). `list_attachment_targets` stays set aside: every
attachment upload already knows its own entity type from the screen it is
called on, the same shape that keeps `ScanContext` a constant, so there is no
form anywhere that would use it.

Adds `ExceptionType`, `ExceptionRepository.listTypes`, an
`exceptionTypesProvider`, and two pieces of UI on the exception queue: a
"raise an exception" FAB opening `RaiseExceptionSheet` (type dropdown sourced
live from the RPC, optional JAN code, optional quantity, a note), and a "取り
消す" action in each open exception's overflow menu opening
`_CancelExceptionDialog` (the same owns-its-own-controller shape
`_RenameDialog` established, so the dialog's pop transition never touches a
disposed controller) for `cancel_exception`'s reason.

No migration: every RPC and its grants were already correct; this closes the
gap between three already-built, already-tested repository methods and the
screen that was supposed to call them. Tested with a repository test for
`listTypes()`, and three new widget tests: raising sends the chosen type
(picked from the dropdown, not just the default), the optional fields and
the note; an empty type vocabulary shows its own message instead of a broken
dropdown; and cancelling asks first, then sends the id and the reason typed
in.

### Recording a parcel by hand after a receipt already closed

Continuing the audit past the last round's finds, most of the remaining
"no client caller" list turned out to be false positives worth naming rather
than acting on: `carton_detail` is already surfaced through
`shipment_packing`'s own `jsonb_agg` (the same "called from inside another
RPC's response" shape `putaway_suggestions` has); `carton_label` duplicates,
deliberately, what the label-printing code already computes from data the
shipment screen has already loaded — calling it would be a second network
round trip for a PDF that has to work offline at the point it prints;
`pick_candidates` is `pick_task_candidates`'s own internal building block;
`pick_list_detail` is edge-routed, same as `pick_list_index`.

`record_receipt_item` (0067) was not a false positive. Its own migration
comment says exactly what it is for: "an operator adding a parcel by hand
comes through `record_receipt_item`", as distinct from the parcels a
reconciliation submits in bulk through the edge function. The receipt detail
screen — read-only until now — is where that hand-add belongs: a parcel
found on the dock after the count was already turned in, or an item
mis-scanned and only noticed a day later once someone is looking at the
receipt.

Adds `DeliveryRepository.recordReceiptItem`, going straight to the guarded
RPC (`receiving.confirm`, checked in the database, not the edge function —
the same split the migration's own comment describes) rather than through
the edge function the bulk-reconcile path uses. The UI reuses `ParcelSheet`
outright — the same form the reconciliation screen already shows for a
parcel, sharing its `ReceivedParcel` result type — behind a new "＋" button
on each receipt line, so a warehouse's whole request boils down to filling
in the same six fields whether the parcel is going into an open
reconciliation or being added to one that already closed.

No migration needed. Tested with a repository test pinning the RPC call
shape, and two widget tests: adding a parcel sends the line id, the quantity
and the lot typed into the reused sheet; a refused add (permission denied)
shows the friendly §34 message rather than the raw RPC text.

### Marking a reservation fulfilled — the write half `release` had no sibling for

`fulfil_reservation` (0064) is the counterpart to `release_reservation`,
which the reservations screen already calls: one records that a promise was
dropped, the other that it was kept. No client called it.

**Correction (9/26).** This section first said that nothing, client or
server, ever marked a reservation fulfilled, so `fulfilled_quantity` sat at 0
for every reservation. That was wrong. `ship_plan` (0075, step 3) already
fulfils every reservation filed against the shipment it completes, inline and
from what the ledger says actually left, and `cancel_shipment` reverses it.
It does not call `fulfil_reservation` (see the 0075 section for why). What
was really left without a way to be marked kept were reservations that never
reach a shipment: manual ones, and sales-order ones still filed on the order.
The manual action below is for those, not a stand-in for shipping.

The action is "出荷済みにする" (mark as fulfilled), beside "解放", the same
posture `raise_exception`/`cancel_exception` took for their own gaps this
pass.

Adds `InventoryRepository.fulfilReservation`, and a `_FulfilDialog` (the
same owns-its-own-controller shape as `_RenameDialog`) prefilled with what
is still outstanding — "no quantity means all of it, the common case at
shipping time," per the RPC's own comment — with a quantity field for a
partial shipment. The action only appears while something is still owed;
once outstanding reaches zero there is nothing left to mark.

No migration needed. Tested with three repository tests (the id and
quantity reach the RPC, a null quantity is sent as null rather than
defaulted client-side, and a refused fulfil surfaces as a failure) and two
widget tests: fulfilling sends the prefilled outstanding quantity and the
button disappears once nothing is left owed; a refused fulfil shows the
reason rather than swallowing it.

### The registration worklist behind the product master

`unlinked_jan_codes` and `product_id_coverage` (both 0058) are the pair that
migration built to make its own gap visible: which JAN codes are in use
across the system — stock levels, receiving lines, shipments, pick tasks,
inspections, and more — that no product record accounts for, and how close
the whole switch from code to id is to complete. Both were reachable by
neither client nor server since the day they shipped; `unlinked_jan_codes`'
own comment calls it "the worklist for registering master data, and the
measure of how far the switch-over is from being safe" — a job description
nothing was doing. The fix on the other side, `link_products_by_jan`, is
correctly `service_role`-only and already wired to a trigger: registering a
product automatically links the history that was already using its code.
What was missing was only ever the visibility half — knowing which code to
register next.

Adds `UnlinkedJan`/`ProductIdCoverage`, `ProductRepository.unlinkedJanCodes`
and `.productIdCoverage`, and a new `UnlinkedJanScreen` on the home menu
beside Products: a coverage summary (a ready banner once every code links,
otherwise the linked/total count) over a worklist sorted worst first, each
row showing its best-guess name, its total row count, and which tables it
turned up in.

No migration needed. Tested with two repository tests (the worklist's
per-table breakdown, the coverage summary) and three widget tests: the
coverage line and each unlinked row render, a code with no recorded name
reads as "名称不明" rather than a blank, and nothing unlinked shows the
healthy empty state.

### 0082 — a reason code for stock the company used itself

Asked to make manual stock changes more flexible, then to confirm receiving
and shipping compute correctly however they are entered. The second half
turned out to be a verification, not a build: `record_receipt_item` and
`ship_plan` both post through the same single choke point,
`apply_stock_movement_detail`, whose insert into `stock_movements` fires the
`stock_movements_project_units` trigger (0061) that keeps `stock_units` in
step with `stock_levels.on_hand` — automatically, regardless of which RPC
triggered it or whether the entry was "manual" or automatic. RLS on both
tables has no INSERT/UPDATE policy for any client role, so this path is the
only way in; there is no side door for the two to drift apart on their own.
The one way they legitimately can (an unlinked JAN, `product_id` null) is
exactly what `unlinked_jan_codes` and `stock_reconciliation` — both wired to
screens this pass — already make visible. Confirmed against the live
database: `select count(*) from stock_units` and the reconciliation query
both came back clean.

The first half was a real gap: `adjust_stock`'s reason vocabulary
(`stock_adjustments_reason_check`, 0017) had DAMAGE, LOSS, FOUND,
CORRECTION, RETURN and OTHER, with nothing for stock the company consumed
itself — samples, in-house use, staff use. That always fell into OTHER with
the real reason buried in free text. Adds `'INTERNAL_USE'` to the check
constraint (migration 0082; the 10 security invariants still hold 10/10
after — a value addition to an existing constraint touches no grant, policy
or RLS surface) and `AdjustReason.internalUse` on the client, appearing in
the stock adjustment screen's reason chips and its history list for free,
since both already iterate the enum rather than a hard-coded set.

Tested with a widget test: choosing 社内消費 posts `INTERNAL_USE` with the
sign the quantity field's direction implies, the same shape every other
reason in that screen already has.

### 0083 — the inbound sibling of 0073: a purchase order becomes a delivery plan

Verifying the ledger's correctness (0082's own section) surfaced a second,
document-level question: does the *business* chain — order placed, goods
arrive, stock lands — hold together, not just the arithmetic? It does not,
one-sidedly. 0073 gave sales orders a real downstream link: approving one
reserves stock, and `create_shipment_from_sales_order` turns it into a
shipment. Purchase orders (0033) never got the matching wire — its own
header comment named the gap and left it undone ("pre-filling a delivery
plan from an approved PO... a natural follow-up, not required for this to
be useful on its own"). Approving or completing a PO never touched
`delivery_plans`, so receiving its goods meant re-typing the same lines into
a second, unrelated document by hand, with nothing on either side to say
they were the same delivery.

Migration 0083 adds `delivery_plans.purchase_order_id` (a unique index
enforces at most one plan per order — unconditional, since `delivery_plans`
has no cancelled state to exclude the way 0073's shipment index does) and
`create_delivery_plan_from_purchase_order`: copies an APPROVED order's lines
into a new plan, `purchase_order.manage`-gated and warehouse-scoped like its
sales-order counterpart. Deliberately narrower than 0073 in one respect: a
purchase order reserves nothing — there is no stock yet to set aside on the
way in, only stock still to arrive — so this only copies lines, no stock
moves and none should. `purchase_order_detail` gains a `delivery_plan_id`
field, the same shape `sales_order_detail` already has for `shipment_plan_id`.

Client: `PurchaseOrder.deliveryPlanId`/`hasDeliveryPlan`,
`PurchaseOrderRepository.createDeliveryPlan`, and on the detail screen — the
same "approving is bookkeeping, turning it into something the floor can act
on is a separate step" shape 0073's sales-order screen already uses — a
primary action that reads "入荷予定を作成" while APPROVED with no plan yet,
becomes "完了にする" once one exists, and an app-bar action to reopen the
plan (`ReconciliationScreen`) at any time after.

Verified live via an aborted-transaction round trip: create → submit →
approve → create the plan → read `purchase_order_detail` back as a separate
statement (the first attempt, reading it in the same statement as the
write, came back null — a snapshot artifact of mixing a `stable` read with
the preceding `volatile` writes in one query, not a bug in the RPC; splitting
into separate statements, as any two real HTTP requests naturally are,
confirmed the correct value) → the DRAFT-state refusal → the double-create
refusal (the unique index). The 10 security invariants held 10/10 both
before and after. Tested client-side with two repository tests and three
widget tests: creating a plan reports its line count, an order that already
has one offers to open it rather than create a second, and the state-machine
walk (draft → submit → approve → create delivery plan) drives the same
button through each step.

### 0084 — order-first: many sales orders, fewer purchase orders, one stock

The warehouse this is built for does not want to hold stock. It takes order
sheets from downstream first (one or many), then buys upstream to cover
them. A purchase does not always cover every order: the rest may come from
another source, so a pick can be smaller than the order. One purchase line is
often bought for several orders at once. Before 0084 the pieces 0064/0073/0083
built assumed the opposite (stock first, orders second), and it showed in
three places:

- `approve_sales_order` skipped any line it could not reserve **in full** and
  reported it once, in the approval response. After that the unmet demand
  existed nowhere, and in an order-first warehouse that is most lines.
- A purchase order had no link to the orders it was raised for, and a
  delivery plan had to be created from exactly one purchase order, once.
- `create_shipment_from_sales_order` copied the order's full quantity whatever
  had been promised, only one shipment per order was allowed, and a short
  ship left the unshipped part held against stock that was not there.

**The model.** Backorder is *derived, never stored*: ordered minus promised,
per sales-order line, so there is no second table to drift from the orders
themselves.

- `stock_reservations.sales_order_line_id`: a promise now knows which line it
  is for, structurally. It used to be only in the note. Backfilled from the
  note. The column survives the re-key from order to shipment.
- `sales_order_line_promised` / `_shipped`: what is promised (live promises,
  kept promises, and what lapsed or dropped ones actually delivered) and what
  has shipped.
- `purchase_order_line_demands`: which sales-order lines a purchase-order line
  was bought for, and how many of it. It exists for traceability only. Stock
  is never earmarked by which purchase it arrived on: when goods land they are
  free stock, pulled into whichever orders are waiting (oldest approval first
  unless an operator picks one). RLS is read-only. Every write goes through
  `create_purchase_order_from_demand`.
- `sales_order_line_on_order` (0085: only what has not been received yet) and
  `purchase_incoming` (open purchase orders minus what their delivery plans
  have received).

**Behaviour changes.**

- *Approval reserves what exists and leaves the rest as backorder.* Skipped
  entries now carry `reserved` and `backordered`, and the response adds
  `backordered_units`.
- *`fill_backorders(warehouse, product?, line?, quantity?)`* promises free
  stock to waiting lines, oldest approval first. It can be narrowed to one
  product, or to one line and a quantity so one customer is served first. It
  always files the promise on the order, never on a shipment already being
  worked: that shipment's lines were fixed at creation, and `ship_plan` would
  let the extra promise go.
- *`open_demand(warehouse)`* is the purchasing worklist. Per product it gives
  ordered, promised, shipped, backordered, available, incoming, can-fill-now
  and to-purchase (backordered − free − incoming), plus the preferred supplier
  and the waiting lines.
- *`create_purchase_order_from_demand`* wraps `create_purchase_order`, so the
  permission, scope and line checks are unchanged. Each line is linked either
  to explicit `demands`, or FIFO across the waiting lines. Since 0085 the FIFO
  skips lines that free stock will cover first and lines other open purchases
  already cover. Ordering less than the backorder is allowed and normal.
- *Split deliveries.* The one-plan-per-PO index is dropped.
  `create_delivery_plan_from_purchase_order` copies only what no plan for the
  order expects yet, and refuses once everything is planned. A supplier's own
  delivery note, imported rather than created from the order, is attached
  with `link_delivery_plan_to_purchase_order`. Whatever format the plan came
  in, its receipts then count against the order.
- *Shipping keeps what left and gives back what did not.*
  - The one-shipment-per-order index becomes one *open* (not shipped, not
    cancelled) shipment per order, so follow-up shipments work.
  - `create_shipment_from_sales_order` carries promised − shipped per line and
    refuses with "fill it from stock first" when nothing is promised.
  - `ship_plan` gains two steps. 3b shrinks a shipment's live promises to what
    actually left and releases the rest, so a short pick returns to backorder.
    3c records units shipped without a prior promise as kept promises on the
    order's lines, so "how much of this line shipped" has one answer.
  - `cancel_shipment` still reverses it: those promises become live again at
    what shipped.
  - `cancel_sales_order` releases every live promise linked by reference or
    line. `complete_sales_order` releases those still on the order (closing
    with backorder left, when the rest is supplied elsewhere).
- *Read side.*
  - `sales_order_detail` adds per-line product, promised, shipped,
    backordered, on-order and linked purchase orders, plus every shipment and
    the open one.
  - `purchase_order_detail` adds every delivery plan, and per line: planned,
    received, and the sales orders it was bought for.

**Client.**

- A new home entry, 受注残・発注, sits between the two order menus. It shows
  per-product demand with a summary row, "在庫から引当" (fill from stock) per
  product, per order line with a quantity, and for everything at once.
  Selecting products raises one purchase order for many sales orders: the
  preferred supplier is prefilled, and quantities start at 要発注 (to buy)
  and can be lowered.
- The sales-order detail shows ordered / reserved / shipped / backordered per
  line, with chips for the purchase orders covering it and a per-line fill
  action. Its primary action follows the work: open the shipment being
  worked, else create a shipment (or "残りを出荷", ship the rest), else fill
  from stock, else complete. Complete and fill stay reachable from a menu.
- The purchase-order detail lists its delivery plans and, per line, planned,
  received and outstanding, plus chips for the sales orders it was bought
  for. "残りの入荷予定を作成" (plan the rest) appears while anything is
  unplanned.
- Reconciliation gains "発注に紐付け" (link to purchase order) for an
  imported plan, or "発注を開く" (open purchase order) once linked.
- The reservations screen reaches the three 0064 RPCs no client called:
  - `allocate_stock`, pinning the unpinned part soonest-expiry-first, and
    reporting what could not be found;
  - `release_allocation`, per parcel;
  - `reserve_stock`, a manual promise by JAN.

**Verified live.**

- All 10 security invariants hold.
- An aborted-transaction round trip, starting from 3 in stock:
  1. Order A for 5 reserved 3 with 2 backordered. Order B for 7 reserved 0
     with 7 backordered. Demand showed 9 to buy.
  2. A purchase for 6 was linked A 2 and B 4, with incoming 6.
  3. Receiving 4 left incoming at 2. A second plan was refused while
     everything was planned.
  4. Filling gave A 2 and B 2.
  5. Shipments carried 5 and 2. A short pick of 4 left A with 1 backordered.
     A follow-up shipment for B was refused with nothing promised.
  6. The last 2 arrived. Filling A and a follow-up shipment carried exactly 1.
  7. The purchase-order detail showed received 6 against both orders.
- A second round trip (0085) confirmed that "on order" drops as goods arrive,
  and that a new purchase from demand skips the lines free stock covers.

**Known limit, unchanged.** The manual `record_receipt_item` does not bump
`delivery_plan_lines.received_quantity`. A parcel added by hand after a
receipt closed therefore still counts as incoming until the plan is
reconciled again.

### 0086 — a purchase keeps its word, and stock bought ahead of orders is a plan

0084 linked a purchase-order line to the sales-order lines it was bought for,
but only as a record. Once goods landed they were free stock like any other,
handed out oldest-approval-first. The user asked why: the link is a decision
("this purchase is for customer A"), and quantity bought beyond the orders is
often deliberate, bought ahead of orders that are expected.

**Arrived goods go to the orders their purchase was linked to.**

- `stock_reservations.purchase_order_line_id` records which purchase a
  promise came from.
- `allocate_purchase_line` reconciles one purchase-order line's links with
  what it has delivered. The links share the receipts in the order they were
  made. Each link is promised up to its share, limited by the order's
  backorder and free stock. A share that shrank (a receipt was cancelled)
  takes promises back.
- It is idempotent and runs:
  - at commit of any receipt change, through a *deferred* constraint trigger
    on `delivery_plan_lines.received_quantity`. It is deferred because
    `reconcile_delivery_plan` bumps the count before it posts the stock
    movement.
  - when a delivery plan is linked to the purchase order;
  - when the links are edited;
  - at the start of `approve_sales_order` and `fill_backorders`
    (`honor_purchase_earmarks`), so goods released from inspection later are
    not handed to someone else first.
- Quantity is kept, not parcels: stock is one pool per product whichever
  supplier sent it, so the shipment draws from the same shelf.

**見込み (bought ahead).**

- Whatever a purchase line's links do not add up to counts as incoming
  against any order, is shown as 見込み, and once landed is free stock. The
  next order approved takes it first, which is the point of buying ahead.
- `open_demand` now also lists products that only have purchases on their
  way. `incoming` sums every supplier. `incoming_unlinked` is the 見込み part,
  and `incoming_orders` breaks both down per purchase order and supplier.

**Links are edited by hand.**

- `purchase_line_demand_candidates(line)` lists the orders one purchase line
  could be for.
- `set_purchase_order_line_demands(line, demands)` replaces its links. They
  may add up to less than the line (the rest is 見込み) but never to more;
  confirmed with the user. Each link is capped at the order line's quantity.
- Promises from this purchase to an order that lost its link are given back,
  and the arrived goods are promised to the new links.
- `create_purchase_order_from_demand` takes explicit links (an empty list
  means all of it is bought ahead) and applies the same cap.

**Client.**

- 発注を作成 from 受注残・発注 opens a full page instead of a dialog. For
  each product:
  - one row per supplier; 仕入先を分ける (split to another supplier) adds
    another;
  - each row has a quantity and a quantity per waiting order, prefilled by
    the oldest-first split that the server would use; 古い順に自動で割り振り
    (split oldest first) re-runs it for that row's quantity without claiming
    orders another row already covers;
  - a live summary: 紐付け x ・見込み y (linked x, bought ahead y).
- Submitting makes one purchase order per supplier.
- The demand screen shows each product's incoming per purchase order and
  supplier, with 見込み.
- The purchase-order detail shows 受注に紐付け x ・見込み y per line (linked
  to orders x, bought ahead y), chips with what each order already got from
  the arrivals, and 紐付けを編集 (edit links), which opens the link editor.
- Sales-order lines show the supplier on each purchase chip.

**Verified live** (aborted transaction, receipts forced through with
`set constraints all immediate`):

1. Setup: S1 bought 4 linked to order A (5). S2 bought 6, 3 of them linked
   to order B (3). Demand showed incoming 10, of which 3 見込み: S1 4 / S2 6
   (3 見込み). To buy: 0.
2. S2's 6 landed first. B got its 3 and 3 stayed free. A got nothing,
   although it is the older order.
3. New order C (2) was approved and took 2 of the bought-ahead 3.
4. S1's 4 landed and all went to A.
5. Moving S2's link from B to A released B's 3 and gave A 1.
6. Cancelling S1's receipt took A's 4 back.
7. Linking 5 against a line of 4 was refused.
8. All 10 security invariants hold. The new helpers are service-role only.

### 0087 — warehouses in two countries, each supplier's name, one downstream slip

**Countries and cross-border transfers.**

- `warehouses.country_code` (default JP) and `receives_cross_border` (default
  off). They are set through `set_warehouse_role` (warehouse.manage and scope)
  and read by `warehouse_roles`, because the `warehouses` edge function
  whitelists the fields it writes.
- Transfers between two warehouses in the same country are unchanged
  (0019): TRANSFER_OUT when picking completes, TRANSFER_IN when receiving
  completes.
- A transfer across a border to a warehouse that has not opted in is an
  export. `complete_transfer_picking` debits the source as usual, then closes
  the transfer as the new status **EXPORTED**. Nothing is received or
  credited anywhere: once goods cross the border, this system no longer holds
  them, as the user asked. `start_transfer_receiving` already refuses
  anything that is not IN_TRANSIT.
- A foreign warehouse that turns `receives_cross_border` on receives
  cross-border transfers like any other transfer, holds the stock, and can
  ship to its own customers through the ordinary sales-order/shipment flow.
  This is the "later, a China warehouse serving individual customers" case,
  built as a switch.
- Shipping from the Japan warehouse straight to a customer in China needs
  nothing new: it is an ordinary shipment, and stock leaves as always.
- Transfer detail and index expose both countries, `cross_border` and
  `exports`, plus the destination's address and phone for the slip.

**Supplier names.**

- `supplier_product_names` holds one name and an optional code per supplier
  per product. A code is unique per supplier. Reads use RLS; writes go
  through `set_supplier_product_name` / `remove_supplier_product_name`
  (product.manage or purchase_order.manage).
- `list_products` search matches supplier names and codes, and each product
  row carries its `supplier_names`.
- On a supplier's delivery plan, a line whose JAN does not resolve is matched
  by that supplier's code, then by name. A BEFORE INSERT trigger is named to
  run before `fill_product_id`.
- The purchase-order detail shows the supplier's own name and code beside
  our product name.

**One downstream slip.** Audit result:

- Every shipment prints the same 送り状 layout (`ShipmentPrinter`), whether
  it came from a sales order, an import or manual entry.
- Two gaps:
  - transfers printed nothing;
  - item names were whatever each source document said, so the same product
    could print under different names depending on how the shipment was made.
- Now:
  - one `SlipDocument` model feeds one `slipHtml` layout; shipments and
    transfers (including exports, which print origin and 仕向国) both use it;
  - `shipment_lines` and `transfer_order_lines` take the product master's
    name through a trigger once the JAN resolves, with the original text
    kept in `source_product_name`, and existing rows were backfilled the same
    way;
  - supplier names are never printed downstream.

**Client.**

- Each warehouse card shows its country and a 国・役割 (country and role)
  dialog.
- Creating a transfer labels warehouses with their country and warns before
  a cross-border export.
- The transfer detail explains an export, confirms with an export-specific
  message, and prints the 送り状.
- Transfers have the 国外へ出庫済み (exported) status, and the list has an
  export badge.
- The product detail has a 仕入先ごとの呼び名 (supplier names) card; the
  product list shows supplier names.

**Verified live** (aborted transaction, with a temporary CN warehouse):

1. JP→CN with the switch off: status EXPORTED, JP stock 10→6, CN 0.
   Receiving was refused.
2. With the switch on: the transfer went IN_TRANSIT, was received, and CN
   held 3.
3. A supplier code and a supplier name each found the product in search.
4. A delivery line with no JAN and the supplier's code matched the product.
5. A shipment line printed the master name and kept the order's wording.
6. All 10 security invariants hold.

### 0088 — a virtual count for warehouses abroad

0087 made an export leave this system at the source. Real stock stays
honest, but "about how much is in the China warehouse now?" had no answer.
Only a few people know what that warehouse ships out.
`virtual_stock_entries` is a separate ledger. It is never available,
reserved, picked or shipped.

**Entry types.**

- `EXPORT_IN`: written by `complete_transfer_picking` when a transfer
  exports (`record_export_arrival`). There is one entry per transfer and
  product, dated in the destination's time zone.
- `COUNT`: "on this day there were N", typed in by hand.
- `ADJUST`: a known change (+/-), typed in by hand.

Typed-in entries go through `record_virtual_stock` (inventory.adjust and
scope). They can be deleted; arrivals cannot.

**How the figure is computed.**

- `virtual_balance(wh, product, day)` is the latest count on or before the
  day, plus every non-count entry after it. A back-dated count lands in the
  right place.
- Every date is the warehouse's own day (`warehouse_today`). The server clock
  is UTC, and a count typed in China at 01:00 must not be "in the future".

**Summaries.**

- `virtual_stock_summary(wh, from, to)` returns totals, one row per month and
  one row per product: opening, from Japan, typed-in changes, **count gap**,
  and closing. The count gap is closing minus everything recorded, mostly
  what left the warehouse unrecorded.
- `virtual_stock_history` lists one product's entries with the figure on
  each day.
- `virtual_stock_warehouses` lists the warehouses that qualify: abroad and
  not receiving cross-border stock, or already carrying entries.

**Client.** A 国外倉庫の仮想在庫 menu entry opens a screen with:

- a warehouse picker and a start/end month range (last three months by
  default);
- the range total, a month table and a per-product list with the last count;
- a history sheet per product (typed-in entries can be deleted);
- a dialog to enter an actual count or a known in/out change with a date.

The transfer export notice now says what was sent is added to the virtual
figure.

**Verified live** (aborted transaction, a temporary CN warehouse): exports
of 6 (dated last month) and 5 took Japan stock 20→9, real CN stock stayed 0.

| | From Japan | Count | Change | Count gap | Closing |
|---|---|---|---|---|---|
| August | 6 | | | 0 | 6 |
| September | 5 | 7 | −1 | −4 | 6 |

A count dated in the future was refused. The security invariants still hold.

### 0089 — dashboard: stock as a stacked bar, and the latest purchase orders

**Stock chart.** `dashboard_stock_chart(limit)` (inventory.view, warehouse
scope) returns the top products by stock with two breakdowns, so the client
switches between them without refetching:

- **By warehouse:** each real warehouse's on-hand, plus each warehouse
  abroad's virtual figure (0088) as its own series.
- **By state:**
  - free (clamped at 0, so an over-committed product shows as fully
    reserved);
  - reserved;
  - not usable (held or waiting for QC);
  - abroad (virtual).

**Recent purchase orders.** `dashboard_recent_purchase_orders(limit)`
(purchase_order.view, scope) lists the latest orders with:

- the destination warehouse and its country;
- the expected date;
- received / ordered units (`purchase_order_line_received`, 0086).

**Client (dashboard).** Two new sections under the overview, each shown only
to users with the permission:

- 商品在庫の内訳 (stock by product): a horizontal stacked bar drawn with
  `CustomPainter` (no chart dependency).
  - Colors come from the documented categorical palette in fixed slot order,
    by warehouse id, so a warehouse keeps its color. The palette was run
    through the validator for light and dark: all hard checks pass. The
    contrast warning in light mode is covered by a label at each bar tip and
    the table view.
  - Marks: 2px gaps between segments, bars 14px thick with a 4px rounded
    end only at the data end, hairline gridlines at 0 / half / max.
  - Virtual segments are hatched at 45°, so they read as virtual without
    relying on hue.
  - A legend, a tooltip per bar with every segment, a table view, and
    "top N of M products".
  - A 9th and later series fold into a neutral "Other".
- 直近の発注 (recent purchase orders): PO number, supplier, status,
  destination warehouse (country), due date, and an arrival meter (blue on a
  lighter blue track) with received / ordered. Each opens the purchase order;
  a link goes to the full list.

**Verified live** (aborted transaction):

- Product A: 30 on hand in JP, 12 reserved by an order, so free 18,
  reserved 12.
- Product B: 10 in JP plus a virtual count of 25 in a CN warehouse, total 35.
  By warehouse it read JP 10 and CN (virtual) 25.

### 0090 — stock is totalled within one country, never across a border

After 0087 put warehouses in more than one country, three reads still added
every warehouse together. The user asked that totals count within a country
but never across countries.

- **`warehouse_overview`:**
  - each warehouse carries its `country_code`;
  - `country_totals` has one total per country, home first (the home country
    is the default warehouse's, `home_country_code()`);
  - SKUs are counted distinct within a country;
  - the legacy `totals` is the home country's alone, so an older client never
    shows a cross-border sum either.
- **`dashboard_metrics`:** with no warehouse selected it covers the home
  country's warehouses only, and reports `country_code`. It was rewritten in
  place from the live definition, so every per-warehouse filter goes through
  one `wh_scope`.
- **`dashboard_stock_chart`:** gains `p_country_code` (default home) and
  charts one country at a time, returning the list of countries to choose
  from.
- **Client:**
  - one 合計（国）card per country on the warehouse overview;
  - 概要（国）(overview, country) on the dashboard;
  - country chips on the stock chart.

**Verified live** (aborted transaction): JP 30 and CN 7 gave country totals
30 and 7, the home-country total 30, dashboard metrics 30 for JP and 7 for
the CN warehouse, and the chart offered [JP, CN].

### 0091 — roles for the office departments; VPS deployment

The user runs the system department by department, each with its own role,
and hosts the web client on the company's own VPS (no Cloudflare, no Stripe).

- **Roles:** the 0012 roles cover the warehouse floor and the admins, but not
  the two office teams the order-first flow is built around. Two roles were
  added:
  - `purchasing` — suppliers and their product names, purchase orders
    (manage and approve), demand links; reads stock, receipts and sales
    orders. No stock changes.
  - `sales` — sales orders (manage and approve), backorder filling,
    customers; reads stock and purchase orders. No stock changes, no
    purchase orders.
  The existing self-approval rule on both order types still keeps one person
  from approving what they raised. Menus already gate on permissions, so no
  client change was needed.
- **Deployment (`deploy/`):**
  - Caddy in Docker Compose serves the Flutter web build over HTTPS, with
    Let's Encrypt certificates renewed automatically. Supabase stays the
    backend.
  - `build_web.sh` builds with `--no-web-resources-cdn`.
  - `mirror_fallback_fonts.sh` copies the engine's 725 fallback fonts from
    fonts.gstatic.com into `fonts/fallback/` and points
    `fontFallbackBaseUrl` there. Without it, Japanese and Chinese text
    renders as boxes wherever Google is unreachable, which includes China.
  - `publish_web.sh` rsyncs the build to the VPS.

**Verified:**
- the live role → permission rows (purchasing 12, sales 10);
- `caddy validate` on the Caddyfile;
- serving the build locally: `no-cache` on the entry files,
  `application/wasm`, gzip, and the SPA fallback;
- a headless Chromium with every non-local host blocked except Supabase,
  whose login screen rendered its Japanese text with no external fetch.

### 0092 — a hand-added parcel counts as received; QC release keeps the earmarks

- **`record_receipt_item`** (a parcel added by hand to an existing receipt):
  - It posted the stock but told nobody upstream. The receipt line's actual
    quantity, the delivery plan's `received_quantity` and the purchase
    order's received figure stayed put. The goods still showed as incoming,
    the 0086 earmark trigger never fired, and cancelling the receipt left
    the parcel on the shelf.
  - The public wrapper now does the bookkeeping `reconcile_delivery_plan`
    does for its own parcels: the receipt line (created for a JAN the
    receipt had none for), the plan line, plan and receipt status, and
    exception detection.
  - A cancelled receipt refuses parcels.
  - The impl is unchanged, because reconcile calls it and counts its own
    parcels.
- **`move_stock_status_impl`** (inspection completion and manual status
  moves both go through it) calls `honor_purchase_earmarks` for the product
  when stock moves from a non-available status to an available one.
  Released goods therefore go to the orders their purchase was linked to at
  once, not at the next approval.

**Verified live** (aborted transaction; SO for 5 linked to a PO for 5):
- a receipt of 0, then +3 by hand: PO received 3, promised 3, plan
  `partial`;
- +2 into QC_PENDING: received 5, promised still 3, plan `completed`;
- QC pass of 2: promised 5;
- cancelling the receipt: on hand 0, received 0, promised 0;
- a JAN with no receipt line got a `manual` line linked to its plan line;
- a cancelled receipt refused a parcel.

### Link editor — cutting a promise asks first

Moving a purchase link after arrival gives the old order's reserved goods to
the new links (0086, unchanged). The editor now shows 「保存すると、この注文に
引当済みの n 個が解除されます」 on each order that would lose reserved goods,
and asks 引当を解除しますか？ before saving, listing each order and count.
Saving without any such cut does not ask.

### 0093 — reports per country

`run_report` only ever lists rows, never sums them. Every warehouse-bound
source now:
- carries `country_code` (`source_country_code` /
  `destination_country_code` on transfers);
- takes a `country_code` filter (either end, for transfers).

The report builder shows a 国 picker once warehouses span two countries; it
narrows the warehouse list and is saved with the report.

**Verified live:** JP 10 plus CN 7 gave all 2, jp 1, CN 1; the CN filter
with a JP warehouse gave 0.

### 0094 — the stock chart names what it leaves out

Stock under a JAN with no product record is in no bar. The chart now returns
`unregistered {jan_count, units}` for the charted country. The dashboard
says 「商品マスタ未登録のJAN n 件（計 x 個）はグラフに含まれていません」 with
a 登録する button to 未登録JAN.

**Verified live:** 2 unregistered JANs of 4 + 2 gave `{jan_count: 2,
units: 6}`.

### 0095 — an inspection closes once and moves only its own goods

- `complete_inspection` locks the inspection row and refuses one that is no
  longer PENDING. Before this, a second close ran the stock moves again.
- `save_inspection_item` refuses changes to a closed inspection.
- Each item moves at most what its own receipt line put into QC_PENDING (that
  line's receipt items), so passing more than arrived cannot release another
  receipt's goods. The excess is reported as `not_in_qc_pending`.
- Client: both refusals are put into words (`errorInspectionCompleted`).

### 0096 — the QC gate covers a plain count; cancelling takes back exactly what came in

Found while verifying 0095. A plain count sends no parcels, and
`reconcile_delivery_plan` posted everything the parcels did not cover as OK
with its own movement. A product that requires inspection, received the
ordinary way, therefore skipped QC entirely.
- **Receiving:** the remainder now goes through `record_receipt_item_impl`,
  so it lands QC_PENDING whenever `receiving_status_for` says so.
- **Cancelling:** `cancel_reconciliation` reverses each receipt item with its
  own status, lot, serial and bin. Before, everything came out of OK, which
  sent OK negative and left the QC stock behind.
  - A receipt whose inspection is closed cannot be cancelled; correct the
    stock with an adjustment instead (`errorReceiptInspected`).
  - An open inspection is deleted with its receipt.

**Verified live** (aborted transaction; a QC-required product, two receipts
of 5 by plain count):
- the counts gave QC_PENDING 10 and available 0;
- inspection 1 passed 8: moved 5, not_in_qc_pending 3, QC left 5, available
  5;
- a second close was refused, and cancelling receipt 1 was refused;
- cancelling receipt 2 (inspection open) gave QC 0, on hand 5, and the
  inspection was gone.

Regression, a lot-tracked product that needs no QC: 6 received as 2 HOLD
(lot L1) plus 4 OK; available 4, PO received 6; the cancel took both parcels
back to 0.

### 0097 — goods that land in inspection open their own inspection

An inspection used to exist only once someone pressed 検品開始. QC_PENDING
goods sat unshippable with nothing in the inspection list. An AFTER INSERT
trigger on `receipt_items` now handles every path (reconcile, a parcel added
by hand):
- **No inspection yet:** a QC_PENDING parcel opens one (PENDING), with a line
  per receipt line that holds goods awaiting inspection. Lines received
  straight to OK are left out, so closing never waits on them.
- **Open inspection:** the parcel adds to its line, or adds a line. A line
  already judged returns to 未チェック.
- **Closed inspection:** refused. Its moves are done, so the goods would never
  be released. Receive them as a new receipt instead
  (`errorInspectionClosedReceiveNew`).

`record_receipt_item` now makes the receipt line before recording the
parcel, so the inspection line knows its receipt line (0095's cap depends on
it). 検品開始 is unchanged: it opens the same inspection, or covers every line
of a receipt with nothing in QC.

**Verified live:** a receipt of QC item 3 plus ordinary item 3 opened one
PENDING inspection with only the QC line (3). A late +2 gave that line 5,
back to PENDING. 検品開始 returned the same inspection. Closing released 5,
and a parcel after the close was refused.

### 0098 — held and failed stock can be dealt with

Nothing in the app could move HOLD, DAMAGED or QUARANTINE stock on, write it
off, or send it back. It sat in on-hand forever.
- **Movement types:** `SCRAP` and `RETURN_TO_SUPPLIER` are added. Neither is
  outbound (`is_outbound_movement`), so both may draw on held statuses.
- **`held_stock(warehouse, status?)`** lists every non-available status, or
  one of them. `qc_pending_stock` stays for older clients.
- **`dispose_held_stock(...)`:**
  - `release` moves goods to OK, and they are promised to linked orders
    (0092);
  - `hold`, `quarantine` and `damaged` move goods between statuses;
  - `scrap` and `return` take goods out parcel by parcel (FEFO) and require a
    reason;
  - status moves need inspection.confirm or inventory.adjust; scrap and
    return need inventory.adjust;
  - shippable stock is refused, as is more than the bucket holds.
- **Client:** the held-stock screen (now 出荷できない在庫) has status chips, a
  status pill and a 処理 sheet on every row except QC_PENDING, which says
  「検品で合否を決めます」. The ledger names SCRAP and RETURN_TO_SUPPLIER.

**Verified live** (10 DAMAGED): releasing 3 gave available 3; quarantining 2,
then scrapping 4 (水濡れ), gave on hand 6; returning the 2 quarantined gave
on hand 4, with ledger `ADJUST:10, SCRAP:-4, RETURN_TO_SUPPLIER:-2`. A scrap
without a reason, a scrap from OK, and a release beyond the bucket were all
refused.

### 0099 — bulk inspection: by arrival date, by purchase order, by product, and part at a time

The user wants most deliveries passed as good in one go: everything that
arrived on a date, or everything from one PO, while leaving a few lines open.
They also want one product passed in full, by scanning it or by hand.
- **Arrival date:** `delivery_reconciliations.arrived_on` (NOT NULL) defaults
  to `warehouse_today` through a trigger, with a backfill from `created_at`
  in the warehouse's time zone. `set_receipt_arrived_on` corrects it; a
  future date is refused. `receipt_detail` returns it.
- **Line-level settle:** new column `inspection_items.finalized_at`.
  - `finalize_inspection_item_impl` holds the per-line stock moves (with
    0095's cap) and locks the line.
  - `close_inspection_if_final_impl` closes an inspection once its last line
    is final.
  - `complete_inspection` settles only what is left.
  - `save_inspection_item` refuses a settled line.
- **Bulk pass:** `pass_inspection_items(ids[])` passes each line in full and
  settles it, and closes any inspection left with nothing open.
- **Open lines:** `open_inspection_lines(warehouse)` lists every open line
  with arrival date, receipt, supplier, PO and product.
- **Client:**
  - 一括検品 (menu, and ✓✓ on the inspection list): filter by date or PO, or
    by scanning a JAN (camera or wedge); everything shown starts selected,
    with per-line and per-delivery ticks; confirm, then pass.
  - Inspection detail: 全数良品 on each open line, a 確定済 lock, and a scan
    field whose JAN offers 全数良品 or 個別に記録.
  - Receipt detail: the arrival date with 入荷日を変更.

**Verified live** (X 4 + Y 3 on PO-1, X 5 on PO-2):
- a future arrival date was refused;
- 3 open lines across 2 dates and 2 POs;
- passing yesterday's X released 4 with the inspection still open, and
  editing X afterwards was refused;
- completing with Y failed 3 gave PARTIAL, with Y DAMAGED 3;
- passing PO-2 released 5 and closed that inspection PASS; open lines 0.

### 0100 — inspection is a count first; goods are good by default

The user's rule: inspection's main job is to confirm the goods and their
number match what arrived, and goods count as good unless someone says
otherwise.
- **Counted quantity:** new column `inspection_items.counted_quantity`.
  `record_inspection_count(item, qty, 'set'|'add')` sets it, or adds one
  piece per scan, and makes the line PASS with the counted goods passed.
  Recorded failures or holds are kept. `save_inspection_item` records its
  pass + fail total as the count and no longer overwrites the arrived
  quantity.
- **Settling checks the count:**
  - counted fewer than arrived: the remainder goes to HOLD and a
    `QC_COUNT_MISMATCH` exception is raised;
  - counted more: nothing extra is booked, and the same exception is
    raised.
  `complete_inspection` reports `count_short_held`.
- **Good by default:** 完了 no longer refuses unchecked lines. A line nobody
  judged passes in full, or at its count if it was counted. The client asks
  once first.
- **Wrong item:** `report_inspection_wrong_item(inspection, jan, qty)` raises
  `QC_WRONG_ITEM` (誤品) for a scanned product the delivery did not bring.
- **Client:** each line shows 数量一致 / 不足 n / 過剰 n / 未カウント with
  「検品数 x / 入荷 y」. A scan counts one piece, and 数量を入力 lets you type
  the count. An unknown JAN offers 誤品として記録. The header shows 数量一致
  m / n 行.
- **Found while testing:** the typed-count dialog's controller was disposed
  mid-close. It now lives in its own stateful dialog.

**Verified live** (A 5, B 5, C 2, all QC):
- scanning A 5 times matched;
- B counted 4 of 5;
- C was left untouched;
- one wrong item was reported.

Completing gave PASS, 11 released: A 5, B 4, C 2. B's uncounted 1 went to
HOLD, and the exceptions were `QC_WRONG_ITEM:2, QC_COUNT_MISMATCH:1`.

### 0101 — delivery note as the checklist; cartons ticked; counts carried over days

Goods usually arrive as cartons of hundreds. The user wants four things.
- **Scan mode:** per-piece scan counting can be switched on or off; it is
  off by default.
- **Delivery-note photo:** the supplier's note is read into the
  inspection's quantities.
- **Ticks:** a line is ticked when its goods and approximate quantity are
  right.
- **Carry-over:** a count left partway (four of six cartons) carries over to
  the next day.

Changes:
- **OCR (`ocr-delivery-note` v10):** also returns `product_code` (品番), and
  keeps lines without a JAN. The reconciliation parser still keeps JAN lines
  only.
- **Note on the inspection line:** new columns
  `inspection_items.note_quantity` and `note_product_name`.
  - `apply_delivery_note(inspection, lines)` matches each note line: by
    JAN, then by the supplier's code or name (`supplier_product_names`,
    via a new `normalize_product_text` that folds full-width letters and
    digits, and drops spaces and hyphens), then by product name.
  - A product listed twice on one photo is summed. A later photo replaces
    only the lines it names, so a second page does not erase the first.
  - Unmatched lines are returned.
- **`record_inspection_count` modes:** `check` (tick: count = the note's
  figure, or what arrived) and `clear` (untick, back to 未チェック) join
  `set` and `add` (one carton more, today or tomorrow).
- **Client:**
  - ⚙ menu 「スキャンで1個ずつ数える」, stored per device through
    `SecureKeyValueStore`. Off: a scan opens the line's quantity dialog.
  - 納品書を読み取る (camera, then OCR, then apply): lines show 納品書 n,
    and a sheet lists what matched nothing, each with 誤品として記録.
  - A per-line tick.
  - The count dialog adds by default once something is counted
    (これまで x / 入荷 y), or sets the total.
  - While open, a short count reads 残り n rather than 不足 n.
- **Found while testing:** the dialog's save captured the value from the
  last rebuild; it now reads the field at the tap.

**Verified live:**
- 4 note lines: 3 matched (by JAN, by supplier code `nb-a5` against
  `NB-A5`, and by name) and 1 unmatched;
- A 600 counted as +400, then +200 on day 2, came to 600;
- ticking B took the note's 300; unticking went back to PENDING;
- ticking C took the note's 90 against 100 received;
- completing released 990, with `count_short_held` 10 and C HOLD 10.

### 0102 — a dashboard per job, switched by tabs

Each department reads the dashboard for its own work. Any other view the
user may read is one tab away.

- **Views and defaults:**
  - admins and warehouse managers open on 概要;
  - purchasing opens on 発注;
  - sales opens on 受注;
  - inspector, receiving and putaway open on 検品.
  - A tab picked by hand is remembered on the device (`dashboard_view`).
  - A tab shows only when the user holds a permission its data needs:
    - 検品: `receiving.view`, `inspection.view` or `inspection.confirm`;
    - 発注: `inventory.view` or `purchase_order.view`;
    - 受注: `sales_order.view`.
- **検品 — what is coming in, and when** (`dashboard_inbound_schedule`):
  - 検品待ち: inspections, lines and units, linking to 検品一覧 and 一括検品;
  - open deliveries grouped as 予定日を過ぎたもの, 今日, 明日, by date,
    then 日付未定, each showing its first lines;
  - lists written by hand carry 手動;
  - approved orders with no delivery list (出荷表のない発注).
- **Inbound list by hand** (`create_manual_delivery_plan`):
  - For when the supplier sent no shipping list.
  - Enter the supplier, an optional expected date (future dates allowed),
    and lines by scanning or typing a JAN (a repeat scan adds one) with
    quantities.
  - Creates a plan numbered `MN-xxxxxx`, which the inspection then checks
    against.
- **発注 — stock as it stands** (`dashboard_stock_position`), per country:
  - each product shows 良品, 検品待ち, 保留, 引当 and 入荷予定, with the
    next expected date;
  - 不足 means backorders not covered by free stock plus incoming;
  - search by name or JAN; totals sit on top.
- **受注 — a year of orders** (`dashboard_sales_cycle`), for CN by default,
  JP or all:
  - units over the last 12 months against the same months a year before
    (前年比);
  - order count;
  - a monthly paired bar chart, this year against last;
  - the most ordered products;
  - これから発注が必要な商品, linking to 受注残・発注.
- **Customer country:**
  - `delivery_suppliers.country_code` (default JP), set in the partner form
    through `set_trading_partner_country`.
  - "Orders from China" means orders from customers whose country is CN.

**Verified live** (aborted transaction):
- a manual list MN-000048 was created; a line without a JAN was skipped;
- the schedule returned the plans, plus unplanned PO-000029 (5 days out,
  15 units);
- the stock position showed backordered 20, incoming 15, shortfall 5;
- the CN sales cycle totalled 50 against 10 the year before (months 30/0
  and 20/10), with 5 to purchase.

### 0103 — what the supplier wrote becomes what we call it

Suppliers write the same product in their own way. The JAN may have hyphens,
full-width digits or a case code (GTIN-14). The maker may be spelled
differently, the name abbreviated, and the supplier may use their own 品番
(some call it 項目名). Whatever arrives from a supplier is booked under our own
JAN, maker, name and 品番. What the supplier wrote is kept beside it, shown
faded, so the inspector can check the two.

- **Our identity:**
  - `products.maker` is new;
  - 品番 is `products.sku`, now labelled 品番（SKU） in the app.
- **Supplier mapping:** `supplier_product_names` also learns the supplier's JAN
  and maker (`supplier_jan_code`, `supplier_maker`).
- **Normalizing:**
  - `normalize_jan` keeps digits only, folds full width, gives UPC-A its
    leading 0, and turns a case code back into the JAN inside it;
  - `normalize_product_text` uses NFKC and drops spaces, middle dots, dashes
    and brackets.
- **Resolving** (`resolve_supplier_product`), in this order:
  1. the JAN or a registered barcode;
  2. the JAN, 品番 or name this supplier is known to use;
  3. our 品番, when only one product has it;
  4. our name (and maker), when only one product has it.
- **Receiving converts:**
  - the stock lands under our JAN;
  - the receipt line keeps what was scanned (`src_jan_code`, `converted_by`);
  - a scan finds its planned line even when the list wrote the JAN
    differently.
- **Inspection lines** keep the supplier's JAN, 品番, name and maker (`src_*`)
  and show ours.
- **Converting by hand** (`convert_inspection_item(item, product, remember)`):
  - for a line nothing matched, or one that matched the wrong product;
  - the stock waiting for inspection moves to our product (movement RELABEL);
  - with *remember*, the supplier's writing is saved so their next delivery
    converts by itself.
- **Nothing unconverted passes:**
  - finalize refuses the line;
  - bulk pass skips it and reports `unconverted`;
  - completing names how many lines are left.
  - Lines judged FAIL or HOLD are exempt.
- **Delivery note:** `apply_delivery_note` matches our JAN or the supplier's,
  their 品番 or ours, and their name or ours.
- **App changes:**
  - each line shows ours, with the supplier's writing faded beneath it;
  - 未変換 lines carry a 自社商品に変換 button (product search, with
    *remember* on by default);
  - a scan matches either JAN;
  - the product form gains メーカー;
  - the supplier-name dialog gains the supplier's JAN and maker.
- **Expiry:** out of scope, as asked. Serials are kept.

### 0104 — each warehouse says how supplier arrivals are inspected

`warehouses.inspection_mode` sets how goods from suppliers are inspected:

| Mode | Behaviour |
|---|---|
| `FULL` (default, and what every new warehouse gets) | Every arrival from a supplier waits for inspection. |
| `SAMPLE` | Arrivals wait, but each line is checked on a sample (`sample_percent` of the pieces, at least `sample_min`). Once the sample is done, the whole line is accepted as the delivery note, or else the receipt, says. |
| `NONE` | Receive only. For a warehouse whose inspection is done outside this system, for example by another company. Arrivals go straight to usable stock. |

- **Scope:** it applies to supplier receipts only. Transfers between warehouses
  are unaffected.
- **Exceptions:** a product can still be an exception in one warehouse
  (`warehouse_products.requires_inspection`). The product-wide flag no longer
  decides anything, and the product form now says the warehouse decides.
- **Inspection record:**
  - `inspections.method` and the day's sample rate are taken when the
    inspection opens;
  - each line gets a `sample_quantity`.
- **Counting the sample:** `record_inspection_count(…, 'sample')` adds sample
  pieces (a scan is one). When the sample is complete, the line is ticked.
- **Setting the mode:** `set_warehouse_inspection(warehouse, mode, percent,
  min)` (warehouse.manage). `warehouse_roles` returns the mode.
- **App changes:**
  - each warehouse card shows 検品方式 (全数検品 / 抜き取り n% / 検品不要),
    with a dialog to change it;
  - a sampling inspection shows its rate, and 抜き取り x/n on each line;
  - in a sampling inspection, a scan or 抜き取り +1 counts a sample piece.

**Verified live** (aborted transaction):
- A plan with three lines:
  - JAN `4999-0000-01038` converted by JAN;
  - an unknown JAN with the supplier 品番 `ｍｕｇｉ－１` converted by that
    supplier code to our 麦茶;
  - an unknown JAN with no mapping stayed unconverted and landed in QC.
- Completing was refused ("1 lines not converted").
- Converting moved 3 units into our product's QC stock (none left under the
  unregistered JAN). It learned the supplier's JAN `4988888888888`, 品番
  `X-9`, name and maker.
- Completing then released 18 units.
- The supplier's next delivery of that JAN converted by itself.
- `SAMPLE` 10%, min 2: 50 units gave a sample of 5; 3 sample pieces left the
  line pending, and 5 passed it with 50 counted.
- `NONE`: the receipt went straight to OK and no inspection opened.

### 0105 — each company's way of writing is a dialect with its own id

Most goods come through trading companies, and each writes the same product a
little differently. That writing is now a first-class thing the system learns.

- **Maker is required.** A `makers` master (with a folded `name_key`) backs
  `products.maker_id`, kept in step with `products.maker` by a trigger.
  `create_product` refuses a product without a maker ('maker is required'),
  and `set_product_identity` refuses clearing it. The app's product form asks
  for it on create and on edit.
- **Dialects.** `notation_dialects` holds one row per (company, field,
  folded value, maker scope). Fields are `jan`, `maker`, `name` and `code`
  (品番 / 項目). Each row shows as `D-000123`, keeps every raw spelling seen
  (`raw_values`), what it points to (a product, or a maker), whether it is
  confirmed, its source and how often it was seen.
- **Folding.** `normalize_product_text` (NFKC, lower case, katakana → hiragana,
  separators dropped, a dot kept only between digits) and `normalize_jan`
  (Excel `.0`, hyphens / dots / spaces / underscores, UPC-A → 13 digits,
  GTIN-14 → 13 with a recomputed check digit) are the same in SQL and in the
  edge functions.
- **Resolution** (`resolve_supplier_product`, `resolve_notation_lines`):
  1. our JAN or a registered barcode;
  2. a confirmed JAN dialect, the company's own first;
  3. a code dialect (scoped by maker), then our SKU when unique;
  4. a name dialect, then our name when unique.
  One company's dialect is never borrowed for another.
- **Learning.** `learn_notation_lines(partner, lines, source, confirmed)`
  records what a checked line showed. A value already confirmed for another
  product is reported as a conflict, never overwritten. The existing
  `supplier_product_names` feed the dictionary (backfilled as `legacy`).
- **Column headings.** `column_aliases` maps headings (漢字, カナ, English) to
  fields: jan / maker / product_name / product_code / name_code / quantity /
  case_quantity / cases / unit_price / amount / spec / tax_rate / order_date /
  ignore. They are seeded globally and learned per company.
- **Reading documents** (`import-plan`, `ocr-delivery-note`):
  - spreadsheets find the header row and map columns by alias, by part of a
    heading, by the values, and by AI, reporting conflicts;
  - PDFs and photos are read twice by the AI (extract, then an independent
    check) — disagreements become `ai_disagree:<field>` with both readings
    kept;
  - a combined 品名+品番 cell is split by rule and by AI and the two compared
    (`split_disagree` / `split_single` / `split_failed`);
  - checks flag `jan_check`, `no_jan`, `no_quantity`, `no_maker`,
    `amount_mismatch`.
- **Plan lines** keep the company's writing (`raw_jan_code`, `raw_name_code`,
  `review_flags`) and are booked under our JAN when they resolve. The import
  review shows our product with the company's writing faded under it; an
  unmatched line can be tied to our product there, and the columns go back
  with the commit so the headings are learned too.
- **Outbound is always ours.** `shipment_lines_a_canonical` rewrites every
  shipment line to our JAN, maker, name and SKU, keeping the source values in
  `source_jan_code` / `source_product_code` / `source_maker`. Every slip
  (送り状, 出庫リスト, 段ボール別) prints the same columns in the same order:
  JANコード / メーカー / 品名 / 品番 / 規格 / 数量 (+ 単価 / 金額).

**Verified live** (aborted transaction): JAN spellings with hyphens, dots,
spaces and underscores folded to one; kana variants matched; a company's code
plus its English maker resolved through a dialect; another company could not
use it; a conflicting value was reported, not overwritten; an outbound line
was rewritten to our notation with the source kept.

### 0106 — training on sample documents before the goods arrive

`notation_trainings` records each practice read: company, file, source
(xlsx / csv / gemini), whether the AI's check ran, line and resolved counts,
counts per flag, the columns and the lines, and its status (read / learned /
discarded).

- `import-plan` with `mode=training` reads a sample exactly like a real
  import but books nothing. JSON `mode: 'learn'` teaches what the checked
  read showed and closes the run (`finish_notation_training`).
- `record_notation_training`, `discard_notation_training`,
  `list_notation_trainings`, `notation_training(id)` and
  `notation_training_stats()` (per company: runs, lines, conversion rate,
  dialects, headings, and which problems its documents have). All need
  product.manage or receiving.confirm (`notation_training_allowed`).
- The app's **管理 → 表記の事前学習** has four tabs:
  - 事前学習: pick a company and a sample Excel / CSV / PDF / photo, see how
    each column and line was understood and what went wrong, correct columns
    and tie lines to our products, then learn or discard;
  - 方言辞書: every learned writing with its id, filterable by company and
    field, to confirm, re-point or delete;
  - 列見出し: headings, shared and per company, with manual additions;
  - 履歴・傾向: past runs and each company's error profile.

**Verified live:** training runs recorded their flag counts, and the stats
summed them per company.

### 0107 — supply chain profit & risk (WMS_SupplyChain_Profit_Risk_統合仕様書)

An analysis layer over the operations, never a replacement for them: nothing
here changes stock or orders (spec rule 3), and every run is kept (rule 4).

- **Masters:** `supply_chain_nodes` (supplier, port, airport, customs,
  warehouse, hub; capacity, dwell days, handling, risk level), `routes` and
  `route_edges` (mode, lead time, base / per-kg / per-unit cost, fuel
  surcharge, insurance, capacity, customs clearance and fee, risk),
  `supplier_products` (our product from a supplier: list price, 掛率, unit
  price, currency, MOQ, lot, lead time, default route, primary),
  `product_profiles` (sales price, annual volume, weight, carton, storage
  days, HS code, origin).
- **Rules, never code (rule 7):** `cost_rules` (storage, receiving,
  inspection, packing, picking, shipping, labour, overhead, domestic freight,
  sales-related; per unit, per unit-month, per carton/line/order/hour, % of
  revenue or purchase, fixed monthly spread over volume; expensed or
  recoverable), `tariff_rules` (HS prefix × origin × destination: duty,
  import tax and whether it is recoverable, CIF/FOB), `fx_rates`,
  `settings` (margin warnings, load thresholds, lot months).
- **Risk and runs:** `risk_events`, `scenarios`, `scenario_results`.
- **Access:** `supply_chain.view` (admins, warehouse manager, purchasing,
  sales) and `supply_chain.manage` (admins, purchasing). Inspectors and floor
  roles do not see the menu (spec §56).
- **Existing data:** `sc_seed_from_history` takes supply terms from purchase
  order lines and from delivery notes read by the document reader (§62);
  nodes are created for every warehouse and supplier in use.
- **Engine** (`supply-chain` edge function, `_shared/supply_chain_engine.ts`,
  Deno-tested): landed cost = purchase + FX + international freight +
  insurance + duty + import tax + customs + port + domestic freight +
  warehouse + receiving + inspection + packing + labour + overhead; profit =
  price − landed − sales-related. Supplier and route choice, scenarios
  (price, 掛率, freight by mode, duty, customs, warehouse, labour, overhead,
  FX, sales price, volume, suppliers on/off or added, splits), up to five
  compared, bottlenecks against capacity, disruption impact (rerouted cost
  and sales lost before stock or the alternative arrives), rule-based risk
  with reasons, and the pre-order check (§30).
- **App:** a サプライチェーン group — 収益ダッシュボード, 仕入先比較 (with the
  supplier record), 原価構造, 物流ルート, 利益シミュレーション, リスク分析,
  ボトルネック, シナリオ履歴 — a 原価・利益 card on the product detail, and a
  profit warning before a purchase order is placed.

**Verified:** the engine's tests reproduce the spec's examples (Osaka port at
125% load, a 14-day closure rerouted by air, 掛率 65/70/75%, sea vs air, FX
as its own line); the RPCs were exercised live in a rolled-back transaction
(legs must join up, terms, FX, tariff and cost rules load into `sc_model`).

### 0108 — invoices matched against the order; AI confidence; library versions

- **Four-way match (spec §51, §53, §55):** `supplier_invoices` and
  `supplier_invoice_lines` hold the supplier's invoice, typed or read by the
  document reader (with each line's confidence and flags). `document_match`
  lays one purchase order against its invoices, delivery notes, receipts and
  inspection, product by product, and flags `not_ordered`, `not_invoiced`,
  `invoice_qty`, `invoice_price`, `short_delivery`, `inspect_short` and
  `defective`. `supplier_match_rules` holds each supplier's quantity and
  price tolerance (%). `document_exceptions` is the queue of every
  difference on recent orders. An invoice is approved or voided by a person
  (`set_supplier_invoice_status`), never automatically. Approving one
  updates the supply terms' prices (`supply_chain_supplier_products`, source
  `document`), except those that were set by hand.
- **AI thresholds (§50):** `ai_settings` holds the auto-candidate threshold
  (0.95) and the check-recommended threshold (0.80). They are read with
  `get_ai_settings` and set with `set_ai_settings`, which needs `ai.review`
  or `user.manage` and refuses a check-recommended threshold above the
  auto-candidate one. Confidence per field is derived in the client from the
  reading's own flags (two independent reads agreeing, JAN check digit,
  name/品番 split, quantity × price = amount, resolved or not), so the same
  reading always scores the same.
- **Library versions:** `notation_library_versions` keeps a snapshot of a
  company's dialects and column headings. A snapshot is taken by hand, and
  automatically every time a sample is learned. `restore_notation_library_version`
  adds back what is missing, never overwrites, reports conflicts, and
  records the restore as a new version. 0108b adds `restore` to the allowed
  sources of dialects and aliases.
- **Offline inspection (§58, client only):** reads are kept on the device;
  counts, ticks and line findings made offline are queued, shown at once, and
  sent in order when the network is back. What the server refuses is set
  aside for a person. Completing an inspection, bulk passing and disposing
  held goods still need a connection.

**Verified live (rolled back):** a hyphenated JAN on the invoice resolved to
the product. The price, short delivery and defect differences and an
unordered line were flagged. A 3% quantity / 5% price tolerance cleared all
but the defect. Approval updated 3 supply terms. A snapshot, delete and
restore brought the dialect back as v2. The thresholds' order is enforced.

### 0109 — the product library: pictures in front of every product name

- **Pictures:** `product_images` records each product's pictures, whose
  files live in the private `product-images` bucket under
  `<product id>/…`. The pictures are kept in the company's order, and the
  first one is the product's face. `add_product_image` can put a new picture
  first. `reorder_product_images` sets the order, and
  `withdraw_product_image` takes a picture down without deleting it. All
  three need `product.manage` and are audited.
- **Faces everywhere:** `product_thumbnails` returns faces by product id,
  or by JAN (normalised, so a hyphenated JAN still matches) for lines not
  yet linked to a product. The app batches these lookups: every row on a
  screen asks for its face, and one call answers all of them. The face is
  shown in front of the name on:
  - receiving (the reconciliation and receipt lines) and the import review;
  - inspection (the lines and the finding sheet) and bulk inspection;
  - held stock, putaway and the stock list;
  - picking (with a large picture in the confirm dialog) and the pick-wave
    sheet;
  - shipping (the lines, cartons and parcels);
  - purchase and sales order lines, transfers and counts;
  - the product list and product detail.
- **Library:** `product_library` lists every product with its face and how
  many pictures it has, and can show only those still without a picture.
  The 商品ライブラリー menu shows this list, and each product opens a
  gallery where pictures are added (camera or file), dragged into order,
  made the face or taken down.
- **Access:** anyone who handles goods can see the pictures, including
  packers and shippers, who hold no product permission
  (`can_view_product_images`).

**Verified live (rolled back):** a picture added "first" became the face,
reordering and withdrawing renumbered the rest, a file outside the
product's folder was refused, a hyphenated JAN found its face, and the
library's "no pictures" filter left only the product without one.

### 0110 — the product library as the hub: each supplier's names and attributes

- **One place per product.** What a supplier calls our product used to be
  split in two:
  - `supplier_product_names` (0087/0103): a name, 品番, JAN and maker per
    supplier;
  - `notation_dialects` (0105): every spelling seen.

  Pre-training filled only the second. Now every confirmed learning — an
  import, pre-training, the product page — writes both, and
  `product_supplier_profile(product)` returns them together with the
  product. A session flag keeps the profile trigger from counting the same
  learning twice.
- **Attributes.**
  - `product_attributes` is our attribute master, seeded with 色, サイズ,
    容量, 規格, 材質, 重量 and 入数; more can be added.
  - `product_attribute_values` holds our value of each attribute for each
    product.
  - `supplier_product_attributes` holds how a supplier heads an attribute
    and what it writes for it (e.g. "カラー: BK").
  - `attribute_value_aliases` records a supplier's word for one of our
    values ("BK" → "黒"). It is learned whenever the supplier's value sits
    beside ours. A word that already means another value is left alone.
- **Reading.**
  - `column_aliases` accepts `field = 'attr'` together with the attribute.
    The global 色 / カラー / サイズ / 容量 headings, which used to be read as
    規格, now go to their own attributes. Headings for 材質, 重量, 寸法 and
    内容量 were added.
  - The reader (`import-plan`, deployed) puts every attribute column of a
    sheet into `line.attributes`. A PDF or photo line's attributes are
    matched to ours through the known headings; any the reader cannot match
    stay in 規格.
  - When there is no 規格 column, 規格 is built from the attributes, so
    slips still print it.
  - A column can be overridden to `attr:<key>`.
  - Learning also takes 入数, and 規格 where the file had a 規格 column.
- **Library versions** (0108) now carry the attribute headings and the
  value words.
- **App.** The product page has three tabs:
  - 写真;
  - 属性 — our values, editable, and new attributes can be added;
  - 仕入先の呼び名 — per supplier: name, 品番, JAN, maker, every spelling
    seen, and each attribute with what it means in ours. Managers can add,
    correct or remove a supplier's entry and adopt a supplier's value as
    ours.

  Pre-training shows each line's attributes and lets a column be pointed at
  an attribute.

**Verified live (rolled back):** learning one line from supplier Z, with
our 色 = 黒, did the following:
- stored the supplier's name "BALL PEN BK", 品番 "BP01" and maker as its
  profile of the product;
- did not store the supplier's hyphenated JAN, which normalises to ours;
- recorded 4 spellings, and "カラー: BK" plus "入数: 10" as attributes;
- resolved "bk" to 黒 through the learned value word;
- learned an attribute column heading.

### 0111 — our own product format, and registering products from documents

Two real samples showed what suppliers send:
- a PDF invoice with only メーカー, 項目 (the 品番), JAN, 数量, 定価, 単価 and
  金額 — no product name;
- an Excel quote with its own 商品コード beside the maker's 品番, 定価 beside
  見積単価, 単位 (ｻﾂ, P, ﾎﾝ) and 掛率, and names in 半角カナ with the size
  and colour inside ("ﾕﾆﾎﾞｰﾙ ｴｱ 0.5MM ｱｶ", "…A4ﾗｲﾄﾌﾞﾙ").

The reader read three of these wrong: the supplier's 商品コード as the 品番,
定価 as the price paid, and 単位 and 掛率 not at all.

- **Reading** (`document_reader`, `import-plan` deployed):
  - new fields `list_price` (定価, 上代, 希望小売価格), `discount_rate`
    (掛率; 52 or "52%" is 0.52), `unit` and `supplier_code`
    (社内コード);
  - when two columns both look like the 品番, the one headed 品番 / 品番 /
    項目 stays the 品番 and the other becomes `supplier_code`;
  - when two columns both look like the price, the one headed 定価 / 上代
    becomes `list_price`;
  - a price missing but 定価 and 掛率 present is 定価 × 掛率;
  - plan and shipment line prices keep their decimals (¥41.6).
- **Our format.**
  - A product keeps its parts: `base_name` (the name without size or
    colour), maker, 品番 (`sku`), JAN, `unit`, `list_price` and its
    attributes (0110).
  - `product_name_formats` holds templates such as
    `{base} {attr:size} {attr:color}`. Seeded: 標準 (the default),
    メーカー名つき and 品番つき. A placeholder with nothing to fill it
    disappears, and so does an empty bracket.
  - A trigger builds the name whenever a part changes. Products from before
    0111 have no `base_name` and keep their names. A name typed by hand
    sets `name_manual`, and the format leaves it alone.
  - Changing it later, in one place:
    - `save_name_format` rebuilds every product using the format and says
      how many;
    - `rename_maker` renames a maker and all its products, and the old name
      still reads as that maker;
    - `rename_attribute_value` (赤 → レッド) changes every product with the
      value and every supplier word for it, and the old word still reads as
      the new one.
  - Text is tidied the same way everywhere: `tidy_text` is NFKC plus single
    spaces, so 半角カナ becomes 全角 and 全角英数 becomes 半角.
  - Seeded words: `unit_aliases` (ﾎﾝ → 本, ｻﾂ → 冊, P → パック, …) and
    colour words (ｱｶ → 赤, BK → 黒, ﾗｲﾄﾌﾞﾙ → 水色, …).
- **Registering from a document.**
  - `propose_products_from_lines` turns the read lines that have no product
    (with a JAN, one per JAN) into products in our format. Size tokens
    (0.5MM, 0.7) and colour words (also one glued to the last word) become
    attributes; 単位 and 定価 come along. A line with no name takes its 品番
    as the name and is flagged. Nothing is written.
  - `register_products` creates what a person confirmed and learns each
    supplier line against its new product in the same call.
  - Learning now also records the supplier's own 商品コード as its code
    for the product, and fills 単位 / 定価 when the product has none.
- **App.**
  - 商品様式 (management menu, product.manage) has three tabs:
    - 様式: templates edited with tap-in parts, an example, and what real
      product names would become;
    - メーカー: rename a maker everywhere;
    - 属性の値: rename a value everywhere.
  - The product page has 商品名の組み立て: base name, 単位, 定価, format,
    or a name typed by hand, with a live preview.
  - Pre-training and the import review offer 未登録の商品を自社様式で登録:
    the proposals can be corrected (base name, maker, 品番, 単位, 定価,
    dropping an attribute) and registered, and the lines are then tied to
    the new products.

**Verified live (rolled back):**
- "ﾕﾆﾎﾞｰﾙ ｴｱ 0.5MM ｱｶ" became "ユニボール エア 0.5mm 赤";
- "C_2穴ﾊﾞｲﾝﾀﾞｰA4ﾗｲﾄﾌﾞﾙ" became "C_2穴バインダーA4 水色";
- ｻﾂ, P and ﾎﾝ became 冊, パック and 本;
- a PDF line with no name took its 品番, flagged;
- six lines with one JAN twice gave five proposals, and all five were
  registered;
- making the default format put the maker in front renamed all five;
- `rename_maker` ミツビシ → 三菱鉛筆 and `rename_attribute_value` 赤 → レッド
  followed through to "三菱鉛筆 ユニボール エア 0.5mm レッド";
- the quote's own 商品コード was kept as the supplier's code, and 冊 / 910
  were filled in.

The uploaded samples themselves are not in the repository (they carry
customer and bank details). The reader test uses a synthetic sheet with
the same headings.

### 0112 — our own partner codes, the field library, and codes upstream of us

A wholesaler's quote carries three codes, and none of them is ours:
- 得意先コード (5001033) is the wholesaler's code for us;
- 仕入先コード (90, 724, …) is its code for its own suppliers, the makers
  upstream of it (724 = ミツビシ);
- 商品コード is its own item code (0111 `supplier_code`).

We had no code of our own for the wholesaler.

- **Our codes for companies.**
  - `delivery_suppliers.code` is our code. A company added without one is
    numbered by `partner_code_formats`, a prefix, digit count and next
    number per kind. The seeds are S00001 for suppliers, C00001 for
    customers and B00001 for both.
  - A code typed by hand is skipped by the numbering.
  - Our code can be changed later (`set_partner_codes`); a code already used
    by another company is refused.
  - `issue_missing_partner_codes` numbers every company that has no code.
  - `their_code_for_us` holds the company's code for us. An import fills it
    the first time a document shows it, from the header or from a 得意先コード
    column repeated on every line.
- **Codes upstream of us.**
  - `partner_vendor_codes` holds a company's codes for its own suppliers.
    Each is learned together with the maker of the product on the same
    line.
  - A later line that has the code but no maker gets its maker from it
    (`propose_product_parts`).
  - The reader (`import-plan`, deployed as v13) has two new fields,
    `upstream_code` (仕入先コード, 仕入先CD, Vendor Code, …) and
    `customer_code` (得意先コード, お客様コード, …).
  - 店名, 件名, 行NO and 行備考 are read as ignore.
- **The field library.**
  - `document_fields` is one row per thing a column can mean: JAN, メーカー,
    品番, 単価, 定価, …, and each attribute.
  - `column_aliases.field` is now a foreign key to it, so a heading can only
    mean a field the library has.
  - `labels` is the name the system shows for a field, per language (ja /
    en / zh). The company chooses it; an empty one falls back to the
    built-in name.
  - `list_document_fields` returns each field with every heading companies
    use for it.
  - `set_column_alias(partner, header, field, attribute)` teaches a heading
    for one company or for everyone, including headings for attributes.
  - Headings seeded: ジャパンコード, JAPANコード, JAN番号, 商品JAN, …
- **JAN in a spreadsheet.**
  - The reader takes a cell's value, not its display. A JAN stored as a
    number (`4901480344041` with format `0`) reads whole, however narrow
    the column or whichever program shows it.
  - A JAN that lost its digits to exponent form is flagged `jan_exponent`
    and not guessed. This covers text such as "4.90148E+12" and numbers such
    as 4901480000000 whose check digit fails.
- **App.**
  - 項目ライブラリー: every field with its headings, grouped by company, a
    pencil to choose the shown name per language, and headings added or
    removed.
  - The chosen names are used in pre-training, the column headings tab, the
    dialect dictionary and the import review.
  - 取引先: shows our code and their code for us, both editable, and the
    company's supplier codes with their makers.
  - A numbering-rule dialog on the 取引先 list edits the rule with a preview
    and can number the companies that have none.

**Verified live (rolled back):**
- new companies got S00001 and C00001, and a hand-typed S00002 was skipped
  (the next one got S00003);
- a duplicate code was refused;
- the rule SUP- with 4 digits from 50 gave SUP-0050;
- saved labels were tidied to {"ja": "JAN", "en": "JAN code"}, with the
  empty and unknown languages dropped;
- ジャパンコード is listed under JAN;
- a heading with an unknown field was refused by the foreign key;
- learning a line with 仕入先コード 724 and maker ミツビシ recorded 724 →
  that maker, and a later line carrying only 724 was proposed with it.

The user's order sheet was read with the reader as it now is. It has 43
lines, a ジャパンコード heading and JANs stored as numbers with format `0`.
All 43 JANs read whole, with valid check digits.

`ocr-delivery-note` shares the reader but was not redeployed. The new
fields matter for imports, and its flag handling is otherwise unchanged.

### 0113 — JAN warnings, and telling the reader when they were right

A JAN in a spreadsheet can be wrong in three ways, and each is now warned
about instead of passing silently.

- **Shown in exponent form, but whole.** The cell is a number formatted
  "General" (or with E+), which Excel shows as 4.90148E+12.
  - The flag is `jan_display_exponent`, a notice rather than a problem: the
    reader takes the value, so the JAN is right.
  - The import review says how many lines were affected and asks for the
    file as .xlsx, because saving it as CSV would lose the digits.
  - A CSV has no cell formats, so it never gets this flag.
- **Digits lost** (`jan_exponent`, 0112).
  - The broken JAN is no longer used to find a product. Its digits run
    together ("49014812") and could have matched some other 8-digit JAN.
  - The 品番 on the same line is looked up on its own, through the dictionary
    code or our `sku`.
  - If that product's JAN starts with the digits that survived (490148…),
    it is taken: `jan_restored`, matched by `jan_restored`, for a person to
    confirm.
  - If it does not start with them, nothing is guessed:
    `jan_restore_mismatch`, and the product found is shown for reference.
- **JAN and 品番 disagree.**
  - A line matched on its JAN whose 品番 names a different product is
    flagged `jan_code_mismatch`, with that other product shown.
  - A JAN that fails its check digit also shows the product the 品番 names.
- **Trial and error.**
  - Every warning on a line can be tapped, in pre-training and the import
    review, to say whether it was right, with an optional note.
  - `reader_warning_reports` keeps each answer with the line as read.
  - `reader_warning_stats` counts right and wrong per warning and keeps the
    latest notes. The 履歴・傾向 tab shows it, so the rules that are wrong
    most often can be tuned first.

The reader (`import-plan` v14) was deployed, and v14 was checked identical
to the local copies. The uploaded order sheet still reads all 43 lines, with
no warnings: its JAN cells use format `0`.

### 0114 — combined cells, text PDFs, 書式メモ and the totals check

Two real PDFs showed what training could not yet teach. Both were taught
using synthetic fixtures; the uploaded files are not in the repository.

- **Crowded text columns** (a text PDF: アケボノクラウン). Columns sit close
  together, and メーカー, 品名 and 品番 share one cell, split by ／.
- **A scan with tight columns** (新東光通商). "商品名・品番" holds a code,
  the maker in 半角カナ and the 品番 ("9A ｺｸﾖ ﾌ-CE755P"). The JAN is in 備考.

The changes:

- **Combined cells (`multi`).**
  - A column can be marked "複数項目". Its `parts` are the fields in order,
    and its `separator` is:
    - a given character;
    - `space`;
    - or none, meaning ／ or / when the cell has one, else whitespace.
  - The last part takes what is left, so a 品番 with a space stays whole. A
    cell with fewer pieces fills the parts from the right.
  - `ignore` can be a part (e.g. the "9A" code).
  - The layout is learned per company in `column_aliases.parts/separator`.
  - The layout is also inferred from a heading made of known headings
    ("メーカー/品名/品番"). The single-cell 品名/品番 heading is still
    `name_code`.
- **Text PDFs read directly** (`readPdfText`).
  - The text layer is read with its positions (unpdf), and words are grouped
    into lines.
  - The header line is the one with the most known headings, at least 3.
  - Each column boundary goes in the gap between two heading centres that
    the fewest words cross (the widest gap on a tie), not at the midpoint.
    So a long 品名 stays in its column.
  - Rows then go through the same path as spreadsheets:
    - the layouts and overrides apply;
    - repeated header rows and summary rows (合計, 消費税, 税抜…) are dropped;
    - 登録番号, date, 得意先No and 伝票No are read by pattern.
  - The source is `pdf_text`, and the partner is found by 登録番号.
  - The PDF falls back to the AI if:
    - there is no text layer (a scan);
    - no header is found;
    - fewer than half the lines have a valid JAN or a 品番.
- **Hints for the AI.** When a PDF or photo goes to the AI, the EXTRACT and
  VERIFY prompts are told:
  - what this company's headings mean, layouts included;
  - the columns corrected on this read;
  - the company's `reading_notes` (書式メモ, set with
    `set_partner_reading_notes`, at most 2000 characters).

  After the AI reads, combined cells are split again by the layout. If the
  AI's 品番 differs, the line gets `split_disagree`.
- **Totals check.**
  - The line amounts are summed and compared with the document, within ±1:
    - its 小計;
    - its total minus tax;
    - its total;
    - any number found outside the lines.
  - The pre-training and import review screens show it matched or didn't
    (`TotalsNotice`). A mismatch can be reported as `total_mismatch`, and
    goes into the same warning statistics as 0113.
- **Fixes.**
  - `toNum` returns null for text without digits. Before, "税抜金額" read
    as 0.
  - The 得意先No pattern accepts "No.:".

The migration was applied live and checked in a rolled-back DO block:
- a `multi` alias with parts and a separator is learned, and one with fewer
  than 2 valid parts is skipped;
- `column_alias_map` returns the layout;
- the 書式メモ is saved, trimmed and length-checked.

`import-plan` v15 was deployed and checked against the local copies.

Tried on the real files:
- The アケボノクラウン PDF reads by text alone:
  - 9 lines, each split correctly into メーカー/品名/品番;
  - 登録番号, date and 伝票番号 are read;
  - the line sum 328,600 matches the document.
- The 新東光通商 scan has no text layer, so it goes to the AI with the hints.
  Its line sum was checked by hand against the document's 614,820.
- The order sheet from 0113 still reads 43 lines with no warnings.

### 0115 — weights, packs and boxes: what a shipment should weigh

Nothing knew what a product weighs, so a shipment's weight was only known
after someone put each box on a scale.

- **Product weight.**
  - `products.unit_weight_g` holds one base unit's weight.
  - `weight_source` records where it came from: `manual`, `web` (with
    `weight_source_url`) or `measured`. A note goes beside it.
  - `set_product_weight` sets or clears it, and is audited.
- **Pack weights.**
  - Pack sizes already existed (`product_uoms`, 0059: 1 DOZEN = 12).
    Each now carries `package_weight_g` (the empty inner box or case) and,
    when one is weighed whole, `gross_weight_g`.
  - `pack_weight_g` is the gross weight when known, else the pieces plus
    the packaging.
  - `set_product_pack` saves a pack and its weights.
    (`remove_product_pack` duplicates 0059's `remove_product_uom` and is
    not used by the app.)
- **Boxes.**
  - `carton_types` holds each box's size, empty weight, the packing
    material that usually goes in, the most it takes, and a usual box.
  - It is seeded with 60–140 size boxes, which can be edited.
  - `save_carton_type` adds or changes one. A box no longer used is
    retired, not deleted.
- **Shipments.**
  - A carton (0076) can name its type (`set_carton_packaging`). It then has
    its own empty weight and packing material, copied from the type and
    changeable.
  - Before packing, `shipment_planned_cartons` says how many of which box
    the shipment will need.
  - `shipment_weight_estimate` adds up:
    - the goods, from the lines at each product's weight;
    - the boxes and packing material, from the real cartons once there are
      any, else from the planned ones.

    It also reports:
    - which products have no weight yet;
    - the measured weight, when the boxes were weighed;
    - how many of each box the goods need by weight alone.
- **App.**
  - The product screen has a 重量 card and weights on its pack sizes.
  - The shipment screen shows the expected weight. Boxes can be planned
    there, and each carton given a type.
  - ダンボールの種類 (box types) is opened from that card.

Checked live in a rolled-back DO block:
- a dozen at 10.5 g a piece with a 30 g box came to 156 g;
- two planned 80-size boxes gave 1,650 g;
- once a real carton existed, the estimate used it (1,360 g);
- a negative weight was refused;
- the product with no weight was reported.

Data entered:
- The 91 products from the past order sheet, quotes and invoices were
  registered through `register_products`, with each supplier's way of
  writing them learned:
  - 新東光通商's Excel quote, and its scanned invoice (read by eye; every
    JAN passes its check digit);
  - アケボノクラウン's text PDF;
  - ウエダ商事's July invoice.

  One invoice line with no JAN (パイロット BIL80EFSULB) was left out.
- With them came:
  - the three trading partners;
  - seven makers, with ミツビシ/uni → 三菱鉛筆, トンボ → トンボ鉛筆, etc.
- 40 products got a web weight (source `web`, with the page and a note to
  check it). The rest have none until entered.

### 0116 — deleting a plan nobody has started on

- `delete_delivery_plan(p_id)` removes a delivery plan that is still open
  and has no receipt. Its lines go with it. Inspections, invoices and AI
  notes that named it keep their rows, with the plan cleared.
- It needs `receiving.confirm` and the plan's warehouse, and is audited.
- The 納品照合 list offers it on each open plan, and has a labelled
  「予定を取り込む」 button to upload one again when it is needed.
- Both plans imported earlier for testing were deleted with it (0901 with
  3 lines, 20260829-事前 with 66).

Also:
- **Button theme.** Filled, elevated and outlined buttons were themed with
  a full-width minimum (`Size.fromHeight`). Any of them placed in a Row
  asked for an infinite width and broke the screen; the 納品照合 OCR
  button did. The minimum is now 64×52. The test harness now uses the
  app's theme, so a style that breaks a layout fails in tests too.
- **Virtual stock.** Its month pickers overflowed at phone width under the
  real theme; they now fill their width.
- **Selectable text.** The whole app sits in a `SelectionArea`, so names,
  JANs, 品番 and labels can be selected and copied.
- **Menu.** 商品マスタ and 商品ライブラリー have their own group, 商品, at
  the top of the menu, instead of the bottom of 管理.

### 0117 — English product names, one product library, bilingual print

- `products.name_en` is the English name. `set_product_name_en` sets it.
  `list_products` and `product_library` return it and search it.
  - English and Chinese screens show it in place of the Japanese name,
    which is not translated.
  - Japanese screens show it under the Japanese name.
  - All 91 products got one. Lines with a known product line are named
    (uni-ball AIR, Sarasa Dry, Mildliner…). The rest are the maker plus
    the code.
- 商品マスタ and 商品ライブラリー were the same products in two screens: a
  list to edit, and a grid of pictures. They are now one entry,
  商品ライブラリー, with a list/photos switch. Either view opens the same
  product screen.
- Unit names (個, 箱, ケース…) are shown in the screen's language by their
  code.
- Half-width kana from suppliers (ｺｸﾖ) is shown full-width. A Chinese
  screen's font has no half-width kana and drew □.
- Chinese text uses 、 for the Japanese ・.
- Printed lists, slips and carton labels carry English under, or beside,
  each Japanese heading (数量 Qty, 送り状 DELIVERY NOTE).

### 0118 — product names by language, print languages and label words

- `product_names(product_id, lang, name, source)` holds every name of a
  product, one row per language.
  - `ja` is `products.name` and `en` is `products.name_en`. A trigger keeps
    both rows in step whatever changes them.
  - `set_product_name(id, lang, name)` sets any other language.
    - `en` goes through `products.name_en`.
    - `ja` is refused: it is changed through the name format (0111).
  - `product_names_of(id)` returns `{lang: name}`.
  - `product_names_by_jan(jans)` returns the same for the products on a
    document.
  - `list_products` and `product_library` return `names`, and search every
    name.
  - All 91 products now have ja, en and zh. The Chinese names use the
    Chinese maker names (斑马, 百乐, 三菱, 派通, 国誉, 蜻蜓, 奥托). The
    product line, colour and code stay as printed.
- Screens show the product name in the screen's language, else English,
  else Japanese. Japanese screens keep the English name underneath. The
  product screen lists every name, and 商品名（言語別） edits en and zh.
- `label_terms(key, ja, en, zh)` holds the words documents and carton labels
  print: headings, titles and label words. `set_label_term` edits one.
- `print_settings.languages` sets which languages print, in order: the
  first is the main line and the rest go under it.
  - It defaults to ja then en, which prints the same as 0117.
  - It is set with `set_print_languages` (ja, en and zh only).
  - `print_language()` reads the languages and the words in one call.
- Printing uses those languages for:
  - document headings and titles;
  - the 送り状 title and its lead line. 御中 is printed only when Japanese is
    one of the languages;
  - product names: each print language the product has a name in.
- Carton label templates use `{{t_<key>}}` tokens for the words
  (`{{t_label_qty}} {{quantity}}`). A row whose values are all empty is
  still dropped, with its word.
- The 印刷の言語 screen (under master data) chooses the languages and edits
  the words.
- Applied without `drop` statements: on this project a `drop` in a
  migration waits for a confirmation and times out. Policies are created
  only if missing, and the trigger uses `create or replace trigger`.

### 0119 — deleting a product, and quotations into the product library

- `product.delete` is a new permission, given to system_admin and
  company_admin. Adding and editing products stays `product.manage`.
- `delete_product(id)` removes a product that was never used, with its
  pictures, names, units and barcodes. A product that stock, an order, a
  receipt, a shipment or an invoice names is refused ("product is in use").
  The app then offers to deactivate it instead.
  - **Not yet applied live.** On this project a migration that deletes rows
    waits for a confirmation, and it timed out here. Apply this function
    from the Supabase SQL editor, or with `supabase db push`.
- `save_supplier_quote(partner_id, lines, note)` keeps a quotation's prices
  per product in `supply_chain_supplier_products`: unit price (or list price
  × rate), list price, rate, their code and the case quantity as order lot.
  It also learns the supplier's writing (`learn_notation_lines`).
- App:
  - 商品ライブラリー: anyone who can view products sees them. With
    `product.manage` there is the add button, 見積もりから一括登録 and, per
    product, 編集 and 有効/無効. With `product.delete` there is 削除, on the
    list and on the product screen.
  - 見積もりから一括登録: choose the supplier and the file (Excel, PDF or
    photo). The import-plan reader reads it in preview mode, so nothing is
    booked. Each line shows 登録済み, 新しい商品 or JANなし.
    新しい商品を登録 opens the register-in-our-format sheet (0111).
    価格を保存 calls `save_supplier_quote`.
- Half-width katakana (ｺｸﾖ, ﾊﾞｲﾝﾀﾞｰ) drew as □ on the web: the browser
  fetches them from Noto Sans JP in several pieces, and some failed. A
  bundled font, WMS Kana (18 KB per weight, a Noto Sans JP subset under the
  SIL OFL), is now the theme's fallback after Fira Sans and Fira Code.

### 0120 — product lifecycle, stock in the library, filters

- `products.lifecycle` says where a product stands:

  | Code | Label | Meaning |
  |---|---|---|
  | `active` | 取扱中 | Handled as usual |
  | `dormant` | 休眠 | Not handled for now; can be made active any time |
  | `discontinued` | 提供終了 | Ended by the maker or by us |
  | `archived` | 削除済み | Logical delete: out of the library, nothing erased, restorable |

  - `lifecycle_reason`, `lifecycle_changed_at` and `lifecycle_changed_by`
    record why, when and who.
  - `status` (active/inactive) is kept in step by a trigger, so every screen
    and RPC that filters on `status = 'active'` is unchanged. The old switch
    (`set_product_status`) moves a product between active and dormant.
    Products that were inactive became dormant.
  - It is a new column rather than new status values, because widening the
    old check would need a `drop`.
- `product.lifecycle` is a new permission, given to system_admin only.
  `set_products_lifecycle(ids[], lifecycle, reason)` changes many products
  at once, and is audited.
- `product_stock_json(id)` is the product's stock in the warehouses the
  caller can see (`can_access_warehouse`). It gives on hand, reserved (ACTIVE
  reservations not yet fulfilled) and available, in total and per
  warehouse.
- `product_suppliers_json(id)` lists every supplier that sells the product,
  by its names for it (0087) or its prices (0107 and 0119).
- `list_products` returns `lifecycle`, `lifecycle_reason`, `stock` and
  `suppliers`. `p_status = null` lists every product. It takes about
  140 ms for 91 products.
- `product_library_facets()` gives makers, suppliers, categories and
  lifecycles with counts. The app counts the same from its list.
- App, 商品ライブラリー:
  - Each card shows its stock: on hand, reserved and available, by
    warehouse. The product screen lists it per warehouse.
  - Filters for 状態, メーカー, 仕入先, カテゴリ and 在庫, plus 絞り込みを解除
    and an "N件を表示（全M件）" count.
  - With `product.lifecycle`, 選んでまとめて変更 opens a selection mode:
    tap to choose or exclude, 表示中をすべて選択, 選択を解除. 状態を変える
    applies 取扱中 / 休眠 / 提供終了 / 削除済み to the chosen products, with a
    reason.
  - The card's own switch now reads 取扱中 ↔ 休眠.
- Not counted yet: stock on order. Purchase-order lines do not record what
  has been received, so it cannot be computed correctly.

### 0121 — the product's parts on the product screen

- `list_products` also returns `base_name` (品名), `unit`, `list_price` (定価)
  and `attributes`, as `[{key, name, value}]` (色, サイズ, 容量 …).
- The product screen is laid out again:
  - a header with the picture, maker, name, state and codes;
  - one row of actions: 編集, 商品名の組み立て, 商品名（言語別）, 写真;
  - 基本情報, one fact a row: メーカー, 品名, 品番, JANコード, each
    attribute, カテゴリ, 単位, 定価, 販売価格, 仕入先;
  - 在庫（倉庫別）;
  - 商品名（言語別）.
- ファイルから一括登録 (formerly 見積もりから一括登録):
  - Any document listing products is accepted: a quotation, an invoice, a
    delivery note or our own catalogue.
  - The supplier is optional. Without one, the reader looks for the company
    named on the file, and the screen chooses it when found.
  - Saving prices needs a supplier. Registering products does not.
  - Each line shows what the reader sorted it into, each part under its
    own name: メーカー, 品名, 品番, JAN, 先方コード, 規格, attributes, 単位,
    入数, 単価, 定価, 掛率.
- Bulk lifecycle (0120):
  - The actions were icons at the right end of the top bar, and could sit
    off-screen. They are now labelled buttons in a bar at the bottom:
    N件を選択中, 表示中をすべて選択, 選択を解除, 取扱中に戻す, 休眠にする,
    提供終了にする, 削除済みにする.
  - 選択して一括操作 and ファイルから一括登録 moved beside the list's count.
  - A long press on a product also starts choosing.

### 0122 — one list for both views of 商品ライブラリー

- The photo view read `product_library` (0109) on its own. So it showed
  archived and filtered-out products, kept its own search, and missed state
  changes made in the list.
  - Both views now draw `list_products`. It returns `image_count`, so 写真なし
    is a filter of the same list.
  - Both views share the search, filters, the count, selection with the
    bottom action bar, and long press.
- The archived lifecycle is now called アーカイブ (アーカイブする), not
  削除済み. Nothing is erased: an archived product is kept out of the
  everyday list and can be made active again.
- ファイルから一括登録:
  - A line tied to a product that is not active says so: アーカイブ中, 休眠中
    or 提供終了, instead of 登録済み.
  - A note counts those products, with 取扱中に戻す for `product.lifecycle`.
  - 価格を保存 asks whether to make them active as the prices are saved;
    otherwise the library's list still would not show them.
  - The screen looks products up in its own unfiltered read, so the
    library's search does not hide them.

### 0123 — products a file brings back, and every supplier with its terms

- Reading a file that lists a product which is not active (ファイルから一括登録):
  - A file listing a product is taken to mean we will handle it. Each line
    is ticked by its product's state, and the person can change any tick.

    | State | Default |
    |---|---|
    | 休眠 | made active (it was only paused; needs `product.manage`) |
    | アーカイブ | made active (needs `product.lifecycle`) |
    | 提供終了 | left as it is (ended by the maker); tick to bring it back |

  - Ticked products are made active when prices are saved, or with
    取扱中に戻す.
  - Stock is not changed: it comes from receiving.
- `reactivate_products(ids[])` applies these rules on the server. Products
  the caller may not bring back are left as they are and returned as
  `skipped`.
- The old on/off switch (`set_product_status`) can no longer bring back an
  archived or discontinued product without `product.lifecycle`. The card's
  switch is hidden for those.
- `product_suppliers_json` gives, for every supplier of a product: what it
  calls the product, its code, unit price, list price, rate, order lot,
  main flag and last update. Cheapest comes first.
  - The library card shows 仕入先 N社 with each price.
  - The product screen has a 仕入先（N社） table with the cheapest marked.

### Product screen: one tab per supplier (app only)

- Everything a supplier says about a product already hangs off the
  product's own id (`products.id`), one relation per supplier:

  | Table | Holds |
  |---|---|
  | `supplier_product_names` | its name, code, JAN and maker for the product |
  | `supplier_product_attributes` | the product's attributes in its words |
  | `notation_dialects` | every way it has written them |
  | `supply_chain_supplier_products` | its price and terms |

- The product screen now has a 自社 tab and one tab per supplier. Each
  supplier tab shows the price on its label.
  - 自社: our name, the parts it is built from, stock, the suppliers
    compared, names by language, and settings.
  - A supplier tab: its terms (取引条件), then its writing. That is its
    name, code, JAN and maker, its attributes with 採用 to take one as
    ours, and every spelling seen. Managers can edit it there.
- 基本情報 shows the product id as P-000143.

### 0124 — 商品ライブラリー on its own, with terms by period and branch

- 商品ライブラリー is now its own set of tables, apart from the product
  master (`products`, now called 商品マスタ), which stock, orders, receipts
  and shipments hang off. Reading a file again, or deleting from the
  library, never touches the master or anything booked.
  - `catalog_items`: every product a file or a person brought in (maker,
    name, 品番, JAN, spec, unit, list price, attributes, source file).
    - Found again by JAN, else by maker and 品番, and updated.
    - `product_id` links it to the master: set by `catalog_to_products`,
      cleared if the product is deleted.
  - `catalog_supplier_terms`: one row per supplier, branch (支店) or our
    warehouse, and period (`valid_from`, `valid_to`). It holds their
    name and code, unit price (or list price × rate), list price, rate,
    case quantity, MOQ and source file.
    - A new term for the same supplier, branch and warehouse ends the one
      before it the day before, so price history stays readable.
- RPCs:
  - `catalog_list(search)`: items with the terms in force today, the
    number of terms ever, and the master product (linked, or found by
    JAN) with its stock.
  - `catalog_term_history(id)`: every term an item has had.
  - `catalog_import(lines, partner, branch, valid_from, file)`: a read file
    into the library.
  - `catalog_add_term(id, term)`: a term set by hand.
  - `catalog_to_products(ids)`: items into the master (new product, or
    linked to the one with its JAN).
- Deleting library items is a row delete under an RLS policy
  (`product.manage`); their terms go by cascade. A function holding a
  `delete` statement could not be applied here (see 0118).
- App:
  - 商品ライブラリー (new menu entry): search; filters for maker, supplier,
    in/not in the master, and in stock; each supplier's current price by
    branch; stock when in the master; ファイルから取り込む; choosing many →
    商品マスタに登録 or ライブラリーから削除.
  - An item: 概要 (its parts, the master and stock, current terms), and one
    tab per supplier. That tab lists terms by branch, current and ended,
    with dates, and can take new ones.
  - 商品マスタ's former file import now opens the library.
- Product data reset: the 91 products were copied into `backup_20261004_*`
  tables. The delete itself waits for a confirmation, so it is in
  `supabase/manual/2026-10-04_reset_products.sql`, to run in the SQL
  editor. Since 0126 the same can be done from 商品マスタ (完全に削除).

### 0125 — 商品マスタ as the product's spec, 商品ライブラリー as its own record

- 商品マスタ shows what the product is, as a buyer reads it: maker, name,
  品番, JAN, attributes, size and weight. Suppliers, their terms and stock
  are the library's.
  - `products.width_mm / depth_mm / height_mm` (幅・奥行・高さ), `size_note`
    for a size that is not three figures (A4, φ10×140mm), `size_source`
    (manual / web / measured / file). `set_product_size` sets or clears it.
  - `list_products` returns them.
- The library keeps its own copy of what it shows, so removing a product
  from the master never reaches it:
  - `catalog_items.weight_g`, `width_mm`, `depth_mm`, `height_mm`,
    `size_note`, and `image_paths` (storage paths of its pictures).
  - `catalog_list` adds them, plus `face_path` (its first picture, else its
    product's) and `image_count`.
  - Stock stays safe on its own: every stock and booking table restricts
    the key to `products`, so a product with any stock cannot be removed.
  - Trigger `products_z_catalog_relink`: when a product with the JAN of an
    unlinked item appears, the item is linked again.
- RPCs:
  - `catalog_master_candidates(search)`: master products not in the library
    (no item links to them or has their JAN).
  - `catalog_from_master(ids)`: copies them in with attributes, weight,
    size, pictures, and each supplier's name, code and terms as they stand.
    Products already in the library are skipped.
  - `catalog_update_item(id, fields)`: corrects an item; only the keys given
    change.
  - `catalog_to_products` now also copies weight, size and pictures.
- Reading files: attribute `dimensions` (寸法) is new. A line's `weight` and
  `dimensions` attributes go to the item's weight and size
  (`parse_weight_g`, `parse_dimensions_mm`: "W100×D50×H20mm", "10x5x2cm").
  Headings 寸法 / dimensions / 外寸 / 外形寸法 / 本体寸法 / 商品寸法 map
  to it (0126). サイズ stays for 0.5mm, A4 and the like.
- App:
  - 商品マスタ: no supplier tabs, supplier table, supplier names or stock.
    Filters are state, maker and category. A サイズ・重量 card has its own
    editor, and cards show "100×50×20 mm · 12 g". The photo screen keeps
    写真 and 属性 only.
  - 商品ライブラリー: list or large pictures (same items, same filters).
    Cards show the face, size and weight, every supplier's current price,
    and stock when there is some. マスタから取り込む lists only products
    missing from the library.
  - Library item: face, size and weight, 商品情報を編集. Each supplier tab
    starts with この仕入先での呼び方と今の条件: their name, their 品番,
    unit price, list price, rate and case quantity per branch.

### 0126 — removing products from 商品マスタ for good

- Removing is a row removal under RLS policies, as for the library:
  - `products: product.delete can remove` (system_admin, company_admin).
  - `product_images: product.delete can remove`. Picture rows go first;
    stored files stay, so library copies keep showing them.
- `products_in_use(ids)` reads which products a restricting key still
  points at (stock, movements, receipts, orders, shipments, counts …). The
  app removes only the others, so a product in use keeps its pictures and
  stays archived.
- Names, codes, units, supplier names and attributes go by cascade. Library
  items only lose their link. Trigger `products_z_log_removed` writes
  `product.deleted` to the audit log.
- App: in 商品マスタ, choosing many → 完全に削除. The person types 削除 to
  confirm. The result says how many were removed and how many were kept
  because they are in use. `product.delete` alone is enough to choose
  products; the state buttons need `product.lifecycle`. The single delete
  on a product uses the same path.

### 0127 — a file into 商品マスタ in one go

- `catalog_import` also returns `ids`: the library items its lines became
  or updated.
- App: 商品マスタ has ファイルから登録. It opens the same reading screen
  as the library, with 商品マスタにも登録する turned on.
  - The file goes into 商品ライブラリー first, so each supplier's names
    and prices are kept.
  - The same items then go into the master through `catalog_to_products`:
    new, or linked to the product with their JAN.
  - Lines with no JAN or maker are marked マスタ登録不可 and stay in the
    library only.
- From the library the box starts off, so the master is not changed unless
  asked.

### 0128 — 商品ライブラリー becomes 価格台帳 (price book)

- The library holds each supplier's names, codes and terms for products, by
  branch and period. It is now named for that, on screen and in the
  database:

  | Before | Now |
  |---|---|
  | `catalog_items` | `price_book_items` |
  | `catalog_supplier_terms` (`catalog_item_id`) | `price_book_terms` (`item_id`) |
  | `catalog_*` functions | `price_book_*` (renamed in place) |
  | trigger `products_z_catalog_relink` | `products_z_price_book_relink` |
  | audit events `catalog.*` | `price_book.*` |

  Sequences, indexes, constraints and policies are renamed to match. Rows,
  keys and grants carry over; nothing is left under the old names.
- App:
  - The feature is now `lib/features/price_book` (PriceBook* types,
    `priceBook*` providers). The menu entry id is `price_book`, so its path
    changes too.
  - Labels: 価格台帳 / Price book / 价格台账.
  - In the list, each item shows every supplier on its own row: name and
    branch, unit price, 掛率, list price and case quantity, cheapest first.

### 0129 / 0130 — 商品マスタ is called 商品ライブラリー; registering products

- On screen, 商品マスタ is now **商品ライブラリー** (Product library / 商品库):
  the products we stock, receive and ship. 価格台帳 keeps what suppliers
  quoted, which may never be bought; nothing moves from there until it is
  chosen.
  - The table stays `products`. That name already says what it holds, and
    every stock, order and shipment table points at it.
  - `comment on table` notes which is which.
  - The old photo screen's label, which was also 商品ライブラリー, is now
    商品の写真.
- Nothing is required to register a product (0130). JAN, maker, name, 品番,
  colour, weight and size are all optional, and `products.jan_code` may now
  be null. A product without a name is called by its 品番 or JAN, else
  名称未設定.
- A JAN or 品番 that is already registered is an **alert**, never an
  overwrite:
  - `products_add_one(p)` (by hand) refuses it with `jan_exists:<id>:<name>`
    or `sku_exists:<id>:<name>`, and the form shows which product has it.
  - `products_import(lines, file)` (a file of our own) registers every line
    without an alert. Each alerted line goes to `product_import_alerts` with:
    - the line as read, and why: `jan_exists`, `jan_in_file` or
      `sku_exists`;
    - the product it collides with (id, name, maker, 品番);
    - the file and row.
    Empty lines are skipped.
  - Alerts are read and removed under RLS (product.view / product.manage),
    by row: chosen ones, or all.
- `price_book_to_products` also copies the item's attributes
  (`product_put_attributes`). An item whose JAN is already registered is
  linked to that product, not duplicated.
- App:
  - 商品ライブラリー has 新規登録 (bottom right) with three ways in:
    - ファイルから登録: the reading screen in library mode, with no
      supplier, branch or date. Lines that will be alerts are marked
      beforehand.
    - 価格台帳から取り込む (`PriceBookPickScreen`): price book items not in
      the library yet. Search, choose some or all, take them in. An item
      with no JAN or maker cannot be taken.
    - 手動で1件追加: the form. It now has colour, weight and size, and no
      required fields.
  - Two tabs: 商品一覧 and アラート（n）. Each alert shows its reason, the
    line's fields, file and row, and the registered product, with a button
    to open it. Alerts can be removed chosen or all, after a confirmation.
  - Editing, the size and weight card, names and deletion stay on each
    product, so every product has full CRUD.
  - 価格台帳 no longer brings products in from the library, and its reading
    screen no longer registers into the library.
    `price_book_master_candidates` and `price_book_from_master` stay in the
    database, unused.

## 0131 — our own company (自社情報), and merged cells in printed PDFs

- `companies` gains `name_kana`, `name_en`, `aliases` (略称・旧社名・支店名),
  `registration_number`, `postal_code`, `address`, `phone`, `fax`, `email`.
  `company_profile()` reads it (anyone signed in); `set_company_profile(p)`
  sets it (user.manage). Only the keys given change; every change is
  audited as `company.profile_set`. The row starts as the placeholder "自社".
- The reader (`_shared/document_reader.ts`) is told who we are:
  - our names and 登録番号 never become the supplier;
  - the AI prompt says which company is us (the addressee), so the other
    one is taken as the issuer.
- Text PDFs printed from a sheet with merged cells (縦結合): the merged
  quantity, price or amount is drawn once, between an item's lines, and
  used to come out as a row of its own that was dropped.
  `mergeCellFragments` folds a line into the item above when:
  - their filled columns do not overlap;
  - they sit within 2.5× the usual line gap;
  - neither is a totals line.
  A name wrapped onto its own line under a line with a JAN or 品番 is
  folded in too.
- A line with no quantity but an amount and a unit price that divide
  evenly gets amount ÷ unit price, flagged `qty_from_amount` (a notice). An
  `amount_mismatch` line keeps what the amount says as the alternative
  quantity.
- App: 管理 → 自社情報 edits all of it (read only without user.manage).

## 0132 — every uploaded file kept as evidence; the supplier read without our name

- Bucket `import-documents` (private) and table `import_documents`. Each
  row holds:
  - what the file was for: plan / shipment / training / quote /
    price_book / library / ocr;
  - name, type, size, sha256, storage path;
  - what it was read as: source, supplier, 登録番号, number, date, lines,
    and the addressee;
  - who uploaded it and when;
  - once committed, the delivery or shipment plan it became.
- Writes are by the edge functions on the service role only (no write
  policies; evidence stays):
  - `_shared/evidence.ts` stores every multipart upload to import-plan and
    every photo sent to ocr-delivery-note;
  - only a signed-in user's upload is kept;
  - the same file sent again for the same purpose before commit is the
    same row.
  - The preview returns `document_id`; the commit sends it back, and the
    row is tied to the plan.
- Reading (`import_document_visible`) follows the purpose:
  - inbound files and photos: receiving.view / receiving.confirm;
  - outbound: pack.complete;
  - the rest: product.view;
  - everything: audit.view;
  - a file tied to a warehouse only inside the caller's scope.
  The same rule gates the bytes in `storage.objects`.
  `import_documents_list(purpose, search, limit)` lists them.
- The supplier, even with our name not set (`companiesIn`):
  - a company written 〇〇御中 / 様 is the addressee (us), also when it
    shares a line with the issuer, as in a text PDF;
  - the other companies are scored by how close they stand to a 登録番号
    (below the name counts most) and to TEL / FAX / 〒 / 住所 / 担当 / 発行元;
  - titles (納品書, 請求書 …) are no company.
  The header now carries `addressee` and `supplier_candidates`. import-plan
  prefers the first candidate already among our suppliers, then the 登録番号.
  - A 様 / 御中 printed on a line of its own, under a name, also marks the
    addressee.
  - Many issuers print their name only as a logo, so the text names only us.
    The supplier is then taken, in order, from:
    - a company in the text or the file's name ("…_株式会社〇〇_請求書.pdf")
      that we already know;
    - the supplier we know by the 登録番号, under the name we keep for it;
    - the first such company we do not know yet;
    - for a text PDF with none of these, one AI reading of the page for its
      issuer (`readIssuer`: logo, seal, URL, mail domain).
  The AI prompt names the addressee (`addressee_name`) and the issuer
  separately, and an answer naming the addressee is dropped.
- With our name unset, the addressee two or more of our documents agree on
  is taken as ours. `own_company_suggestions()` offers those names on
  自社情報 ("社名にする" / "別名に追加").
- App:
  - 管理 → アップロード履歴: every kept file with its purpose, plan or
    "read only", supplier, number, lines, size, uploader and time; filter by
    purpose, search, download.
  - 納品照合 has a 元のファイル button for the file a plan was read from.
  - The import review shows the other companies on the document as chips to
    switch the supplier, and the addressee it took as us.

## 0133 — is the AI working? (AIの稼働状況)

- `ai_calls` records every Gemini call made by the edge functions:
  - which function and task (columns / split / extract / verify / issuer /
    ping) and which model;
  - whether it answered, the HTTP status, attempts, time in ms, tokens in
    and out;
  - on failure, its kind: no_key / auth / quota / overload / bad_request /
    network / parse / other.
  Writes come from `gemini()` in the reader (service role) and never fail
  a reading. Reading needs ai.review, user.manage or audit.view.
- `import_documents.quality` holds `readingQuality()` for every read file:
  lines, how many the two AI readings disagreed on, the check added or
  dropped, no quantity, bad JAN check digit, quantity from amount, and
  whether the lines add up to the document's total.
- `ai_health(p_hours)` judges four measures. A measure with no data is
  unknown and does not count.

  | Measure | Formula | Good | Warn |
  |---|---|---|---|
  | Answer rate | answered calls ÷ calls made | ≥ 98% | ≥ 90% |
  | Response time | 95th percentile of answered calls | ≤ 20 s | ≤ 45 s |
  | Reading agreement | 1 − (disagreed + added + dropped lines) ÷ lines the AI read | ≥ 90% | ≥ 75% |
  | Totals match | files whose lines meet the document's total ÷ files compared | ≥ 90% | ≥ 70% |

  - The overall verdict is the worst of the four.
  - If the last call failed for a missing or refused key, or for quota, the
    verdict is bad whatever the measures say, and `blocking` names why.
- `import-plan` takes `{mode: "ai_ping"}` (ai.review or user.manage): one
  tiny call that reports whether the key works, how fast, and on which
  model.
- App: 管理 → AIの稼働状況:
  - the verdict, with what to do for a missing, refused or exhausted key;
  - each measure with its value, formula and thresholds;
  - calls, tokens and files for 24 h / 7 days / 30 days;
  - recent errors;
  - a 接続テスト button.

## 0134 — a totals row read as goods; AI credits run out (no migration)

- 明細の合計 compares the sum of line amounts with the document's own
  totals (税抜合計, 税込−消費税, 税込合計, or a figure on the page). It is a
  warning only; the plan can still be registered.
- A file came back with the line sum exactly twice the document total: a
  合計 row had been kept as a product line.
  - More summary words now mark a row as a totals row (税抜, 税込, 対象額,
    総額, 値引, 送料, 繰越, 請求, 入金, 残高, 買上, 差引, 振込, 手数料).
  - `dropTotalsLines`: a line with no JAN, no quantity and no unit price,
    whose amount equals the sum of the other lines (or ×1.1, ×1.08, or the
    10% / 8% tax), is taken out and kept as a document figure. This runs for
    spreadsheets, text PDFs and the AI reading.
- Gemini answers 402 "prepayment credits are depleted" when the prepaid
  balance is used up. That is now counted as `quota`, so AIの稼働状況 shows
  it as blocking.
- The import screens say in plain words when the AI has no credits
  (`errorAiCredits`) or its key is refused (`errorAiKey`).

## 0134 / 0135 / 0136 — 仕入先ファイル起点の入荷 and the Product Master

From `WMS_仕入先ファイル起点_ProductMaster追加仕様書.md`. Orders are placed by
phone and mail; the supplier's file is what the warehouse works from. The
tables keep their names:

| Spec | Table |
|---|---|
| Expected Receipt | `delivery_plans` + `delivery_plan_lines` |
| Actual Receipt (one per delivery, 分納) | `delivery_reconciliations` + `reconciliation_lines` |
| Inspection (one per receipt) | `inspections` + `inspection_items` |
| Attachment / Inbound Document | `import_documents` (0132) + `inbound_plan_documents` |
| Supplier Product Mapping | `supplier_product_names` (+ `notation_dialects` for further spellings) |
| Stock Movement | `stock_movements` — unchanged: a receipt books QC_PENDING, only a passed inspection releases it |

### 0134 — dates, state, over-receipts, documents, duplicates

- Dates kept apart:
  - `delivery_plans.expected_arrival_date` — 予定入荷日; null is 未定, never
    filled with today.
  - `delivery_plans.scheduled_inspection_date` — 予定検品日, a plan only.
  - `delivery_reconciliations.arrived_on` — 実際の入荷日 of each delivery.
  - `inspections.scheduled_date` — proposed from the arrival date; can be
    moved (`set_inspection_schedule`).
  - `inspections.started_at` — the first count or judgement.
  - `inspections.completed_at` — unchanged.
  - The printed `delivery_date` text and the expected date are kept in step
    by trigger.
- `delivery_plans.receipt_state`, kept by trigger: EXPECTED,
  PARTIALLY_RECEIVED, RECEIVED, OVER_RECEIVED, CLOSED (closed short),
  CANCELLED, ON_HOLD, DRAFT. Plus `on_hold`.
- `document_type` on plans and files: purchase_confirmation,
  delivery_schedule, delivery_note, invoice, other. It is guessed from the
  file name (`guess_document_type`). An invoice never posts a receipt.
- `receive_delivery(plan, lines, complete, note, arrived_on, over)`:
  - receiving as a guarded call (receiving.confirm and the warehouse);
  - more than the plan still expects stops with `OVER_RECEIPT [...]`
    unless the caller chose:
    - `accept` — everything (new permission `receiving.over_accept`,
      given to admins and warehouse managers);
    - `cap` — only what was still expected;
    - `hold` — everything, the excess on HOLD.
- `set_expected_receipt(plan, changes, document_id)`: only the keys sent
  change. Every date change is logged (`inbound.expected_date_changed`) with
  the document that brought it.
- `inbound_plan_documents`: every file behind a plan, and what it did:
  - created;
  - dates_updated;
  - attached;
  - receipt_candidate.
- `inbound_duplicates`: the same file (sha256) or the same supplier and
  document number already became a plan.
- `expected_receipt_timeline(plan)`: header, lines with 予定/入荷済/残, each
  receipt (第n回) with its inspection, the files, and the history.
- `inbound_today(warehouse)`: counts for the floor:
  - due today, overdue and 未定;
  - awaiting inspection;
  - waiting for put-away.

### 0135 — Product Master and the Supplier Product Mapping

- One product, one product id. `supplier_product_names` gains
  `supplier_model_number`, `supplier_unit`, `last_seen_at`, `seen_count`,
  `is_active` and `source`.
- A plan line tied to one of our products fills the mapping for that
  supplier on its own, so the next file is recognised without a person
  choosing again. This is skipped for the UNKNOWN placeholder supplier.
- `product_match_candidates(partner, lines)`: candidates for a line nobody
  could place.
  - Identifiers come first:
    1. the supplier's own code — 99%;
    2. JAN — 99%;
    3. the supplier's JAN — 98%;
    4. our SKU — 95%;
    5. the model number inside our name — 85%.
  - Then name likeness (Dice coefficient of character pairs, × 0.9) is
    checked against our name, the English name, other names, every
    supplier's writing and learned readings.
  - Nothing is tied automatically.
- The library search (`list_products`) also matches a supplier's JAN, their
  maker writing and every learned reading (AI認識用別名).
- `product_inbound_history(product)` returns:
  - plans that expect it;
  - each receipt with its inspection;
  - the files;
  - supplier names;
  - learned readings.

### 0136 — totals on the plan

- `planned_units`, `received_units` and `remaining_units` on
  `delivery_plans`, kept by the same trigger, so a plan list shows
  予定・入荷済・残 without reading lines.

### App

- 納品照合 list: each card shows 予定・入荷済・残, 予定日 (未定) and the state.
  A tap opens 入荷予定の詳細.
- 入荷予定の詳細:
  - edit the expected date, the inspection date (未定 allowed), the
    document type and the hold;
  - lines with what is left;
  - 第n回入荷 with its inspection dates, and moving the inspection date;
  - the files (downloadable) and the history.
- Receiving:
  - 実際の入荷日 is picked (today by default);
  - goes through `receive_delivery`;
  - more than expected asks: 全量受入 / 予定数のみ受入 / 超過分は保留で受入.
- Import review (inbound):
  - 書類の種類, 予定入荷日 and 予定検品日; a note for invoices;
  - a duplicates banner offering:
    - 既存データを開く;
    - この書類で既存の入荷予定を更新 — a delivery note goes on to receiving
      with its quantities as candidates;
    - 別書類として登録;
  - 一致度 for tied lines and candidates for the rest; 新商品候補 when there
    are none.
- Dashboard: 今日の入荷 (due / overdue / 未定, 検品待ち, 棚入れ待ち).
- Product detail: what each supplier calls it, the learned names, receipts
  with inspection results, open plans and files.

- 商品ライブラリー → 仕入先商品名: every supplier's writing and code, each
  pointing at one product id; searchable, and a tap opens the product.
- New products (§43): the registration sheet has an 英語標準名 field and an
  "AIで英語標準名を提案" button.
  - It calls `import-plan` with `mode: suggest_names` (product.manage).
  - The rules are given to the AI: English, the product kind stated,
    size and model kept, no supplier name, no marketing words or packing
    counts. `tidyEnglishName` removes a supplier name or packing count if
    one still slips in.
  - Nothing is saved until the person registers; the name is then stored as
    the product's `name_en`. The supplier's own name stays in the mapping
    as written.

### Not done here

- The putaway completion time per receipt is not recorded. Put-away works on
  stock units, which no longer know their receipt; 棚入れ待ち shows what is
  still unbinned.
- The `suggest_names` mode of `import-plan` is in the code but not yet
  deployed (the deploy needs approval in this session). Until it is, and
  while the Gemini prepaid credits are used up, the button answers with an
  error and the English name is typed by hand.

## 0137 — the Gemini API key chosen from the screen

Until now the key was the `GEMINI_API_KEY` secret of the edge functions, so
only someone with the Supabase dashboard could change it. When the prepaid
credits ran out (HTTP 402) nobody in the app could move to another key.

- **Where:** 管理 → AI設定 → Gemini APIキー. Shown to whoever holds
  `ai.key_manage` (new; given to system_admin and company_admin) or
  `user.manage`.
- **Storage:** `ai_api_keys` holds a label, the last four characters, the
  tier (無料枠 / 有料 / 不明), an optional model, and whether it is the one
  in use (one at a time, by a unique partial index). The key itself is in
  Supabase Vault (`vault.create_secret`). RLS is on with no policies: the
  table is read and written only through the functions.
- **Functions:**
  - `ai_keys_list()` — the keys, with calls and failures in the last 24
    hours, and `using_server_key`. Never returns the key.
  - `ai_key_add(label, key, tier, model, activate, note)`.
  - `ai_key_activate(id)` — null goes back to `GEMINI_API_KEY`.
  - `ai_key_update(id, …, new_key)` — replacing the key clears the last
    result.
  - `ai_key_retire(id)` — blanks the secret in the vault and stops using it.
  - `ai_active_key(id default null)` — for the service role only: the key
    in use, or one key by id for a connection test.
  - Every change is written to the audit log with the hint, never the key.
- **Edge functions:** `resolveAiKey()` in `_shared/document_reader.ts` asks
  `ai_active_key` with the service key and keeps the answer for 60 seconds,
  so a switch takes effect within a minute. When no key is chosen it uses
  `GEMINI_API_KEY` as before. A key's own model, when set, replaces
  `GEMINI_MODEL`. Each call is logged in `ai_calls` with `key_id`, and a
  trigger notes the last result on the key, so the screen shows
  "最後の呼び出し: 回数上限" next to the key that ran out. The `ai_ping` mode of
  `import-plan` takes a `key_id` to try one key before using it.
- **Screen:** radio buttons for the server key and each registered key, a
  connection test per key, edit (name, tier, model, or a new key), and delete
  with a confirmation. The key field is masked and the key is never shown
  again after saving.

### Not done here

- `import-plan` and `ocr-delivery-note` must be deployed for the screen's
  choice to reach the AI calls (the deploy needs approval in this session):
  `supabase functions deploy import-plan --project-ref vjunicsfobglmncjucbb`
  and the same for `ocr-delivery-note`. Until then the DB part works, but
  the AI keeps using `GEMINI_API_KEY`.

## 0138 — one file: 商品マスタ first, then the stock in 商品ライブラリー

The flow agreed for registering the goods of a warehouse: a list of products
and quantities (Excel, CSV, PDF or a photo) is chosen once and goes through
two stages. Where: 商品 → ファイルから商品・在庫登録 (also 商品ライブラリー →
新規登録 → ファイルから商品と在庫を登録).

### Stage 1 — 商品マスタ

- The file is read (our own sheet locally; anything else by import-plan, dry
  run) and every line checked: a JAN that is missing, not 8/13 digits, has a
  wrong check digit or comes twice; no name; a quantity that is not a whole
  number; a line the AI read two ways; a document whose total disagrees with
  its lines.
- **Any of these stops the file and nothing is written.** The screen says
  what stopped it, line by line, and offers:
  - **手動で見分けて直す** — every line on screen, editable, lines can be
    added or removed;
  - **AIでExcelに変換して確認する** — the reading becomes an .xlsx with the
    cells to check in yellow; the person corrects it in Excel and chooses it
    again. When nothing could be read (an AI error, no lines), an empty
    sheet to fill in is offered instead, and the reading can be retried.
- The original file, the converted sheet and the sheet sent back are all kept
  in the private bucket `master-import-files` under `imports/<id>/`, and can
  be downloaded from the import and from the history.
- Registering (`master_import_commit`, all or nothing, the same checks
  again on the server): a JAN we have keeps its name and gets the English
  name and any empty maker / 品番 / unit filled; a JAN we do not have becomes a
  product named as the line says, with its English name (proposed by the AI
  when the line has none and the AI answers). With a supplier, what it calls
  the product goes into `supplier_product_names`.

### Stage 2 — the stock

- Each line's product is found by JAN and its stock in the chosen warehouse
  shown. The stock there can be corrected by hand first; the file's quantity
  (editable) is then added.
- `master_import_apply_stock` posts both through the ledger
  (`apply_stock_movement_detail`, ADJUST, reference `master_import`) with a
  `stock_adjustments` row each (CORRECTION for the hand correction, OTHER for
  the addition), so stock_units follows and the movements are in the ledger.
  It runs once per import.
- For every line the import keeps the stock found (`on_hand_before`), the
  corrected figure (`on_hand_set`), what was added and what it came to
  (`on_hand_after`).
- Stage 2 needs `inventory.adjust` and the warehouse in scope; stage 1 needs
  `product.manage`. An import left after stage 1 can be taken on from the
  history (在庫に反映する).

### Changing stock by hand

- `stock_set_on_hand(warehouse, jan, quantity, note)` sets one product's
  stock to a figure; the difference is booked as a CORRECTION adjustment.
  On a product's page (この倉庫での扱い) 今の在庫 has 在庫数を変更 for whoever
  holds `inventory.adjust`.

### Not done here

- The English name proposal goes through the `suggest_names` mode of
  import-plan, still waiting for its deploy; until then English names are
  typed (by hand on screen or in the sheet). Reading Excel sheets of our own
  format needs no edge function at all.

## 0139 — 出庫の提案, saved destinations, sheets to send

- **出荷先** (`ship_destinations`): the companies goods often go to: name,
  department, contact, postal code, address, phone, email, country and a
  note. They are listed with the most used first. They are saved from the
  proposal screen or from 出荷先 (`ship_destination_save`). Removing one only
  takes it off the list; shipments keep the address they had.
- **出庫の提案** (`outbound_stock`, `outbound_create`):
  - For each product the screen shows its stock in the warehouse: on hand,
    reserved, already on shipments that have not left, and what is free to
    send.
  - The quantities are either proposed as a percentage or typed per product.
    The percentage is of all stock or of what is free, rounded down, to the
    nearest or up, and never more than is free.
  - The result becomes an open shipment (`OUT-000123`). It keeps its
    destination as it was at the time (`shipment_plans.ship_to`) and how it
    was proposed (`proposal`).
  - From there it is packed and shipped like any other shipment; stock moves
    when it ships.
  - The server refuses a line over what is free (`over_free:<jan>:<free>`).
- **Excel to send**:
  - `outbound_sheet(shipment)` gives any shipment's destination and lines.
    The app turns them into an .xlsx: a 出荷明細書 / Packing List with the
    ship-to block, our sender (差出人 from the sender settings), and the lines
    with JAN, name, English name, maker, item code, quantity and unit, plus a
    total. Headings are in Japanese and English.
  - The sheet downloads from the proposal (a draft before saving, and the
    sheet once made) and from every shipment's detail screen.
- **All stock in Excel** (`stock_export`): every product's stock in the
  warehouses the person may see, or in one, with the reserved figure and
  totals. It downloads from 在庫一覧 and from 出庫の提案.
- Everything here is SQL plus the app; no edge function needs deploying.
- Not covered: two people proposing the same last units at the same moment
  can both pass the check. Packing and shipping still check the stock.

## 0140 — 入荷希望リスト: asking a supplier what they have

- **Where:** 発注 → 入荷希望リスト. It needs `purchase_order.view` or
  `purchase_order.manage`, or `product.manage`.
- **Candidates** (`request_candidates(warehouse, supplier)`):
  - Every product in 商品マスタ, in stock or not, except archived or
    inactive ones.
  - Each comes with its stock in one warehouse or in all the warehouses
    allowed, and that warehouse's min / reorder point / max.
  - With a supplier chosen, each also shows that supplier's code and name
    for the product (`supplier_product_names`), and the list can be cut
    down to that supplier's products.
- **Setting quantities:**
  - In bulk, on the chosen rows or on all shown: a percentage of the stock
    (rounded up, to the nearest or down), the same number for all, or up to
    the maximum stock (the reorder point when there is no maximum).
  - Rows are chosen as in a spreadsheet: one at a time, all shown, or a
    range. For a range, choose the first row, then the last one with Shift
    held or 範囲選択 on.
  - Chosen rows are added to the list (a row without a quantity gets the
    bulk setting's, at least 1) or taken out.
  - Any quantity can be typed by hand. A product not in the master can be
    added by hand (name, JAN, maker, code, quantity, unit, note).
- **Kept lists** (`purchase_requests`, `purchase_request_lines`, numbered
  REQ-000001):
  - The supplier is optional.
  - Each save writes a new revision of the lines, and the earlier ones stay.
    The database tooling here holds back functions containing DELETE, so
    nothing is deleted: a removed list is marked `removed`.
- **Excel to send:**
  - The sheet is headed 入荷希望リスト（在庫・お見積りのご確認）, with the
    number, the date, the supplier (御中), the subject, a reply-by date,
    our sender and a note.
  - Each line has JAN, name, English name, maker, item code, the supplier's
    code and name, the quantity wanted and the unit. Yellow columns are left
    for the supplier to fill in: 在庫の有無, ご用意数量, 単価, 納期, 備考.
  - Our own stock goes on the sheet only when asked for.
- Nothing is ordered from here. Everything is SQL plus the app; no edge
  function needs deploying.

## 0141 — a Gemini key per use; サイズ・重量を調べる

- **Keys by use.** On 管理 → AI設定 → Gemini APIキー a key is chosen for
  each use:
  - 読み取り用 (`is_active`, as in 0137): files, names, the connection test.
  - サイズ・重量の調べもの用 (`spec_active`): the lookup below. With none
    chosen, the lookup uses the reading key.
  - Any registered key can be chosen for either use, or for both.
    `purpose` records what a key was registered for, so that "use it now"
    at registration applies it to that use.
  - `ai_key_add_for(purpose, …)` registers; `ai_key_use(purpose, id)`
    chooses. `ai_active_key_for(purpose, id)` gives the edge functions the
    key, with `fallback` set when the lookup took the reading key.
  - Retiring a key takes it off both uses.
  - With no key chosen anywhere, the server's secrets are used:
    `GEMINI_SPEC_API_KEY`, then `GEMINI_API_KEY`.
  - The tooling here would not run `drop index`, so 0137's one-active index
    stays. The lookup therefore has a column of its own rather than a
    purpose-scoped `is_active`.
- **サイズ・重量を調べる** (import-plan `mode: lookup_spec`, `product.manage`):
  - Gemini looks each product up with Google Search, by name, maker, item
    code, JAN and English name. It is told not to guess and to use only
    pages it can trust. It answers in grams and millimetres, says whether
    the values are for the product itself or with its packaging, and gives
    the source page and a confidence.
  - `parseSpecLookup` keeps only positive, sane numbers and http(s) links.
  - The pages the search used are returned as well. Each call is logged in
    `ai_calls` with `task = spec_lookup` against the key used.
  - On a product's page (サイズ・重量) the button shows what was found. A
    person ticks the values to keep; they are saved through
    `set_product_weight` / `set_product_size` with source `web`, the page,
    and the note "AIで調べた値（要確認）".
  - Up to 10 products per request; the app sends one at a time.
- Google Search through Gemini has its own limits on the free tier and is
  billed on a paid key, which is why it can have a key of its own.
- **Deploy:** `import-plan` must be deployed for the lookup and the per-use
  keys to work (`supabase functions deploy import-plan --project-ref
  vjunicsfobglmncjucbb`). Until then the DB and the screens are ready, but
  the button answers with an error.

## 0142 — prices on the shipment slip; bulk price setting

- **Data:**
  - `shipment_lines.price_snapshot jsonb` keeps {cost, list, sell} as they
    were when the shipment was made. A later price change does not move an
    old slip.
  - `unit_price` / `amount` (already there) hold the 出荷単価 and its amount.
- **`product_cost(product_id)`:** 原価 is the price book term in force
  (`unit_price`, or `list_price × discount_rate`). Without one, it is the last
  purchase order price. Null when there is neither.
- **`outbound_stock`** also returns `cost_price`, `list_price` (定価) and
  `sell_price` (販売価格 = `products.price`).
- **`outbound_create`:**
  - Each line may carry `unit_price` and `price_snapshot`.
  - It stores the amount (`round(price × qty)`) and returns `total`.
  - `proposal.price_columns` records which prices the slip shows, and
    `proposal.pricing` records how they were set.
- **`outbound_sheet`** returns `price_columns`. Each line carries
  `unit_price`, `amount` and the cost, list and sell prices, taken from the
  snapshot first, else from the current values.
- **App (出庫の提案):**
  - A 価格 section picks the base column: 原価, 定価, 販売価格, or 今の出荷単価
    (the price after a rate, so steps can be stacked).
  - It then sets the price by one of three methods:
    - 掛け率: base × rate;
    - ％: base ± percent;
    - 式: an Excel-like formula. It knows 原価・定価・販売価格・出荷単価・基準;
      ROUND / ROUNDUP / ROUNDDOWN(x, digits); CEILING / FLOOR(x, step);
      MIN / MAX / ABS; `15%`; × ÷; full-width digits.
  - Rounding is to 0.01, 1, 10 or 100 yen, down, nearest or up.
  - The setting applies to the lines going out, or to every product shown.
    A product without the base value (no 原価, say) is left as it is and
    counted in the message.
  - Each line shows 原価・定価・販売価格 and a ¥ field for its price. A price
    under 原価 is flagged, and the total amount is shown.
  - Chips choose which prices the slip shows (原価・定価・販売価格・出荷単価).
    The Excel adds those columns in a fixed order, plus 金額. 金額 is at
    出荷単価 when that is shown, else at the first price shown, with a total.
  - A shipment downloaded later uses the columns saved with it. Older
    shipments that have a unit price show 単価.
- Tests:
  - The pricing parser and rounding (`test/features/outbound/pricing_test.dart`).
  - The sheet columns, and the screen from rate to formula to creation
    (`outbound_test.dart`).
  - DB create/sheet, checked in a rolled-back transaction.

## 商品ライブラリー: which warehouse, and two at once (app only)

- No migration is needed. `list_products` already returns each product's
  stock per warehouse (`product_stock_json`, 0120), covering the warehouses
  the person may see.
- **The chosen warehouse is always visible.** A tinted band at the top of the
  list says 「表示中の倉庫: …」. It has:
  - a chip for 全倉庫 and one for each warehouse (stopped ones marked 停止中);
  - a 全商品 / 在庫あり / 在庫なし filter that tests that warehouse's stock;
  - a count of 在庫あり N品目・合計 M個 among the products shown.
- **Each card shows its stock** for the chosen warehouse (在庫 · 引当 · 出荷可能),
  or 「この倉庫に在庫なし」. For 全倉庫 it shows the total and the warehouses
  it is in. This brings back what 0125 had taken off the list, now that the
  library is where stock is looked at.
- **Two panes:** the 2画面 button in the app bar (shown when there are two
  or more warehouses) splits the list.
  - The panes are side by side from 720 px wide, else one above the other.
  - Each has its own warehouse and stock filter. Search, the other filters,
    the list/photo view and selection are shared.
  - The first split shows the first two warehouses when one pane was on
    全倉庫. Either pane can still be set to 全倉庫.
  - Panes are numbered 1 and 2, each in its own colour.
- The choices last for the session (`libraryPaneWarehouseProvider`,
  `libraryPaneStockProvider`, `librarySplitProvider`).
- Tests are in `test/features/product/product_list_screen_test.dart`:
  - the band, chips and per-warehouse stock filter;
  - side by side, and stacked on a narrow screen;
  - no split with one warehouse.

## Small fixes: bulk-select button, automatic warehouse codes, copy buttons (app only)

- **商品ライブラリー:**
  - 「選択して一括操作」 is now a small icon in the app bar (`lc-start`). It
    no longer sits mid-screen.
  - Each pane's warehouse band and its count line run full width from the
    left.
- **倉庫を追加:**
  - The code may be left blank (「倉庫コード（空欄で自動）」). The code it will
    get is shown below the field and changes as the name is typed.
  - The code comes from the name's letters and digits ("Kobe DC" → KOBE-DC).
    Without any, it is the next free WH01, WH02…
  - It never repeats a code the overview lists.
  - If the server says the code is taken (a warehouse this person cannot
    see), the next one is tried, up to three times.
  - A code typed by hand is kept as typed. The `warehouses` function still
    receives a code, so nothing needs deploying.
- **Copying:**
  - Every text could already be selected (`SelectableApp`).
  - A one-click copy button (`core/ui/copy_text.dart`: `CopyButton`,
    `CopyableText`, `copyToClipboard`) now sits next to:
    - the JAN and 品番 under a product's name;
    - every value in 基本情報 and the names by language;
    - each barcode;
    - every value on a price book item;
    - a shipment's weight, carrier and tracking number;
    - the JAN on each library card.
  - A copy says 「…」をコピーしました. Blank values have no button.

## 0143 — 仕入先から: supplier cards, purchase history, the next order; one warehouse choice; downloads on the web

- **The library follows the warehouse picker.** The first pane of
  商品ライブラリー is the app's own warehouse (`activeWarehouseIdProvider`).
  - Choosing a warehouse at the top right shows it in the list, and choosing
    in the list moves the picker. 全倉庫 is the picker's 「すべての倉庫」.
  - The second pane, when split, keeps a warehouse of its own.
- **Downloads on the web.** The `file_picker` in use (8.3.x) has no
  `saveFile` in the browser, so every 「ダウンロード」 there failed: the
  import history's 元のファイル, the shipment and stock Excel files, CSV
  exports and アップロード履歴.
  - `core/export/save_bytes.dart` now saves every file. In the browser it
    downloads a blob through a hidden link (`package:web`); elsewhere it opens
    the save dialog. Each file gets the right MIME type.
  - The files themselves were stored correctly; checked in storage.
- **`supplier_purchase_lines(supplier)`** (internal) puts purchases from three
  places into one shape: product, JAN, name, quantity, unit price, date,
  source and reference.
  - **Sent orders.** Drafts, rejected and cancelled orders are not counted.
    An order with a delivery booked against it counts once, as the delivery.
  - **Deliveries and invoices read in.** The quantity is what was received,
    else what was planned.
  - **Files put through 商品マスタ → stock** (0138) that reached stock.
- **`supplier_cards(search)`** returns each supplier (not customers, not
  stopped ones). For each it gives:
  - products bought or with a name on file;
  - purchases, units and amount;
  - the last purchase date;
  - the three products bought most.
- **`supplier_purchase_history(supplier, warehouse)`** returns the supplier's
  details and totals, plus every product, most often bought first.
  - Each product has the supplier's own name and code for it, times bought,
    the total, the average, the last quantity and price, and the first and
    last dates.
  - It also has the average days between purchases and the next date due,
    plus stock in the chosen warehouse (or every warehouse allowed).
  - It ends with the last 50 purchases.
  - Products with only a name on file for the supplier are listed as never
    bought.
- **App:**
  - 仕入先商品名 opens on supplier cards (仕入先ごと), and the old names list
    is the other view (商品名の一覧). Search also matches what is bought.
  - A card opens 仕入先 with two tabs: よく仕入れる商品 and 仕入れの履歴. The
    first tab starts with the supplier's contacts, which can be copied.
  - Everything bought before comes ticked, with last time's quantity. The
    quantity can be switched to the average or blank.
  - Quick choices: すべて選ぶ, 次回目安を過ぎたものだけ, 選択解除. A product
    past its next date is shown in red.
  - 入荷希望リストを作る saves a 入荷希望リスト (0140) for this supplier
    with the chosen products, quantities and the supplier's own names and
    codes. It then opens the list to adjust and download as Excel.
- **Also fixed:** an empty 入荷希望リスト no longer breaks its layout (an
  empty state inside a sliver list).
- Tests:
  - `supplier_history_test.dart`: cards, detail, history, the next order,
    and a supplier with nothing yet;
  - the picker sync in `product_list_screen_test.dart`;
  - `save_bytes_test.dart`.
  - The DB functions were checked against the live data: one supplier,
    9 products, 4,100 units.

## AI reading re-checked with the new key; AI failures said plainly (functions only)

- **Deployed:** `import-plan` (v22) and `ocr-delivery-note` (v14) now run the
  code in main. They had last been deployed on 2026-10-04/05.
  - The old functions did not read the keys kept in 管理 → AI設定 (0137,
    0141). They used the server's `GEMINI_API_KEY`, whose prepaid credits
    were used up, so every call failed with 402. In `ai_calls` those calls
    have no `key_id`.
  - The deployed copies are the same code with comments removed (esbuild).
    The reader's tests were run on that copy before deploying.
- **The key added** (「ganki AITELIN WMS」, id 5) is the one in use for reading.
  With no lookup key of its own, it is used for サイズ・重量 too.
  - The key's text was checked as clean (no spaces).
  - It could not be called from here: the database has no outbound HTTP, and
    the functions need a signed-in user. 管理 → AI設定 → 接続テスト confirms
    it.
- **AI failures are no longer hidden.**
  - `document_reader.ts` keeps each failed AI call of a request: no_key,
    auth, quota, network, overload or bad_request.
    `resetAiFailures()` starts a request and `aiFailure()` returns the most
    serious.
  - A column mapping that fell back to the dictionary used to leave
    「商品名がありません」 on every line, with no sign that the AI had failed.
  - `import-plan` returns `ai_failure` with the reading. When nothing could
    be read, its 422 carries the AI's own error, which the app turns into
    「AIの残高…」.
  - In ファイルから商品・在庫登録, `ai_unavailable` is the first stop
    reason. It says which kind of failure it was and what to do: switch key,
    add credits, check the key, or retry.
- Tests:
  - Deno: an AI failure is kept, then cleared (50 pass).
  - Flutter: `ai_unavailable` comes first, is read from the answer, and is
    gone once the lines are checked by hand (958 pass).

## Menu without repeats; unfinished parts checked again (app; `inspections` redeployed)

- **The menu no longer offers the same work twice.** `FeatureEntry.inMenu`
  (default true) leaves an entry out of the sidebar and the dashboard tiles.
  The entry keeps its screen, route and permission rule, and is opened from
  the screen it belongs to with `FeatureLinkButton` / `FeatureLinkChips`
  (`home/presentation/feature_link.dart`). A link shows only to a user the
  entry's own permission rule lets in.
- Left out of the menu, and where each is now:
  - 一括検品, 検品待ち在庫 → buttons in 検品.
  - ウェーブピッキング → a button in ピッキング.
  - 出荷先 → a button in 出庫の提案 (it was already chosen and added there).
  - 書類の差異 → a button in 例外対応.
  - 予約・引当, 補充提案 → buttons in 受注残・発注.
  - 在庫整合性チェック → a button in 在庫調整.
  - 未紐付けJANコード → a button in 商品ライブラリー (and the dashboard chart,
    as before).
  - AIの稼働状況, AIレビュー → buttons in AI設定.
  - サプライチェーン: 仕入先比較, 原価構成, ルート, シミュレーション, リスク,
    ボトルネック, 履歴 → chips on the サプライチェーン dashboard, which is now
    the group's only menu item.
  - コネクタ → not linked anywhere. It is still the 0012 skeleton: a
    registration records intent and no adapter runs. Its URL still works.
- **Kept, though they look alike:** 入荷希望リスト (an Excel for a supplier)
  and 発注 (the order itself); アップロード履歴 (every kept file) and the
  import history inside ファイルから商品・在庫登録; 仕入先商品名 (cards per
  supplier) and 取引先 (the partner record).
- **Deployed:** `inspections` (v5). The running copy dated from 2026-09-18
  and did not return `stock_effect`, so closing an inspection could not say
  how much was released to OK and how much was held (0068). The other
  functions were checked against their last commits and are current.
- Still unfinished: コネクタ (above); the new AI key is untested until
  管理 → AI設定 → 接続テスト is pressed.
- Tests: the catalog leaves these entries out yet keeps them openable; a
  link opens its screen, and none shows without the permission (962 pass).

## Excel export from 価格台帳 and 商品ライブラリー (app only)

- Both screens have an Excel button in the app bar (`ExcelExportMenu`,
  `core/ui/excel_export_menu.dart`) with two choices:
  - 表示中のN件: what the search and filters show now.
  - 全件: everything, fetched again without the search.
- 価格台帳 (`price_book/data/price_book_export.dart`): a row per supplier's
  terms, cheapest first within an item (仕入先, 支店・倉庫, their name and
  code, price, list price, 掛率, 入数, 最低発注数, dates), then stock, whether
  it is in 商品ライブラリー and the file it came from. An item with no terms
  has one row.
- 商品ライブラリー (`product/data/product_export.dart`): a product a row
  with codes, names, maker, category, prices, state, the main supplier's
  terms, weight and size, the stock in total, and a column per warehouse.
  表示中 is the first pane (the warehouse chosen at the top right).
- JAN codes stay text. Files are named 価格台帳_絞り込み_YYYYMMDD.xlsx,
  商品ライブラリー_全件_YYYYMMDD.xlsx and so on.
- Tests: both sheets' rows and columns; each screen saves the shown rows or
  all of them (966 pass).

## 仕入先商品名 is a tab of 商品ライブラリー (app only)

- 商品ライブラリー has a third tab, 仕入先別, after 商品一覧 and アラート. It
  is the old 仕入先商品名 screen: supplier cards (0143), or each supplier's
  names for our products, with one search box for both.
- The menu entry is gone (`inMenu: false`). `/supplier-product-names` still
  opens the same view on its own screen.
- `SupplierProductNamesView` is the view; `SupplierProductNamesScreen` is
  only its Scaffold.
- Tests: the tab shows the cards and its search narrows them (967 pass).

## One way in for files: products through 価格台帳, stock on its own (0144)

- **Products from files go through 価格台帳 only.** 商品ライブラリー →
  新規登録 → ファイルから登録 now reads the file into 価格台帳 (a supplier is
  optional), then opens the choice of items to register. The direct
  file → library path (`ImportTarget.library`) is no longer offered from the
  app; its code stays.
- **The 0138 two-stage import (ファイルから商品・在庫登録) is no longer
  started.** Its menu entry is gone and 新規登録 no longer offers it. Its
  history stays, at `/master-stock-import` and from the new screen's
  取込履歴 button: an import left at 商品マスタ登録済み can still have its
  stock put in, and every original can still be downloaded. No row was
  removed.
- **Stock from a file is its own function: ファイルから在庫登録**
  (`stock_import/`, menu 商品, permission `inventory.adjust`).
  - A sheet (Excel or UTF-8 CSV/TSV) with JANコード and 数量 headings in one
    of its top ten rows; other columns are ignored. Read in the app, without
    AI. A blank sheet to fill in can be downloaded.
  - A warehouse is chosen (the one at the top right by default), and a mode:
    今の在庫に足す (add) or 在庫をこの数にする (set; the difference is booked
    as a correction).
  - The same JAN twice is one line, summed. Rows with no readable JAN or
    quantity are listed and left out. JANs 商品ライブラリー does not have are
    listed and left out, with a button to read a file into 価格台帳 and look
    them up again.
  - 在庫に反映 asks first, then calls `stock_file_import`.
- **DB 0144** (additive):
  - `stock_file_import(warehouse, mode, lines, file name, type)` books each
    line through `master_import_post` (stock movement and adjustment, as in
    0138). The batch is kept in `master_imports` with source `stock_file` and
    its lines in `master_import_lines`. It is audited as
    `inventory.stock_file_imported`. Unknown JANs come back as `skipped`.
  - `stock_file_import_attach` keeps the original with the import.
  - A storage policy lets `inventory.adjust` upload to `master-import-files`.
  - Checked in a transaction that was rolled back, with nothing written: add
    5, then set to 2 (−3), an unknown JAN skipped, the file attached.
- 取込履歴 shows a stock file as 「在庫ファイル: N商品・増減 X個」. Its
  button starts ファイルから在庫登録.
- Tests (973 pass):
  - Reading: headings under a title, full-width digits, 1,200, duplicates
    summed, bad rows listed, Excel and quoted CSV.
  - The screen: set mode into the chosen warehouse, unknown JANs left out,
    the file kept, nothing without the permission.
  - The history row; 新規登録 goes through 価格台帳.

## Stock files add to what is there; the JAN decides; stock over time as charts (0145)

- **A stock file adds to the stock there is.** In ファイルから在庫登録 each
  line shows 「現在庫 40 ＋ 15 ＝ 55」 for the chosen warehouse. The
  confirmation gives the total before and after.
  - 今の在庫に足す stays the default.
  - 在庫をこの数にする shows a warning every time it is chosen, and each line
    reads 「現在庫 4 → 10（+6）」.
  - The screen also opens from 商品ライブラリー (a button in the app bar).
- **The JAN decides whose stock it is, not the name in the file.**
  - Lines are matched to 商品ライブラリー by JAN and shown under the
    product's own name. A different name in the file appears as
    「ファイルでの表記: …」.
  - The same JAN on several rows is one line, its quantities summed (as
    before).
  - A JAN the library does not have but 価格台帳 does can be registered from
    the screen under the price book's name (`price_book_to_products`, needs
    product.manage). It is then added like the rest.
  - Reading a product file into 価格台帳 already kept an existing item's
    name when its JAN matched (0128). The file's own name goes to that
    supplier's term (their_name).
- **Stock over time (BI), DB 0145, read-only:**
  - `stock_movement_method` names how each stock movement came about:
    - file_stock: ファイルから在庫登録
    - file_master: ファイルから商品・在庫登録
    - receipt: 入荷・検品
    - adjust: 手動修正・棚卸
    - ship: 出荷
    - transfer: 倉庫間移動
    - other
  - `product_stock_history(product, warehouse, days)` returns a product's
    changes, each with when, how, which file (`master_imports.original_name`)
    and which warehouse. It also gives the stock at the start of the period
    and now.
  - `library_stock_inflow(warehouse, days)` returns units in and out per day
    and method, and each file that changed stock: when, which file, how,
    products, units and by whom.
  - Checked against the live data: import #3 gave 9 products and 4,106
    units, matching its movements.
- **Charts** (`core/ui/time_line_chart.dart`, drawn in Flutter):
  - Hairline grid, 2px lines, names at the line ends, and a crosshair whose
    readout lists every series at the nearest date (hover or tap).
  - Colors are four fixed slots (blue, orange, aqua, yellow), validated for
    colour-blind separation in light and dark. Two light steps are under 3:1
    on white, so every chart has labels and a table.
  - 商品詳細 → 在庫の推移:
    - A stepped line of the stock, with an orange dot where a file added to
      it.
    - Under it, every change, newest first: ±quantity, how, file, warehouse,
      and the stock after.
    - Periods: 30, 90 and 365 days.
  - 商品ライブラリー → 在庫の推移 (fourth tab), for the first pane's
    warehouse:
    - Units added in the period by how: ファイル取込, 入荷・検品,
      手動修正・棚卸, その他.
    - Their running totals as stepped lines.
    - A table of every file that changed stock.
- Tests (979 pass):
  - Stock import: add math, set warning and math, a different name in the
    file, rows summed, registering from 価格台帳.
  - History: levels from the period start to today, running totals per
    method.
  - Charts: the product card (dot, table, readout, period), the library view
    (totals, series, files).

## Suppliers in 価格台帳; one way to register products (app only)

- **What suppliers call our products is in 価格台帳**, where their terms are.
  - Each supplier's row on an item card now carries the supplier's own name
    and code: 「仕入先A 「テストペン アオ」 TP-B ¥80」. The search already
    matched them (0128).
  - 価格台帳's view switch is now 一覧 / 写真 / 仕入先別. 仕入先別 is the
    supplier cards (0143): what is bought from each, how often, and the next
    order. It also lists each supplier's names, one by one.
- **商品ライブラリー loses the 仕入先別 tab** added in 4e87d7c. Its tabs are
  商品一覧 / アラート / 在庫の推移.
- **新規登録 no longer has ファイルから登録.** Product files are read in
  価格台帳 only. 新規登録 offers 価格台帳から取り込む (choose from what was
  read) and 手で1件.
- Unchanged: Excel export of everything or the filtered rows, from both
  screens (f12118d).
- Tests (981 pass): the supplier view of 価格台帳 with its search; the
  library has no supplier tab and no file option; the supplier's own name
  on a term row.

## ファイルから在庫登録 reads PDFs and pictures too (app only)

- **What is read where:**
  - Excel (.xlsx/.xlsm) and CSV/TSV are read in the app, by their JANコード
    and 数量 headings.
  - PDFs (text or scanned), photos (jpg, png, webp, heic), old .xls, and a
    sheet whose headings are not found go to the AI.
  - The AI reading is the same one 0138 used (`import-plan` with
    `dry_run=1`): nothing is booked, and the file is kept as evidence.
  - `stockSheetFromRead` turns what it read into stock lines. JANs are
    normalized and checked, the same JAN is summed, and a line the reader
    flagged (its two readings disagreed, the check digit failed…) is marked
    要確認.
- **What the AI read is checked before anything goes in.**
  - A banner says the file was read by the AI and how many lines to check.
  - A 要確認 line carries a red ?.
  - Tapping any line opens its quantity to correct, or 「この行を外す」.
  - The current-stock arithmetic (現在庫 ＋ ファイル ＝ 反映後) and the
    confirmation are as before.
  - The original PDF or picture is kept with the import.
- When the AI cannot be used (no credit, a refused key, no key, no
  connection), the screen says which, as 0138's import did. When it reads
  nothing, it says to copy the lines into the blank sheet.
- Fixed while testing: the quantity dialog now owns its text field, so the
  field is not freed while the dialog is still closing.
- Tests (984 pass): the AI lines as a stock sheet; a PDF read, a doubtful
  line corrected from 100 to 10, another left out, the corrected line sent
  and the PDF kept; the reason shown when the AI is out of credit.

## A stock file lands whole; its reading set beside the original (DB 0146)

- **Products the library lacks are registered before their stock goes in.**
  In ファイルから在庫登録, the 「商品ライブラリーにない商品」 card has a
  checkbox, on by default for whoever has product.manage: 「これらも商品
  ライブラリーに登録して在庫に入れる」.
  - A JAN that 価格台帳 has is registered under its name there.
  - Any other JAN the file names is first read into 価格台帳 (JAN, the file's
    name, its maker and 品番 when the sheet or the AI gave them), then
    registered.
  - Then all the stock goes in together. The button counts every line that
    will go in, and the confirmation says how many products are new.
  - Lines with no product name cannot be registered. They are listed and
    left out.
  - Unticked, only what the library already has goes in.
  - Sheets now also read a メーカー and a 品番 column when the file has them.
- **What the file was read as is kept (0146).**
  - `master_imports.read_lines` holds every row as it was read: the file's
    own JAN, name and quantity, maker and 品番, and the reader's flags.
    `read_by` says whether the AI read it or it was read cell by cell.
  - `stock_file_import_note(import, read, read_by, document)` notes it right
    after the import, the way `stock_file_import_attach` keeps the original.
  - `stock_file_import` itself is unchanged: two attempts to replace it with
    a longer signature timed out over the connection and were rolled back,
    so this smaller function does the job instead.
- **読み取り結果 (`/import-view/:id`).** A file opened beside what was made
  of it.
  - Left, the original: the PDF's pages (pdf.js through `printing`), the
    picture, or the sheet's cells with their row numbers.
  - Right, every row as read: what the file says, the reader's doubts in
    words, a quantity corrected by hand (「ファイルの 105 から 15 に直して
    反映」), and what became of it. Either 「→ テストペン 青: 在庫 40 → 55
    （+15）」 or why it was not put in: no JAN, no quantity, not in the
    library, left out by hand, or added to the row above with the same JAN.
  - Totals at the top: rows, put in, not put in, to check.
  - Side by side on a wide screen, tabs on a narrow one.
  - Opened from 取込履歴 (every row with a file) and from the finished
    import: 「読み取り結果を見る」. On the web, 「別ウィンドウで開く」 opens it
    in a window of its own, without the sidebar, to keep beside the app.
  - An import from before 0146 shows only the lines that went in.
- Tests (991 pass):
  - The whole file lands: a library product, a price-book product and a new
    one; the new one read into 価格台帳 with its maker; both registered; all
    three put in; the reading noted.
  - Unticked, only the library's.
  - Each row's fate.
  - The viewer side by side and as tabs.

## A stock file is checked in full before it goes in (DB 0147)

- **The reader keeps within the time limit.**
  - A long PDF used to run past the function's 150 s limit, and the app only
    saw the timeout.
  - The extraction now has a 125 s budget (`READ_BUDGET_MS`, `withinTime`).
  - The checking pass runs only when at least 15 s are left. When it is
    skipped or fails, every line is flagged 「未確認」 (`not_verified`)
    instead of failing the whole reading.
  - A timeout reaches the app as 「ファイルが大きく時間内に読み切れません…」,
    with the advice to split the file or use the review sheet below.
- **The prompt names what was being missed.**
  - Rows that are only a branch, an office, a person in charge, a note or a
    page number are not line items.
  - Every page's lines are returned.
  - A JAN printed under the name, or on another row of the same item, belongs
    to that item's line.
- **Every row read is shown.**
  - 「在庫に入る行」 lists each line that will go in, with its calculation:
    在庫 → 反映後.
  - 「入らない行」 lists each line left out and why.
  - 「商品ではない行」 lists rows with no JAN and no quantity. These are
    ignored, not counted as errors.
  - A quantity of 100,000 or more is marked as too large.
- **確認用Excel (the review sheet).**
  - 「確認用Excelをダウンロード」 saves every row with these columns: the
    file's row, JAN, name, maker, 品番, quantity, what will happen, the AI's
    doubts, and what the AI read.
  - The JAN and quantity cells that need a look are yellow.
  - Corrected and uploaded again, it is read cell by cell.
  - A row whose JAN or quantity differs from what the AI read is marked
    `human_corrected`. The reading keeps both values, so the viewer shows
    「AIは … と読みました → … に直しました」. Misreadings can then be
    counted.
  - A file the AI cannot read at all can be typed into the same sheet (or the
    stock template) and uploaded.
- **Nothing goes in without a final check.**
  - 「内容を確認しました」 must be ticked before 在庫に反映 is enabled.
  - Picking another file, or changing a line, unticks it.
- **Duplicates are caught (0147).**
  - `master_imports.file_fingerprint` (CRC-32 and length of the bytes) and
    `lines_fingerprint` (CRC-32 of the sorted `JAN=quantity` list) are
    recorded after each import by `stock_file_import_fingerprint`.
  - Before applying, `stock_file_import_duplicates` returns earlier imports
    that are not undone and have the same file or the same lines.
  - The app shows them and asks before adding again. In add mode, putting the
    same file in twice would double the stock.
- **A file import can be undone (0147).**
  - `stock_file_import_undo(import)` checks every line first. If any product
    has already gone below what the file added, it refuses and names it.
  - Otherwise it posts reverse CORRECTION movements, then marks the import
    `undone_at` / `cancelled` and audits `inventory.stock_file_undone`.
  - In 読み取り結果, 「この取込を取り消す」 is offered to whoever has
    inventory.adjust. 取込履歴 shows 「取り消し済み」.
  - Tried in a rolled-back transaction: a duplicate was found, the undo
    brought the stock back to 0, and a second undo after the stock had moved
    was refused.
- **Limits.**
  - The AI does not learn by itself from day to day. Readings improve through
    the prompt rules, the supplier's 書式メモ and column aliases, and the
    recorded corrections, which show where it goes wrong.
- Tests (994 Flutter, 51 Deno pass):
  - Apply is disabled until the check is ticked.
  - The duplicate dialog.
  - Every row is shown, including non-items and implausible quantities.
  - The review sheet round trip finds the corrections.
  - The timeout message.
  - The viewer shows corrections and undo.
  - The reader gives up by name when it runs out of time.

## Every text on screen can be selected, in the browser too

- **What was wrong.** Text in the app shell's scrolling areas could not be
  selected with a mouse drag in the browser: the content of every screen
  and the sidebar. Only text outside them (screen titles, the breadcrumb)
  could be, and the browser's own selection lit up only on links.
  - Selection reads one area in a single order. When a press lands outside
    a scrolling list and to its right, Flutter treats it as "after all of
    that list" (`_ScrollableSelectionContainerDelegate`). So the sidebar,
    which runs past the bottom of the window, took every press in the
    content beside it. The caret went to its last item, 「表記の事前学習」,
    and the drag selected nothing.
  - Found by driving a web build in Chromium with a debug hook on the
    paragraphs. Widget tests do not show it.
- **Fix: one selection area per column (`SelectablePane`).**
  - The sidebar and the content are each their own area.
  - So are the side-by-side panes: 読み取り結果 (the original and the
    reading), 商品ライブラリー split view, and the SC simulation.
  - A drag selects what is under the mouse, and Ctrl+A takes the column's
    text (in the content: the open screen).
- **Hidden tabs are no longer selectable.** A tab kept alive behind the
  open one lies in the same place. Its text used to join drags and Ctrl+A.
  - Each tab now reports to the real registrar only while it is in front,
    and to one that takes nothing in otherwise.
  - It is always the same widget, so switching tabs keeps its state.
- Tests (996 pass):
  - A drag beside a long column copies the text under the mouse.
  - Ctrl+A on the picking tab copies the picking screen, not the
    dashboard behind it or the menu. This test fails without the fix.

## A stock file kept for seven years, checked in by an inspector (DB 0148)

- **Filed under the document's date.** Each stock-file import carries
  `document_date` and where it came from (`document_date_source`):
  1. `content`: what the file prints. For a PDF or picture this is the AI's
     `header.doc_date`. For a sheet it is the top rows: a cell naming
     発行日・作成日・請求日・納品日・日付 with the date in it or just after
     it (an Excel serial number counts), else the first date there. Accepted
     forms: 2026年8月19日, 2026/8/19, 2026-08-19, 令和8年8月19日.
  2. `uploaded`: today. It can be changed by hand (`manual`) before it goes
     in and afterwards.
  - The file's own creation date (a PDF's /CreationDate, a workbook's
    dcterms:created) is not used. It says when the file was saved, not the
    document's date, and was dropped at the user's request.
  - Only dates from 2000 up to a month ahead are taken.
- **取込カレンダー (`stock_file_calendar`).**
  - A month grid (Sunday first) with the count on each day, a mark where
    something waits for inspection and where something is unpaid.
  - Year and month to move back through the seven years, and 今日.
  - A day lists its files with warehouse, state, paid or not, and the memo;
    a file opens its 読み取り結果.
  - Opened from ファイルから在庫登録's app bar.
- **Payment and memo (`stock_file_import_update`).** 仕入先へ振り込み済み
  (`paid`, `paid_at`, `paid_by`) and 備考 (`note`, up to 4000 characters).
  They are set on the import screen before it goes in, and changed in
  読み取り結果 at any time by whoever has inventory.adjust. 取込履歴 shows
  the date, paid or not, and the memo.
- **Added stock waits for inspection.**
  - 今の在庫に足す no longer books stock. `stock_file_stage` keeps the lines
    with status `awaiting_inspection` (検品待ち); nothing moves.
  - 在庫をこの数にする (a count correction) still goes in at once.
  - 取込の検品 (`stock_inspection`, new menu entry under 現場作業;
    inspection.confirm or inventory.adjust) lists the files waiting.
  - Per file, each line shows the file's quantity and a field for what was
    counted. Ticking can be done by hand, by すべて選ぶ, or by scanning a JAN
    (an unknown JAN is said so).
  - 検品完了 says how many units go in and the difference from the file,
    then `stock_file_inspect` books what was counted (reason OTHER, 「在庫
    ファイル取込 #N を検品して追加」), noting who and when on each line.
  - When no line is left the import becomes `stock_done`. A line already
    checked in is not booked twice.
  - A waiting file can be taken back (取り消し); only the lines checked in
    are reversed.
  - The duplicate check counts waiting files too.
- **商品ライブラリー shows the two apart (`stock_pending_inspection`).**
  - Under each product's stock: 「未検品 +500」.
  - In the warehouse band: 「未検品 2商品・600個（在庫と合わせて 640個）」.
  - Both are per warehouse. Waiting units are never added into the stock
    figures.
- **読み取り結果 as a sheet, not the app again.**
  - 別ウィンドウで開く opened the WMS a second time. It is replaced by
    「Excel形式で別タブに開く」: a new browser tab (opened in the click, so
    it is not blocked) showing the reading as a spreadsheet. That means
    column letters, row numbers, a header that stays put, the cells to
    check in yellow, and light/dark.
  - 「Excelでダウンロード」 saves the same as .xlsx:
    `読み取り結果_<id>_<file>.xlsx`, with the import's date, warehouse,
    state, payment and memo above the rows.
  - Where a tab cannot be opened, the file is saved instead.
- **Seven years, then deleted.**
  - `stock_file_expired` (service role only) lists stock-file imports whose
    date is more than seven years back, with their files.
  - purge-expired (edge function, verify_jwt off) deletes the files through
    the Storage API first, then the import (its lines go with it) and the
    kept copies no other import refers to. It writes an audit entry.
  - An import whose files could not all be deleted is kept for the next run.
  - The stock it moved stays in the ledger: today's stock does not change.
  - pg_cron (now enabled, with pg_net) calls it every day at 03:17 JST with a
    random secret kept only in the vault (`purge_expired_secret`, checked by
    `purge_secret_matches`).
  - Tried: a wrong secret is refused (401); a dry run answers nothing due.
  - A `stock_file_purge` SQL function was planned, but the MCP connection
    hangs on any statement that deletes, so the edge function does it
    through PostgREST instead.
- Tried in a rolled-back transaction:
  - Staging leaves the stock at 0 and lists 500 waiting.
  - The date, payment and memo save, and the calendar finds the import.
  - Inspecting 498 makes the stock 498 and the import done, with nothing
    left waiting. A second check-in is refused.
  - Taking back a waiting file moves nothing.
  - An eight-year-old import is listed as expired and this year's is not.
- Tests (1013 Flutter, 56 Deno pass):
  - Dates from the AI, the sheet and today (never the file's own), and the
    kept-until day.
  - Pending stock by warehouse.
  - The sheet page escapes text.
  - Staging with the date, payment and memo; a count correction is not
    staged.
  - The inspection screen: scan, count, difference, check in, and no
    permission.
  - The calendar.
  - 読み取り結果: waiting lines, notes, and the Excel.
  - The library's 未検品 breakdown.
  - Purge: files first, a failed file keeps its import, a shared copy stays,
    dry run, secret.

## The library on one line on a PC; stock as figures; weights in bulk (edge only)

- 商品ライブラリー: once the card is at least 1100 px wide (`wideProductRow`),
  each product is one row. Name, attributes (`ProductFacts(oneLine)`), stock
  and the menu sit side by side, so more products fit on a screen. A
  narrower screen keeps the card.
- 本 and 個: no product converts between them.
  - The uoms table has no 本, and every product counts stock in its base
    unit, 個.
  - `product.unit` '本' is the unit text copied from the supplier's file. One
    本 is one 個.
  - The detail's 単位 row now says so (`pdUnitEquals`) whenever the two words
    differ.
- 商品詳細 in-stock figures: with 「すべての倉庫」 chosen, the warehouse card
  only says "倉庫を選ぶと設定できます", so no number showed.
  - A stock card (`_StockCard`) now sits under the header. It shows the total
    and each warehouse, with what still waits for inspection beside each.
  - `PendingInspection.byWarehouse` supplies the waiting figures.
- Looking up weight and size with AI:
  - Both keys answer 429 to Google-search grounding on every model tried.
    That is the free tier's limit. Plain generation works.
  - Key 6 is now the lookup key (`ai_key_use('spec_lookup', 6)`). Reading
    files keeps key 5.
  - `lookupSpecs` searches the web with the lookup key first, then the
    general key. A key out of quota is skipped for the rest of the run.
  - When no key can search, the AI estimates from what it knows instead:
    `mode: 'estimate'`, no source URL, confidence at most 0.5. The answer
    says `search_unavailable`.
  - The sheet shows an estimate unticked under a warning. It explains that
    web search needs a key with billing enabled, and names the key used.
  - A saved estimate is recorded as manual, with a note saying so.
- 重さをまとめて調べる: a new button in the library's app bar, for managers.
  - It covers every product in use that has no weight, five per call.
  - Only a weight found on the web with confidence of at least 0.7 comes
    ticked. Nothing saves until 保存 is pressed.
  - The run stops on quota, authentication or a missing key.
  - Saving also fills the size when the product has none.
- Deployed: import-plan v24.
- Tests (1018 Flutter, 60 Deno pass):
  - The key order, a quota key skipped, the estimate fallback, and stopping
    on authentication failure.
  - The sheet with estimates and with quota.
  - The bulk screen: what comes ticked, and saving.
  - The detail's stock card and the 本 = 1個 line.
  - The library's one-line row.

## Stock counted in 本 (DB 0149)

- 0149 adds the unit 本 (code `HON`, a count).
- A new product now takes its base unit from its file's unit text
  (`products.unit`) when that text names a counting unit: 本, 個, 箱, 枚 and
  so on. Anything else, or no text, stays 個 as before.
- The existing products were moved by hand at the user's request, not by
  the migration (moving them is a data decision):
  - All 11 products went from 個 to 本, the two without unit text included.
    Their `product_uoms` base row was moved as well.
  - Each move is in the audit log as `product.base_uom_changed`, with the
    reason.
  - 1本 = 1個, so no quantity changed. A rolled-back rehearsal showed the
    names and `stock_levels` the same before and after.
  - `set_product_base_uom` refuses this for products with movements,
    because a different unit would change what the counts mean. With a
    factor of 1 they mean the same, so the move was done directly.
- App:
  - `uomName` knows `HON` (本 / pc / 支).
  - The library's totals use the unit every shown product shares
    (`sharedUnitName`), otherwise 個.
  - 補充 now shows the unit's name, not its code.
- Tests (1020 Flutter pass): the unit's names, the shared unit, and 補充.

## A smaller 取込カレンダー; stock files on 検品 too (app only)

- 取込カレンダー:
  - The grid stretched to the full width, so on a PC each day was about
    240 px and the month ran off the screen.
  - The calendar is now at most 480 px wide (`calendarMaxWidth`), with
    smaller day cells.
  - From 900 px wide (`calendarSideBySide`) the month's files sit beside
    the calendar. Narrower, they sit below it.
- 検品: files registered for inspection (0148) are listed at the top
  (`StockFileWaiting`), for the warehouse in view.
  - It shows the first three, each opening its lines to count, plus a link
    to 取込の検品 when there are more.
  - It shows under the 全て and 未検品 filters.
- Checked against the database, rolled back: staging a file lists it in
  `stock_file_awaiting` and `stock_pending_inspection`, and stock stays the
  same until it is inspected.
- Import #13 is in stock without inspection because it was taken in before
  0148 added the inspection step. It is not on the list, and that is
  expected.
- Tests (1022 Flutter pass):
  - The calendar fits a 1600×800 screen with the list beside it, and sits
    above the list on a phone.
  - 検品 lists the waiting file for its own warehouse only.

## Reading with the cheapest model that reads right (edge only)

- Compared on a made-up invoice (`_shared/testdata/ai_bench`), clean and
  blurred, with the same prompt and schema as `readDocument`:
  - 2.5 Flash-Lite is no longer served to new keys (404).
  - 3.1 Flash-Lite read every JAN, count, unit and price right. It left out
    the date, the registration number, the subtotal and the tax, and put
    each line's amount in `upstream_code`.
  - 3.5 Flash-Lite misread a code (TP-07B as TP-078) and took the row
    number for `upstream_code`.
  - 3.8 Flash (the old default) read everything right, but thinks too: about
    700 tokens more per call.
- The fix was the schema, not a bigger model:
  - Every header field and each line's `quantity` and `amount` are now
    required, and each may be null (`nullable`).
  - With that, 3.1 Flash-Lite read both pictures exactly as 3.8 Flash did.
- `DEFAULT_MODEL` is now `gemini-3.1-flash-lite`. A key's own model (AI
  settings) or `GEMINI_MODEL` still wins.
- Cost per reading (two calls: read, then check; about 2,000 tokens in and
  700 out each):
  - 3.1 Flash-Lite: about $0.003, roughly ¥0.5.
  - 3.8 Flash with its thinking: roughly ten times that.
- Deployed: import-plan v25 and ocr-delivery-note v15.
  - Each deploy is a one-line entry that imports the function from this
    repository at a pinned commit (`raw.githubusercontent.com/.../5c431af/...`).
    Supabase bundles it at deploy time, so nothing is fetched at run time.
  - This avoids pasting the whole reader into the deploy. To update, push,
    then deploy the same line with the new commit.
  - A function named `import-plan-canary` tried this first. It now only
    answers 410 and can be deleted in the dashboard.
- Tests (61 Deno pass): the schema asks for every field, each nullable, and
  lists stay lists.

## A purchase ledger's (明細) columns, read and kept (DB 0150)

- A ledger row has: 発注日, 入荷日, 番号, 仕入先, メーカー, 品番, JAN, 数量,
  定価(税抜), 単価(税抜), 単価(税込), 金額, 注番.
- A reading kept only JAN, 商品名, メーカー, 品番 and 数量 per row (0146).
  Prices, amounts, dates and 注番 were read but then dropped.
- 0150 adds five fields: `serial`, `supplier`, `unit_price_tax`,
  `delivery_date` and `order_number`.
  - It also teaches headings for them, and the Chinese headings such a
    ledger uses for the fields we already had: 下单时间, 到货时间, 编号,
    供货商, 品牌, 零售价（税拔）, 单价（税前）, 单价（税入）, 合计, 注番.
- Reader (edge):
  - The AI is asked for each of these per line, plus `order_date`, which it
    was never asked for before.
  - A sheet reads them by heading.
  - `keep_rows=1` returns each row as it is, not summed by JAN. ファイルから
    在庫登録 asks for it, and stock still sums by JAN in the app.
- App:
  - `ReadRow.ledger` (`LedgerFields`) keeps the columns in the import's
    reading. No DB change was needed: `read_lines` is jsonb.
  - A sheet read in the app knows the same headings, Chinese too.
    `ジャパンコード` now counts as the JAN column, so such a ledger no longer
    goes to the AI.
  - 読み取り結果 shows them under each row. Its page and Excel put the
    ledger's columns first, in the ledger's order.
  - 単価(税込) is taken as written, else 単価(税抜) × (1 + the line's tax,
    10% when none).
  - 仕入先 is the line's own, else the document's.
- 品名と品番の分け方が不一致 (`split_disagree`):
  - It is raised when the AI's split of a 品名・品番 cell differs from a
    simple rule's.
  - On invoices that print only a maker and a 品番 ("9A ｺｸﾖ ﾗ-N205B",
    "ﾊﾟｲﾛｯﾄ BIL80EFSULB"), the rule took the leading "9A" for the 品番, or the
    maker for the name. So every line was flagged.
  - `splitDisagrees` now raises it only for a real alternative: a different
    品番 of 4 characters or more, or two different real names.
- Checked on an uploaded ledger, locally (not committed): 710 rows read,
  every column kept. The rows with no JAN are listed as before.
- Deployed: import-plan v26 and ocr-delivery-note v16, from commit d9aed9c.
  0150 is applied: 5 fields and 24 new headings.
- A reading taken before this keeps only what it had. Its file must be read
  again to get the new columns.
- Tests (1025 Flutter, 63 Deno pass):
  - The ledger's Chinese headings and five fields, in Deno and in the app.
  - The split check on the invoice's own cells.
  - 税込 worked out.
  - A row's columns kept through `read_lines`.
  - The export's column order.
  - The reading asking for separate rows.

## One product's 在庫の推移 in the library (app only)

- Each product's ⋮ menu has 在庫の推移を見る, for everyone who can see the
  library: viewers now get a menu with just that item.
  - It opens the library's 在庫の推移 tab on that product
    (`libraryStockProductProvider`).
- The tab's top (`LibraryInflowView.header`) is a search by 商品名, JAN, 品番
  or メーカー. Once a product is chosen, it shows that product's own chart and
  every change (`ProductStockChartCard`, as on its detail), in the warehouse
  chosen above.
  - With a product chosen, the tab shows that product alone. Its units still
    waiting for inspection are noted, since they are not stock yet.
    全体に戻る brings back the library's figures, with the search above.
- Both use the same period chips.
- Tests (1026 Flutter pass):
  - The menu opens the tab on the product, with its chart and changes.
  - Back to all, and another product chosen by its 品番.
  - A viewer's menu holds only this.

## A reading checked in a table beside the original, then counted (app only)

- ファイルから在庫登録, after the AI has read a PDF, scan or photo, opens
  読み取り結果の確認 (`ReadingCheckScreen`) first.
  - On a PC the original sits on the left and the table on the right. On a
    narrow screen they are two tabs.
  - The table has a row per line: JAN, 商品名, メーカー, 品番 and 数量, plus
    the ledger columns (0150) the file had. すべての列を表示 shows the rest.
  - Every cell can be edited. A row can be left out or brought back, and a
    row can be added.
  - The foot shows the totals: rows, quantity and amount.
- Colours, with a key on the screen:
  - Yellow: a cell the reader doubted (`doubtfulCells`, from its flags),
    until it is changed; or a row where 数量 × 単価 is not 金額
    (`amountMismatch`, within a yen or 0.5%).
  - Blue: a cell a person changed.
  - Both are set colours that read the same in light and dark. The theme's
    tertiary and secondary containers were the same grey in dark mode.
- 内容は正しい・次へ returns every row:
  - Each is marked `human_checked`, plus `human_corrected` if changed, or
    `human_removed` if left out.
  - Where the JAN or quantity changed, the AI's value stays beside it.
  - The stock is then worked out from that, as before.
- What a person checked is no longer in doubt, in `stockSheetFromRead` and
  in 読み取り結果. A row left out is kept in the reading but not taken.
- Until the table is checked, the stock step is not shown; a card asks for
  the check. 表で確かめる・直す reopens the table at any time.
- 元のファイルを見る, beside 記入用のExcel, shows the chosen file. The
  確認用Excel button now sits next to it.
  - `OriginalFileView` is shared with 読み取り結果. Its PDF pages are drawn
    once, not on every keystroke beside them.
- Tests (1032 Flutter pass):
  - The table opens first, its doubts and amount check shown.
  - Corrected, a row left out, then counted; the reading kept as left.
  - Nothing counted before the check; reopened, with a row added.
  - On a PC, side by side, with only the columns the file had.
  - The original shown from the new button.

## Documents read with the accurate model again; daily AI limits (DB 0151)

- With 3.1 Flash-Lite for everything, PDFs lost their JANs.
  - A made-up invoice laid out like the real one: 商品名・品番 holds a maker
    and a 品番, and the JAN is in 備考 (`testdata/ai_bench/invoice_bikou`).
  - Flash-Lite returned no JAN and no 品番 on any line. The nullable schema
    lets it leave what it does not see.
  - 3.8 Flash read all four JANs, the 品番 and 序番.
- 0151, in `ai_settings`:
  - `document_model` (default gemini-3.8-flash): for `extract` and
    `verify`, the reading of a PDF, scan or photo.
  - `light_model` (default gemini-3.1-flash-lite): for the rest (headings,
    splits, lookups).
  - `daily_limit` (300 calls) and `daily_document_limit` (50 documents,
    counted by `extract` only). Null means no limit. A day is Japan's day.
  - `ai_usage_today()` counts calls that reached Google. `ai_policy()` is
    for the service role. `get_ai_settings` now includes them, and
    `set_ai_limits` sets them (ai.review or user.manage, audited).
- Reader (edge):
  - `aiModelFor(task, key, policy)`: the setting for the task, else the
    key's model, else `GEMINI_MODEL`, else `DEFAULT_MODEL`.
  - `limitReached` runs before every call, `gemini` and `geminiSearch`
    alike. Over a limit, the call is not sent: it is logged with error kind
    `limit` and fails as an `AiError` of that kind.
  - The policy is read at most every 20 s and counted on in between.
- App:
  - AI設定 has モデルと1日の上限: both models, both limits, and today's use.
  - The `limit` error is named in the reading, the weight lookup and AI稼働状況.
- The original disappeared on the second view: in a browser, `Printing.raster`
  hands the PDF bytes to pdf.js, which takes them for its own.
  - The file held for the import was left empty. That also put the copy
    kept with the import (`keepFile`) at risk.
  - `_PdfPages` now draws from a copy.
- Deployed: import-plan v27 and ocr-delivery-note v17, from 6c57e6b.
- Tests (1034 Flutter, 64 Deno pass):
  - Model by task, and the limits.
  - The AI設定 section loads and saves.

## The maker is not the product name; 50 AI calls a day (DB 0152)

- Of the four reference files, three print no product name:
  - an invoice with メーカー and 項目 (= 品番) columns;
  - an invoice whose 商品名・品番 cell holds a short code, a maker and a
    品番 ("9A ｺｸﾖ ﾗ-N205B");
  - the 明细 ledger, with 品牌 and 品番.
  The fourth prints maker／name／品番 ("三菱鉛筆／ジェットストリーム…／SXRL7.15").
- The reading put the maker in 品名, with メーカー empty.
  - `MAKER_ONLY_RULE`, in both the extract and check prompts: such a cell's
    maker goes to `maker` (full-width), its 品番 to `product_code`, and
    `product_name` is null; the short code in front is neither.
  - `settleMakerName` does the same after the reading:
    - A name that is only the maker (with the 品番, and a short code in
      front) is cleared.
    - A single word without digits, from a cell that held the 品番, is
      taken as the maker.
    - A real name, or a single word with no 品番 in its cell, stays.
- On the made-up 備考 invoice, 3.8 Flash with the rule read maker テスト /
  サンプル, no name, the 品番 and every JAN. No split warning was raised.
- App: a line with no name registers its product under its 品番
  (`StockFileLine.registerName`), as the library's own products are named.
- 0152: the daily AI call limit starts at 50 (it was 300); documents stay at
  50. A document read is two calls.
- Deployed: import-plan v28 and ocr-delivery-note v18, from d24e234.
- Tests (1035 Flutter, 65 Deno pass):
  - The maker settled on the invoices' own cells; a real name kept.
  - A line with no name registered under its 品番.

## メーカー（品名） in one column; a reading looked back at; the trial cleared

- 読み取り結果の確認: メーカー and 品名 share one column, メーカー（品名）.
  - Most invoices print no name, and the empty 品名 column took the most
    room.
  - A name, when there is one, follows the maker in （）. On editing, the text
    is split back (`splitMakerAndName`: what is in （） or () at the end is the
    name).
  - A doubt about the maker or the name marks that column.
- 読み取り結果 has 表で見る: the same table, read only (`readOnly`), beside the
  original.
  - It shows the rows as they were left: corrections in blue (the AI's JAN or
    quantity kept beside them), rows left out struck through, and no
    leftover doubts on rows a person checked.
- What an import keeps, for looking back:
  - its rows as checked (`read_lines`, with the person's marks and the AI's
    values);
  - the original file (master-import-files);
  - the reading's evidence copy (`import_documents`);
  - the filing date, payment, memo and fingerprints.
- The trial's records were cleared on 2026-10-27, as asked: imports, their
  lines and files, and all stock.
  - Backups first: `backup_20261027_master_imports`, `…_master_import_lines`,
    `…_import_documents`, `…_stock_movements`, `…_stock_levels`,
    `…_stock_units`, `…_stock_adjustments` (RLS on, no policies).
  - Deleted by a one-off edge function, `reset-trial-data`, guarded by the
    purge secret. MCP SQL cannot delete. It now answers 410 and can be
    removed in the dashboard.
  - Removed:
    - 7 imports, 43 import lines and 7 files;
    - 21 stock movements, 21 adjustments, 9 stock units and 9 stock levels;
    - 6 reading evidence rows (purpose library or plan).
  - Kept: the 32 products, the price book and its 3 documents. The price
    book's files are shared with those readings.
- Tests (1038 Flutter pass):
  - The combined column, and split back on edit.
  - The read-only table, opened from 読み取り結果.

## The check table fits, scrolls visibly, and works out 金額 (app only)

- 金額 was cut off at the pane's edge.
  - The table did scroll sideways, but with no bar on a PC nothing said so.
  - It now has an always-shown horizontal scrollbar (`rc-across`). Shift +
    wheel, or dragging the bar, scrolls it.
  - 単価 and 金額 come right after 数量. The columns are narrower, and the
    table takes 7/10 of the width beside the original.
- Changing 数量 or 単価 sets 金額 to 数量 × 単価 (`recalcAmount`), to the
  hundredth, whole yen kept whole. 金額 can still be typed by hand.
- The 品名 column in the user's screenshot was the build before the merged
  メーカー（品名） column; a pull and restart shows the current one.
- Tests (1039 Flutter pass): 金額 follows both, the totals with it, and the
  bar is shown.

## 在庫に入れる行 as a table (app only)

- After the check, the lines going in are a table on a PC
  (`_GoingInTable`, from 900 px): doubt, 商品, JAN, メーカー, 品番, 現在庫,
  増減, 反映後 and 備考.
  - 備考 holds: new product, the file's own name for it, rows summed, a
    quantity too large.
  - In add mode 増減 is ＋数量; in set mode it is the difference.
  - A row still opens its quantity, to change it or leave the line out. The
    bar sideways is always shown.
- A phone keeps the list, with 現在庫 ＋ 数量 ＝ 反映後.
- Tests (1040 Flutter pass): the table's cells on a PC, the list on a phone.

## 0153–0154: JAN catalogs (a maker's catalog to check a JAN against)

- `jan_catalogs` / `jan_catalog_entries`: a catalog registered by its viewer URL
  (mediapress iCata, e.g. the Pilot 総合カタログ), and every JAN read from its
  pages with what is printed before it (the 品番 or its end: MAB-F, L（ブルー）),
  the whole line and the page. Read by product.view; written only by the
  `jan-catalog` edge function (service role). Products and the price book are
  not touched.
- `jan-catalog` (verify_jwt=false; a signed-in product.manage user, or the
  database's job with the shared secret): `GET` the list, `POST /sync {url}`
  reads every page a search for 49/45 finds and replaces the catalog's JANs,
  `POST /refresh` reads every catalog again, `DELETE /:id`. Only a
  `*.mediapress-net.com` host is fetched from.
- `jan_catalog_lookup(jans[])`: per JAN, found (page, hint, a URL opening the
  viewer at that page) or not, and `covered` — whether any catalog has a JAN
  with the same first 7 digits (the maker's GS1 prefix). Not found but covered
  means the maker's own catalog does not list it: perhaps misread.
- App: 商品ライブラリ → JANカタログ (list, add by URL, read again, delete). The
  reading check table (and the read-only look back) has a カタログ照合 column
  beside the JAN: p.30 MAB-F (a click opens the page), カタログに無し in yellow
  with the JAN cell marked, or — for a maker with no catalog.
- 0154: pg_cron `jan-catalog-refresh`, the 2nd of each month 04:23 JST.
- First read (2026-10-27): LOOK UP2026/2027 パイロット総合カタログ, 306 pages,
  3,066 JANs (3,026 under 4902505).

## 0155: catalog weights, PDF catalogs, and the AI's weights kept apart

- `jan_catalog_entries.weight_g / weight_text / weight_basis` (product,
  package, pack). The parser places a printed weight (「●重量：11.5g／パック」,
  or 「55×15×191mm/20g」 under a 「…/重量」 heading; a carton's 「物流…」 never)
  on its JANs by layout: JANs one under another in one place are one group,
  and a page's weights sit either above their groups (Pilot) or below
  (Tombow) — whichever places more. A tie that disagrees, or a weight two
  groups would take, places nothing.
- PDF catalogs (`jan_catalogs.kind = 'pdf'`, keyed by the file's SHA-256):
  the browser reads the text with pdf.js (the one `printing` loads) and sends
  runs `[x, y, w, text]` ten pages at a time to `jan-catalog/pdf/pages`;
  `pdf/start` clears what the file had, `pdf/finish` counts. The optional URL
  makes page links (`url#page=N`). Not read again monthly.
- `jan_weight_lookups`: what the AI (lookup_spec, web search) found for a JAN
  with no catalog weight — its own table. `jan_weight_save` (product.manage)
  keeps it.
- A product's weight (`products.unit_weight_g`) by rule, in
  `apply_jan_weights` (after every catalog read and AI save) and the
  `products_fill_jan_weight` trigger (a JAN set or changed): a person's
  (manual / measured) is never replaced; the catalog's (new source
  `catalog`) replaces the AI's; the AI's (`web`, found on a page,
  confidence ≥ 0.7, not a guess) only where there is nothing.
- `jan_lookup(jans[])` = `jan_catalog_lookup` plus the weight as it stands
  and where it came from (manual/measured, catalog, ai).
- App: the check table gains 重量 (catalog / 登録済み / AI / 推定); for
  product.manage, JANs with no weight are sent to the AI five at a time,
  stopping at its daily limit. JANカタログ gains PDFのカタログ.
- 2026-10-27: Tombow 総合 2026-2027 852 JANs (637 with a weight),
  オリジナル文具 vol3 2. Its エコロジー and ギフト catalogs print no JAN.

## 0156: one unit's weight × quantity, in a shipment

- A weight is always ONE unit as counted in a quantity: one pen; for a JAN
  that is itself a pack (a refill pack), the pack. The catalog reader drops
  a weight printed for several together (箱, ダース, ケース, 入数, N本入) —
  the count is not always there to divide by — and the AI lookup prompt
  asks for one unit, dividing only when the count is printed, else null.
- `unit_weight_of(product, jan)`: the product's own, else the catalog's for
  the JAN, else the AI's (trusted only), with where it came from.
- `shipment_weight_estimate` uses it for lines and cartons, and each line
  carries `weight_source / weight_basis / weight_text`. The shipping card
  gains 内訳（数量 × 1単位の重さ）: 12 × 11.5 g = 138 g · カタログ.

## 0157: a catalog read 40 pages at a time

- One run reading a whole catalog hit the function's compute limit
  (WORKER_RESOURCE_LIMIT at 373 and 920 pages). `jan_catalogs.next_page` is
  how far a read has got; `jan-catalog/sync` only sets it to 0, and
  `jan-catalog/step` reads the next 40 pages of one waiting catalog (from 0:
  its entries cleared first). The app loops /step with a progress bar; the
  `jan-catalog-step` job (every 2 minutes, only when one is waiting) finishes
  a read a closed tab left. The monthly job now just sets next_page = 0.
- The scheduler's secret is checked twice: a cold start's first database
  call failed it once in three.
- 0158: the job steps every waiting catalog at once, each by its id
  (entries are upserted, a JAN already added let go, so two steps of one
  catalog cannot clash).
- JANs are taken only as catalogs print them (13 digits, 2-5-6, 7-6,
  1-6-6): a looser pattern made JANs of runs of short codes in the Lion
  catalog (498-33 498-34 …), which prints almost none and was removed.

## 0159: catalogs from a meclib library (Kobe Ecole)

- Kind `meclib`: a book at `https://<site>.meclib.jp/<book>/book/` (Kobe
  Ecole's maker catalog library has some 90: ゼブラ, 三菱鉛筆, ぺんてる,
  コクヨ, キングジム …). Its `data/txtsearch.txt` (a line a page, digits run
  together) says which pages have a JAN's digits; those pages are read from
  the book's own page PDFs (`pdf/0001.pdf`, offered when book.txt `pdf[0]`
  is 1) with unpdf on the server, 12 at a step, and placed by the same
  parser as the others. A book that offers no PDF is not read
  (jan_catalog_no_pdf). A JAN's link opens the book at its page
  (`index.html#target/page_no=N`). The monthly refresh and the stepping
  job take meclib books too.
- mergeEntries asks for what a catalog has 150 JANs at a time: a step's few
  hundred JANs made too long a URL once.
- Reading a meclib book from its page PDFs on the server did not work: pdf.js
  ran past the function's 2 s of CPU (and its Japanese fonts want CMaps).
  So a meclib book is read whole, in one call, from its search text
  (`data/txtsearch.txt`, offered when book.txt `txtsearch[0]` is 1). There
  digits run together, so a JAN is taken standing alone with a good check
  digit, or inside a run of digits only with a maker prefix the book shows
  standing alone at least twice. No weights from it: without positions a
  weight cannot be put to its JAN (the AI lookup fills those).
- A book that prints only a JAN's end and says what goes before it
  (「下6ケタ…前に4904085をつけて」, 「上7ケタ(4902580)は省略」, 「JAN(共通
  457116336)下4桁」) has its runs of ends split and taken only when every
  end makes a JAN with a good check digit (three or more, or two just after
  the word JAN). About 20 of Ecole's books have no text at all (pictures
  only) and give nothing; 11 have no search text (404).

## 0160: 参照資料 — the catalogs and sites referred to, kept by 年度

- `reference_sources`: one per catalog (`jan_catalog_id`, kept as null when
  the catalog is deleted, so its history stays) and one per site a person
  adds (`url`). `reference_snapshots`: a copy as it was, in its 年度 (April
  to March, Japan time; `jp_fiscal_year`, set by a trigger), with its files
  in the private bucket `reference-archive` (read by product.view, written
  by the jan-catalog function only).
- A catalog leaves a copy each time it has been read (`entries.json`: every
  JAN with what was printed beside it, its weight and basis, its page and
  the text around it; and a meclib book's `text.txt`) — only when something
  changed (`content_hash`); else `last_checked_at`. `POST /reference/backfill`
  made the first copies.
- A site (`POST /reference {url, title, maker, note}`, http(s) on a public
  name only, up to 25 MB) is kept as it is: a PDF as `page.pdf`; a page as
  `page.html` (UTF-8, with a `<base>` so it still shows) and `text.txt`.
  Saved again on the 2nd of each month (`reference-sites-refresh`) or with
  「今の内容を保存」; `DELETE /reference/:id` removes a site and its copies.
  A page is not rendered to a PDF on the server (no browser there): its
  HTML and text are kept; a table opens in a tab, and the browser's 印刷 →
  PDFに保存 makes the PDF.
- App: JANカタログ gains a 参照資料 tab: a chip per 年度, each source's copies
  in it, a catalog's JAN list as a table in a new tab or as Excel, a site's
  saved page, text or PDF, the page as it is now.

## Product library: columns sized by hand; 品名未登録

- On a PC the library has a heading over its columns (商品名, JAN, 品番,
  サイズ・重量, 在庫, 単位など, 単価); a column's right edge is dragged to
  widen or narrow it (double-click: its default; the icon at the end: all
  back). The widths are kept in this browser (localStorage,
  `wms.productLibrary.columns`). When they do not fit, the name gives way
  first, then every column in proportion, so heading and rows line up.
- A product registered from a file with no 品名 had its 品番 as its name
  (StockFileLine.registerName); the list now says メーカー（品名未登録） there
  instead of repeating the 品番.
- 在庫なし on 2026-10-28: the trial data was cleared on 10-27 at the user's
  request (imports, stock, 検品待ち; backups in backup_20261027_*: 8,206 on
  hand, 43 lines awaiting inspection). Nothing had been shipped.

## 0163: the 品番 names the item; headings judged by the AI (no migration)

- 品名 and 商品名 were the same field (products.name / price_book_items.name).
  The detail screens also showed it as a 品名 row under 基本情報, beside
  the 品番. Many items were registered with no name, so the 品番 stood in
  as the name and showed twice. Now:
  - The library has no name column. Its first column, 品番, shows the
    maker and the 品番. A 商品名 that says more than the 品番
    (ジェットストリームライトタッチ0.7赤替) sits under it, small; one that only
    repeats the 品番 is not shown. Column widths moved to
    `wms.productLibrary.columns.v2`.
  - The product detail and 価格台帳 detail have no 品名 row: the 商品名 is
    the title above. A 基本名 (the part a name is built from, 0118) is
    shown only when it is a part of its own, as 「基本名（名前の部品）」.
  - The 価格台帳 list is headed by the 品番, with the 商品名 under it.
  - A reading preview shows 商品名 only when it differs from the 品番.
  - The edit dialog has 商品名 and no separate 品名 field.
  - The field library says 商品名 for product_name.
  No data was changed: names stay as they were, and each supplier's own
  name and code stay in supplier_product_names.
- Headings judged by the AI: a stock sheet read on the device finds its
  JAN and 数量 with its own word lists, then sends the headings it does not
  know (商品名称, メーカー品番, …) and up to six rows to `import-plan`
  `{mode: "map_columns", headers, samples}`.
  - `mapColumns` (document_reader) takes the headings learned for the
    company and the shared ones first (`column_alias_map`), then asks the
    AI (`aiColumns`, which looks at the values too) about the rest.
  - The sheet is read again with the answer. A judged heading fills only a
    column the app left empty.
  - 「列見出しの判断」 lists each heading → field (AIが判定 / この商社で学習済み
    / …), and names the ones a stock reading does not keep (規格, 入数).
  - Without an answer, the sheet stands as read. Nothing is kept.
  - Sheets with no JAN and 数量 headings, PDFs and photos were already read
    by the server, where the AI judges every column.

## 0164: 商品名 as the market knows it; removing products is the system administrator's

- The library has its 商品名 column again, beside the maker and 品番.
  - A product whose only name is its 品番 (or JAN) says 未登録 there.
  - A name the AI found is marked with a small icon (its page in the
    tooltip).
- 商品名をAIで調べる (library, product.manage): every product named only by
  its 品番 is looked up on the web by its JAN, 品番 and maker
  (`import-plan` `lookup_names`, `lookupMarketNames`).
  - Lookups run five at a time, with the lookup key first, then the
    reading key.
  - Names are never answered from the AI's memory: without web search
    there is no name.
- Answers are kept per JAN in `jan_name_lookups` (`jan_name_save`).
  - An answer without a name is kept too, so the JAN is not asked again.
  - A name is taken (confidence ≥ 0.6) only onto products lacking one:
    their 基本名 is empty or the 品番/JAN, and they were not named by hand.
  - It is taken as the 基本名, so the product's name format builds the name
    as usual, marked `base_name_source = 'ai'`.
  - 価格台帳 lines whose name is only their 品番 take it too.
  - A person changing the 基本名 (or naming by hand) clears the mark.
- A product registered later with a JAN already looked up is named at once
  (`products_a_fill_jan_name`, before the name is rendered).
- 在庫の取り込み: the products just registered with no name of their own are
  looked up meanwhile, and the result is said on the done card.
- 在庫の取り込み, the lines going in (after the person's check):
  - The column is 商品名, never the 品番. It shows the library's name, else
    the one the web gave, else the file's; blank when none is known.
  - Under it is the catalog page the JAN is on (カタログ名 p.N, a link), or
    the web page the name came from.
  - Names and catalog pages are looked up only once what was read is
    checked: at once for a sheet read here, after 表で確かめる・直す for a
    file read by the AI. The lookup runs meanwhile.
  - The catalogs come first, then names asked before (`jan_name_lookups`),
    then the web for the rest.
  - The products are registered under the name found. A line with none
    keeps its 品番 as the name, and the library says 未登録; that JAN is not
    asked again.
- The Japanese UI says 商品名 where it said 品名 (検索・並べ替え・読み取り).
  The printed shipping slips keep their 品名 heading.
- AI key for name lookups: the key used for sizes and weights, key 5
  (free tier). Its web searches succeeded on 10-29; if its search quota
  runs out, a paid key is added in AI設定.
- Removing products: `product.delete` is now the system administrator's only
  (taken from the company administrator).
  - The library shows 「選択して削除」, which chooses every product shown;
    unticking one leaves it out (said in the bar).
  - The removal is confirmed by typing 削除; products in use stay (0126).
- 2026-10-29: all 31 products were removed at the user's request, to start
  the trial again. None was in use.
  - Backups are in backup_20261029_*: products, product_names, product_uoms,
    product_barcodes, supplier_product_names, and the 価格台帳 and purchase
    request links.
  - 価格台帳 (56 lines) is kept; its lines link again by JAN when the
    products are registered.

## 0165: 取込カレンダー by the day taken in; one table to look back; メーカー and 商品名 apart

- `stock_file_calendar` shows an import on the day it was taken in as well
  as on its document's date.
  - Before, it showed only on the document's date, so a 09-01 invoice taken
    in on 10-29 was not on 10-29.
  - Each row says which day it is (`day_kind`: document / imported / both).
  - The list shows both: 取込 2026/10/29 13:13 · 書類の日付 2026/09/01.
- 読み取り結果の確認 has メーカー and 商品名 as two columns. The combined
  「メーカー（品名）」 column is gone.
  - The 商品名 is the name shops show. It is empty when the file gives none:
    never the maker or the 品番.
- 取込履歴 → 読み取り結果を見る opens the same table as when the file came in.
  - The original is beside it, read only, with the catalog and weight
    columns.
  - A last column, 反映, says what became of each row.
  - 取込の詳細（メモ・取り消し） opens the former detail view.

## 0166: 表示名 and 商品名; 商品名 by hand in three languages; a picture from the web

- Two names, said apart:
  - 商品名: the name shops and the maker use (the 基本名, `base_name`).
  - 表示名: built from the 商品名 by the product's format (0111) — the
    product's `name`.
  - The product detail shows the 表示名 beside its picture, and 商品名 as a
    row of its own: 未登録 when it is only the 品番, with the AI mark and
    page when the web gave it.
  - 「商品名の組み立て」 is now 「表示名の組み立て」.
  - The library's 商品名 column shows the 商品名, not the 表示名.
- 商品名（言語別）:
  - Japanese is the 商品名, typed by hand (`set_product_market_name`, which
    clears the AI mark) or looked up on the web again (Webで探す, checked
    before saving).
  - English and Chinese are kept as before (product_names).
  - A blank Japanese 商品名 makes it 未登録 again.
- Names found before registering are marked AI on insert, and the 7
  registered on 10-29 were marked.
- The stock import compares a name with the 品番 as codes (UMR05S.33 =
  UMR05S 33 = full-width).
  - On 10-29, 14 三菱鉛筆 products were left unasked because the 価格台帳's
    name was the 品番 written another way.
  - They show 未登録 and are found with 商品名をAIで調べる.
- A picture from the web: `jan-catalog` `POST /photos`.
  - The page is the one the 商品名 was found on (jan_name_lookups.source_url),
    or a page given. That page's own picture (og:image, twitter:image,
    image_src, JSON-LD) goes into product-images.
  - It is added as the person who asked (`add_product_web_image`:
    product.manage), with `product_images.source_url`.
  - Only products with no picture get one, unless asked again.
  - Run after names are found (library, stock import) and from the product
    (ネットから写真を探す). A person changes or removes it under 写真.
- 引当 explained on the product's stock: set aside for planned shipments and
  picking; 出荷可能 = 在庫 − 引当.

## 0167: marks, filters, a full inspection line, 棚メモ, who entered a plan

- 検品 and 取込の検品 are two screens.
  - 検品 judges received goods (合格・不合格・保留) for deliveries
    received through 納品照合.
  - 取込の検品 counts what 「ファイルから在庫登録」 staged, and only then puts
    it into stock (0148). The files waiting are listed on 検品 too.
- ★ / ⚠ on products: `products.marks`, with `mark_note` for the warning.
  - Set with `set_product_marks` by anyone who handles goods (product.manage,
    inspection, receiving, putaway or stock adjustment); seen by all.
  - On the library rows, the product, 棚メモ and inspection lines.
  - The library filters by ★ / ⚠ and now by 仕入先 too (メーカー was
    there).
- 取込の検品, each line shows:
  - the picture, 商品名 and 表示名, maker, 品番, JAN, attributes, weight,
    ★ / ⚠ with the warning's note, and the shelf notes;
  - on a PC as one row under a heading, on a phone as a card with every
    field.
- 取込の検品, done there as the goods are in hand:
  - add or change pictures (写真 / ネットから), enter the weight (source
    measured), set marks, add a 棚メモ.
- 取込の検品 narrows by words (商品名・JAN・品番・メーカー), maker, ★ / ⚠,
  and all / to check / checked. 「表示中の…をすべて選ぶ」 ticks only those
  shown.
- 棚メモ (`shelf_notes`): free notes on where things were put.
  - A note may have a product (kept by JAN too) and a place; the note itself
    can be bullets.
  - Searched by place, note, 商品名, 品番, JAN or maker.
  - Written by putaway, stock adjustment or product.manage (`save_shelf_note`).
    A note taken off is kept with who and when (`remove_shelf_note` sets
    `removed_at`).
  - Reached from 棚入れ (the 棚メモ button), the product (its section) and the
    inspection line.
- 納品照合: `delivery_plans.created_by` / `created_by_name`.
  - The import passes the caller; a plan made in the database takes
    auth.uid().
  - The list says 入荷予定, the document's date, and 登録 date and time (who).
- Applied in parts:
  - The `delete from` of a first draft asked the database owner for
    approval and timed out twice.
  - Notes are therefore removed by `removed_at`, not deleted, and the file
    says so.

## 0168: 税理士用ファイル — each month's purchases as Excel, with the invoices

- The menu has 税理士用ファイル (in-app; stock adjustment, reports or user
  management may open it). Each month shows:
  - its invoices, count, 税抜, 消費税 and 税込;
  - what to check, when it last changed, and how long it is kept.
- Each month has two downloads: 「Excelをダウンロード」 and 「証拠ファイル一式
  （ZIP）」, the Excel plus every invoice's original in 証拠/, named
  YYYYMMDD_仕入先_取込N.
- Source: `tax_purchases(from, to)`.
  - It covers every 「ファイルから在庫登録」 import not taken back (検品待ち
    included), with its evidence document (0132): supplier, 登録番号, number,
    file and SHA-256.
  - The month is the document's date, else the day it was taken in.
  - Made from the records each time, so an import, a correction or an undo
    shows at once.
- The Excel has four sheets:
  - 請求書一覧: one invoice a row, with 10% and 8% 税抜 and tax, 非課税, totals,
    the document's own total and whether it agrees, paid, evidence name,
    import number, SHA-256, kept until, and notes and doubts in yellow.
  - 明細: each line, with the tax and 税込 for reference.
  - 仕入先別.
  - 説明: how the figures are made.
- How the tax is worked out:
  - 税抜 is as the invoice prices it. A row priced only 税込 is worked back
    by its rate.
  - Tax is worked out once per invoice and rate, rounded down (as 適格請求書
    do).
  - When the invoice has one rate and prints its tax, that tax is used.
  - Rows a person left out do not count. A row with no rate is 10%.
- Checked against the two invoices of 10-29:
  - #18: 614,820 + 61,482 = 676,302.
  - #19: 328,600 + 32,860 = 361,460.
  - Both are the invoices' own totals.
- `import_documents.totals`: the document's own 小計・消費税・合計, kept from
  now on by import-plan, so the Excel says 一致 / 不一致. Earlier documents
  have none (the column is blank).
- Kept 7 years from the document's date, like the imports and their files
  (0148's purge).

## 0169–0170: the invoice's supplier, and what was paid each time

- Why the supplier was missing:
  - import-plan reads the supplier from the invoice (社名・登録番号) and
    keeps it on the evidence document (`import_documents.supplier_id`).
  - The import itself (`master_imports.supplier_id`) was not linked to it.
    So the supplier cards counted nothing (0 purchases), and
    `master_import_detail` returned no supplier for the reading's Excel.
- 0169:
  - `master_imports.supplier_id` is filled from the evidence document: for
    those already in (backfill), and by a trigger on insert or a new
    document.
  - `supplier_purchase_lines_v2`: a stock file counts while it waits for
    inspection too, is dated by the document, and carries the 単価 and 定価
    the invoice printed (`read_lines`, parsed by `money_of`).
  - `supplier_cards` and `supplier_purchase_history` read it. The history's
    products add `last_list_price`, `last_rate` (掛率), `min_price` and
    `max_price`.
  - `master_import_detail` adds `supplier_name`, `registration_number` and
    `doc_number`.
- 0170: each product in a supplier's history lists every purchase (`buys`):
  the day, quantity, 単価, 定価, and the order, delivery or file it came in.
- App:
  - 価格台帳 opens on 仕入先ごと.
  - A supplier's products show 単価 · 定価 · 掛率 · the range paid, and
    「仕入れの記録（N回）」 opens every purchase. A file opens its reading.
    The 仕入れの履歴 tab opens a file's reading too.
  - The reading's Excel / tab heads with 仕入先, 登録番号 and 請求書番号, and
    each row's 仕入先 is the invoice's when the line names none.
  - The 確認用Excel during an import names the supplier (and 登録番号).
  - 税理士用ファイル marks the same invoice taken in twice (same file, or the
    same supplier, number, date and total) as 要確認, naming the first import.
    Checked: #19 and #20 are the same invoice (same SHA-256).

## 0171: 会計 — 支払い, and 振込先 out of the goods lines

- The reader:
  - It no longer takes the 振込先・登録番号 box beside the table for goods
    lines. The AI is told so and reads the 振込先 into the header
    (`payee_*`).
  - `dropNonItemLines` also takes out any line with no JAN whose text is
    only a 振込先, 登録番号, total or remark. Its words fill what the AI
    left (`settlePayee`). PDF text reads it from the page (`payeeFromText`).
  - import-plan keeps it on `import_documents.payee` (v34).
- `delivery_suppliers.bank_account`: the supplier's 振込先, from the first
  invoice that prints one, or written on the payments screen. It is used
  when an invoice prints none.
- `payment_proofs` in the private `payment-proofs` bucket: the transfer's
  proof per import. Taken off by marking (`removed_at`); the file stays.
- `payments_list(from, to, unpaid_only)`: the imports as in
  `tax_purchases`, with the supplier, the 振込先 and its source, who marked
  it paid, and the proofs.
  - Readers: `can_view_purchase_books`.
  - Recording: `can_record_payments` (`inventory.adjust`, as for 支払い済).
- App: a new menu group 会計, holding 支払い and 税理士用ファイル (moved
  from 管理).
  - 支払い lists every unpaid invoice, or a month's, each showing:
    - the supplier, the invoice date and number, and the 税込 amount;
    - the 振込先, with a copy button and the supplier's account to edit;
    - the invoice's original and its reading;
    - 支払い済: the import's own `paid`, so it is the same tick as on
      取込の詳細 and the calendar;
    - the transfer proofs. Adding one marks the payment paid.

## 0172: 会計 → 発注 — each order's way, and the same order twice

- Menu: 会計 sits between 商品 and 現場作業. It holds:
  - 発注, with two tabs:
    - 注文の進み具合・支払い: the payments, each as a timeline;
    - 発注書: the purchase orders.
  - 税理士用ファイル.
  - 支払い keeps its address but is no longer in the menu.
- Each order (an invoice taken into stock) is one vertical line of steps:
  1. ファイルをアップロード (when, who; the original and its reading)
  2. 読み取り内容を人間がチェック (rows checked / rows kept)
  3. 商品ライブラリーに登録 (lines with a product)
  4. AIで商品名・重量を書き込み (lines named, lines weighed)
  5. 検品して在庫に反映 (inspected; stock_done and when)
  6. 振込先・振込金額 (the 振込先, editable or read again by the AI; 税込)
  7. 送金（支払い済） (the import's own `paid`)
  8. 送金完了の記録 (the proofs)
  - Each step shows done / under way / where the order is now.
  - The card says 「今: …」 or すべて完了.
- 振込先 by the AI (import-plan `read_payee`, v35):
  - After a stock registration, once the AI has done the products (商品名,
    photos), the kept invoice is read again for its 振込先 and totals, unless
    the reading already found one.
  - Sheets and PDFs with text are read from their words first.
  - What is found is kept on `import_documents.payee` (and `totals` when
    missing); the supplier's account follows from the first one.
  - The payments screen also asks, once per session, for every unpaid order
    with no 振込先, and has 「AIで振込先を読む」.
- The same order twice: `payments_list.same_as` lists other imports, not
  taken back, with the same file (fingerprint 0147, or the evidence's
  SHA-256), the same lines (JAN × quantity, 0147), or the same supplier,
  invoice number and date.
  - It is a warning on the card, not an exclusion: the same goods are
    ordered again, on another day or the same one.
  - Ticking 支払い済 when such an order is already paid asks first.
  - The import's own check (0147/0148) still asks before the stock goes in.

## 0173 (app): 発注 = the stock file import, with each order's way

- 「ファイルから在庫登録」 is now 「発注」 (cart icon), still under 商品. It has
  two tabs:
  - ファイルを取り込む: the import as before. On top is one bar of the
    order's 8 steps with 「今: …」:
    - before a file: アップロード;
    - after reading: 内容チェック;
    - after the stock: the order's own steps;
    - 「この注文の進み具合・支払いを見る」 opens it in the other tab, first
      and unfolded.
  - 注文の進み具合・支払い: the orders (0172), each folded to its summary
    line and a bar of numbered steps; 「くわしく」 opens the timeline.
- 進行中, the default view, lists every order not through (in stock, paid
  and its proof kept). An order shown there stays for the session once it
  is through, so paying or adding the proof does not close it — the
  inspection may still be going.
  - 月ごと lists every order of the month.
- Each transfer proof can be downloaded again (the button beside it).
- 会計 holds 税理士用ファイル only. The purchase orders (発注書) are out of
  the menu; `/purchase-orders` and `/payments` still open.

## 0173: カレンダー in the menu, and its labels

- `stock_file_calendar` adds `proof_count` (transfer proofs kept, 0171).
  Each import in the calendar's list is labelled:
  - 振込済 / 未払い;
  - 送金記録あり / なし;
  - 検品済（入庫済） / 検品待ち.
- 商品 → カレンダー, right under 価格台帳. The calendar button in 発注 still
  opens it.
- An import opened from the calendar (取込の詳細) shows the order's 8 steps
  and its payment at the top (to those who see the books).
- 商品ライブラリー: 検品待ち beside 全商品・在庫あり・在庫なし — products with
  stock from a file not yet inspected, in the warehouse shown.

## 0174 (app): one 検品

- 検品 and 取込の検品 are one menu entry, 検品. 取込の検品 leaves the menu; its
  address and the buttons to it stay.
- Filter by where it came from: すべて · ファイル取込 · 受領.
  - すべて: files waiting (every one, first), then received goods waiting
    (PENDING), then 検品済み — files checked and in stock, and received
    goods with a result.
  - ファイル取込: the files only, waiting then checked.
  - 受領: the received goods as before, with 未検品・一部合格・不合格・保留・合格
    (those kinds are received goods' only).
- A file opens its lines to count (the 取込の検品 screen) as before; a checked
  one opens its import.
- 検品 is open to inventory.adjust too (as 取込の検品 was).
- `MasterImport.warehouseId` is read from the list.

## 0175–0176: システムの初期化

- To test again from nothing, or before handing the environment over:
  管理 → システムの初期化, for `system.reset` only (system_admin).
  - The screen first shows how much there is of each kind.
  - It runs only after 「初期化」 is typed and confirmed once more.
- `system_reset(confirm, options)` empties, in one transaction:
  - Always: what was done.
    - The stock files and their readings, evidence and transfer proofs.
    - Deliveries, receipts, inspections, invoices, orders, requests,
      shipments, picking, transfers and counts.
    - The stock and its ledger.
  - By choice (defaults):
    - products: 商品ライブラリー and 価格台帳 with all that hangs on them (on).
    - suppliers: the suppliers and what was learned of them (off).
    - lookups: the AI's names and weights by JAN (off).
    - logs: the audit and AI call logs (on).
  - Every table is named; nothing cascades. Identities restart (取込 #1).
  - The reset is written as the first line of the new audit log.
- Never touched: users, roles, permissions, warehouses and their layout,
  the company, AI keys and settings, makers' catalogs, references, the field
  library, units, name formats, print settings, common heading names.
- The `system-reset` function calls it as the caller, then removes the files
  from import-documents, master-import-files, payment-proofs (and
  product-images with the products). It says how many files were removed
  and how many could not be.
- 0176: `system_reset_counts` is read only through `system_reset_preview`.
- Checked inside a transaction rolled back on purpose:
  - Imports, products and the price book went to 0.
  - Suppliers, the AI's lookups and the files stayed (files are the edge
    function's).

## 0177 (app): scan to check in, with the phone's camera

- 取込の検品: 「スキャンしたら入庫まで」, on by default. A JAN scanned, typed
  or read by a hand scanner checks its line in at once, without asking.
  - The count is the file's, or the one typed on the line.
  - Off: a scan only ticks, to check in together at the end (as before).
- A camera button beside the scan field opens the scanner kept open
  (continuous, 2 s duplicate window). Each JAN read is checked in;
  - one not in the file, or already in, is refused with the reason;
  - check-ins go to the server one after another, never two at once.
- The camera is mobile_scanner. It works in the native app and in the
  browser and installed PWA alike (getUserMedia).
  - Needs HTTPS (localhost only on the same machine) and the camera
    permission.
  - On an iPhone, Safari and a home-screen PWA both work on current iOS.
- The top bar on a phone held upright (< 600 px): no brand mark; the text
  size and language move to the menu's foot. The bar no longer overflows at
  400 px.

## 0178 (app): the delivery note in hand, photographed

- 納品書を写して見る (from 検品 and 取込の検品, the photo icon at the top).
  - A note photographed with the camera, or its image or PDF chosen, is read
    by the AI. It is kept as evidence, purpose ocr, each row on its own.
  - It is listed line by line: the good's picture (from 商品ライブラリー),
    商品名, maker, 品番, JAN and the count in large.
  - A JAN not in the library, or a good with no picture, is shown without
    one.
  - A tap marks a line seen, on the screen only. Nothing is booked.
- 取込の検品 → 「検品済みの納品書を読み込む」: the note checked by hand,
  photographed or chosen, is read.
  - Every JAN on it ticks its open line, with the note's count.
  - Lines not on the note stay unticked (counted).
  - JANs not in this import are listed in red; already checked-in ones are
    not strangers.
  - Lines not delivered (未発送) are unticked by hand, then 検品完了 as
    usual (with its confirmation).
  - 「読み取った納品書を写真つきで見る」 opens the same note in the view above.
- `MasterImportRepository.read` takes a `purpose` (library by default).

## 0179: pictures kept per JAN, undo a check-in, inspection notes and calendar

- jan_photos: a picture found on the web for a JAN is kept in product-images
  under jan/<JAN>.<ext>, with the page it came from.
  - The database is asked first: a JAN is looked up on the web once, found
    or not (found = false is noted too), and never again.
  - A JAN whose name was never looked up has no page yet; it is not noted, so
    it is tried once it has one.
  - jan-catalog `POST /photos/jans {jans, look}` (anyone signed in): each
    JAN's kept picture as a link for an hour; at most ten new lookups a call.
  - 「写真を探す」 for a product uses the kept picture first, and keeps what it
    finds for the JAN.
  - 納品書を写して見る shows the kept picture for goods not in the library.
- stock_file_uninspect(import, line): a line checked in by mistake taken back,
  by those who inspect (inspection.confirm or inventory.adjust — an ordinary
  stock role, not only a manager).
  - Its stock is booked back as a correction (修正), the line waits again,
    and a finished import goes back to 検品待ち.
  - Refused (uninspect_below_zero) when the stock already went out and would
    fall below zero.
  - 取込の検品: 「検品を取り消す」 in the ⋯ menu of each checked-in line (not
    a button of its own, so it is not pressed by mistake), with a
    confirmation.
- import_documents.inspection_import_id: the delivery note read on 取込の
  検品 is kept with that import (stock_file_link_inspection_document).
  - 取込の検品 lists 検品時のファイル: a picture is shown in the app, a PDF
    saved; each can be downloaded.
  - ocr documents are visible to those who inspect.
- stock_file_inspection_calendar(from, to): the days lines were checked in
  (Japan time), per import — lines, units, first and last time, by whom, and
  the notes kept.
  - 検品履歴カレンダー (現場作業, and the calendar icon on 検品): stamped by
    the system on each check-in, never typed.
  - Counts are the day's only: an import inspected over several days shows
    on each day with that day's lines.
  - A file opens its inspection narrowed to that day's lines (the
    check-in tools hidden); 「すべての行を表示」 shows them all.
- No foreign keys on the new table and column: システムの初期化 empties
  import_documents and master_imports together.
- system-reset keeps jan/ pictures and jan_photos unless 「AIが調べた商品名・
  重量・写真」 is chosen (0180 counts them with the lookups).
- 税理士用ファイル:
  - zh name 税务师用的文件.
  - 「別タブで見る」 per month: the same sheets as the Excel (請求書一覧・明細・
    仕入先別・説明) in a browser tab, switched along the top, nothing
    downloaded. Where there are no tabs (phone and desktop apps) the Excel
    is saved instead.
  - htmlBook (core/export/html_sheet.dart): several sheets in one page,
    without a script; numbers grouped (48,400).

## 0181: 予定外の入荷 (goods with nothing to import)

- A regular supplier sometimes brings goods with no order and no invoice yet.
  予定外の入荷 (現場作業, inventory.adjust) registers them on the spot:
  - The delivery note that came with them is photographed or chosen; the AI
    reads it (kept as ocr evidence) and every JAN on it is ticked with the
    note's count. The supplier and date are read from it too.
  - With no note, the goods are scanned (one scan, one piece; the camera
    works too).
  - What did not come is unticked; counts are put right; 検品完了 puts them in
    stock at once (unplanned_receipt: staged and checked in, in one go).
  - Products the library lacks are registered first (as 発注 does) by those
    who may; otherwise they are left out, and the confirmation says so.
  - It is 取込 #… (kind unplanned, note_supplier): 検品 (取り消し in ⋯), the
    note kept as 検品時のファイル, 検品履歴カレンダー and 取込カレンダー
    (labelled 予定外の入荷) all apply. Not in 支払い or 税理士用ファイル:
    there is nothing to pay until the invoice comes.
- The invoice that comes later goes in through 発注 as usual:
  - unplanned_open_lines finds what was received and not yet invoiced, by
    JAN and warehouse. 発注 shows it (received / this invoice, the
    difference in red) with 「入庫済みとして紐付ける（在庫は増やさない）」 on.
  - Each invoice line takes the oldest receipt line of its JAN.
    stock_file_cover_lines checks those invoice lines in as received
    (0 added), tied both ways (covered_by_* / invoiced_import_id).
  - A different count is shown, not adjusted: untie and handle the
    difference apart.
  - Tied lines cannot be taken back alone (uninspect_covered /
    uninspect_invoiced), nor the receipt as a whole (undo_invoiced). Undoing
    the invoice frees the receipt again.
  - 検品履歴カレンダー leaves out lines checked in as already received.
- 納品照合 (delivery plans) is out of the menu; its address stays.

## 0182: 予定外の入荷 goes the way 発注 goes

- The screen shows where the receipt is, as 発注 does (今: … and the steps
  アップロード → 内容チェック → 商品登録 → 検品・在庫 → 請求書).
- The note read by the AI opens 読み取り結果の確認 first (beside the note,
  to put right); nothing goes on before it is checked. Goods scanned without
  a note need no table.
- unplanned_register_products: the products the library lacks are made from
  the note by whoever adjusts stock (inventory.adjust), not only product
  managers. A maker not read is 「メーカー未確認」, to put right later.
- unplanned_stage keeps the lines for inspection as 予定外の入荷 (the
  supplier, date and note with it, the reading noted as for 発注) and the
  ordinary 検品 screen opens with every line ticked (tickAll).
- 検品完了 on an unplanned receipt offers to close the unticked lines as not
  delivered (unplanned_close_lines: nothing added, not_delivered) — off by
  default: unticked lines keep waiting unless closing is chosen.
  Every line keeps its checkbox (as everywhere in 検品), and it answers: a
  checked-in line unticked is taken back, a closed line ticked is opened
  again (ticked, for 検品完了) — both asked first. Only lines an invoice ties
  stay fixed. A checked file in 検品 opens this same table (the reading
  beside the file is one button away). A day opened from
  検品履歴カレンダー shows only the lines checked in that day, not those
  closed. A closed line is not shown as checked in: its own filter
  (届いていない), left out of 検品済み, and the status says how many were
  checked in, closed and still waiting. 取り消し (⋯) opens a closed line again. 検品履歴カレンダー
  leaves closed lines out.
- The 検品 screen of an unplanned receipt shows its steps too.
- The lines going to 検品 are listed field by field across (写真・商品名・
  JAN・メーカー・品番・数量・備考), as 発注 lists what goes in.
- unplanned_receipt (0181, registered and checked in at once) is no longer
  used by the app.

## 0183: 予定外の入荷 and its invoice — or none

- 請求書待ち: 予定外の入荷 has a second tab listing every receipt with goods
  checked in that no invoice covers yet (unplanned_awaiting_invoice), oldest
  first, with the days since (red from 30). 発注 → 注文の進み具合・支払い
  says how many wait and opens the tab.
- 請求書なしで完了 (unplanned_settle_without_invoice): a sample, given free,
  the supplier's mistake, returned, or other (with a memo). The stock stays;
  a return is taken back first on the 検品 screen. 請求書待ちに戻す reopens
  it (unplanned_reopen_invoice). Both kept in the audit log.
- One invoice line for several receipts: 発注 matches each invoice line to
  the receipt lines of its JAN, oldest first, as far as its count reaches
  (ペン30 = #7 の20 + #8 の10), and stock_file_cover_lines ties them all.
- A summary invoice with no JAN lines: the receipts are chosen in 請求書待ち
  and the invoice photographed or chosen once (unplanned_invoice_create). It
  becomes 取込 #… of kind invoice (nothing in stock), read by the AI, its
  original kept, its 振込先 read — in 支払い and 税理士用ファイル like any
  invoice. Receipts of different warehouses cannot share one; different
  suppliers are warned about. Undoing it frees the receipts again.

## 0184: メモ — notes per warehouse (in place of 棚入れ in the menu)

- warehouse_memos: a note for one warehouse, on the day it was written
  (Japan time), by whom; changed (who and when kept) or taken away
  (removed_at — not deleted, out of the lists). Every change in the audit
  log.
- warehouse_memos_list(warehouse?, from?, to?, query?): one warehouse's or
  every visible warehouse's notes, of some days and/or holding some words
  (case-insensitive). warehouse_memo_save / warehouse_memo_remove.
- Anyone signed in who may see the warehouse reads and writes its notes.
- メモ (現場作業, where 棚入れ was; for whoever works in a warehouse —
  棚入れ's permission included): the warehouses as chips
  (すべての倉庫 or one), a search box (every day), the month as a calendar
  with each day's count, the day's notes beside it on a PC (below on a
  phone), the words searched for marked; メモを書く, and ⋯ to change or
  take a note away.
- 棚入れ leaves the menu; its address and the links to it (ダッシュボード)
  stay.

## 0185–0186: メモ in two (カレンダー・掲示板), with files

- 0185 warehouse_memos.kind: 'calendar' — on a day chosen by hand
  (memo_date: goods due, the warehouse's plans, how many part-timers came;
  any day, past or to come) — or 'board' — the 掲示板, tied to no day but
  the one it was written. Notes from 0184 are on the board.
  warehouse_memos_search(kind, …) lists the カレンダー's by day (earliest
  first) and the 掲示板's newest first; warehouse_memo_write(id, kind,
  warehouse, body, date) — a calendar note needs its day.
- 0186 files: the private memo-files bucket, a folder per note, put in and
  read by whoever may see the note's warehouse (memo_file_allowed);
  warehouse_memo_files (name, type, size, who, when; taken away with
  removed_at). The search finds file names too.
- メモ screen: tabs カレンダー and 掲示板 (warehouse chips and search above
  both).
  - カレンダー: the month's notes listed at once by day, under a date
    heading; a day narrows them, 「この月のメモをすべて表示」 widens again;
    months ahead open too. メモを書く asks for the day.
  - 掲示板: the board's notes, newest first, with when each was posted.
  - On each note: ファイルを添付 (several at once; also while writing a new
    note); each file opened in a new browser tab as it is (a picture, a
    PDF …), downloaded, or taken away. ⋯ → メモを編集する / 消す.

## 在庫調整: pick the product (app only)

- 在庫調整 opens on 「商品から選ぶ」: the whole product library, each with
  its stock in the warehouse being written to. A search box (name in any
  language, maker, JAN, 品番; full-width letters and digits too; every word
  must match), a maker dropdown and 在庫ありのみ narrow it; 「絞り込みを解除」
  clears them. The same filters narrow 「調整の履歴」.
- Pressing a product opens the adjustment form with that product fixed (no
  JAN to key): its name, maker, JAN and 品番, 現在の在庫 here and 調整後 as
  the quantity is typed. Pressing a history entry opens the same product
  again (a JAN no longer in the library is filled in to be adjusted).
- The 「在庫を調整」 button still opens the form to key or scan a JAN.

## 0187–0188: 仕入れ値の履歴, and 出荷リストで出庫 with the 出庫カレンダー

- 0187 仕入れ値: every time a product was bought, from which supplier, at
  what price (税抜; 税込 from its tax rate, else 10%).
  - receipt: the lines read from stock files (master_imports.read_lines of
    発注 / 予定外の入荷 — not undone, not a summary invoice, not closed as not
    delivered), dated by the document.
  - manual: purchase_price_entries, written by hand on the product
    (purchase_price_record / purchase_price_withdraw — kept, removed_at).
  - outbound (0188): a 出荷リスト's row with its supplier and price — drawn
    on its own, kept out of the averages so one purchase is not counted twice.
  - product_purchase_prices(product): the points, each month's average over
    every supplier (weighted by quantity, with min/max) and each supplier's
    last and average price. Seen by can_view_purchase_prices (report.view,
    inventory.adjust, product.manage, purchase_order.view, user.manage).
- 商品詳細 「仕入れ値の推移」: a line chart — 月平均（全仕入先）, the suppliers
  bought from most (the rest as その他の仕入先), 出荷リストの単価 — then the same
  as tables: 仕入先ごと, 月ごとの平均, 記録 (file, quantity; a hand-written one
  can be withdrawn), and 「仕入れ値を記録」.
- 0188 出荷リストで出庫: the list people already keep (an .xlsx such as the
  明细 sheet, or CSV) read as it is.
  - Every sheet is read; the one with a quantity and a JAN or 品番 is chosen
    (a name such as 明细 / 出荷 decides a tie), its heading row found in the
    first 15 rows. Headings are understood in Japanese, Chinese, English and
    Korean (ジャパンコード, 条形码, 数量, 单价（税前）/（税入）, 零售价, 供货商, 品牌,
    品番, 合计, 注番, 到货时间 …); with no JAN heading, the column whose cells
    are 8 or 13 digits. 「列の割り当て」 changes any column by hand.
  - outbound_match: each row's product by JAN (or another barcode), else by
    品番 — the product's, a supplier's code for it, the 価格台帳's — narrowed
    by maker; its stock in the warehouse, weight and last 仕入れ値.
  - Each row: 出庫できる / 在庫不足 / 未登録のJAN / JANなし / 候補が複数 / 数量なし,
    and what is done: 出庫する (as much as is in stock; the rest recorded as
    short — stock never goes below 0), 記録のみ (kept, no stock moved), 除外.
    The same product on several rows takes from one stock. A product can be
    chosen by hand (「商品を選ぶ」).
  - outbound_file_post: the file kept in the private outbound-files bucket
    (<warehouse>/<file>), each row SHIP-ped with its prices, supplier, 注番,
    the row as read; the same file twice asks first (outbound_duplicate).
    outbound_file_undo puts it back (SHIP_CANCEL) and marks the file undone.
  - 出庫カレンダー: the month's lists by the day shipped; each opens its rows,
    its file in a new browser tab, a download, and 「出庫を取り消す」.
  - product_stock_history (0145) names the list a shipment came from.
- 商品ライブラリー's Excel download also saves 出荷用_….xlsx: the 明细 layout
  (下单时间 … 注番) with 重量（g/個） and 総重量（kg）; 单价（税入）=J×1.1,
  合计=H×K and 総重量=H×N÷1000 are formulas (a quantity changed changes them),
  with a totals row. It reads back through 出荷リストで出庫.

## 0189: 代理出荷 — a shipment kept as a record only

- Goods shipped on someone's behalf, or anything to be written down as
  shipped, that are not in our stock: kept with no stock moved, the products
  need not be in the 商品ライブラリー.
- outbound_files.kind 'stock' (0188) or 'proxy', and principal (依頼元).
  proxy_shipment_post: as outbound_file_post, every row a record (a 'ship'
  becomes 'record'); a file seen before as the same kind asks first.
- The 代理出荷's prices are not this business's 仕入れ値: left out of
  purchase_price_points (0187).
- 代理出荷 screen (menu, beside 出荷リストで出庫): read the shipping list the
  same way, and/or 「行を追加」 (商品名 / JAN / 品番 / メーカー, 数量, 税込単価;
  typed rows numbered after the file's, removable); 依頼元, 出荷先, メモ,
  出荷日; each row shows ライブラリーにあり / ライブラリーにない; 記録のみ or 除外.
  No file needed (kept as 手入力).
- 出庫カレンダー shows both kinds — 代理出荷 marked, with its 依頼元 — and
  narrows to すべて / 在庫から出庫 / 代理出荷; the 代理出荷 screen's own tab shows
  them alone. 「記録を取り消す」 marks one undone (nothing goes back to stock).

## 0190: 出荷先カード — what an export needs, with each destination

- ship_destinations (0139) gains: name_en / address_en (for the invoice),
  phones [{label, number}] beside the main phone, tax_id_kind + tax_id
  (統一社会信用コード / VAT / EORI …), port, incoterms (FOB / CIF / DAP …),
  transport (sea / air / courier / truck / other), the Notify Party when it
  is not the consignee (notify_same off: name, address, contact, phone),
  the forwarder (name, contact, phone, e-mail) and documents_note.
  ship_destination_save keeps them; ship_destinations_list finds by them.
- 出荷先カード is in the menu beside 出庫: cards side by side with every
  section, searched by any word, 「カードの内容をコピー」 (English where it has
  English: Consignee, Address, Tel, Tax ID, Notify Party, Port, Incoterms,
  Forwarder) to paste into an invoice or a mail.
- 出荷リストで出庫 and 代理出荷: 「出荷先カードを選ぶ」 (or a new card from
  there) fills 出荷先; after posting, outbound_file_set_destination keeps
  the card's id and the card as it was then (outbound_files.ship_to), so a
  card changed later does not change where goods went. The detail shows it,
  copies it, and can choose another card.

## 出庫 in one screen, in the trade's words (app only)

- The menu has one 出庫. Its tabs: 出荷明細から出庫 (0188), 在庫外出荷 (0189),
  出庫カレンダー, 出荷先カード (0190), 出荷指示・梱包 (the shipment list: a
  customer's order packed into cartons and shipped), 出庫の提案 (0139). The
  former entries keep their addresses (links, bookmarks) out of the menu and
  open the hub at their tab.
- Words: 出荷リスト → 出荷明細 (items, quantities, prices — such as the 明细
  sheet; the packing list is per carton: contents, weight, size). 代理出荷 →
  在庫外出荷 (直送 from a supplier, 出荷代行 for another — not through our
  stock); its 依頼元 → 依頼元・手配元.

## Menu: 出荷 (sales) apart from 現場作業 (warehouse) (app only)

- 出荷 (new group, the sales side): 出荷手配 (tabs: 出荷明細の取込, 在庫外出荷,
  出荷先カード, 出荷指示・梱包, 出荷の提案), 受注, 受注残・発注, 入荷希望リスト,
  国外倉庫の仮想在庫.
- 現場作業 (the warehouse side): 検品, 検品履歴カレンダー, 予定外の入荷, メモ,
  出庫カレンダー (on its own now), 在庫調整, 倉庫間移動, 期限管理, 例外対応,
  棚卸, ピッキング, 流通加工（セット組み） (was 作業指示: parts consumed, a set
  made).
- 出荷 is the business of sending goods to a customer; 出庫 is goods leaving
  the warehouse's stock — hence 出荷手配 / 出荷明細の取込 in 出荷, and the
  出庫カレンダー in 現場作業.

## 流通加工（セット組み）: warned before stock moves (app only)

- Kept in the menu though no sets are made now. The list says, in red, that
  completing a job changes the stock.
- 作業開始 asks first and says no stock moves yet.
- 完了にする opens 「在庫が変わります」: the warehouse, each part going down
  (−qty), the set going up (+qty), that undoing it takes a stock
  adjustment; 「在庫を変更して完了」 works only after 「在庫が変わることを
  確認しました」 is ticked.

## 0191: 出庫予定 — registered by sales, shipped when the warehouse confirms

- outbound_files.status 'planned' / 'shipped' and planned_on.
  outbound_file_plan: as outbound_file_post, nothing out of stock, nothing
  short; the list sits on the 出庫カレンダー on its day. outbound_file_confirm
  (id, day): each 'ship' row takes what there is then (the rest short), the
  list becomes shipped on that day (planned_on kept). outbound_file_reschedule
  moves a planned list; outbound_file_undo cancels it (nothing to put back).
- 出荷明細の取込: 「出庫予定として登録」 (default; 出庫予定日) or 「今すぐ出庫」.
- 出庫カレンダー: 出庫予定 marked, a 出庫予定 filter; the detail of a planned
  list: 「出庫を確定」 (the day, default today), 「予定日を変更」, 「予定を取り消す」;
  no 出庫数 / 不足 columns until it is shipped.
- Menu: 流通加工（セット組み） at the end of 出荷.

## 0192: 梱包 — boxes worked out, checked on the floor, the packing list made

- product_case_packs: each product's own case (メーカーの元箱) — 入数, size,
  weight full; source manual or packing_list (learned, seen_count). A learned
  value never overwrites one set by hand. case_packs_list / case_packs_save /
  case_pack_retire.
- outbound_packages / outbound_package_lines: a shipping list's boxes (box
  number within its mark — BL, HL from the 注番), carton or own case, size,
  tare, worked-out and weighed weight, who checked it; each product in it,
  ticked when scanned. outbound_packing_get / outbound_packing_save (the boxes
  before put aside; one given back by id keeps who checked it) /
  outbound_package_update (one box changed on the floor).
- outbound_packing_lists: packing lists kept — an upload with the original
  and the improved file, or one made here — in outbound-files under
  <warehouse>/pl/. packing_list_add / packing_lists_list / packing_list_withdraw
  (taken off the list; the files stay).
- Edge function packing-list: the AI names the columns of a packing list whose
  headings do not say (ja/zh/en), from the headings and a few rows.
- App:
  - 箱詰め案 (planPacking): per mark, full cases in their own case, the rest in
    our cartons first-fit by volume (90%) and weight (the carton's limit, else
    20 kg), each box then the smallest carton that holds it; weight = units ×
    unit weight + the box.
  - 梱包 screen (from a list in the 出庫カレンダー): JAN scan ticks the product
    (moving to the box that has it), quantities changed, carton chosen,
    weighed weight with a warning over 10% off, box check, labels printed,
    a check against the shipping list, 「パッキングリストを作る」.
  - パッキングリスト tab (出庫): an upload is read (箱番号 on the first row of a
    box, continuation rows, 箱量 and 12-15 ranges, size strings, totals and
    side summaries passed over, JANs from a 明细 sheet beside it and from the
    library), the AI asked only for sheets that do not read; kept as it came
    and as the improved list (PACKING LIST / BOXES / BOX_TYPES / SUMMARY with
    formulas and cached values, a box-type list to choose from); single-product
    boxes teach 入数 if wanted. Both files open or download.
  - 明細 in the improved list (second sheet): the shipping list in its own
    layout (下单时间 … 注番, 重量, 総重量; 合计 and 総重量 as formulas) — from
    the 明细 sheet beside an uploaded packing list, or from the list's rows for
    one made here. SUMMARY then gives each product's 明細 quantity and the
    difference (箱 − 明細), yellow where they differ; products in the 明細 but
    in no box are listed with 0.
  - 箱と入数 tab: メーカーの元箱 (入数) and 自社の段ボール.

## 0193: 表示設定 — ADMIN, 管理者ユーザー and 通常ユーザー

- Three kinds of user from the roles held: ADMIN (system_admin,
  company_admin), 管理者 (warehouse_manager, inventory_controller,
  purchasing, sales), 通常 (every other role). No role: nothing hidden (there
  is no permission to show anything).
- menu_visibility (feature_id, tier manager|user, visible): set per menu entry,
  plus content.prices (仕入れ値・金額). menu_visibility_list (anyone signed in),
  menu_visibility_save (ADMIN only, is_app_admin()).
- Defaults kept in the app: 通常 sees 現場作業 only; 管理者 sees 商品マスタ,
  現場作業, 出荷 and reports, locations, partners, stock reconciliation,
  reservations, and prices; ADMIN sees everything.
- App: 表示設定 screen (管理, user.manage): a tick per entry and tier, save,
  back to the defaults. The menu, the dashboard and in-screen links leave out
  what the tier is not shown; prices hidden take away the purchase price card
  and the 出庫 amounts. User management shows each user's kind. Only what is
  offered changes: permissions still decide what may be done.

## 0194: ADMIN adds users from the app — no Supabase dashboard

- Edge function user-admin (the caller must be an ADMIN, is_app_admin):
  create — each {email, name?, tier} made with Supabase Auth's admin API
  (email confirmed, a 12-character temporary password returned once, no mail
  sent); an account already there keeps its password and gets the roles.
  reset_password — a new password for one user: the ADMIN's own (8–72
  characters) or a temporary one made up. The password in use cannot be
  shown (Supabase keeps only a one-way hash), so it is set anew instead.
- admin_provision_user (service role only): app_users row, the tier's roles
  (通常: receiving, inspector, putaway_operator, picker, packer, shipper;
  管理者: warehouse_manager; ADMIN: system_admin) and every active warehouse.
- App: ユーザー管理 → 「ユーザーを追加」: email and 区分 a line, pasted from a
  sheet (普通 / 管理 / ADMIN), each row's 区分 changeable, then the results
  with the temporary passwords and 「すべてコピー」; 「パスワードを再発行」 on
  each user; everyone changes their own password from the person icon at the
  foot of the menu.

## 0195: 現場スタッフ — a 通常ユーザー may also adjust stock

- New role floor_staff (Floor Staff（現場スタッフ）): every permission of the
  six floor roles (receiving, inspector, putaway_operator, picker, packer,
  shipper) and inventory.adjust. Not a manager role, so its holder stays a
  通常ユーザー (0193).
- user-admin gives a new 通常ユーザー this one role instead of the six.
- inventory.adjust also opens what checks it on the server (stock and
  shipping list files, 出庫 confirm); for a 通常ユーザー those menus stay
  hidden by 表示設定 unless an ADMIN shows them.

## 0196: 予定外の入荷 marked in a product's stock history; 倉庫間移動 by drag or file; tabs open without the dashboard flashing

- product_stock_history (DO-block replace): each movement from a master
  import also gives import_kind, no_invoice_reason and, for 予定外の入荷,
  invoice_state (waiting / invoiced / none). The app's stock history marks
  those rows 「予定外の入荷」 with 「請求書待ち」 / 「請求書あり」 /
  「請求書なし: 理由」, so a 「請求書なしで完了」 pressed by mistake is seen
  looking back; it is put back from 予定外の入荷 → 請求書なしで完了したもの.
- 倉庫間移動 (app): 移動を作成 is a screen of two sides — 出庫する倉庫 with
  what it holds (search), 入庫する倉庫 with what is to move; a product
  dragged across (or sent with →) is added with its quantity (all it holds
  offered, over the stock warned). 「ファイルから読み込む」: a shipping list
  (JAN or 品番 and 数量) matched with the library fills it at once; rows not
  found are named. The list: by state (準備中 / 輸送中・入庫中 / 完了 /
  取消・却下), 出庫する倉庫, 入庫する倉庫 and a word; with a warehouse chosen
  at the top, what leaves it and what comes in are shown apart.
- App shell: a location just opened is put in the tab stack at once, so the
  first tab (the dashboard) no longer shows for a frame before it.

## 0197: 出庫日 未定, each row's currency (AI), 仕入先 kept out of sight, tabs that explain themselves

- outbound_files.date_undecided: a planned list registered without a day
  (the default now). Kept off the 出庫カレンダー's days (outbound_files_list)
  and listed by outbound_files_undecided until a day is set — 「日程を入れる」
  on the dashboard card, beside the calendar and in the list's detail
  (outbound_file_reschedule, or outbound_file_confirm when it ships, clears
  it); outbound_file_mark_undecided puts a planned list back.
- Currency: outbound_file_lines.currency (JPY / CNY / USD) and
  currency_source (file / ai / guess / manual); outbound_files.currency (the
  main one) and fx_cny_jpy (1 元 in 円, if given), written by
  outbound_file_set_currency after the list is posted. Edge function
  price-currency: the AI judges each priced row from its product, its price
  and what it was bought for in 円 (a price under about a third of it is
  likely 元). Headings that name a currency (单价（元）…) decide without the
  AI; without the AI our own rule does. In 出荷明細の取込: rows in 元 shown
  as such, a tap switches 円 ⇄ 元, all at once to 円 or 元, the rate; totals
  by currency. The detail shows each price with its currency.
- 仕入先 is not shown in 出荷手配's table nor the list's detail (kept with
  the list), and left out of the 明細 sheet of the packing lists made here.
- Tabs of 出荷手配, 発注, 予定外の入荷, メモ and 在庫調整 say what they are for
  when the pointer rests on them (HelpTab).

## 出荷手配: 不足 tags and 入荷の提案 (app only)

- Ship first, then bring in what is missing: every row the stock cannot
  cover gets a red 「不足 n」 tag — 在庫不足 for what exceeds the stock (one
  stock shared by rows of the same product), 未登録のJAN / JANなし / 候補が複数
  for the whole quantity. The 「不足」 filter shows those rows only.
- The summary line reads 「在庫から出せる数 n個」 (was 「出庫 n個」, which looked
  like 在庫 0) and 「不足（入荷が必要） n個（m行）」.
- 入荷の提案: one row a product (rows of one product added up) with 出荷明細の
  数量, 在庫, 不足, 入荷する数 (to edit; 不足 to begin with), 前回の仕入れ値,
  金額の目安 (= 入荷する数 × 前回の仕入れ値, a formula), 注番 and the list's
  rows; totals under; products to register first are filled yellow. Opened
  as a page in a new tab, or downloaded as 入荷の提案_<file>.xlsx
  (inbound_proposal_export.dart).

## 0198: 在庫外出荷 with its day 未定; 出荷手配's table ticked, lighter, downloadable

- 在庫外出荷 (代理出荷) is registered with 出庫日 未定 by default, like a
  planned list: outbound_file_mark_undecided, outbound_file_reschedule and
  outbound_files_undecided take a 代理出荷 too (its planned_on is left as it
  was). It is listed in 未定 with a 在庫外出荷 mark (the 在庫外出荷 tab's
  list shows its own) and its day is set from there or its detail.
- The table: a tick a row (対象) in place of 除外 in the 対応 menu — every row
  ticked to begin with, unticked rows left out, one tick in the heading for
  all rows shown. 対応 offers 出庫 / 記録のみ only where both can be
  (a product of ours, not 在庫外出荷); else it just says 記録のみ.
- 不足 (入荷が必要) is shown in the 不足 column (it was a tag under 状態, the
  column empty for rows not found): what the stock cannot cover, rows not
  found in full.
- Over 40 rows the table scrolls in a box of its own, rows built as they
  come into view, the heading kept in sight: a list of 700 rows built whole
  froze the page on every change (opening 対応's menu included).
- 「この表をExcelで保存」: the list as read and checked, improved
  (<file>_照合済み.xlsx), or the rows typed in for a 在庫外出荷 — 対象, 状態,
  対応, the library's product, 在庫 / 出庫数 / 不足, prices, 通貨, weights,
  合計 and 総重量 as formulas, totals; not-found rows yellow; 仕入先 left out
  (outbound_plan_export.dart).
- 列の割り当て says what its letters are: A, B, C… are the file's columns;
  assigned ones become our fields, the rest are kept with each row (raw) and
  the file itself is kept.
- The sidebar's entries say what their screen is for when the pointer rests
  on them (the rail keeps its label).

## 入荷の提案 Excel: a plan split over three suppliers (app only)

- The downloaded 入荷の提案 is a plan to order from: no 状態 column (whether
  a JAN is in the library does not matter there; the page still shows it).
- 入荷する数 (不足 to begin with) is split over three suppliers, headed
  （表示名１）（表示名２）（表示名３） to be written over with their names:
  ２ and ３ typed in, １ a formula taking the rest (= 入荷する数 − ２ − ３),
  so the three always add up. Totals under each. What actually comes in is
  taken in later from the suppliers' invoices.
- 入荷の提案を開く shows the same columns as the Excel (no 状態): the
  supplier names and the numbers for ２ and ３ typed in on the page, １ and
  the totals following as they are typed. 対応 column widened (記録のみ was
  cut).

## 出荷手配: no 対応 column; 商品を選ぶ only where a product may be ours (app only)

- 対応 is gone from the table (and from 「この表をExcelで保存」): a row whose
  product is ours is taken out of stock, any other waits for goods to come in
  (不足) and stays on the list without moving stock; whether a row goes at all
  is its tick. 記録のみ as a choice belonged to 在庫外出荷, not here. The
  summary says 照合できない n行 for rows with no product of ours.
- 商品を選ぶ shows for JANなし and 候補が複数 rows (and one chosen by hand), not
  for 未登録のJAN: a JAN not in the library is a product to register.

## 発注: rows not understood shown where they are (app only)

- 入れない行 says what a row with no JAN holds (品番, maker, name, quantity)
  instead of an empty （）, and offers 「元のファイルと並べて見る・直す」.
- In 表で確かめる・直す the original sheet marks the rows not taken in (red),
  so what was not understood is seen in place and can be completed there.
- Office suites such as GenOffice are desktop (Electron) apps, not a part a
  web page can hold; the original is shown by our own viewer.

## 発注: the original handed back with what was not read marked (edge function mark-pdf)

- 「読めなかった所に印をつけたファイル」 beside 入れない行:
  - an .xlsx / .xlsm read here: the workbook as it came, the rows not taken
    in filled light red with a red frame and the reason in a new column at
    the right (取り込めなかった理由 on the heading row); values, formulas,
    other sheets and styles kept (markXlsxRows). Saved as
    <file>_読めなかった行.xlsx. A CSV / TSV is put into a workbook first.
  - a PDF: edge function mark-pdf (unpdf + pdf-lib) frames each row in red
    where its words stand (by its 品番 / JAN / name; a bare quantity is not
    enough) and writes its row number beside it; a scan's rows are placed
    by the AI (dashed frame, approximate; ai_calls task mark_pdf). Opened
    in a new tab; the count framed and not found is said.
- A file of many rows is looked at in Excel or a PDF viewer, not on the
  screen, so a long file is still checked.

## 出荷手配 shows the file read beside the table; 発注's check ticks rows (app only)

- 出荷明細の取込 (and 在庫外出荷 from a file): on a PC the sheet read is
  shown on the left as it is, the rows not matched to a product of ours in
  red, as 発注's 読み取り結果の確認 does; it can be hidden and shown again.
  The pane is made again only when the sheet or those rows change.
- The original sheet view (OriginalFileView) builds its rows as they come
  into view and shows every row (it stopped at 500, built whole), each
  column as wide as its longest cell; it takes a sheet already read (the
  one chosen of several).
- 読み取り結果の確認 (発注): a tick a row in place of the − button —
  unticked rows are left out (struck through) — and one in the heading for
  all rows, as in 出荷手配.

## 出荷明細の取込: the top kept small, the rows given the room (app only)

- Once a file is read, its line is one row: choose again, the name, the
  sheet, where the headings are, 列の割り当て (a tap opens the columns under
  it; what each is read from on the pointer), the original beside. The
  introduction shows only before anything is read (and on the pointer).
- Settings, summary and filters dense; 出庫予定's note on an (i), the
  help (JANがない行・在庫と合わない行の扱い) in a dialog behind a (?).
- A long table scrolls in the whole height left below the top.
- 「この表をExcelで保存」 stays for 在庫外出荷 (rows typed in) only.

## Design pass with Impeccable + Frontend UI Engineering (app only)

- Skills kept in the repo: .claude/skills/impeccable (pbakaus/impeccable,
  Apache-2.0, without its hooks) and .claude/skills/frontend-ui-engineering
  (addyosmani/agent-skills, MIT; its checklist in .claude/references).
- Refinement, not redesign (Operate mode): the navy/blue Flat look, Fira
  Sans/Code and the layouts kept.
- Contrast measured: control edges (inputs, outlined buttons, checkboxes)
  were 1.4–2.4:1 → outline light #768599, dark #64748B (≥3:1, WCAG
  1.4.11). Green/amber status text was 3.2–3.3:1 on white → ColorScheme
  .success / .warning (+ containers, errorTint) chosen per theme; fixed
  AppColors.success/warning/danger used as text replaced; StatusPill takes
  its colours from the scheme (no pastel patches on the dark theme).
- Theme: tabular figures in every text style (numbers line up); text
  selection, caret, focus, scrollbars and tooltips from the palette;
  checkbox edges at 3:1.
- 出荷明細の取込: statuses by meaning (出庫できる green, 在庫不足 red,
  未登録/JANなし/候補が複数 amber; blue left to what can be pressed), rows
  about 40px instead of 57px, compact toolbar buttons keep the app font; the
  original's marked rows a tint, not a solid red block on the dark theme.

## 出荷手配: 在庫から出せる数; 出庫日 未定 said plainly; a warehouse chosen here (app only)

- 数量 is the file's number (what is to go out); the column that read
  出庫数 is 在庫から出せる数 (what the stock gives of it), in the table and
  its Excel. 在庫 shows what is held (0 when none) for a product of ours and
  — for one not in the library (no stock to speak of; the pointer says
  why); 不足 is what the stock does not give.
- With 「すべての倉庫」 the rows were never checked (all looked
  unregistered) and nothing could be registered: the screen now asks for
  the warehouse (出庫する倉庫) and holds the table back until one is chosen;
  the app's warehouse changing checks the rows again.
- 出庫日 未定: the day button on 出荷明細の取込 is amber (event_busy) with
  what it means on the pointer; the list's detail opens with a notice
  「出庫日がまだ決まっていません（未定）」 and 日程を入れる; confirming a list
  with no day says the day chosen there (today to begin with) becomes its
  day.

## 出荷手配: a list read stays across the tabs; 価格の通貨 on the settings line (app only)

- 出荷明細の取込 and 在庫外出荷 keep what was read when another tab of
  出荷手配 is opened and closed (TabBarView let go of tabs out of sight).
- 「価格の通貨: 円 69 · 元 3」 on the settings line, once a list has prices:
  its menu puts every row in 円, 元 or ドル; one row is still changed by
  tapping its price (the price says so on the pointer). The notice with the
  rate stays when any row is not in 円.

## 出庫日 未定 listed in 出荷手配, not on the 出庫カレンダー (app only)

- The 出庫カレンダー holds lists with a day only; those with none yet are
  listed where they are made — 出荷明細の取込 (出庫予定) and 在庫外出荷 (its
  own), above the way in when nothing is being read — with 日程を入れる,
  and still on the dashboard.

## 出荷手配: 価格の通貨 in a window closed by 確定, prices in both currencies; 出荷指示・梱包 out (app only)

- 価格の通貨 (amber when a row is not in 円 or the AI is unsure) opens a
  window: what the AI found, every row in 円 / 元 / ドル, the rate (1元 =
  円) and 確定 to close it. No box stays open on the screen.
- With a rate, each price shows the other currency under it (≈ 860 円 /
  ≈ 2.6 元) and the total too (合計 … 元（≈ … 円）).
- 出荷指示・梱包 (a customer's order packed into cartons, shipment_plans)
  is no longer a tab of 出荷手配: never used (0 rows) and covered by
  出荷明細の取込 → 出庫予定 → 出庫を確定 → 梱包・パッキングリスト. Its screen,
  tables and data are kept; an old link opens 出荷手配.

## 0199: 出庫元の倉庫の変更・総重量の見積もり・出荷手配の「出庫日 未定」タブ

- **出庫元の倉庫を変える**: `outbound_file_set_warehouse(id, warehouse)`。
  - 出庫予定、または取り消していない在庫外出荷だけが対象です。どちらもまだ在庫は動いていません。
  - 出庫済みの明細は変えられません。変えるときは出庫を取り消してから登録し直します。
  - 確定のときは、選んだ倉庫の在庫から出ます。
  - その明細のパッキングリストも新しい倉庫に付け替えます。
  - 監査ログは `outbound.warehouse_changed`（from / to）です。
  - アップしたファイルの保存場所（先頭が最初の倉庫ID）はそのままです。
  - 出庫の詳細には「出庫元の倉庫: ○○ ［倉庫を変える］」を表示します。出庫済みは鍵のアイコンで、理由をツールチップに出します。
- **総重量の見積もり**: 船便・航空便に先に総重量を伝えるためのものです。
  - 列を追加: `outbound_files.pack_carton_count`、`pack_carton_kg`、`pack_material_kg`。null は未定です。
  - 保存は `outbound_file_set_pack_estimate`。マイナスは不可で、監査ログは `outbound.pack_estimate_set` です。
  - `outbound_file_detail` もこの3つを返します。
  - 計算式: 総重量 ＝ Σ(商品の重さ × 数量) ＋ 箱の数 × 1箱の重さ ＋ 梱包材（合計）。
  - 商品ライブラリーに重さがない行は計算に入れず、「重さが分からない行」として件数を出します。
  - 箱の数は「箱数の目安を出す」で、元箱の入数と段ボールの大きさから目安を出せます。目安を出しても箱詰め案は保存しません。
  - 標準の段ボールの重さは、入力欄の下にヒントとして出します。
  - 見積もりを設定すると、出庫の詳細にも「総重量の見積もり」を表示します。
- **梱包画面のデフォルトは「箱詰め: 未定」**:
  - 箱詰め案は自動では作りません。「箱詰め（現場での確認・任意）」で必要なときだけ作ります。
  - 作った案は「箱詰め案を外して未定に戻す」で戻せます（`outbound_packing_save` に空の一覧を渡します）。
  - 実際のパッキングリストは、梱包後に「パッキングリストをアップ」で追加します。
  - 詳細画面のボタン名は「梱包・総重量」です。
- **出荷手配 › 出庫日 未定** タブ（在庫外出荷の次）:
  - 出荷明細と在庫外出荷のうち、日程が未定のものを並べます。
  - 上部の倉庫選択に関係なく、見られるすべての倉庫の分を出します。種類と倉庫で絞り込めます。
  - 行ごとのボタン: 開いて編集（詳細）／日程を入れる／倉庫を変える／総重量（梱包画面）。
- テスト: `test/features/outbound_file/outbound_undecided_weight_test.dart`。

## 0200: 「出庫予定日を決める」と「実際に出庫した記録」を分ける

- 「出庫日の確定」と「出庫の確定」が紛らわしいという指摘を受けて、2つの操作をはっきり分けました。
  - **出庫予定日を決める／変える**（`outbound_file_reschedule`）: 出庫カレンダーに載るだけです。在庫は動きません。
  - **出庫した（在庫から引く）**（`outbound_file_confirm`）: 荷物が実際に倉庫を出たという記録です。このときに在庫が減ります。
- DB:
  - `outbound_file_confirm` は、未来の日付（Asia/Tokyo の今日より後）を `outbound_ship_day_future` で拒否します。まだ出ていないものを出庫済みにはできません。
  - 列を追加: `outbound_files.shipped_by` / `shipped_at`（記録した人と日時）。
  - `outbound_file_detail` が `shipped_by_name` と `shipped_at` を返します。
- アプリ:
  - 確認の窓の題は「実際に倉庫から出しましたか？」です。
  - 日付は「実際に出した日」で、今日より後は選べません。予定日より前の日を選ぶと注意を出します。
  - 「荷物が倉庫を出たことを確認しました」にチェックを入れるまで、実行ボタンは押せません。
  - 詳細の状態表示: 出庫予定は「まだ倉庫から出ていません」、出庫済みは「出庫済み 日付（○○ が 日時 に記録）」です。
  - 文言変更: 「日程を入れる」→「出庫予定日を決める」、「予定日を変更」→「出庫予定日を変える」、「出庫を確定」→「出庫した（在庫から引く）」。
- 日付が来ても、自動で出庫済みにはなりません。

## 0201: 出庫予定のキープ（引当）と、予定日の翌日の自動出庫

- **キープ**:
  - 出庫予定として登録した出荷明細は、出庫済みか取り消しになるまで、出す行の数をその倉庫でキープします。
  - 対象は `kind = 'stock'`、`status = 'planned'` で、出庫予定日が未定のものも含みます。
  - 在庫外出荷（`proxy`）は在庫を動かさないので、キープしません。
  - `outbound_kept_qty(product, warehouse)` でキープ数を出します。
  - `product_stock_json` の「引当」にこのキープを足しています。商品ライブラリーでは「在庫・引当・引当可能」に反映されます。
  - `outbound_match` は行ごとに `kept` を返します。出荷明細の取込では、在庫からキープを引いた残りで「在庫から出せる数」と「不足」を計算します。在庫の欄には「キープ n」を添えて、ツールチップで説明します。
  - 入荷の提案の「在庫」も、キープを引いた残りです。
- **不足の確認**: `outbound_file_shortage(id)`。
  - 商品ごとに、必要数・在庫・先の予定のキープ・空き・不足を出します。
  - 「先の予定」の順番は、予定日が早いもの → 同じ日なら先に登録したもの → 予定日が未定のもの（登録順）です。
  - `outbound_file_detail` が `shortage` として返します。
- **予定日の翌日の自動出庫**: `outbound_auto_ship()`。
  - pg_cron `outbound-auto-ship` で、毎日 15:07 UTC（日本時間 0:07）に動きます。
  - 予定日が過ぎた出庫予定を、全部そろっている場合に限り、予定日の日付で出庫済みにして在庫を減らします（`auto_shipped`）。
  - 1つでも足りなければ自動にしません。予定のまま残し、`auto_hold_at` と `auto_hold_short` を付けます。監査ログは `outbound.auto_ship_held` です。
  - 出庫予定日が未定のものは、自動で出庫済みにしません。
- **出庫予定に戻す**: `outbound_file_back_to_plan(id)`。
  - 出庫済みだが実際には出ていない場合に使います。在庫を戻し、出庫予定（日程は未定）に戻して、またキープします。
- **アプリ**:
  - 出庫予定の詳細に、キープと自動出庫の説明（緑）か、不足の警告（赤・商品ごとの内訳）を出します。予定日を過ぎて止まっているときは、その旨も出します。
  - 「出庫した」の確認窓にも不足の注意を出します。
  - 自動で出庫済みになったものは「予定日の翌日に自動で記録」と表示し、「出庫予定に戻す（実際は出ていない）」ボタンを付けます。
  - 出庫カレンダーで、予定日を過ぎた出庫予定に「要確認」を付けます。
- テスト: `test/features/outbound_file/outbound_keep_test.dart`。DB は取り消し前提のテストで確認しました（キープ 12、自動出庫 1件・保留 1件、予定に戻すで在庫が戻る）。

## 出庫の詳細のあとの表示更新と、「出庫日 未定」の行の見た目（アプリのみ）

- **画面が更新されなかった原因**:
  - 出庫の詳細で「出庫を取り消す」「出庫した」「出荷先カードを選ぶ」をしても、「出庫日 未定」の一覧（`outboundUndecidedProvider`）を読み直していませんでした。
  - そのため、ダッシュボードや出荷手配に古い案件が残り、URLを読み直すまで消えませんでした。
- **直したこと**:
  - 詳細での変更のあとは、すべて `_refreshAll()` で読み直します。対象は、その出荷明細・出庫カレンダー・未定の一覧・商品ライブラリーの在庫です。
  - 未定のカードから詳細を開いて戻ったときも、未定の一覧を読み直します。
- **未定のカードの行**:
  - 枠付きのタイルにして、ファイル名をリンク色＋下線にし、「開いて編集 ›」を付けました。マウスを乗せるとクリックできるカーソルになります。
  - 「出庫予定日を決める」は、行の右に別のボタンとして置きました。
  - 説明文に「行をクリックすると開いて編集できます」を加えました。

## 出荷手配 › 「出庫」タブ（旧「出庫日 未定」、アプリのみ）

- タブ名を「出庫」に変えました（`OutboundHubTab.shipments`、`OutboundShipmentsTab`）。
- **画面の構成**:
  - 左に月のカレンダーを置きます（出庫カレンダーの日付グリッド `OutboundDayGrid` を共通化）。
  - 右に、その月の出庫の一覧を出します。日付をクリックすると、その日だけに絞ります。
  - 出庫予定日が未定のものはどの日にも載らないので、日付を選んでいないときに一覧の上へ「出庫予定日 未定（日付なし）」として別に並べます。
- **絞り込み**:
  - 状態: すべて／出庫済み／出庫予定（日程あり）／出庫予定日 未定／取り消し。
  - 種類: 出荷明細／在庫外出荷。
  - 倉庫: 画面上部の倉庫選択とは別で、はじめは「すべての倉庫」です。
- **各行**:
  - 状態のバッジを付け、予定日を過ぎた出庫予定には「要確認」を付けます。
  - 行をクリックすると詳細を開きます。
  - ボタン: 出庫予定日を決める／変える（出庫予定と在庫外出荷）、倉庫を変える（まだ出庫していないもの）、総重量。
- データは、月の一覧（`outbound_files_list`）と未定の一覧（`outbound_files_undecided`）を合わせて使います。データベースの変更はありません。

## 0202: 出荷内容の変更（行の直し・ファイルで差し替え）と、詳細での通貨・レートの編集

- **対象**: まだ倉庫から出ていないもの（出庫予定、または取り消していない在庫外出荷）。
  - 出庫済みは直せません（`outbound_not_editable`）。直すときは、先に「出庫予定に戻す」か「出庫を取り消す」を使います。
- **行ごとに直す**: `outbound_file_lines_edit(id, edits)`。変えたものはすぐ保存します。
  - `{line_id, quantity}`: 数量を変えます。金額は、元の金額があれば数量の比率で直します。
  - `{line_id, action}`: `skip` にすると、その行は出荷もキープもしません。行は残るので戻せます。`ship` で戻します（在庫外出荷の行は記録のまま）。
  - `{add: true, product_id, quantity}`: 商品ライブラリーの商品を、最後の行として追加します。
- **ファイルで差し替える**: `outbound_file_replace_lines(id, lines, file…)`。
  - 前の行は消さず、その出荷明細の写し（取り消し済み・日程なし、`replaced_by` で差し替え先を指す）に移して残します。
  - 写しはカレンダーにも一覧にも出ず、仕入れ値の履歴にも入りません。
  - ファイルの保存場所は写しに移り、出荷明細には新しいファイルが付きます。
  - 出荷先カード・倉庫・日程・総重量の設定・パッキングリストは、そのまま残ります。
- どちらも、件数・数量・金額の合計を `outbound_file_retotal` で計算し直します。キープ・不足・翌日の自動出庫は、新しい中身で判定されます。
- **アプリ（出庫の詳細）**:
  - 「中身を直す」を押すと、編集の帯が出ます。
    - 「出荷する」チェックボックス、数量を押して直す、「商品を追加」（商品を選んで数量を入れる）。
    - 「ファイルで差し替える」は、取込画面を差し替え用に開きます。倉庫は固定で、日程・出荷先の設定は出しません。
    - 差し替える前に「追加・外れる・数量が変わる」商品を一覧で確認してから実行します。
    - 価格を押すと、その行の通貨が 円 → 元 → ドル の順に切り替わります。
  - 「通貨・レート」で、すべての行の通貨（または行ごとのまま）とレートを直せます（既存の `outbound_file_set_currency` を使います）。
- **総重量**:
  - 商品の重さは、その時点の行から計算しているので自動で連動します。
  - ダンボールの数・梱包材は手入力のままです。編集の帯と差し替えの確認窓で、見直すよう案内します。
- DB は取り消し前提のテストで確認しました（出荷明細 #10: 数量 +10 と 1行追加で 72→73行・数量 +13、外す、差し替えで前の 73行が写しに残る、写しは編集不可）。
- テスト: `test/features/outbound_file/outbound_edit_test.dart`。

## 0203: 取り消した出庫を見えるように（✕マーク、日付なしの取り消し）

- **日付なしの取り消し**:
  - 出庫予定日が未定のまま取り消した出庫（例: No.9）は、どこにも出ていませんでした。カレンダーは日付のあるものだけ、未定の一覧は取り消しを除くためです。
  - `outbound_files_cancelled_undated(warehouse)` で一覧にし、出荷手配 › 出庫 の「日付なし」の欄に「✕ 取り消し」として出します。
  - カレンダーには載せません（日付がないため）。差し替えで残した前の中身の写し（`replaced_by`）は含めません。
- **✕マーク**:
  - 出庫カレンダーと「出庫」タブの日付で、取り消した出庫は件数とは別に赤い「✕n」で表示します。
  - 一覧の行は ✕ のアイコンと「✕ 取り消し済み」で示します。取り消しても一覧から消えません。
- **取り消したときに起きること（変更なし、確認のみ）**:
  - 出庫済み（在庫から出したもの）: `outbound_file_undo` で出した数を在庫に戻します。
  - 出庫予定（日程あり／未定）: 在庫は動いていないので、キープ（`outbound_kept_qty`）から外れるだけです。
  - 出荷先カード・商品ライブラリーへの影響はありません。

## 受注・受注残（発注）をメニューから外す（アプリのみ）

- サイドメニューの「受注」(`sales_orders`) と「受注残・発注」(`demand`) を `inMenu: false` にしました。ダッシュボードから受注残へのリンクも出しません。
- **理由**:
  - 注文は出荷明細のファイルで届き、「出荷手配 › 出荷明細の取込」で出庫予定として登録します。そこで在庫をキープし（0201）、足りない分は不足として表示して、入荷の提案に回します。受注画面の役目（受注の登録・引当）と、受注残画面の役目（引当できなかった分を発注へ）は、ここで果たせます。
  - 承認の手順は使っていません。
  - 受注は0件、受注の引当（`stock_reservations`）も0件でした。
- 画面のコードとテーブルは残しています。`feature_catalog.dart` の `inMenu` を戻せば、また使えます。

## 0204: 出荷の提案を、商品ライブラリーからチェックで選ぶ形にし、出庫予定として登録

- `outbound_proposal_products(warehouse)`:
  - 有効な全商品を、その倉庫の在庫・キープ（出庫予定＋受注の引当）・出せる数・原価／定価／販売価格つきで返します。
  - 在庫のある商品が先に並びます。前の `outbound_stock` は在庫のある商品しか出しませんでした。
- **画面**:
  - 開いた時点で商品が並びます。倉庫は既定の倉庫（なければ最初の倉庫）を自動で選びます。
  - 選び方: チェック、Shift を押しながらで範囲選択、「表示中をすべて選ぶ」。
  - 絞り込み: 検索・メーカー・在庫ありだけ・選んだものだけ。
  - 数量: 選んだ商品に「出せる数の％」「出せる数ぜんぶ」を一括で入れられます。数量を手で入れた商品は自動でチェックされます。
  - 価格の一括設定は折りたたみにしました。
- **登録**:
  - 前は外した古い「出荷指示」（`shipment_plans`）に登録していました。今は `outbound_file_plan` で出庫予定として登録します。キープ・出庫カレンダー・梱包・総重量・翌日の自動出庫につながります。
  - 出荷先カードは任意です。出庫予定日を入れなければ未定になります。
  - 出せる数を超える分は、確認の窓で警告したうえで登録できます（その分は不足として表示されます）。
  - Excel の下書きは今までどおり作れます。

## 0205: 入荷希望リストを「下流（エンド客）からの希望」の場所に

- 列を追加: `purchase_requests.customer_name`（依頼元）、`destination_id`（出荷先カード）、`wanted_by`（希望時期）。`purchase_request_save` と一覧がこれらを扱います。
- `purchase_request_set_status(id, 'closed'|'draft')`: 完了にする／進行中に戻す。
- `purchase_requests_summary(warehouse)`:
  - 進行中のリストを商品ごとに合計します（希望数の合計、依頼元ごとの内訳と希望時期）。
  - 在庫・キープ・出せる数と比べた「足りない数」を出します。
- **アプリ**:
  - 一覧は「リスト」「まとめ」の2タブです。
  - リストには依頼元・希望時期・完了を表示します。完了したものは「完了したものも表示」で出ます。
  - まとめでは、足りないものだけの絞り込みと倉庫の切り替えができます。商品を押すと依頼元ごとの内訳が出て、そこからそのリストを開けます。
  - リスト画面は、仕入先の欄と仕入先向けExcelをやめました（上流への希望は別に作る予定）。代わりに依頼元（入力するか出荷先カードから選ぶ）と希望時期を入れ、完了／進行中に戻すボタンを付けました。
  - 説明文の不具合を直しました。在庫外出荷の説明と同じ文言を共有していたため、在庫外出荷の説明が出ていました。

## 0206: 入荷希望リストをファイルから読み込む（出庫の取込と同じ形）

- **DB**:
  - バケット `wish-files` を追加しました（非公開・50MB）。書き込みはリストを編集できる人、読み取りはリストを見られる人だけです。
  - `purchase_requests` に列を追加: `file_name`, `storage_path`, `file_size`, `file_fingerprint`, `sheet_name`, `columns`（どの列を何として読んだか）。
  - `purchase_request_set_file(id, file)`: リストに読み込んだファイルを記録します。
  - `purchase_requests_list` がファイル名も返します。
- **画面**（リストの編集画面）:
  - 依頼元・在庫の対象・件名・希望時期・備考を上にまとめ、その下を2つのタブにしました。
    - 「ファイルから読み込む」: 新しいリストはこのタブから始まります。
    - 「商品ライブラリーから選ぶ」: 今までのチェックで選ぶ画面です。保存済みのリストはこのタブで開きます。
  - ファイルの読み込みは、出庫の「出荷明細の取込」と同じ形です。
    - ファイルを選ぶ → シートの選択 → 見出しの行 → 列の割り当て（JAN・品番・メーカー・商品名・数量）。
    - PCの幅では、元のファイルを左に並べて表示します。リストに入らない行は赤くなります。
    - 表には 行・対象のチェック・状態・商品・JAN・品番・メーカー・希望数・在庫 が並びます。絞り込みは「すべて／ライブラリーにあり／未登録／要選択」です。
  - 照合は商品ライブラリーと画面の中で行います（倉庫を選ばなくても使えます）。
    - JAN で探し、なければ品番（商品の品番、または仕入先の品番）で探します。品番に当てはまる商品が複数あるときは、メーカーで絞ります。
    - 見つからない行や品番で当てた行は「商品を選ぶ」で選び直せます。
    - ライブラリーにない商品は、手入力の商品としてリストに入ります（まだ扱っていない商品の希望も残せます）。数量のない行は入りません。
  - チェックした行はすぐリストに入り、下の「◯品目・合計◯個」に反映されます。同じ商品の行は数量を合計します。チェックを外すと、読み込む前の状態に戻ります。
  - 「保存」でリストを保存し、続けてファイルを `wish-files` に保存して記録します。同じファイルを2回送ることはありません。
  - ファイルから作ったリストは、一覧に「ファイル: 名前」と出ます。開いて「ファイルから読み込む」タブで、元のファイルを見たりダウンロードしたりできます。

## メニュー: 使う頻度の少ない現場作業を「その他」にまとめる（アプリのみ）

- 在庫調整・倉庫間移動・期限管理・例外対応・棚卸・ピッキングを、現場作業の「その他」の下にまとめました（`FeatureEntry.more`）。
- 「その他」を押すと開き、もう一度押すと閉じます。次の場合は自動で開いています。
  - 今開いている画面がその中にあるとき
  - メニューの絞り込みに何か入れているとき
- アイコンだけの細いメニューでも同じように開けます。
- 画面のアドレスや権限は変えていません。

## 出荷の提案を、入荷希望リストと同じ操作に（少ロットの出荷、アプリのみ）

- チェックは「選ぶ」だけになりました。出荷するかどうかは「出庫リスト」に入っているかで決まります。
  - 選ぶと「◯件選択中」の帯が出ます。帯には「出庫リストに追加」「出庫リストから外す」「選択を解除」があります。
  - 各行の ⊕／⊖ でも出し入れできます。出庫リストに入っている行は色が付きます。
  - 数量を手で入れると出庫リストに入り、0 にすると外れます。
- 一括設定（`ShipBulkMode`）は4つです。
  - 出せる数の◯%
  - 在庫の◯%
  - 一律◯個（少ロット向け。出せる数が少ない商品はその数まで）
  - 出せる数ぜんぶ
- 一括設定は「選択した◯件に適用」「表示中の◯件に適用」で数量を入れ、その商品を出庫リストに入れます。
- 「出庫リストに追加」したとき、数量のない商品には一括設定の数が入ります（最低1）。
- 選び方は入荷希望リストと同じです: Shift か「範囲選択」で範囲、「表示中をすべて選択」。
- 絞り込みに「出庫リストに入っている商品だけ」を追加しました。
- 合計と「出庫予定として登録」は画面下に固定しました。登録の中身（出庫予定・キープ・カレンダー）は変えていません。

## 0207: 国外の仮想在庫（独立したDB・ファイル取込）と、メモ（添付ファイルつき）

### 国外の仮想在庫

- 国外にある自社の支店やパートナー会社の在庫を、だいたい把握するための仕組みです。
  - 自社の商品・在庫のテーブルとは別に記録します。こちらで自社の在庫は動きません。
  - JAN が自社の商品ライブラリーにある行には「自社ライブラリーにあり」と表示します。表示だけで、データはつなげていません。
- **テーブル**:
  - `overseas_sites`（拠点）: 名前、種類（自社の支店 `branch` ／パートナー会社 `partner`）、国・都市・担当・備考。使わなくなった拠点は `archived_at` で一覧から外します。
  - `overseas_stock_imports`（読み込んだファイル）: 拠点、在庫の日付、ファイル、シート、列、読み方（`sheet` 列で読み取り／`ai` AIで読み取り）、行数・合計。取り消しは `undone_at` です。
  - `overseas_stock_lines`（行）: JAN・品番・商品名・メーカー・数量・単位、元の行。
  - 拠点の「現在の在庫」は、取り消していない読み込みのうち、日付がいちばん新しいものです（`overseas_latest_import`）。
- 元のファイルはバケット `overseas-files`（非公開）に保存します。
- **関数**:
  - `overseas_sites_list` / `overseas_site_save` / `overseas_site_archive`
  - `overseas_stock_import` / `overseas_stock_imports` / `overseas_stock_undo`
  - `overseas_stock_lines` / `overseas_stock_overview`（商品ごとに、各拠点の数と合計）
- **権限**:
  - 見る: 在庫・商品・レポート・発注・受注を見られる人
  - 編集: 在庫調整・商品管理・発注管理ができる人
- **画面**（メニュー「国外の仮想在庫」）: 3つのタブです。
  - 拠点: 拠点の一覧と追加。
  - 全拠点の在庫: 検索し、商品ごとに拠点別の数と合計を表示します。
  - 国外倉庫（転送分）: 前の画面（0088）をそのまま置いています。
- **拠点の画面**: 4つのタブです。
  - 在庫: 現在の在庫と元のファイル。
  - ファイルを読み込む。
  - 読み込みの履歴: 元のファイルを見る、取り消す。
  - メモ。
- **ファイルの読み込み**: 出庫・入荷希望リストと同じ形です。
  - Excel・CSV は列で読み取ります。分からない見出しがあれば AI が判定します（import-plan の `map_columns`）。「AIで列を判定」で、いつでも頼めます。
  - PDF・写真は AI が読み取ります（import-plan の読み取りのみ。何も登録しません）。
  - 元のファイルを左に並べて見比べます。行のチェックと、数量のタップで確認・修正します。
  - 在庫の日付を決めて「この拠点の在庫として登録」します。

### メモ（添付ファイルつき）

- 1件のメモに、本文と複数のファイルを付けられます。テーブルは `record_notes` / `record_note_files`、ファイルはバケット `note-files`（`<メモID>/<ファイル>`）です。
- 付けられる先: 入荷希望リスト（`wish_list`）と国外の拠点（`overseas_site`）。
- 見る・書く権限は、付け先の権限に合わせています。
- **関数**: `record_notes_list` / `record_note_write` / `record_note_remove` / `record_note_file_add` / `record_note_file_remove`。外したものは `removed_at` で一覧から外れるだけです。
- 入荷希望リストの編集画面に3つ目のタブ「メモ・添付ファイル」を追加しました。保存したリストで使えます。
- 一覧にはメモの件数を出します（`purchase_requests_list` が `note_count` を返します）。

## 0208: どのファイルも Excel・PDF・画像で読み込み、読み取り結果を Excel で保存

- 出庫（出荷明細の取込・在庫外出荷・ファイルで差し替え）、入荷希望リスト、倉庫間移動、国外の仮想在庫で、Excel・CSV のほかに PDF・画像も選べるようにしました。
  - PDF・画像は AI が読み取ります（import-plan、何も登録しません）。
  - 読み取った行は、見出しのついたシートとして扱います。そのあとは Excel と同じく、列の割り当て・照合・チェックができます（`aiReadAsSheet`）。
  - 横の「元のファイル」には、PDF や画像をそのまま表示します。
- 登録したとき、読み取り結果を Excel にして、元のファイルと同じ場所に保存します。名前は「<元の名前>_読み取り結果.xlsx」です。
  - 出庫: 照合結果の Excel（前からあった「改善版」と同じ形）を `outbound_files.read_path` に保存します。出庫の詳細の「読み取り結果（Excel）」からダウンロードできます。
  - 入荷希望リスト: 行・対象・状態・商品・JAN・品番・メーカー・商品名・希望数・在庫を `purchase_requests.read_path` に保存します。保存したファイルのカードからダウンロードできます。
  - 国外の仮想在庫: 行・対象・JAN・品番・商品名・メーカー・数量・単位を `overseas_stock_imports.read_path` に保存します。在庫タブと履歴からダウンロードできます。
- **関数**: `outbound_file_set_read_path`、`overseas_stock_set_read_path`、`purchase_request_set_file`（`read_path` を受け取る）。一覧と詳細は `read_path` も返します。
- 入荷希望リストに「このリストは希望を記録するだけで、商品ライブラリーの在庫数や引当は変わりません」と表示しました。
  - DB でも確認しました。入荷希望リストの関数は、入荷希望リストのテーブルにしか書き込みません。トリガーもありません。

## 0209: 国外の仮想在庫を「出荷先カードごとのまとめ」に、段ボールのタブを整理

### 国外の仮想在庫

- 拠点を出荷先カードに結びつけました（`overseas_sites.destination_id`、カード1枚につき拠点1つ）。
- **デフォルト**: 「国外の仮想在庫（中国・広東）」を出荷先カードとして登録し、その拠点も作りました（`is_default`）。
  - 国は CN、住所は「中国 広東省」です。
  - 出荷先カードには都道府県・省の欄がないため、住所に入れています。
- **出荷の記録**:
  - 出荷先カードを選んだ出庫が出庫済みになると、そのカードの拠点に記録します（`overseas_shipments` / `overseas_shipment_lines`）。拠点がまだなければ作ります。
  - 記録は自社の在庫とは別のテーブルに、行を写して残します。
  - 記録されるもの: 出庫済み、取り消していない、差し替えていない出庫。
  - 取り消したとき・出庫予定に戻したときは、記録を外します（`removed_at`）。
  - あとからカードを付けた場合や変えた場合も、記録が付け直されます。
  - 仕組み: `outbound_files` のトリガー（トランザクションの最後に実行。行が出庫より後に書かれるため）。
- **推定在庫**（`overseas_site_estimate`）:
  - 推定在庫 ＝ 最新の在庫の報告数 ＋ 報告日より後に出荷した数。報告がまだなければ出荷累計です。
  - 報告に載っていない商品は 0 として扱います。
  - 報告日より後の出荷には、まだ届いていない輸送中の分も入ります。
- **画面**:
  - 一覧は「出荷先ごと」です。各カードについて、出荷回数・数量・最終出荷・最新の報告・推定在庫を表示します。
  - 「出荷先を追加」では、出荷先カードを選ぶか、その場で新しく作ります。
  - 全出荷先の在庫は、推定在庫で合計します（`overseas_estimate_overview`）。
  - 出荷先の画面のタブ: 推定在庫／出荷の記録（出庫を開ける）／最新の報告／報告を読み込む（Excel・PDF・写真・AI。元ファイルと読み取り結果を証拠として保存）／報告の履歴／推移・分析／メモ。
- **推移・分析**（BI）:
  - 商品別またはメーカー別に、推定在庫を折れ線グラフで表示します。出荷で増え、報告でその数になります。報告の日はオレンジの点です。
  - 報告と報告の間に減った数（期首＋出荷−期末）と、月あたりの数を表にします。
  - 減った数を月ごとに日割りで配分し、グラフにします。
  - 元のデータは `overseas_site_events` から取ります。
- 出庫するとき、出荷先カードは既定では選ばれていません。今までどおり、選ぶこともその場で新しく作ることもできます（出荷明細の取込・出荷の提案・出庫の詳細）。

### 箱と入数 → 段ボール

- 「メーカーの元箱（入数）」の画面をなくしました。タブ名は「段ボール」で、自社の段ボールだけを表示します。
- 自社の段ボールは、次の3つに使います。
  - 箱詰め案の計算（サイズ・耐荷重・空箱の重さ）
  - 総重量の見積もり（空箱の重さの目安）
  - パッキングリストの箱
- アップロードしたパッキングリストから覚えた元箱の入数は、今までどおり箱詰め案に使います。

## 国外の仮想在庫から「国外倉庫（転送分）」のタブを外す（アプリのみ）

- 国外の仮想在庫の「国外倉庫（転送分）」タブ（0088 の画面）を外しました。
  - この画面は、倉庫間移動で国を設定した倉庫へ送った数を見るためのものでした。国を設定した倉庫はなく、使われていませんでした。
  - 国外のパートナーや支店への出荷は、出荷先カードごとの記録（0209）でまとめます。
- 倉庫間移動の詳細にある「国をまたぐ転送」の説明も、これに合わせて直しました。
- DB の表と関数（0088）はそのまま残しています。

## UIデザインを Astryx Neutral に（アプリのみ）

画面全体の見た目を、Astryx（github.com/paazuuu/astryx）の **Neutral** テーマに合わせた。DB は変えていない。

- **色**: 灰色の段階（黒〜白）を土台にした。強調色は「ライトは黒、ダークはほぼ白」のひとつだけ。色が付くのは状態（情報＝青、OK＝緑、注意＝黄、エラー＝赤）のときだけにした。
- **ページと面**: ライトは #f1f1f1 のページに白いカード、ダークは #1b1b1b のページに #262626 のカード。区切り線は 8%（ダーク 10%）の細い線。入力欄やボタンの枠は背景に対して 3:1 以上のコントラストを保つ。
- **角丸**: 内側 6、ボタンや入力 10、カード 12、ダイアログ 16。ボタンと入力の高さは 40 を基本にした（現場の押しやすさのため、最小タッチ 52 はそのまま）。
- **文字**: 英数字は Figtree（OFL、assets/fonts に同梱）。Fira Sans は外した。日本語・中国語は今までどおり端末のフォントで表示する。サイズは 14 を基準に 1.2 倍刻み、数字は桁がそろう表示。
- **部品**: タブは選択中を濃い文字と下線にした。セグメントは選ばれた側を白く浮かせた。チップは丸く、選ばれると強調色になる。表・メニュー・ツールチップ・ダイアログも同じ線と角丸にそろえた。
- **主要画面**:
  - ロゴのタイル（サイドバー・ログイン・ダッシュボードのあいさつ）は青から強調色に変えた。
  - ダッシュボードの機能カードは、グループごとに付けていた緑・黄・青をやめて灰色のアイコンにした。色は状態のためにだけ使う。
  - グラフの系列色と、費用内訳の色は区別のための色なので残した。
- 色は `AppColors`（ColorScheme の light/dark）と `StatusColors` の拡張から取る。画面のコードに色の値を直接書かない。

## デザインを5種類から選べるように（Astryx のテーマ、アプリのみ）

上の Neutral に加えて、Astryx のテーマから性格の違う4つを Flutter に写し、画面から切り替えられるようにした。DB は変えていない。

| 名前 | 元のテーマ | 見た目 |
| --- | --- | --- |
| シンプル | Neutral | 白黒の落ち着いた画面（これまでどおり、既定） |
| ナチュラル | Matcha | 抹茶の緑とクリーム色、角は大きめ |
| ビジネス | Stone | 青みの灰色、角は控えめ、見出しは Montserrat |
| あたたか | Chocolate | 茶色とベージュのカード、見出しは明朝風（Fraunces） |
| ポップ | Y2K | 藤色の背景、濃い線、角なし |

- **切り替え方**: パレットのアイコン（文字サイズの隣）からデザインを選ぶ。同じメニューで明るさ（端末に合わせる／ライト／ダーク）も選べる。その場で全画面に反映され、この端末に保存される（文字サイズと同じ仕組み）。
- **重さ**: 色・角丸は数値だけなので、何種類あっても重くならない。各デザインの欧文フォントは、そのデザインを選んだときに初めて読み込む。1デザインあたり 70〜150KB 程度で、5種合計 440KB。日本語・中国語の文字はどのデザインでも端末のフォントで表示する。
- **変わらないもの**: 文字の大きさ・余白・ボタンの高さは全デザイン共通。デザインを変えても画面の配置は動かない。
- **読みやすさ**: Astryx の色のうち、倉庫の画面には薄すぎる文字色を濃くしている（Chocolate の薄茶の補足文字、Matcha の薄緑の枠線など）。文字は背景に対して 4.5:1、入力欄の枠は 3:1 以上になるよう自動で調整し、テストで確かめている。
- **省いたもの**: Matcha の見出し用の筆記体（Playwrite）は日本語と並ぶと読みにくいので使わず、本文と同じ DM Sans にした。
- **コード**:
  - `AppThemeSpec`（core/theme/app_theme_style.dart）が各デザインの色・角丸・フォントを持つ。
  - `AppTheme.light(style)` / `dark(style)` がそこから ThemeData を作る。
  - 選んだ値は `appearanceControllerProvider` が持ち、メニューは `ThemeMenuButton` に置いた。

## 0210: 出荷先カードがないと「出庫済み」にしない

出荷先は出庫の一部として扱う。国外の仮想在庫（0209）はカードごとに数え、パッキングリストや輸出書類もカードを読むため。在庫を動かす出庫（kind = stock）は、出荷先カードがなければ出庫済みにならない。

- **DB**:
  - `outbound_card_required`: outbound_files の遅延制約トリガー。出庫済みになる時点（outbound_file_post の登録、outbound_file_confirm の更新）でカードがなければ、その操作ごと取り消し、`outbound_card_required` を返す。
  - すでに出庫済みの記録と、在庫外出荷（kind = proxy）は対象外。
  - `outbound_file_post_to`: 取込画面から「今すぐ出庫」するとき、登録とカードの設定を1回で行う。
  - `outbound_auto_ship`: カードのない予定は自動出庫せず、予定のまま残す。夜の処理全体は止めない。
  - 適用時点で、カードのない生きたリストは出庫予定の1件だけだった。出庫済みの記録はそのまま。
- **出庫の詳細**:
  - 「出庫した（在庫から引く）」の確認ダイアログに出荷先カードの行を置いた。そこで選べ、選ぶまで実行ボタンは押せない。
  - 出荷先カードの欄に「選ぶまで出庫した は押せません。夜の自動出庫もしません。」と表示する。
- **編集（中身を直す）**: 編集バーに「出荷先: …」のボタンを置き、カードの選択・変更をそこでもできるようにした。
- **出荷手配の取込**: 「今すぐ出庫」ではカードが必須（ボタンに＊）。未選択のまま押すと、カードの選択画面が開く。出庫予定として登録するときは、今までどおり後で選べる。
- **一覧**: 出庫日未定の一覧と出荷の一覧で、カードがない予定に「出荷先カード未選択」と赤く出す。
- テスト: DB は自分で作った行だけを使い、ロールバックで確認した。結果は「カードなしの即出庫→拒否」「カードあり→可」「予定の確定：カードなし→拒否／ありで出庫済み」「自動出庫：カードなし→予定のまま」。

## 編集は横から出るパネル（drawer）、軽い確認はその場の確認（popconfirm）に（アプリのみ）

画面のダイアログを、使い方に合わせて2つの形に分けた。DB は変えていない。

- **編集パネル（drawer）**: 入力欄がいくつもある編集フォームは、画面の右から出るパネルにした。元の一覧や記録を横に見ながら直せる。
  - 部品: `showEditDrawer` / `EditDrawer`（core/ui/edit_drawer.dart）。
  - 見た目: 幅 520。スマホでは全幅。見出しと閉じるボタンは上、保存・キャンセルは下に固定し、間の入力欄だけスクロールする。
  - 閉じ方: Esc か閉じるボタン。パネルの外を押しても閉じないので、入力途中の内容は消えない。
  - 対象（28）: 出荷先カード、AIキー、商品名（3言語）、名前の付け方、表示名の書式、在庫外出荷・入荷希望の手入力行、通貨・レート、メモ（倉庫メモ・記録メモ・棚メモ）、段ボール、元箱と入数、仮想在庫の記録、倉庫の役割・検品設定、受注・発注・セット組みの明細追加、請求書の行、取引先コードのルール、支払いの口座、サプライチェーンの各設定（ルート・拠点・区間・仕入条件・費用ルール・関税・リスク）。
- **その場の確認（popconfirm）**: 押したボタンのすぐ横に小さく出る確認にした。戻せる・記録が残る、軽い操作が対象。
  - 部品: `showPopconfirm`（core/ui/popconfirm.dart）。
  - 位置: 直前にクリックした位置の下（下に余白がなければ上）。キー操作で開いたときは画面の中央。
  - 閉じ方: Esc・キャンセル・外のクリックで閉じる。削除系はボタンを赤にした。
  - 対象（21）: メモやファイルを外す、段ボールを削除、バーコード・パック単位・倉庫設定の削除、出荷先カードを外す、写真・添付の取り下げ、パッキングリストを一覧から外す、箱詰め案の作り直し／外す、送金完了の記録を外す、商品を休眠にする、予約の解放、ユーザーの倉庫・ロールを外す、入荷希望リストの削除、国外拠点の読み込みの取り消し。
- **ダイアログのまま残したもの**: 次のものは、画面の中央で手を止めて読むべき確認なので、これまでどおりダイアログにした。
  - 在庫が動く操作: 出庫・入荷・検品の確定や取り消し、在庫調整、棚卸の確定、取込の反映や取り消し。
  - 元に戻せない削除: 商品、価格台帳、アラート、カタログ、AIキー、システムの初期化。
  - 二重登録などの警告。
  - 中身に一覧や入力があるもの。
  - 数字1つだけの入力や、候補から選ぶ画面。

## 0211: 月ごとの収益（すべての出荷から）と、出荷先カードを詳細の上部へ

**出庫の詳細**: 出荷先カードを、下の別枠から上部の「出庫元の倉庫」の下に移した。予定日・倉庫・数量・レートと同じ場所で一目でわかる。
- 1行に「出荷先: 会社名 · 英語名 · 港 · 条件」と出す。「カードを選び直す」、コピー、カード全体の開閉ボタンを並べた。
- 未選択のときは、同じ場所に赤で「出荷先カードを選ぶまで『出庫した』は押せません…」と出す。

**月ごとの収益（収益ダッシュボードの最上部）**
- DB: `profit_by_month(p_from, p_to, p_warehouse_id)`。月×商品ごとに、数量・売上・（仕入値がわかる分の）売上・原価・仕入値なしの数・レートなしの数を返す。仕入値を見る権限がある人だけが使え、見られる倉庫の分だけを集計する。
- 売上: 出庫済み（取り消し・日付未定を除く）の出荷明細の全行。在庫外出荷も含む。
  - 単価（税抜。なければ金額÷数量）×出た数。在庫の行は実際に出庫した数、記録だけの行は数量で数える。
  - 元はその出荷明細のレートで円にする。レートのない通貨の行は円にできないので別に数える。
- 原価: 「仕入れ値の履歴」から、出荷日以前で最新の仕入値を使う。なければ出荷日の後で最初のものを使う。履歴とは、取り込んだ仕入先の請求書・明細と、手入力の仕入値のこと。
  - 仕入値がない行は収益から外し、「仕入値がわからない n個（売上 ¥…）」として別に出す。仕入値がないまま売上がそのまま利益に見えることを防ぐため。
- 画面:
  - 期間（6・12・24か月）、表示（収益・売上・原価）、メーカー、商品の検索で絞り込める。商品一覧の行を押すと、その商品だけになる。
  - 月ごとの棒グラフは一軸で 0 が基準。プラスは青、マイナスはオレンジ（色覚の違いでも見分けられる組み合わせ）。棒に触れると、その月の売上・原価・収益が出る。
  - 下に同じ数字の表（月・数量・売上・原価・収益・利益率・仕入値なし）と、商品ごとの期間合計（収益の多い順）を置いた。
  - 価格を隠す設定のときは出さない。
- テスト: DB は自分で作った商品・出荷先・出荷だけを使い、ロールバックで確認した。
  - ペン10本を100円で売り、出荷日以前の仕入値60円 → 売上1,000・原価600。
  - 仕入値のないノート3冊 → 収益から外れ、仕入値なしとして数える。
  - 今月20元×5本、レート21 → 売上2,100、原価は直前の仕入値70円で350。

## 0212: 必須項目の設定 — 収益に使う数字を入荷・出荷の時点で必須に（システム管理者が調整）

**確認した結果**: これまで入荷の仕入単価と出荷明細の単価は、ファイルにあれば保存されていた。ただし空でも登録・出庫ができた。今のデータは入荷62行・出荷72行すべてに単価が入っている。

**ルール（初期値はすべて必須）**
- `receipt.unit_price`: 入荷（仕入先のファイル・発注の取込）の各行の仕入単価。
  - 税抜単価を使う。なければ税込単価、それもなければ金額÷数量。
  - 予定外の入荷は対象外。単価は後から届く請求書で決まるため（請求書待ち）。
- `shipment.unit_price`: 出庫・在庫外出荷の各行の出荷単価（なければ金額）。
- `shipment.fx_rate`: 元の行があるときのレート（1元＝?円）。
- `shipment.destination_card`: 出庫済みにするときの出荷先カード（0210 をルール化）。

**DB**
- 表 `system_requirements` に、外したルールだけを記録する。行がなければ必須。
- 関数:
  - `requirement_on(key)`: そのルールが今オンかどうか。
  - `requirements_list()`: 誰でも読める。編集できるかどうかも返す。
  - `requirement_set(key, required)`: system_admin だけが使え、監査ログに残る。
  - `is_system_admin()`: 呼んだ人が system_admin かどうか。
- 入荷のチェック: `stock_file_stage` と `stock_file_import`（追加モードのとき）が、渡された行の単価を確かめる。足りなければ `requirement_missing:receipt.unit_price:行番号` を返す。`unplanned_stage` はこのチェックを外して呼ぶ。
- 出荷のチェック: 出庫済みになる時点の遅延トリガー（0210）が `outbound_requirement_problem` で確かめる。
  - 在庫外出荷にも同じトリガーを追加した（`outbound_requirements_proxy`）。
  - 夜の自動出庫は、ルールを満たさない予定を出庫済みにせず残す。
- 出庫予定の登録時は止めない。単価は出庫前に「中身を直す」で入れられる。

**アプリ**
- 管理 →「必須項目の設定」: 作業ごとに必須のものを一覧する。
  - 作業は、入荷、予定外の入荷、検品、出庫予定、出庫、在庫外出荷、在庫調整・棚卸。
  - 外せない「固定」と、スイッチで外せる「必須／任意」を並べ、最後に変えた人と日時を出す。
  - スイッチを使えるのは system_admin だけ。必須を外すときは、横に確認が出る。
- 入荷の取込: ファイルの単価を行と一緒に送る。単価がない行があると、反映の前に行番号付きで止める。
- 出荷明細の取込: 今すぐ出庫・在庫外出荷のとき、単価がない行があれば行番号付きで止める。
- 出庫の詳細: 「出庫した」の確認に、単価がない行・レートがないことを赤で出し、そのあいだは実行ボタンを押せない。
- サーバーからのエラーは「仕入単価がない行があります（2, 5行目）…」のように表示する。
- テスト: DB は自分で作った行だけを使い、ロールバックで確認した。
  - 単価のない入荷・出庫・在庫外出荷は拒否された。単価があれば通った。予定外の入荷は通った。
  - ルールを外すと、単価がなくても通った。

## 仕入ファイル・出荷ファイルで、読み込まれない理由を表示する（アプリのみ）

読めなかった行やファイルを、理由と行番号をつけて画面に残すようにした。DB は変えていない。

**出荷明細の取込**
- 読み込まなかった行: 数量・JAN・品番のどれもない行（合計・小計・備考など）を、これまで黙って飛ばしていた。今は「読み込まなかった行 n件（4, 5行目）：…のため」と出す。マウスを当てると、その行の中身が見える。
- 1行も読めないシート:
  - これまでは決まった文で「数量と、JANまたは品番の列が見つかりません」と出していた。
  - 今は足りないものを具体的に出す（見出しの行がない／「数量」の列がない／「JAN」も「品番」の列もない）。
  - 見出しの下に行がないときも、そう出す。
- 開けないファイル（壊れている・パスワード付き）や、AI が読み取れなかった理由: 一瞬のお知らせだけでなく、次のファイルを選ぶまで画面に赤字で残す。
- 出荷単価がない行: 必須項目（0212）が有効なとき、取込の時点で行番号を出す。
  - 出庫予定として登録するときは注意（黄）で「出庫までに必要」と出す。
  - 今すぐ出庫・在庫外出荷のときは赤で「このままでは出庫・記録できません」と出す。

**仕入ファイルの取込**（JAN なし・数量が読めない・未登録の商品の理由は、これまでどおり行ごとに出す）
- 仕入単価がない行: 必須のとき、反映を押す前に行番号・JAN・商品名つきで一覧する。
- 商品ではない行（支店名・住所・空行など）: 件数だけでなく行番号も出す。

## 0213: 在庫外出荷の委託手数料と、収益を自社在庫・在庫外に分ける

在庫外出荷は「自社が仕入れた商品（地域配分で仕方なく取る分）を、他社の倉庫から手数料を払って出荷してもらう」取引。商品の持ち主は自社なので、自社が本人として売っている扱いになる。

- 売上は総額で計上する。
- 委託手数料は費用として収益から差し引く。

**DB**
- `outbound_files.fee_jpy`：一覧ごとの委託手数料（円）。
- `outbound_file_set_fee(p_id, p_fee)`：手数料の設定。出庫完了の権限が必要。マイナスは不可。監査ログに残す。
- `outbound_file_detail` と `outbound_files_list` が `fee_jpy` を返す。
- `profit_by_month_split`：`profit_by_month`（0211）の行に、区分（`stock`＝自社在庫から／`proxy`＝在庫外出荷）と手数料の取り分（`fee`）を足したもの。
  - 手数料は、一覧の各行に売上額の比率で割り振る。
  - 一覧に価格がまったくない時は、数量の比率で割り振る。

**画面**
- 在庫外出荷の読み込み設定に「委託手数料」欄。依頼元は「委託先」に名前を変えた。
- 在庫外出荷の詳細に手数料を表示し、そこから後で入力・修正できる。未入力の時は注意色で示す。
- 月ごとの収益：
  - 「すべて／自社在庫から／在庫外出荷」の切り替えを追加。
  - 合計に委託手数料を表示し、自社在庫・在庫外それぞれの収益も並べる。
  - 表に「仕入原価」と「委託手数料」の列。
  - 「費用」の指標は仕入と手数料の合計。
- 在庫外の商品の仕入値も、ほかの商品と同じく仕入ファイルと仕入れ値の履歴から取る。

## 0214: 輸送費と、費用の証拠（請求書）

**業界でのやり方**
- 出荷にかかる運賃（発送費・荷造運賃）は販売費として扱う。
- 運送会社の請求は月締めで、出荷の後に届くことが多い。
- そのため、予定の段階では見積の金額を入れ、請求書が届いたら実際の金額に直す。
- 締めた後の修正は責任者だけが行い、記録を残す。

**DB**
- `outbound_files.freight_jpy`：一覧ごとの輸送費（円・税抜）。
- `outbound_file_set_freight(p_id, p_amount)`：輸送費の設定。マイナスは不可。監査ログに残す。
- `outbound_costs_editable(p_id)`：費用を変更できるかの判定。輸送費・委託手数料・証拠ファイルに共通。
  - 出庫の権限がある人は、出庫済みになるまで変更できる。
  - 出庫済みの後は、システム管理者だけが変更できる。
  - 在庫外出荷は他社が出荷した後に記録し、請求も後から届くので、常に変更できる。
  - 0213 の `outbound_file_set_fee` にも同じ判定を加えた。
- `outbound_cost_files` とバケット `cost-evidence`（パスは `<倉庫id>/<一覧id>/<ファイル>`）：証拠ファイル。
  - `outbound_cost_file_add` で追加し、`outbound_cost_file_remove` で外す。外しても記録とファイルは残る。
  - 追加と取り外しは監査ログに残す。
- `outbound_file_detail` に `freight_jpy`・`costs_editable`・`cost_files` を追加。`outbound_files_list` に `freight_jpy` を追加。
- `profit_by_month_costs`：0213 の集計に、輸送費の割り振り（`freight`）を加えたもの。手数料と同じく、売上の比率（なければ数量の比率）で割り振る。

**サーバー**
- import-plan に `read_cost` モードを追加。証拠ファイルの請求額（税抜・消費税・税込）をAIが読む。
  - PDF・画像・Excel・CSV に対応。
  - 読むだけで保存はしない。費用を変更できる人だけが使える。

**画面**
- 出庫の詳細に「輸送費」の行を追加（在庫外出荷は委託手数料の行も）。
  - 証拠ファイルはチップで表示し、押すとその場で開ける。
  - 「金額・証拠」ボタンで右のドロワーが開く。
    - 金額（税抜）を入力できる。
    - 証拠のファイルを追加できる。金額が未入力なら、最初のファイルをAIが読んで税抜の金額を入れる（確認してから保存する）。
    - ファイルごとに「開く・ダウンロード・金額を読み取る・外す」ができる。
  - 変更できない時は、鍵のアイコンと理由を表示する。出庫済みの一覧を管理者が直す時は注意書きを出す。
- 出庫予定・在庫外出荷の読み込み画面に、輸送費の欄（任意）を追加。
- 月ごとの収益：
  - 輸送費も費用に含める（合計・表の列・グラフの「費用」・ツールチップ）。
  - 自社在庫・在庫外それぞれの収益も、輸送費を引いた後の金額にする。

## 収益ダッシュボード: 1か月を選んで見る

- 「月」のプルダウンで、期間の中から1か月を選べる。
  - グラフの棒、または表の月を押しても選べる。もう一度押すと期間全体に戻る。
- 1か月を選ぶと、次の3つがその月だけの数字になる：
  - 合計（「2026/11の合計」）
  - 仕入値が分からない分の注意
  - 商品ごとの順位
- 選んだ月は、グラフで色を濃くし、表でも選択中の表示にする。チップの×で解除できる。
- 商品ごとの順位は、「自社在庫から／在庫外出荷」の切り替えにも合わせるようにした。
- 売上はあるのに仕入値が分かる出荷が一つもない時は、収益の棒が0になる理由と、「売上」に切り替える案内を出す。

## メニューの並び: 会計・管理・システム管理

- **収益ダッシュボード**（`sc_dashboard`）を「サプライチェーン」から「会計」に移し、税理士用ファイルの隣に置いた。
  - サプライチェーンのほかの画面はメニューに出していないので、「サプライチェーン」の見出しはメニューから消える。
  - URL は変わらない。
- 新しいカテゴリー「**管理**」（`administration`）：通常の管理者も使う画面をまとめた。
  - 自社情報・取引先・ロケーション・レポート作成。
  - 管理者ユーザーには、初期設定で表示する。
- 元の「管理」（`management`）は「**システム管理**」に名前を変え、システム管理者（system_admin）だけに表示する。
  - `FeatureGroup.adminOnly` と `isSystemAdminProvider` で判定する。company_admin にも表示しない。
  - メニューの見出しに「🔒 システム管理者のみ」と表示する。
  - 表示設定の画面では、この中の画面を「システム管理者のみ（変更できません）」と表示し、チェックを出さない。
  - 画面の権限チェックはサーバー側でも従来どおり行う。今回はメニューに出すかどうかを変えただけ。

## レポート作成: 月の選択、列ごとの絞り込み、A4縦の表示、Excel/PDF

- **月の選択**：「月」のプルダウン（直近24か月）で、その月の1日から末日までを開始日・終了日に入れる。日付を手で選ぶと、月の選択は外れる。
- **終了日の修正**：これまでは終了日を0時0分で送っていたため、終了日当日のデータが抜けていた。今は端末の時刻でその日の23:59:59.999まで含める。
- **結果の見せ方**（`ReportView`）：
  - 内部のID（id、warehouse_id、actor_user_id など）は出さず、見出しを日本語にする（日時・倉庫・種類・JAN・商品名・変更前・数量・変更後 など）。
  - 種類の値は日本語にする（ADJUST → 在庫調整 など）。国の列は、国が2つ以上あるときだけ出す。
  - A4縦のページ（794×1123を縮小表示）に、1ページ30行で並べる。
    - 1ページ目にタイトルと条件、2ページ目以降はタイトルを小さく、見出し行は毎ページに出す。
    - 最後のページに合計を出す。合計するのは「数量」だけ（変更前・変更後や価格は足しても意味がないため）。
    - 下に作成日時とページ番号。
- **列ごとの絞り込み**：列のチップを押すと、その列の値の一覧が開く。検索・すべて選ぶ・すべて外すができ、チェックした値の行だけ残す。絞り込みの内容は条件の行にも書く。
- **ダウンロード**（`report_export.dart`）：
  - Excel：タイトル・条件・作成日時を上に置き、見出し行、行、合計の順。数量は数値として入れる。
  - PDF：A4縦。見出し行は毎ページ、行は薄い縞模様、数値は右寄せ、ページ番号付き。
- **PDFの日本語フォント**：`assets/fonts/pdf/ipag.ttf`（IPAゴシック、改変なし、IPAフォントライセンスv1.0を同梱）。
  - PDFを作るときだけ読み込む。
  - PDFには使った文字だけを埋め込むので、ファイルは小さい（48行で約35KB）。
- 保存済みレポートの一覧は、結果より上（実行ボタンの下）に移した。

## 0215: 作業実績（入荷・出庫・メモの月次記録）

毎月の作業実績の記録と、そこから作る覚書のための一覧。レポート作成（商品ごとの在庫の動き）とは別の画面で、メニューは「管理」の中。

**DB：`work_log(p_from, p_to, p_warehouse_id, p_amounts)`**
1か月の作業を、1件ずつ日付順に返す。取り消したものは入れない。
- **入荷**（予定外の入荷は区分を分ける）：在庫を入れた日（まだなら取り込んだ日）。
  - 仕入先・倉庫・ファイル名・行数・数量（入庫済みは入れた数、検品待ちはファイルの数）・状態。
  - メモ、請求書なしの理由、書類の日付。
- **出庫・在庫外出荷**：出た日（予定は予定日）。
  - 出荷先カードの名前（なければ出荷先の文字）・倉庫・ファイル・行数・数量・不足・箱数・状態。
  - メモ。在庫外出荷は委託先もメモ欄に入れる。
- **メモ・指示**：倉庫メモ。カレンダーのメモはその日、掲示板のメモは書いた日。
- **金額**：`p_amounts` が true で、価格を見る権限がある人にだけ返す（請求額・出荷金額・委託手数料・輸送費）。
- 入荷・出庫・メモは、それぞれを見る権限と倉庫の範囲に従って返す。

**画面（作業実績）**
- 初めは今月を表示する。月・倉庫・区分（入荷／予定外の入荷／出庫／在庫外出荷／メモ・指示）で絞り込める。
- 結果はレポート作成と同じA4縦の表示。取引先（仕入先・出荷先）・倉庫などの列でも絞り込める。ExcelとPDFでダウンロードできる。
- メモ・指示の列は省略せず、折り返して全文を載せる。ページは行の高さに合わせて分ける（`paginateReport`）。
- 条件の行に「入荷 n件・出庫 n件・在庫外出荷 n件・メモ n件」の内訳を出す。
- 「金額も載せる」は価格を見られる人にだけ出し、初めはオフ。社外に渡す記録や覚書には金額を載せないことを勧める注意書きを添える。

## レポート: 入出庫履歴と入出荷実績をタブに、絞り込みをコンパクトに

- メニューの「レポート作成」を「**レポート**」にした。中は出荷手配と同じくタブで分ける（`ReportsHubScreen`）。
  - **入出庫履歴**：元のレポート作成。商品ごとの入荷・出庫・調整の動きを見る。監査ログや商品一覧もデータとして選べる。データ名「在庫履歴」も「入出庫履歴」に変えた。
  - **入出荷実績**：元の作業実績（0215）。仕入先ごとの入荷、出荷先ごとの出庫、倉庫メモを月ごとにまとめたもの。
  - 名前を変えた理由：「作業実績」は業界では作業時間や人時生産性を指すことが多い。仕入先・出荷先ごとの入荷と出庫の記録は「入出荷実績」と呼ぶのが一般的。
  - 「入出荷実績」のメニュー項目（`work_log`）はメニューに出さず、URLから開くとレポートの2つ目のタブが開く。
- **絞り込みを1行に**（`report_period.dart`）：
  - 期間は1つの欄にした。月を選ぶか、入出庫履歴では「すべての期間」も選べる。
  - あまり使わない選択肢は「⋮（その他の条件）」の中に入れた。
    - 直近3／6／12か月。
    - 期間を指定（○月〜○月）。
    - 日付で指定（入出庫履歴のみ）。
    - 状態・JAN・カテゴリ（入出庫履歴）。
    - 金額も載せる（入出荷実績、価格を見られる人のみ）。
  - ⋮で選んだ期間は欄に「2026/09〜2026/11 ×」のように表示し、×で元に戻す。⋮で入れた状態・JAN・カテゴリや金額も、チップとして表示し、×で外せる。
  - 入出荷実績の区分のチップも同じ行に並べた。

## レポート: 入出荷実績を先頭に、データを複数選択、「条件を保存」

- タブの順番を「入出荷実績 → 入出庫履歴」にした。「レポート」を開くと入出荷実績が出る。
- 入出庫履歴のデータは、プルダウンをやめて横一列のチップにした。
  - 複数を同時に選べる。実行すると、選んだデータごとにA4のレポートを順に並べる。それぞれExcel・PDFで出せる。
  - チップにマウスを乗せると、そのデータが何かの説明を出す。
    - 入出庫履歴：在庫の数が変わったすべての記録。
    - 出庫・発注：以前のしくみの記録。出荷明細や仕入ファイルからの分は、入出庫履歴と入出荷実績に出る。
    - ほかのデータにも、それぞれ説明を付けた。
- 「保存」は「条件を保存」にした。データ・倉庫・期間・絞り込みの組み合わせに名前を付けて残すもので、ファイルの中身ではない。
  - 選んだデータは `filters.sources` に入れる。
  - 一覧は「保存した条件」と呼び、どのデータを選んだかも表示する。
  - ボタンにマウスを乗せると、ダウンロードとの違いを説明する。

## 0216: 未ログインで呼べた関数を閉じる（点検 2026/11/16）

**点検した結果**
- DB：エラーログは直近24時間で0件。定期処理は5本あり、直近7日の失敗は0件。
- 在庫：在庫数と、各商品の最後の移動記録の「変更後」は全件一致。マイナス在庫・JANの重複・形式のおかしいJANはなし。
- 画面が使う主な関数15個を管理者として実行し、すべて成功。
- アプリ：静的チェックは既知の3件（info）のみ。テスト1317件はすべて通過。Web版のリリースビルドも成功。
- 性能の指摘は、外部キーの索引不足・使われていない索引など、今のデータ量では影響のないものだけ。

**この移行で直したこと**
- 所有者の権限で動く関数のうち19個が、公開キー（未ログイン）でも呼べる状態だった。
  - 中で権限を確認しているので、変更はできなかった。
  - ただし `user_display_name` は、ユーザーのIDが分かれば名前とメールアドレスを返せた。
- これらはログインした人とサーバー関数だけが呼べるようにした。
- `my_access` と `my_roles` は、未ログインなら「誰でもない」と返すだけなので、開けたままにした。

**残っている設定項目**
- 漏えいしたパスワードの使用を防ぐ機能（Auth の設定）がオフ。
- `pg_net` 拡張が public スキーマに入っている。
- `normalize_barcode` の search_path が固定されていない。

## 0217: ユーザーは「区分」で切り替える、役割を外すときの安全策、normalize_barcode

**ユーザー管理**
- 区分は3つで、それぞれ役割1つに対応する。ユーザー追加（0194）と同じ対応。
  - 通常 ＝ floor_staff（現場スタッフ）
  - 管理者 ＝ warehouse_manager（倉庫責任者）
  - ADMIN ＝ system_admin（システム管理者）
- 画面では、役割のチップ（×で外せた）と「ロールを追加」をやめ、区分を選ぶメニューにした。
  - 選ぶと、変更前と変更後を示して確認を出す。キャンセルすれば何も変わらない。
  - 各区分でできることを、メニューの横に表示する。
  - 自分の区分は変えられない（鍵のアイコンで表示）。
- `set_user_tier(user, tier)`：ユーザーの役割を、その区分の役割1つにそろえる。
  - システム管理者だけが実行できる。
  - 先に新しい役割を付けてから、ほかの役割を外す。役割が1つもない瞬間を作らないため。
  - 監査ログ `user.tier_set` に、変更前の役割も残す。
- `revoke_user_role` に安全策を2つ足した。
  - 自分のシステム管理者を外せない（`user_role_self_admin`）。
  - 最後のシステム管理者を外せない（`user_role_last_admin`）。
- 役割の一覧（Receiving・Picker など13種）はDBにそのまま残す。今使っているのは上の3つだけ。

**normalize_barcode**
- `search_path` を固定した。DBの標準の機能だけを使う関数なので、動きは変わらない。
- `pg_net` は public のまま。移すには入れ直しが必要で、定期処理が止まるため。

## スマートフォン・タブレット対応（レスポンシブ）

PC 向けの画面はそのままに、iPhone・iPad で開いたときに崩れないようにした。

- 画面の骨組みは既に幅で切り替わる（`core/ui/responsive.dart`）。900px 未満はサイドメニューがドロワー（☰）になり、600px 未満は上部バーも詰める。
- 全画面を iPhone 縦（390×844）、iPad 縦（820×1180）、iPad 横（1180×820）の幅で、全テスト（1317件）を通して確認した。「はみ出し（overflow）」が出たのは次の4か所だけで、いずれも直した。
  - 出庫日 未定の行（出荷明細の取込・在庫外出荷）: 幅 600px 未満では「開いて編集」の文字を省き、「日付を決める」ボタンをアイコンのみ（ツールチップ付き）にする。
  - 入荷希望リスト: 番号を省略表示（…）にする。
  - 箱の編集: 進み具合の表示を折り返せるようにする。
  - 出荷の詳細: 箱ごとの操作ボタンを折り返せるようにする。
- PC では何も変わらない。折り返しは場所が足りないときだけ起き、アイコン化は 600px 未満だけで起きる。
- 列の多い表は横にスクロールし、A4 のプレビューは画面幅に合わせて縮む（従来どおり）。

### 開発中のコンソールに出ていた警告（幅 0 のウィンドウ）

`flutter run -d chrome`（デバッグ）で、ダッシュボードの KPI グリッドから `crossAxisExtent > 0.0` の警告と、続けて「RenderFlex overflowed」が出ていた。

- **原因:** ブラウザがウィンドウの大きさを一瞬ほぼ 0 と伝えたときに起きる。たとえば、タブを裏に回したとき、最小化したとき、DevTools を開閉したとき、サイズを変えている途中など。そのとき全画面が幅 0・高さ 0 で組み直され、グリッドとシェルの縦並びが警告を出していた。
- **影響:** 画面には出ない。どちらもデバッグ版だけの確認で、リリース版では表示されない。
- **対策:** アプリの土台を `MinimumLayoutSize`（`core/ui/responsive.dart`）で包んだ。幅 320 × 高さ 400 より小さいときはこの大きさで組み、はみ出す分は切って表示する。通常の大きさではこれまでとまったく同じ形で組まれ、ウィジェットの構成も変わらないので、開いている画面の状態も失われない。
- **テスト:** `dashboard_section_test` で、0×0・0×900・1200×0・1×1 にしても例外が出ないことを確かめる。安全策を外すと同じ `crossAxisExtent` の警告で失敗することも確認した。

### 0218–0219 — 識別コード・入出庫履歴の改良・商品カテゴリー・仕入先回答

**1. 識別コード（発注で取り込む請求書・納品書）**
- 仕入先が商品のくくりごとに付ける短い英字の記号（HL・BL・BH など。2文字とは限らない）を、明細の行ごとに読んで保存する。
- 読み取り（`import-plan` / `document_reader.ts`）:
  - AI には「日付の横・備考欄など毎行同じ欄にあり、同じ欄に複数の種類が並ぶ記号」として `class_code` を読ませる。日付・伝票番号・品番・JAN・品名先頭の 9A/11D は識別コードではない。
  - 「20261027 HL」「11月5日 BL」のように日付と同じ欄に入ったときは、日付と記号に分ける（`inferClassCodes`）。
  - Excel・CSV は「識別コード」などの見出しで拾う。見出しが無くても、ほかに使われていない列が「2種類以上の短い英字記号」ばかりなら識別コードの列とみなす。
- 保存:
  - `master_import_lines.class_code`（0218）。取込時に `stock_file_stage` / `stock_file_import` が各行の `class_code` を保存する（0219、予定外の入荷も同じ経路）。
  - 確認の表には識別コードの列が常に出る。「識別コードをまとめて入力」で、選んだ行（初めは空欄の行）に一括で入れられる。
  - 取込のあとでも、取込の詳細画面から同じ操作でまとめて入力・変更できる（`stock_file_set_class_codes`、監査ログ `stock_file.class_codes`）。
  - 読み取り結果の Excel にも「識別コード」列を足した（注番の右）。

**2. 入出庫履歴（レポート）**
- 列を増やした:
  - 日付は日本時間の日付だけ（`movement_date`、時刻は出さない）。
  - 識別コード: 入荷元の取込行のもの。無ければその商品の最新のもの。
  - 仕入先と入荷時メモ: その在庫を入れた取込のもの。
- ⋮ →「その他の条件」に「識別コード」「入荷時メモ」を追加した。入力しても、▼の一覧（使われている識別コード・過去のメモ）から選んでもよい。
- 期間は日本時間の日付で絞り込む（`day_from` / `day_to`）。列ごとの絞り込みでも検索と選択ができる。
- 入出庫履歴・入出荷実績とも、表示・PDF・Excel（印刷設定）を A4 横にした。

**3. 商品カテゴリー（階層）**
- `product_categories`（親子のつながりで何段でも）と `products.category_id`。`products.category` には「文房具 > 筆記具 > ボールペン」のような言葉の道筋を入れ、これまでの一覧・レポートもそのまま読める。
- AI 分類:
  - 取込の確認が終わると、商品名の検索に続けて AI が分類する（`import-plan` の `classify` モード）。既にある分類の言葉をそろえて使い、2〜6段で付ける。
  - 新しく登録した商品にも、登録のあとで付ける。
  - 人が付けたカテゴリー（`category_source = manual`）は AI が上書きしない。
- 商品ライブラリー:
  - カテゴリーの絞り込みは上の階層を選ぶと下の階層もすべて含む。一覧では階層ごとに字下げして表示する。
  - 新しい「商品カテゴリー」画面: ツリーと件数、名前の変更、「カテゴリーのない商品を AI で分類」。
  - 商品の編集ではカテゴリーを「大分類 > 中分類 > …」で入力する。

**4. 仕入先回答（入荷希望リストの新しいタブ）**
- 仕入先から届いた「供給できるか・数量・納期」の回答書（在庫回答・納期回答・見積）を、ファイルとメモでためる。
- 1件ごとに次を持つ: 仕入先、回答日、対象の入荷希望リスト（任意）、件名、メモ、複数のファイル。
- ファイルはその場で開いて確認でき（PDF・画像・Excel・CSV）、あとからダウンロードできる。仕入先・件名・メモ・ファイル名で絞り込める。
- 保存先:
  - 表は `supplier_answers` と `supplier_answer_files`。
  - ファイルはバケット `supplier-answers`（`<回答id>/<ファイル>`）。
  - 権限は入荷希望リストと同じ（見る: 発注・商品の閲覧、編集: 発注・商品の管理）。

**検証:**
- DB は巻き戻しの DO ブロックで確認した。
  - 識別コードの保存・一括変更・最新コード・一覧。
  - 入出庫履歴の新しい列と、識別コード・メモ・日本時間の日付での絞り込み。
  - カテゴリーの作成・AI が人の分類を上書きしないこと・ツリーの件数・名前の変更。
  - 仕入先回答の保存・ファイル・権限・削除。
  - `stock_file_stage` が `class_code` を保存すること。
- アプリ: `flutter analyze` は従来の情報3件のみ。全テスト 1329 件が通過した。

### 0220 — 入出庫履歴の品番・種類の言葉、AI読み取り中の表示

- **入出庫履歴:**
  - JAN の右に「品番」（商品マスタの品番）を出す。
  - 「種類」の言葉を分けた。発注ファイルの取込で入った在庫は、これまで「在庫調整」と出ていた。データ上は ADJUST で、参照先が取込になっている。これを「入荷（ファイル取込）」と出し、取込の取り消し・「在庫をこの数にする」で減った分は「取込の取消・修正」と出す。「在庫調整」は人が手で直した分だけになる。
  - ほかの種類も言葉にした: 期首在庫、入荷、入荷の取消、棚入れ、ピッキング、出庫、出庫の取消、移動（入／出）、棚卸、流通加工（材料／完成品）、廃棄、仕入先へ返品、貼り替え。
- **プレビューの案内文:** 「A4縦」と残っていたのを「A4横」に直した。
- **AI 読み取り中の表示:** 発注のファイル取込で AI が読んでいるあいだ、白い紙の上を色とりどりのポインターの群れが行ごとに読み進み、読んだ行に色が付いていく動きを見せる（`core/ui/reading_swarm.dart`）。経過時間も出す。
  - 実際の進み具合とは関係のない、待ち時間のための表示。
  - 端末で「視差効果を減らす」などが有効なときは止まった絵になる。
  - 外部のリポジトリのコードは使わず、独自に作った。

**検証:**
- 実データで、取込由来の16件が「入荷（ファイル取込）」15件・「取込の取消・修正」1件になり、品番が出ることを確かめた。
- 全テスト 1332 件が通過した。

### 0221–0222 — JAN の無い請求書・PDF のプレビュー・読み取り中の表示

**JAN の無い請求書（エコーマインドの請求書など）**
- 現象: メーカーと品番しか印字されていない請求書は、AI の読み取りは正しくても全行が「JANコードが読めません」になり、何も取り込めなかった。発注の取込は JAN で商品を決めるため。
- 対処: 読み取りの直後に、JAN が空で品番がある行の JAN を品番から探す（`jans_by_code`、何も書き込まない）。探す順番は次のとおり。
  1. 商品ライブラリーの品番（メーカーも合えば）。
  2. 仕入先商品名の、仕入先のコード・品番。
  3. メーカーカタログ。品番のすぐ後に JAN がある形（「UB150.15 4902778497807」「コードPUS103T.15JAN…」）と、品番で始まる行（パイロットの「LFBTRF30EF3B ブラック | 49-02505-437847」）の両方を見る。メーカー名がカタログ名に含まれるものを優先し、チェックデジットが合い、答えが 1 つに決まるときだけ採る。
- 見つけた JAN は確認の表で黄色にし、「JANは品番から補いました（メーカーカタログ）」と出す。人が元の書類と見比べてから進む。
- 予定外の入荷の読み取りでも同じ。
- 実例: 11/13 のエコーマインドの請求書の品番 26 件中 20 件が見つかった。三菱鉛筆カタログ 18 件・ライブラリー 1 件・パイロット 1 件。
  - 見つからなかったのは UMNS05 系とパイロットの一部で、読み込んだカタログに載っていない。初回だけ JAN を入れるかスキャンすれば、次からは商品ライブラリーで見つかる。

**PDF のプレビューで文字が消えていた**
- 原因: この請求書の PDF は、色の付いた背景の画像の上に、文字を JBIG2 という形式の白黒画像で重ねている。アプリのプレビューは、印刷パッケージ（printing 5.15）が CDN から読み込む pdf.js 5.7.284 で描いている。pdf.js 5 は JBIG2 を WebAssembly のデコーダでしか読まず、printing はその設定をしていない。そのため文字の画像が飛ばされ、表の線と色だけが出ていた（同じ版の pdf.js で再現し、確認した）。
- AI（Gemini）とほかの PDF リーダーは正しく読めていたので、読み取り結果そのものは正しかった。
- 対処: `web/index.html` で `window.dartPdfJsVersion = "4.10.38"` を指定した。4.10.38 は JBIG2 を自前で読み、同じページが全文表示されることを確かめた。

**AI 読み取り中の表示（作り直し）**
- 箱全体を名前付きのポインターが飛び回り、手分けして書類の枠を描いていく。描くものは、外枠・見出しの帯・行の線・列の線・文字の枠。
- できあがったら一呼吸おいて消え、別の形の書類を描き直す。
- 外部リポジトリのコードは使わず、独自に作った。動きを減らす設定では、完成した一枚を止めて見せる。

**検証:**
- `jans_by_code` を実際の 26 品番で確かめた（20 件見つかり、カタログ本文と一致）。
- 品番から JAN が入り、見つからない行は従来どおり外れることのテストを追加した。
- 全テスト 1333 件が通過した。

### 0223 — JAN の無い請求書の JAN を、より確実に（エコーマインド向け）

エコーマインドの請求書には JAN が無く、メーカーと品番だけが印字されている。JAN の探し方を増やし、確かめる仕組みを足した。

**探す順番（`jans_by_code`、上で見つかればそこで決まる）**
1. 商品ライブラリーの品番。
2. 仕入先商品名の、仕入先のコード・品番。
3. 過去の取込（新規）。同じ品番の行で、人が元の書類と見比べて確認した JAN。取込で保存している読み取り結果のうち `human_checked` で、外していない行を使う。2 回目からは前回の確認がそのまま使われる。
4. メーカーカタログ（0221/0222）。
5. 以前ネットで見つけたもの（新規）。`code_jan_lookups` に確からしさ 0.7 以上で保存したもの。

**それでも無いものは AI がネットで探す（新規、`import-plan` の `lookup_jans`）**
- メーカー・品番・品名で、メーカー公式・カタログ・大手通販を Google 検索する。品番が色番号まで完全に一致するものだけを答えさせる。
- 答えを採る条件:
  - チェックデジットが合う。
  - そのメーカーの会社番号（いま持っている JAN の先頭 7 桁。`maker_jan_prefixes`。三菱鉛筆は 4902778、パイロットは 4902505 など）で始まる。合わないものは捨てる。
- 見つからなかった品番も記録し、30 日は探し直さない（`code_jan_recent_misses`）。
- 一度に 3 件ずつ、3 本同時に問い合わせる。読み取り中の表示の下に「JANが印字されていない品番を、AIがネットで探しています n/m」と出す。
- 予定外の入荷の読み取りでも同じ。

**書類に無かった JAN の目印**
- 確認の表の JAN の欄と、取り込む行の一覧に小さな印を付ける。
  - ネット検索: 紫の「✨AI」。
  - それ以外: 「カタログ」「ライブラリ」「仕入先」「過去」。
- 印にマウスを重ねると「JANは品番から補いました（AIのネット検索）。元の書類と見比べてください」と出る。
- 欄は黄色のままにする。人が JAN を書き換えると印は消える。

**検証:**
- DB は巻き戻しで確認した（会社番号・保存・再利用・探し直さないこと）。
- AI の答えの確かめ方（チェックデジット・会社番号）は Node で確認し、Deno テストも追加した。
- 取込画面のテストで、カタログ → AI の順に入り、印が付き、書き換えると消えることを確かめた。
- 全テスト 1333 件が通過した。

## 読み取り検査（システム管理・0224）

読み取りを改善するための記録です。発注（ファイル取込）・予定外の入荷・出庫（ファイル取込）でファイルを読み取るたびに、問題のあった箇所を文章で残し、読み取ったファイルと一緒にサーバーに保存します。別のPCやブラウザーからも同じ一覧が見られます。

- 種類は6つです。
  - 読み取れなかった: JANが無い、数量が無い、見出しの意味が分からない、人が行を追加した。
  - 読み間違い: 読み取り結果の確認で人が直した値（「100」→「10」）、人が外した行。
  - 候補が複数: AIの2つの読みが食い違った、品番や数量に別の候補が出た。
  - 対処できた: システムの対処で補えたもの。対処の内容も残します（品番からJANを補った、金額÷単価で数量を出した、指数表記のJANを戻した、見出しをAIや学習済みの対応で判断した、JAN列を中身から推定した）。
  - 対処できなかった: JANや数量が無いまま取り込めなかった行、ファイル全体が読めなかった場合（AIの上限など）。
  - 要確認: チェックデジット、合計の不一致、商品ライブラリーに無いJAN、読まなかった行（合計・備考）。
- 同じ読み取りは1件にまとめます（`client_id`）。読んだ時点で記録し、確認表を閉じたときに人の修正を加えて上書きします。問題が無かった読み取りは残しません。元のファイルは最初の1回だけ保存します。記録は裏で行い、失敗しても取込の作業は止めません。
- 保存先は専用の `reading_audits` テーブルと `reading-audits` バケットです。
  - 商品・在庫・取込など、ほかのテーブルとはつながっていません。既存のテーブルは変えていません。
  - テーブルは直接読めません（RLSのみ）。関数 `reading_audit_save`・`reading_audit_attach`・`reading_audits_list`・`reading_audit_remove` から使います。
  - 記録は、ファイルを読んだ本人だけが書けます。
  - 見られる人・削除できる人は、システム管理者と、監査ログ・ユーザー管理・AI確認・在庫調整・商品管理・発注管理・レポート閲覧・レポート管理・出荷のどれかの権限を持つ人です（0225）。倉庫責任者・在庫管理・購買・営業の管理者も含みます。
- 画面は「管理」→「読み取り検査」です（0225でシステム管理から移しました。通常ユーザーには、表示設定で出さない限り出ません）。ファイルの一覧として次のことができます。
  - ファイル名・仕入先で検索、画面と種類で絞り込み。
  - 文章のコピー、1件ずつまたは表示中をまとめてMarkdown（.md）で保存。
  - 元のファイルのダウンロード。
  - 1件ずつまたは表示中をまとめて削除。
- 削除すると、記録とファイルを完全に消します。元には戻せません。
  - 消すのはエッジ関数 `reading-audit`（POST `{ids}`）です。呼んだ人の権限（`reading_audit_can_view`）をその人のトークンで確かめてから、サービスロールで消します。システムの初期化・期限切れ削除と同じ方式です。
  - 消すのは `reading_audits` の行と、`reading-audits` バケットの `<id>/` 以下のファイルだけです。
  - 前の版で一覧から外した記録（`removed_at` あり）も、次に削除したときに一緒に消えます。
  - ファイルが消せなかった記録は、行を残して一覧から外すだけにします。そのため、行の無いファイルは残りません。
- 前の版でブラウザーに残した記録（`reading_audit_v1`）は、画面を開いたときに一度だけサーバーへ送り、ブラウザーからは消します。
- AIが出した別候補（`alternatives`）も、アプリの読み取りデータ（`MasterLine.alternatives`）に残すようにしました。

## 初期化・識別コード・読み取り検査の手直し（0226）

- システムの初期化（0226）
  - 0175のあとに足した表を一緒に空にします。これまで、商品を指している表が残っていたため、「商品ライブラリー」を選ぶと外部キーのエラーで止まっていました。
  - 「これまでの作業」に加えるもの: 出庫ファイル（明細・梱包・梱包リスト・運賃の証拠）、国外の仮想在庫の取込と出荷、仕入先回答。
  - 「商品ライブラリー」に加えるもの: 入数、仕入価格の履歴、カテゴリー。
  - 「AIが調べた」に加えるもの: 品番から調べたJAN。
  - そのファイル（`outbound-files`・`cost-evidence`・`overseas-files`・`wish-files`・`supplier-answers`）も空にし、初期化前の件数にも入れます。
  - 国外の拠点とそのメモ、読み取り検査の記録は残します。
- 識別コードをまとめて入力
  - 選べるコードは、このファイルの行にあるコードと、これまでに登録した取込のコード（`class_codes_in_use`）の2段に分けて出します。
  - 固定の候補はありません。コードは、取込を登録したときにその行と一緒に保存されます。
- 読み取り検査
  - 「自社商品なし」（`unresolved`）は読み取りの問題ではないので記録しません。商品ライブラリーが若いうちは、ほとんどの行に付くためです。
  - 出庫で、JANが商品ライブラリーに無いだけの行も記録しません。
  - 「確認の読み取りなし」（`not_verified`）は、ファイル全体で1件にまとめます。AIの2回目の照合が、時間切れやAIの上限でできなかったという意味です。
  - 画面では、1件ずつチェックして選んだものだけをMDで保存・削除できます。
  - 「古い記録を削除」で、7日・30日・90日より前の記録をまとめて削除できます。

## エラーログ（0227）

アプリの中で起きたエラーを自動でサーバーに記録し、システム管理 →「エラーログ」で確認・保存・削除できます。

- 記録するエラーは3種類です。
  - 通信: サーバー（DB・関数・ファイル）への要求が失敗したとき。サーバーの返した文言、通信先（`POST /rpc/…`、`?`以降は除く）、状態コードを残します。ログインの更新で救われた要求、取り消した要求、ログインの期限切れ（401）、エラーログ自身の送信は記録しません。
  - 画面: 画面の表示中のエラー（`FlutterError`）。スタックも残します。
  - 予期しない: どこでも受け止められなかったエラー。
- 一緒に残す内容: 起きた人、開いていた画面（URLの#以降）、端末（ブラウザー名）、時刻。
- 同じ人の同じエラーが10分以内に続いたときは、1件にまとめて回数と最初・最後の時刻を残します。
- 量の上限
  - アプリ側: 同じエラーは30秒に1回、1分に20件まで送ります。
  - サーバー側: 1人1時間に300件まで受け付けます。
- ログイン前のエラーは記録しません。送れなかったものは、最大50件までアプリに残して次の機会に送り直します。
- 保存先は専用の `app_error_logs` テーブルで、ほかの表とはつながっていません。
  - 書き込みは関数 `app_error_log` だけで行います。
  - 見られるのは、監査ログまたはユーザー管理の権限を持つ人と、システム管理者です。
- 削除はエッジ関数 `app-error-log` が完全に消します（`{ids}` または `{older_than_days}`）。権限は `app_error_log_can_view` で確かめます。
- 画面でできること
  - 期間（1日・7日・30日・すべて）、種類、文言・画面・人での検索。
  - 詳細（スタック）の表示と、文章のコピー。
  - 表示中や選んだものをMarkdownで保存。
  - 選んだもの・表示中・7日/30日/90日より前を削除。
- サーバー側だけで起きて、アプリに返らないエラー（定期処理など）は、これまでどおりSupabaseのログで見ます。

## カードの管理者と完全削除（0228）

- 取引先・価格台帳の仕入先カード
  - 追加・編集・有効/無効・完全削除は、システム管理者（`system_admin`）だけができます（`partner_can_manage`）。
  - 対象の関数: `create_trading_partner`・`update_trading_partner`・`set_trading_partner_status`・`set_trading_partner_country`・`set_partner_codes`。
  - 番号の付け方と読み方メモは、これまでどおり `partner.manage` で変えられます。
  - 価格台帳の「仕入先ごと」のカードにも「仕入先を追加」と ⋮（編集・完全に削除）を付けました。
- 取引先の完全削除（エッジ関数 `card-erase`、`{kind: "partner", id}`）
  - 先に `partner_erase_check` で次の3つを数えて画面に出します。
    - 使っている作業の記録: 納品予定・納品照合・出荷・発注書・受注・ロット・請求書
    - 取引先の記載がなくなるもの: 取込・書類・入荷希望リスト・出荷先・出庫明細・商品の優先仕入先
    - 一緒に消えるもの: 仕入先の商品名・価格台帳の条件・仕入価格の履歴・覚えた見出しと表記・先方のコード
  - 使っている作業の記録がある間は削除できません。その場合は「無効」にします。
  - 「未確認（要手動確認）」はシステムが使うため削除できません。
  - 削除したことは監査ログに残します（`card_erased_note`）。
- 国外の仮想在庫の出荷先カード
  - 追加・編集・使わない拠点にする・デフォルトの設定・完全削除は、システム管理者と管理者ができます（`is_manager_or_admin` → `overseas_can_manage`）。管理者とは、倉庫責任者・在庫管理・購買・営業です。
  - 在庫の報告の取り込みは、これまでどおり `overseas_can_edit` で行えます。
  - デフォルトは `overseas_site_set_default` で1枚だけ（外すこともできます）。
  - 完全削除（`card-erase`、`{kind: "overseas_site", id}`）では、在庫の報告・出荷の記録・メモと、それぞれのファイルも消えます。
  - 出荷先カード自体は残ります。また出荷すると、新しい国外の仮想在庫のカードが作られます。
- 画面の表示
  - 権限のない人には、追加・編集・削除のボタンを出さず、誰ができるかを書きます。
  - サーバー側でも同じ判定で断ります。

## ユーザー区分の呼び名

画面に出す3つの区分の名前を、一般的な呼び方にそろえました。変わったのは表示名だけで、権限・役割・データ（`menu_visibility.tier` の admin / manager / user など）はそのままです。

| これまで | これから | 当てはまる役割 |
|---|---|---|
| ADMIN | システム管理者 | system_admin・company_admin |
| 管理者 | 責任者 | 倉庫責任者・在庫管理・購買・営業 |
| 通常 | 一般ユーザー | それ以外（現場スタッフなど） |

- 「管理者に依頼してください」などの文も「システム管理者」に直しました。
- ユーザーをまとめて追加するときの貼り付けは、新しい名前（一般ユーザー・責任者・システム管理者）も、これまでの名前（通常・普通・管理者・ADMIN）も読み取ります。

## エラーログは監査ログのタブに・操作できずの記録

- エラーログは「監査ログ」画面の2つ目のタブにしました（1つ目は「操作の記録」）。メニューの「エラーログ」はなくし、`#/error-log` のリンクは監査ログのエラーログタブを開きます。
- ルール上できない操作は、エラーログに「操作できず」として残します。中身は、通信の記録で状態コード409のものです。
  - 例: 使われている取引先の削除、「未確認」の削除。
  - アプリが事前の確認で断った場合も、`POST /rpc/partner_erase_check` 409 として記録します。
  - 種類の絞り込みで「操作できず」だけを出せます。
- 「未確認（要手動確認）」（コード UNKNOWN、0005で作成）
  - 書類から会社を読み取れなかった納品予定や取込の受け皿で、システムが使います。
  - 取引先の一覧には出しません。
  - 価格台帳の「仕入先ごと」には、仕入れが入っているときだけ出します。読み取れなかった書類の仕入れは要確認なので、そのときだけ見えるようにしています。編集・削除のメニューは出しません。
  - 削除はできません（データベースでも断ります）。
- 監査ログでは、取引先の完全削除・国外の仮想在庫のカードの完全削除・システムの初期化を日本語で表示し、消したカードの名前も出します。

## 登録番号の確認（国税庁 Web-API・0229）

請求書の登録番号（T＋13桁）を、国税庁「適格請求書発行事業者公表システム」のWeb-APIで確認します。

- 分かること
  - 登録されていて有効か、取り消し・失効していないか、見つからないか。
  - 登録されている名前（法人・個人の別、所在地、登録日）。請求書の会社名と違うときは警告します。会社名は「株式会社」・全角半角・空白を除いて比べ、支店名などを含む場合も同じとみなします。
- 出る場所
  - 発注（ファイル取込）: 読み取った登録番号の下。
  - 納品予定の取込: 登録番号欄の下（直すとその番号で確認）。
  - 自社情報: 自社の登録番号の下。
  - 取引先: 画面上の「登録番号の確認」で、手で複数をまとめて確認。
- 仕組み
  - エッジ関数 `invoice-check`（`POST {numbers, refresh}`）が国税庁に問い合わせます。
    - 問い合わせ先: `https://web-api.invoice-kohyo.nta.go.jp/1/num?id=…&number=…&type=21&history=0`
    - 1回に10件まで。答えのJSONは項目が欠けても読めるように読みます。
  - 答えは専用の `invoice_registrations` に1週間残し、その間はそこから返します。「国税庁に再確認」で問い合わせ直します。
  - 番号の形（T＋13桁）だけを確かめ、チェック用の数字では判断しません。個人事業者の番号の決まりを公式資料で確認できていないためです。
- アプリケーションID
  - 国税庁のサイトで申請して受け取るIDが必要です（無料）。
  - システム管理者が自社情報で入れます。`integration_keys`（service `nta_invoice`）に保存し、画面にもAPIにも読み出しません。設定と削除は監査ログに残します。
  - IDがない間は「設定が必要」と表示し、国税庁の公表サイトへのリンクを出します。
- 結果の画面には、国税庁の情報であり内容は国税庁が保証するものではない旨の文を出します。

## スマホアプリ化の準備（iPhone・Android）

同じDartのコードから、Webのほかにスマホアプリも作れるように手直ししました。サーバー（Supabase）の接続先はアプリに組み込み済みなので、ビルド時の追加設定はいりません。

- Web専用だった部分のアプリ版
  - 外部ページ（メーカーのカタログ、国税庁の公表サイトなど）: スマホのブラウザで開きます（`url_launcher`）。
  - 列の幅などの設定: 端末に保存します（`shared_preferences`）。起動時に一度読み込みます（`initLocalPrefs`）。
  - 別ウィンドウ・別タブ: アプリにはないので、今までどおり、その場で開くかファイルを保存する形になります。
  - エラーログの「画面」: アプリの画面の場所（ルーター）から取ります。
- Android
  - アプリID `com.warakutrade.wms`、表示名「WMS」。
  - インターネットとカメラの許可を設定（インターネットの許可がないと、本番ビルドはサーバーにつながりません）。
- iPhone
  - `ios/` を作成。Bundle ID `com.warakutrade.wms`、表示名「WMS」。
  - カメラ・写真の利用目的の文を設定。
  - 最低 iOS 15.5（端末で文字を読む Google ML Kit の条件）。
  - 作るには Mac（Xcode）と Apple Developer の登録が必要です。
- 作り方
  - Android: `flutter build apk --release`
  - iPhone: Mac で `flutter build ipa`
  - 配布用の署名鍵はまだ設定していません。今は開発用の鍵で署名されます。Google Play に出す前に、自社の鍵を作って設定します。

## アプリ名を Chongko に

- 表示名: アプリ内の名前（appTitle・ja/en/zh）。サブタイトル「WMS」（brandSubtitle）をログイン画面とサイドバーの名前の下に添え、ブラウザのタブ名・Web アプリ名は「Chongko WMS」。スマホのホーム画面は切れないよう「Chongko」のまま、ブラウザのタブ名・説明・テーマ色（web/index.html、manifest.json）、Android のラベル、iPhone の表示名を「Chongko」に。
- ID: Android の applicationId と namespace、iPhone の bundle id を `com.warakutrade.chongko` に（まだどのストアにも出していないので今のうちに）。MainActivity も同じ package へ移動。
- マーク: 「C」が荷物（四角）を抱える形。アプリ内の BrandMark（CustomPaint）、Android ランチャーアイコン、iPhone のアイコン一式、Web のアイコン・maskable・favicon を同じ図形から作成。Android の通知アイコン（白一色・ic_stat_chongko）も同じ図形。

## 通知（0230）

- 何を: 入荷予定の登録、検品待ちのファイル、出庫予定の登録、出庫完了、エラーの記録（管理者向け）。
- 誰に: その種類に関わる権限（例: 入荷予定 → receiving.view / receiving.confirm / inspection.confirm）を持ち、その倉庫を見られる人（システム管理者・会社管理者は全倉庫）。やった本人には出さない。エラーはエラーログを見られる人とシステム管理者に。
- まとめ: 同じ種類が未読のまま 10 分以内（エラーは 1 時間）に続いたら 1 件にまとめ「他N件」。
- 仕組み: notifications / notification_prefs テーブル（RLS、関数経由のみ）。delivery_plans・master_imports（awaiting_inspection になったとき）・outbound_files（planned で登録 / shipped になったとき）・app_error_logs のトリガーで作成。通知が作れなくても元の作業は止めない（例外は握りつぶす）。文言はアプリ側（言語に合わせる）、行には種類と事実（params）だけ。
- RPC: notifications_list（直近 30 日・未読数）、notifications_mark_read（id 指定 / 全部）、notification_prefs_get / set（受け取らない種類）。システムの初期化で通知も空に。
- アプリ: 上部バーにベル（未読バッジ）。開くと一覧、タップで該当画面へ、すべて既読。歯車で通知の設定（種類ごとのオン・オフ、この端末にも表示）。60 秒ごとに確認。
- 画面の外へ: 「この端末にも通知を表示」をオンにすると、PC はブラウザの通知（Notification API）、iPhone・Android は端末の通知（flutter_local_notifications）で表示。許可はその時に端末へ確認。アプリを開いている間だけ。
- Android: POST_NOTIFICATIONS 権限、desugaring、compileSdk 37 以上。iPhone: AppDelegate で前面でも表示。
- 次の段階: アプリを閉じていても届けるには FCM（Android・Web）／APNs（iPhone）のプッシュが必要。Firebase プロジェクトと Apple の Push 用キーを用意してもらえれば、サーバー側（Edge Function）から送る形で追加できる。

## 読み取りのキャンセルと、読み取り中の演出

- キャンセル: 仕入れファイルの取込で AI が読んでいる間（見出しの判定中も）「キャンセル（ファイルを選び直す）」を表示。押すとファイルを選ぶ前の状態に戻る。読み取りには番号を振り、取り消した読み取りが後から返ってきても使わない（この段階では何も登録していない）。
- 時間切れ: 長い PDF で AI の読み取りが 125 秒を超えると、サーバーは read_timeout（500）を返す。画面には「長すぎて読み切れませんでした」と出る（これまで通り）。
- 演出（ReadingSwarm）: ポインターは波紋とともに少し弾んで現れ、名前は一拍遅れて出る。消えるときは火花。線の途中で消えたら別のポインターが続きを引き継ぐ。遠い仕事へは時々瞬間移動。飛ぶ間は彗星の尾。1枚描き終えると楕円の輪になってゆっくり回り、広がりながら火花で消え、次の1枚では順番に現れる。動きを減らす設定では静止画のまま。

## AIの作業ログ（0231）と、確認表での商品名・カテゴリー

- 作業ログ: 仕入れファイルを AI が読んでいる間、アニメーションの下にターミナル風の枠で「いま何をしているか」を1行ずつ表示。
  - サーバー（import-plan）が実際の手順を ai_job_steps に書き、アプリが1.5秒ごとに読む: ファイル受け取り・原本保存・学習済み見出しの読み込み・PDFの文字確認・AI 1回目の読み取り（行数・秒数）・2回目の確認（または時間切れで省略）・食い違いの比較・仕入先・商品ライブラリーとの照合・止まった理由。
  - アプリ側の手順も同じ枠に: 送信・見出しの判定・品番からJAN（Web検索の件数）・読み取り完了。
  - 行は手順の記号と事実だけを保存し、文言はアプリ（言語に合わせる）。1日で消える。本人しか読めない。
- 読み取り時間の案内: 「PDFは2分以上かかることがあります」に。
- 確認表（読み取り結果の確認）:
  - 商品名がない行（メーカーと品番だけの請求書）は、表を開いた時点でWebから商品名を探して欄に入れ、「Web」印（出典へのリンク）を付ける。書き直せば印は消える。以前に調べた名前は再検索しない。
  - 続けて各行を上位 › 下位カテゴリーにAIで分類し、列に表示（全階層はマウスを乗せると出る）。分類済みの商品は変えない。結果は登録時に商品へ保存され、商品ライブラリーのカテゴリー絞り込みに使える。
  - どちらも商品を管理できる人（product.manage）のときだけ。
- カタログの自動収集は今回はしていない（Web検索で名前を補う形）。

## AIの1日の上限をなくす（0232）

- このシステム側の1日の上限（AIを使える回数・PDF/画像を読める数）をなくした。使いすぎの防止は Google（Gemini API）の請求・予算設定で行う。
- ai_settings の上限を空（上限なし）にし、既定値も空に。サーバーの判定は空なら止めない（0151 のまま）。
- AI設定の画面から上限の欄を外し、今日の利用回数だけを表示。保存すると、前に残っていた上限も消える。
- 回数の数え方は変わらない（PDF・画像1枚＝読み取りと見直しで2回、商品名のWeb検索・カテゴリー分類も1回ずつ）。

## AIの読み取りが1行で止まったときの読み直し

- 事例: スキャンPDF（49行）で AI の1回目が1行だけ（出力129トークン）を返し、2回目の確認が残り48行を「追加」したが、追加行は数量・金額しかなく、JAN・メーカー・品名・品番が空になった。
- 対策（document_reader の readDocument）:
  - 1回目が2行以下なら、確認の前に「全行を読む」よう念を押してもう一度読む（時間に余裕があるとき）。
  - 確認で追加された行が1回目の行数より多ければ、「約N行ある」と伝えて全項目を読み直し、時間があれば再確認、なければ全行を要確認にする。
  - 確認の指示に「追加した行もJAN・メーカー・品名・品番・数量・単価・金額をすべて埋める」を追加。
- 作業ログに「全行を読み直しています」の手順（extract_retry）を表示。

## 上位・下位カテゴリーで絞り込む（0233・0234）

- 共通の「カテゴリー」ボタン（CategoryFilterChip）: 押すとカテゴリーの木（上位から下位へ字下げ・件数つき）が出る。名前を入れて探せる（筆記具、ボールペン、ゲル…。同じ名前が別の場所にあれば、どこの下かも表示）。選んだ階層はその下もすべて含む。「カテゴリーなし」も選べる。
- 付けた画面:
  - 商品ライブラリー（従来のカテゴリ選択をこのボタンに）
  - 検品（取込の検品の各行、商品のカテゴリーで。絞り込みの文字でもカテゴリー名に当たる）
  - レポート › 入出荷実績（ファイルごとに、その中の商品のカテゴリーをサーバーが付ける＝0233。どれかの商品が当たるファイルを表示。条件欄にも載る）
  - レポート › 入出庫履歴（条件の「カテゴリー」に上位・下位の名前を入れれば、その下もすべて当たる＝0234。今まで入出庫履歴ではカテゴリーが効いていなかった）
  - 収益ダッシュボード（月ごとの収益・商品一覧）
  - ほかに: 在庫調整（商品と履歴の両方）、出荷手配の商品選び
- メモ: AI の分類が「ゲル」と「ゲルインク」のように揺れることがある。商品ライブラリーのカテゴリー画面で名前をそろえられる。

## 新システム（main）: 仕入れ案件・35日アラート・パッキングリスト（0235）

これまでのシステム全体はブランチ `wms-v1` に保存し、`main` のアプリ（mobile/lib）は
仕入れの流れだけを扱う新しいアプリに入れ替えた。データベースは共有のまま
（旧システムの表は消さない）。倉庫・仕入先・商品・ログインと権限は旧システムのものを使う。

* 流れ: 問い合わせ（納品先倉庫と識別コードを付けて送る）→ 仕入先の回答（有無・提供可能数）
  → こちらの返答 → 確定 → 納品（何回でも足し算）→ 出庫。どのステップも日時を持ち
  （pc_steps.happened_at）、そのとき送った・届いた内容（snapshot）とファイルを残す。
* 識別番号 = 識別コード（class_code）。案件にも行にも持てる。
* 読み取り: Excel・CSV はアプリで行にして procurement-read（AI）へ、PDF・画像はそのまま送る。
  見出しが何であっても 有無・提供可能数・返答・確定・納品数 に振り分ける。行は JAN、
  なければ品番（記号・空白を除いて比較）とメーカーで案件の行に結びつけ、無い商品は
  「回答で追加」として行を足す。
* 差の表示: 希望 / 有無 / 提供可能 / 差(提供−希望) / 返答 / 確定 / 納品 / 差(納品−確定) /
  出庫 / 在庫。画面と比較表Excelで同じ並び。
* 在庫: 案件ごと（注文ごと）に 納品 − 出庫。パッキングリストに載っている分は
  「予定」として出庫可能数から除く。
* 発注希望日: ファイル名の最初の有効な8桁（YYYYMMDD）。手で直せる。
* 35日アラート（ダッシュボード）: 希望日から35日以上たって、出庫が目標に届かない行。
  目標は確定後なら max(確定, 納品)、確定前なら 返答 → 提供可能 → 希望 の順。
  仕入先が「なし」と答えた行と完了した案件は除く。
* 再注文: 案件から（納品があれば納品数、なければ確定数、なければ希望数で）新しい問い合わせを作る。
  一覧を「納品日」と「識別コード」で絞り込み、表示中の案件をまとめて再注文できる。
* 出庫・パッキング: 在庫からパレットごとに積み（商品名・数量・品番・JAN・識別コード）、
  パレットのサイズと重量を付けて予定を保存 → 出庫で各案件の在庫から引き、案件の経過に
  「出庫」が付く。パッキングリストは Excel（.xlsx）と PDF（A4横・印刷用）で出せる。
* 事務作業のプラットフォーム: 出力は .xlsx なので Microsoft 365（Excel デスクトップ / Web）と
  Google Workspace（スプレッドシート）のどちらでも開ける。パレット単位の印刷レイアウトや
  仕入先とのExcelのやり取りが多いなら Microsoft 365 Business を推奨。
* Edge 関数の配置: リポジトリが非公開になり raw.githubusercontent の参照が使えないため、
  procurement-read は必要なファイルを直接含めて配置している（verify_jwt は有効のまま）。

## 手書きの流れに合わせた変更（0236）

流れ: 発注（excel①・発注日から35日）→ 仕入先の回信（excel②）→ 回信修正（最終案）→ 正式発注
→ 請求書・支払（PDF/Excel 2ファイル）→ 納品（仕入先のパッキングリスト・PDF読み取り）
→ 在庫整理（パレット・品番で選品）→ 出庫 → 国内配送（インボイスに英語の一般名称）。

* 画面の呼び名をこの流れに合わせた（発注（問い合わせ）/ 仕入先の回信 / 回信修正（最終案）/ 正式発注）。
* 請求書・支払（pc_invoices）: 請求書（受領日時・番号・金額・ファイル）と支払（日時・金額・振込控え）。
  請求書の読み取りで単価を各行へ。経過に「請求書を受領」「支払（振込）」がそれぞれの時刻で並ぶ。
  一覧と案件に「請求書あり」「支払済み」。正式発注のあと未払いなら次の一手として目立たせる。
* 照合は品番が先、次にJAN。品番で結びついたのにファイルのJANが案件と違う行、
  または商品マスター（products.sku）でその品番のJANと違う行は赤くして理由を表示（pc_check_codes）。
* 読み取りの誤りは行をタップして修正（発注管理の権限のみ）。修正前後・理由・人・時刻を
  pc_line_changes に残し、経過に「修正」として表示。
* 英語の一般名称（pc_lines.name_en、無ければ商品マスターの name_en）。読み取り時にAIが付け、
  足りない分は「英語名をAIで付ける」（procurement-read の english モード）。
  出庫画面からインボイス（Excel: Description・品名・品番・JAN・数量・単価・金額・パレット）を出せる。
  英語名や単価が無い所は黄色。パッキングリスト（Excel/PDF）にも英語名の列。
* 出庫画面の検索欄で品番（またはJAN）を入力・スキャンして Enter → 積み先パレットに残り全数を積む。

## 注文: 発注からインボイス作成までを1つのくくりに（0237）

* 注文（pc_orders, OD-番号）が発注リスト（pc_order_lines）と、仕入先ごとの案件（pc_cases.order_id）をまとめる。
  1つの注文で複数の仕入先に問い合わせられ、あとから仕入先を追加（商品を選んで）もできる。
* 案件の行は注文の行に結びつく（pc_lines.order_line_id）。注文から作れば明示、そうでなければ品番→JANで照合。
  仕入先が勝手に提案した商品は「追加提案」として別に表示。
* 単独で作られた案件（案件の再注文など）はトリガーで自動的に1つの注文を持つ。
* 注文画面: 9つの段階（発注 → 回信 → 回信修正 → 正式発注 → 請求・支払 → 納品 → 在庫整理（パレット）
  → 出庫 → インボイス作成）を「済・進行中・未」と日時で表示。判定:
  - 回信〜正式発注は、まだ動いている仕入先（未完了、または正式発注まで進んで完了したもの）すべて。
  - 請求・支払と納品は、正式発注した仕入先について判定する。
  - 在庫整理・出庫・インボイスは、納品された数量について判定する。
  - 仕入先ごとの各段階の日付表、商品ごとの「発注／仕入先別の提供可能・正式発注／差／納品／出庫／在庫」、出庫一覧、書類一覧、全体の時系列を表示。
* 出庫は複数の注文の商品をまとめられ、関わる注文すべての時系列に「在庫整理」「出庫」として載る。
* 書類（pc_docs）: 発注書・比較表・パッキングリスト・インボイスを出力すると procurement-files の
  o<注文>/、<案件>/、s<出庫>/ に保存し、版（v1, v2…）を記録。ONLYOFFICE 連携ではここに新しい版として保存する。
* 一覧は注文単位（進んだ段階のドット表示）。納品日と識別コードで絞り込み、表示中の注文をまとめて再注文（pc_order_reorder）。

## 品番を基準にしたJANの確認（0238）

ファイルのJANは間違っていることがあるため、照合の基準は品番。読み取った各行について、
品番から見つけたJANを「JAN（品番から）」の列に並べ、ファイルのJANと比べる。

* 探す順（procurement-read の find_jans モード）:
  1. 商品マスター（products.sku）
  2. 仕入先コード
  3. 過去に人が確認したもの
  4. メーカーカタログ
  5. 以前のネット検索結果（jans_by_code）
  6. 残りは AI が Google 検索でメーカー公式・カタログ・大手通販を探す（1回8件・4件ずつ並行、残りは次の回に）
* AI の答えはチェックデジットとメーカーの JAN の番号（先頭7桁）で確かめる。見つからなかった品番は30日間探し直さない（code_jan_save / code_jan_recent_misses）。
* 結果は pc_lines / pc_order_lines の jan_found・jan_found_source・jan_found_url に保存。
  ファイルの JAN と違えば赤く表示し、理由（どこで見つけた JAN か）を出す。
  新しい行は「このJANにする」で置き換えられる。
* 案件画面:
  - 列「JAN（品番から）」。不一致の行は赤く、上に件数の案内を出す。
  - 「品番のJANにそろえる」でまとめて修正できる（pc_line_take_found_jan。修正履歴に残る）。
  - メニュー「品番からJANを確認」で既存の行を探し直せる（結果はメモの段階として残る）。
* 比較表 Excel（案件・注文）にも「JAN（品番から）」の列。不一致は黄色。
* jans_by_code と code_jan_save は、発注の閲覧・管理の権限でも使えるようにした。

## ONLYOFFICE 連携（0239）

* 書類（pc_docs）を ONLYOFFICE Docs で開いて編集する。
  - office-editor（ログイン必須）が、署名付きの編集設定（HS256 JWT）を返す。設定には、Supabase Storage の半日有効なリンクとコールバック先が入る。
  - アプリは Web 版なら新しいタブに、スマホ・PC 版なら `WEB_APP_URL/office.html#c=…` で編集画面を開く。設定は # の後ろにあり、サーバーには送られない。
* 保存すると ONLYOFFICE が office-callback（Supabase のログインなし）を呼ぶ。
  - office-callback は ONLYOFFICE の合言葉の署名を確かめる。
  - ONLYOFFICE のサーバー上のファイルだけを取りに行き、元の版と同じフォルダに置く。
  - pc_doc_from_office で次の版として記録する（編集した人つき）。
* 編集できるのは、発注管理・入荷・出荷の権限がある人。閲覧だけの人は表示のみ。PDF は表示のみ。
* 他のソフトで直したファイルは「新しい版をアップロード」で戻せる。
* Supabase の Edge Function Secrets に `ONLYOFFICE_URL` と `ONLYOFFICE_JWT_SECRET` を入れるまでは「未設定」と表示する。
* VPS の構成は `deploy/cloudflare/`:
  - Cloudflare Tunnel を使い、ポートは開けない。
  - wms.warakutrade.com → Chongko の Web 版、office.warakutrade.com → ONLYOFFICE。
  - 日本語・中国語フォント入り。

## カタログの置き場（0240）

* メーカーのカタログ（今年の PDF 総合カタログ、価格表、チラシなど）を WMS に保存する専用の置き場。
  - バケット `catalog-files`（1ファイル100MBまで）。`<年度>/…` に保存する。
  - 記録は catalog_files（年度・メーカー・名前・メモ）。
  - 消さずに「しまう」（hidden_at）。
* PDF はブラウザ（pdf.js）でページごとに文字を取り出し、jan-catalog の pdf 手順で品番と JAN の組を読み取る。
  - 読み取った結果は jan_catalogs / jan_catalog_entries に入る。
  - 品番からの JAN 確認（jans_by_code）の「メーカーカタログ」として、そのまま使われる。
  - 読み取りには商品管理（product.manage）の権限が要る。ファイルの保存だけなら発注管理の権限でもできる。
* 「カタログの中を探す」（catalog_search）:
  - 品番・JAN・商品名で、保存した PDF とメーカーの Web カタログ（icata/meclib、既存の80件）をまとめて検索する。
  - 結果からそのカタログ（PDF、または Web のページ）を開ける。
* 画面: 下のメニュー「カタログ」。年度・メーカーで絞り込み、まとめて追加でき、Web カタログの一覧も見られる。

## 操作画面：新しい仕様を旧画面の形で（0241）

新しい流れ（注文 → 回信 → 正式発注 → 請求・支払 → 納品 → 在庫整理・パッキング → 出庫・インボイス）だけを、旧アプリの画面の形（サイドバー・パンくず・開いた画面のタブ・検索・通知ベル・倉庫切替・ユーザー欄）に組み直した。

- **サイドバー**（`features/home/domain/nav.dart`）：作業の順に 3 つのまとまり。
  - 注文：注文一覧 / 新しい注文 / 回信待ち / 正式発注待ち / 支払待ち
  - 倉庫作業：納品待ち / 在庫整理・パッキング / 出庫・インボイス
  - 資料：書類 / カタログ
  - 「〜待ち」には、その段階で止まっている注文の件数を表示（選んだ倉庫で絞る）。権限のない項目（例：出庫権限がなければパッキング）は出さない。メニュー絞り込み欄あり。畳むとアイコンだけの細い列になる（端末に記憶）。
- **待ちの定義**（`PcOrderRow.waitingAt`、閉じた注文は対象外）：
  - 回信待ち：どの仕入先からも回信がない
  - 正式発注待ち：回信は来たが正式発注していない
  - 支払待ち：正式発注した仕入先のうち未払いがある
  - 納品待ち：正式発注したが、まだ納品のない仕入先がある
- **上の帯**：パンくず（ダッシュボード › 注文 › 支払待ち › OD-000003）、検索（注文番号・品番・JAN・仕入先 → `/orders?q=…`）、35日アラートのベル（件数と上位8件、押すとその注文へ）、倉庫切替（「すべての倉庫」または 1 つ。注文一覧・待ち・出庫一覧を絞り、新しい注文・出庫の既定の倉庫になる。端末に記憶）。
- **タブ**：開いた画面がタブで並ぶ（最大10）。注文・仕入先・出庫の詳細は番号がタブ名になる。閉じると隣のタブへ。
- **スマホ**：サイドバーは左のメニューボタンから引き出す形。検索はアイコンから。
- **書類**（新画面 `/documents`、`pc_docs_list` 0241）：発注書・比較表・請求書・パッキングリスト・インボイスなど全ての書類を新しい順に。種類と言葉で絞り、既定は各書類の最新版のみ（「古い版も表示」で全版）。各行から ONLYOFFICE で開く・ダウンロード・新しい版を上げる、と注文・仕入先・出庫へ移動。
- **新しい注文**：上に「今: 発注ファイル → 内容・JANの確認 → 仕入先・倉庫 → 保存」の段階表示。

## 流れの見直し：次にやること・段階ごとの書類（0242）

注文 → インボイスまでを「どこで止まっていて、次に何を押すか」が画面上で分かるように見直した。

- **注文の詳細に「次にやること」**（`next_work.dart` の `PcOrderNextWork`）：まだ作業の残る仕入先ごとに、状態・ひとこと説明・「送る書類」ボタン・「記録」ボタンを並べる。仕入先の画面へ移らずに、その場で回信や正式発注を記録できる。納品済みで未出庫の数量があれば「パッキングへ」（その注文の識別コードで新しいパッキングリストを開く）。
- **仕入先（案件）の画面に「今: …」カード**（`PcCaseNextWork`）：今の段階の説明、送る書類、記録ボタンを大きく。ほかの記録（順番外）は下に小さく。
- **段階ごとの書類**（`pcSendDoc`）：
  - 発注（問い合わせ）→ 発注書（Excel①）
  - 回信あり → 比較表
  - 回信修正（最終案）記録後 → 最終案（`buildOrderSheetXlsx` reply：希望・提供可能・最終案の数量）
  - 正式発注後・未払い → 正式発注書（同 confirm：確定数量のある行だけ）
  - 最終案・正式発注書は「発注書」の次の版として残る（題名で区別）。
- **次の記録の決め方**（`pcNextStep`）：問い合わせ中 → 回信、回信あり → 回信修正、最終案 → 正式発注、正式発注 → 未払いなら請求・支払／支払済みなら納品、納品済み → 未払いなら請求・支払／済みなら完了。
- **書類一覧に「受け取った書類」**（`pc_docs_list` 0242）：各ステップに添付した回信 Excel②・納品書、請求書ファイル、振込控えも同じ一覧に（ダウンロードのみ、版なし）。種類「受け取った書類」で絞れる。
- **出庫の画面**：上に「パレットに積む → 英語名 → パッキングリスト → インボイス → 出庫する」の段階表示と、名前付きのボタン（アイコンだけだったものを文字付きに）。

## 発注ファイル作りの手助け：品番の曖昧検索・足りない項目の補充（0243・0244）

「新しい注文」で、品番だけのファイルからでも発注リストを完成させられるようにした。

- **品番で探して追加**（`code_search_panel.dart`、`pc_code_search` 0243）：品番の一部（ハイフン・空白の違いは無視）と、任意でメーカーを入れると、入力しながら候補を出す。
  - 探す先：商品マスター（品番・品名）、仕入先の品番、過去の注文、以前 Web で調べた結果、メーカーのカタログ（約4.6万行）。
  - カタログは、品番がその行の JAN の近くにあるほど上位。どのカタログの何ページか、行の一部も表示して判断できる。
  - 選ぶと 1 行追加し、JAN・メーカー・品名を入れる（黄色＝補充した項目、マウスを当てると補充元）。品名がなければ、既知の情報 → Web（AI）で探す。Web の JAN が違えば赤で警告。
  - 速さのため、カタログ行の英数字だけの列 `code_text` を持たせた（0244、自動計算列）。1 回の検索は約 0.1 秒。
- **足りない項目を補充**（`order_fill.dart` の `pcFillMissing`）：ファイルを読み込むと自動で、ボタンでもいつでも。
  1. 品番から探した JAN（商品マスター・カタログ・Web）
  2. 品番または JAN で分かっているメーカー・品名（`pc_code_fill` 0243）
  3. Web のページにあった商品名（procurement-read の find_jans が `name` を返すようにした）
  - 空の欄だけを埋め、入っている値は変えない。
- **完成ファイルを保存**：
  - 読み込んだのが Excel なら、その Excel に書き戻す（`fillXlsxCells`）。JAN・メーカー・品名の列があれば空欄へ、なければ右に「○○（補充）」の列を足す。書いたセルは黄色、右端に「補充元」。ほかの値・数式・シートはそのまま。行は品番（なければ JAN）で突き合わせる。
  - CSV・PDF・手入力なら、当社の形式の表（No・JAN・メーカー・品番・品名・識別コード・希望数・補充元）。
- **読み取りの変更**：数量やメーカーのない「品番だけの行」も明細として残すようにした（procurement-read v4）。

## 案件の大きな時系列・ステップ完了の案内・ステップを飛ばす（0245）

発注希望ファイルからインボイスまでを 1 つの案件として、流れを大きく見せ、ステップごとに次を案内する。

- **大きな時系列**（`flow_stepper.dart` の `PcFlowStepper`）：
  - 注文の詳細の一番上に「案件の流れ（発注希望 → インボイス）」。発注・回信・回信修正・正式発注・請求・支払・納品・在庫整理・出庫・インボイス作成の 9 段階を大きな丸で左から右へ。
  - 仕入先の画面の一番上に「この仕入先の流れ」（発注〜納品の 6 段階）。
  - 丸の印：済（✓）／スキップ（⏩）／進行中／今ここ（枠と光、「今ここ」の札）／未。それぞれの日時つき。画面が狭ければ横に流れる。
- **ステップ完了の案内**（`next_work.dart` の `pcGuideAfter`）：記録（または飛ばし）が終わるたびに窓が開く。
  - 「○○が終わりました／飛ばしました」、その仕入先の流れ（今ここ付き）、「次は○○です」と説明。
  - ボタン：［次へ：○○を記録］（そのまま次の画面へ。終わるとまた窓）、［飛ばす］、送る書類（最終案・正式発注書など）、［あとで］。すべて済めば［パッキングへ］。
- **ステップを飛ばす**（`pc_step_skip` 0245）：「ファイルなしで進める（飛ばす）」。確認の窓で、何が記録されるか・日時・メモ（既定「ファイルなし（電話・口頭など）」）を確かめてから。
  - 回信：提供可能数は回信済みの数、なければ希望数のまま／回信修正：最終案は回信の数のまま／正式発注：最終案の数のまま／納品：残りがすべて届いた／請求・支払：支払済み（金額なし）。
  - ステップは通常どおり記録され（数量が次へ引き継がれる）、`pc_steps.skipped`・`pc_invoices.skipped` で「スキップ」と分かる。時系列の一覧にも「（スキップ）」と出る。

## 商品ナレッジ：品番ごとに JAN・品名・重量・サイズを覚える（0246）

注文ファイルの品番から調べたことを、システム用のナレッジDBに覚えておき、次の注文では調べ直さない。

- **テーブル** `product_knowledge`（品番＋メーカーで 1 行）：JAN、品名、英語名、重量(g)、幅・奥行・高さ(mm)、サイズ文字、出典（手入力・商品マスター・カタログ・Web・注文ファイル）、項目ごとの出典 `sources`、カタログ名・ページ、出典URL、確認済み（手入力）、Web で最後に調べた日。
- **調べる順番**（`knowledge_lookup` → procurement-read の `knowledge` モード）：
  1. ナレッジ（覚えたもの）
  2. 商品マスター・仕入先の品番・過去のファイル・カタログ（`jans_by_code`）、さらにカタログの「品番の近くの JAN」（0243 の検索。JAN が 1 つに決まる時だけ採用）
  3. その JAN の重量（カタログ・商品マスター）とサイズ（カタログ行の「本体／商品サイズ 47×18×174mm」など。外箱より本体を優先）
  4. まだ JAN か重量が足りなければ Web（AI＋Google 検索）：メーカー公式・カタログ・大手通販を信頼。そのメーカーについて覚えさせたサイトを優先。JAN はチェックデジットを確認。
  - 見つかったものはその都度ナレッジへ（空欄だけ埋め、手入力は上書きしない）。Web は見つからなくても 30 日は聞き直さない。
- **新しい注文での使い方**：ファイルを読み込むと自動でこの順に調べ、JAN・メーカー・品名を補充。JAN（品番から）欄に重量・サイズも表示。「完成ファイルを保存」に重量(g)・サイズ(mm) の列も付く。
- **商品ナレッジ画面**（資料 › 商品ナレッジ、`/knowledge`）：一覧（JANなし・重量なし・サイズなしで絞り込み、検索）、出典の表示、行を押して手で修正（確認済みになり最優先）、［品番から調べる］（品番を貼り付けてまとめて調べて覚える）、［手で登録］。
- **カタログ・サイトを覚えさせる**（`knowledge_sources`）：URL を入れると種類を自動判定。
  - 電子カタログ（ecatalog／meclib）：`jan-catalog/sync` で登録し、システムが順に読み取る。
  - PDF の URL：procurement-read の `fetch_pdf` がサーバーで取得してカタログ置き場（`catalog-files/<年>/`）に保存し、そのままブラウザで JAN・重量を読み取る。https・公開ホストのみ、80MB まで。
  - その他のページ：そのメーカーを Web で調べる時に優先して見るサイトとして覚える。
- PDF カタログの置き場は既存のカタログ置き場（資料 › カタログ）。画面からもリンク。

## パッキングリストの重量（0247）

- **1個の重量**（`pc_unit_weight`）：商品ナレッジ（手入力を最優先）→ 商品マスター（`unit_weight_g`）→ カタログ（JAN の重量）の順。案件・在庫の行（`pc_line_json`）と出庫の行（`pc_shipment_json`）に `unit_weight {g, source}` として付く。
- **出庫画面**：
  - 各行に「250g × 10 = 2.50 kg」、重量が分からない行は「重量不明」。
  - パレットの重量(kg)欄の下に「商品 x kg（計算）」。
  - 上の段階表示の下に「商品重量 合計」「パレット重量 合計」（入力したパレット重量、なければ商品の計算値）と「重量不明 n行」。［重量を調べる］で商品ナレッジ（→カタログ→Web）を引き、分かった重量を行に入れる（ナレッジにも残る）。
- **パッキングリスト（Excel）**：列に「単位重量(g)」「重量(kg)」、パレット小計・合計に重量、上に「商品重量 合計」「パレット重量 合計」「重量不明の行」。重量不明の行は黄色。
- **パッキングリスト（PDF）**：各パレットの見出しに「商品 x kg」、行ごとの重量(kg)（不明は ?）、小計と合計。
- **インボイス（国内配送・Excel）**：商品ごとに「単位重量(g)」「正味重量(kg)」（数量×1個の重量）、合計行に正味重量の合計。上に「パレット数」「正味重量(kg)」（商品の重量の合計）「総重量(kg)」（パレット重量：入力値、空欄のパレットは商品の計算値）「重量不明の行」。重量不明の行は黄色。

## パッキングAI：発注からパッキングリストを提案し、人が直した結果から学ぶ（0248）

- **置き場**：ストレージ `knowledge-files`（登録は `packing_ai_can_edit`＝purchase_order.manage か ship.complete、閲覧は `pc_can_view`）。事例のファイルは `ex/`、提案に使った発注ファイル・人が直したファイルは `pp/`。
- **事例（発注＋パッキング）** `packing_examples`：過去の発注ファイル（任意）とパッキングリスト（必須）をセットで登録。AI（`packing-ai` の `read_packing`）が読み取った行（品番・JAN・数量・パレット番号）と、品番・メーカーのキー（`code_keys` / `maker_keys`）を持つ。採用された提案も自動で事例になる（source `adopted`）。
- **似た事例の選び方** `packing_examples_for`：今回の品番・メーカーと重なる数でスコアを付け、上位4件を AI に渡す。
- **ルール（MD）** `packing_rules`：AI が提案のときに従う Markdown。版ごとに残る（v1 は基本ルールを初期登録）。画面で読む・手で直す（新しい版）・.md で保存・これまでの版を見る。
- **提案** `packing_proposals`（`packing-ai` の `propose`）：
  1. 注文（在庫数、なければ確定数・希望数）か発注ファイル（AI読み取り）から行を作り、今回の条件（例：1パレット500kgまで）を添える。
  2. 商品ナレッジ（`knowledge_lookup`）で各品番の重量・サイズを補う。
  3. 似た事例・最新のルール・重量を AI に渡し、パレットごとの行と理由・確認してほしいこと・考え方を返させる。数量は元の行と合うよう検算し、重量が全部分かるパレットは推定重量を出す。
  4. 提案として保存（使った事例・ルールの版も残す）。
- **人が決める**（`decide`）：提案ファイル（Excel：パレット・品名・品番・JAN・メーカー・数量・単位重量・サイズ・理由、パレットごとの小計と推定重量）を見て、
  - ［そのまま採用］→ 事例になる。
  - ［直したファイルで採用］→ 直したファイルを AI が読み取り、提案との違いを品番ごとに比べる（別のパレットへ・数量が違う・追加・外した、パレット数）。違いがあれば AI が理由を吟味（見直し＋学んだこと）し、ルール MD を書き直した新しい版を保存（「## 人が直した結果から学んだこと」に日付と提案番号付きで追記）。直したものが事例になる。
  - ［不採用］→ 記録だけ。
- **画面**：メニュー「倉庫・出荷」の［パッキングAI］（`/packing-ai`）。タブ「提案」「事例（発注＋パッキング）」「ルール（MD）」。提案の詳細に違いの表・AIの見直し・「ルールを vN に更新しました」。商品ナレッジ画面からもリンク。
- **次の提案に効く仕組み**：直すたびにルール MD が育ち、採用したパッキングが事例として増えるので、似た発注ほど過去のやり方に近い提案になる。

## インボイスAI：出庫からインボイスを提案し、人が直した結果から学ぶ（0249）

パッキングAI（0248）と同じ「事例 → 提案 → 人が決める → 違いを吟味 → ルールMDを更新」の流れを、インボイスにも用意した。

- **テーブル**：`invoice_examples`（パッキングリスト＋インボイスの事例）、`invoice_rules`（版付きMD、v1 を初期登録）、`invoice_proposals`。ファイルは `knowledge-files` の `iv-ex/`・`iv-pp/`。権限はパッキングAIと同じ（登録は `packing_ai_can_edit`、閲覧は `pc_can_view`）。
- **品番ごとの過去の書き方** `invoice_code_history`：事例のインボイス行から、品番ごとに一番新しい英語品名・HSコード・原産国・単位・単価・通貨を返す。採用されたインボイスも事例になるので、人が直した英語品名・HSコードが次の提案でそのまま使われる。
- **提案**（edge `invoice-ai` の `propose`）：
  1. 出庫（商品ごとに全パレットの数量を合計、単価・英語名・重量・パレット番号・識別コード、出庫番号・出庫日・仕向け先・パレット数・総重量）か、パッキングリストのファイル（AI読み取り）から行を作る。今回の条件（例：USD建て、FOB）を添える。
  2. 商品ナレッジで品名・重量・JAN を補い、品番ごとの過去の書き方・似た事例（上位3件）・最新のルールを AI に渡す。
  3. AI は条件（通貨・貿易条件・支払条件・原産国・荷送人・荷受人・荷印・備考）と、行ごとの英語品名・HSコード・原産国・単位・単価・根拠を返す。数量は出庫のまま（AIには変えさせない）。金額＝単価×数量、正味重量＝1個の重量×数量はこちらで計算する。
  4. 英語品名・HSコード・単価・重量がない行、単価を仕入単価から変えた行は「確認してほしいこと」に出す。通貨が決まらなければ JPY。
- **人が決める**（`decide`）：提案ファイル（Excel：上に条件、行ごとに英語品名・品名・品番・JAN・HS・原産国・数量・単位・単価・金額・正味重量・パレット・根拠、合計。英語品名・HS・原産国・単価が空欄なら黄色）を見て、
  - ［そのまま採用］：事例になる。
  - ［直したファイルで採用］：AI が読み取り、品番ごとの項目の違い（英語品名・HSコード・原産国・単位・単価・数量。ファイルで空欄の項目は「変更」としない）、条件の違い、足した・外した商品を比べる。違いがあれば AI が吟味してルールMDの新しい版を保存する。
  - ［不採用］：記録だけ。
- **画面**：メニュー「倉庫・出荷」の［インボイスAI］（`/invoice-ai`）。タブ「提案」「事例（パッキング＋インボイス）」「ルール（MD）」。出庫画面の［AIでインボイス案］から開くと、その出庫を選んだ状態で提案の画面が出る（`/invoice-ai?shipment=<id>`）。商品ナレッジ画面からもリンク。
- **共通化**：ルール（MD）タブ（表示・手で編集・.md 保存・版の履歴）と進行中の表示は `packing_ai/presentation/ai_common.dart` にまとめ、パッキングAIとインボイスAIで共用。

## インボイスAIの採用結果を商品ナレッジへ（0250）

- **商品ナレッジの項目を追加**：`product_knowledge` に `hs_code`（HSコード）と `origin`（原産国）。英語品名 `name_en` は既存。どこから来たかは `sources` の `name_en` / `hs` / `origin`（`invoice`＝採用したインボイス、`manual`＝人が手で入力）。
- **採用したら反映** `knowledge_from_invoice`：インボイス提案を採用すると（そのまま採用でも、直したファイルで採用でも）、採用したインボイスの行ごとに、品番で商品ナレッジを探して英語品名・HSコード・原産国を書き込む。
  - 無い品番は新しく作る（JAN・品名も入れる）。
  - 人が手で入力した値（`manual`、または確認済みの行で以前から入っていた英語品名）は上書きしない。空いている項目だけ埋める。
  - HSコードは4〜10桁のものだけ。原産国は英大文字にそろえる。
  - 何品反映したかを `invoice_proposals.knowledge_count` に残し、提案の画面に「商品ナレッジにn品の英語品名・HSコード・原産国を反映しました」と出す。
- **次の提案で使う**：`knowledge_lookup` が `hs_code`・`origin` も返すようにした。インボイスAIは出庫の各行に、商品ナレッジの英語品名・HSコード・原産国（人が確認・採用したもの）を添えて AI に渡し、基本はこれに合わせるよう伝える。AI が空欄にした場合も、ナレッジの値で埋める。
- **商品ナレッジ画面**：表に「英語名」「HSコード」「原産国」を追加（どこから来たかは各セルのツールチップ。採用したインボイスなら「インボイス（採用）」）。行の編集でも HSコード・原産国を入力でき、入力した項目は「人が入力」として次のインボイスで上書きされない（`knowledge_set`）。

## 経過（時系列）の見た目をタイムライン型に

- 注文・仕入先ごとの案件の「経過」を、縦線に点が並ぶタイムラインにした（`PcTimeline`）。
- 新しいものが上。各できごとの上に「3時間前」「4日前」のような経過時間（灰色）、その下にタイトル。開けるもの（出庫など）は青い下線付きのリンク。
- その下に小さく、種類のアイコン・仕入先・日時・最初からの日数（+n日）・担当者・行数。メモ・詳細・添付ファイルは今までどおり。
- 最新5件だけ表示し、残りは「すべて表示（n件） →」で開く（「新しい5件だけ表示」で戻る）。

## ONLYOFFICE と Chongko のつながりを画面で分かるように

- **書類画面の上に「書類の編集（ONLYOFFICE）」の欄**（`PcOfficePanel`）：編集サーバーにつながっているか（`office-editor` の `{status: true}` が ONLYOFFICE の `/healthcheck` を確かめる）を「つながっています（office.aitelin.com）」「つながりません」「まだ設定されていません」で表示。使い方の流れ（①書類を作る → ②ONLYOFFICEで編集 → ③タブを閉じると新しい版が戻る）と、編集サーバーのアドレスを直接開く必要はないことを書く。スマホ幅では見出しと状態だけにたたむ。
- **書類の行のボタンを文字付きに**：「ONLYOFFICEで編集」（PDF や編集できない人は「ONLYOFFICEで見る」）。スマホ幅ではアイコンのみ。
- **書類を作った直後に「ONLYOFFICEで編集」**：比較表・パッキングリスト・インボイスなどを作って書類に保存したとき、知らせの帯にそのまま編集するボタン（`pc_doc_add` が返す書類の id で開く）。
- **注文画面の「書類」欄**に「Excel・Word の書類は『ONLYOFFICEで編集』でこのまま編集できます」の一行。
- **エディタのタブの上に Chongko の帯**：「Chongko WMS｜書類の種類 v番号｜編集は自動で保存され、このタブを閉じると Chongko の書類に新しい版として戻ります｜Chongko に戻る（タブを閉じる）」。ブラウザ版（その場で作るページ）とスマホ・PC アプリ版（`office.html`）の両方。
- **office.aitelin.com のトップ**：Cloudflare の Redirect Rule で `/`・`/welcome`・`/example` だけを `https://wms.aitelin.com/#/documents` へ送る手順を `deploy/cloudflare/README.md` に追加（編集に使う他のパスはそのまま）。
- `StatusPill` は長い文字を「…」で省略するようにした（狭い画面ではみ出さない）。

## 仕入先をファイルから自動で・発注の始め方と全体の流れの案内（0251）

- **表記**：「品番で探して追加」→「品番で探して追加」（ja/en/zh）。
- **仕入先の自動判定** `pc_supplier_guess`：
  - ファイル名から（`pc_file_name_names`）：8桁の日付・金額・拡張子・「注文／注文回答／発注／見積／請求書／仕入」などの語を除いた残り。例：`20261127注文_新東光.xlsx` → 新東光、`20261116_4,183,560_新東光通商株式会社_仕入_請求書.pdf` → 新東光通商株式会社。区切りは「_」と括弧（英語の会社名 `ABC Trading Co., Ltd.` は切らない）。
  - ファイルの中から：AIが読んだ仕入先名。
  - 仕入先マスター（`delivery_suppliers`）と、株式会社・(株)・Co., Ltd. などを除いた名前のキー（`pc_name_key`）で照合：名前が一致 100、覚えた略称（新しい列 `aliases`）が一致 95、片方がもう片方を含む 80。
  - 実データで確認：注文 Excel（`…注文_新東光.xlsx`）はファイルの中に仕入先名がなく（読み取り記録で supplier なし）、ファイル名だけが手がかり。請求書 PDF はファイル名と中の両方に正式名。
- **新しい発注画面**：
  - 読み込むと一番よい候補を自動で選ぶ（チップに✨、ツールチップに「ファイル名の『新東光』から選びました」など）。チップを押すと別の仕入先に変更、×で外す、「仕入先を追加」から追加・「新しい仕入先を登録…」。
  - マスターにない名前は「ファイル名に『新東光』とありますが、仕入先にまだ登録されていません」→［登録して使う］（正式名と、ファイルでの呼び方＝略称を入力。`pc_supplier_add`）か［登録済みの仕入先に結びつける］（その名前を略称として覚える。`pc_supplier_learn`）。次から同じ名前のファイルは自動で選ばれる。
  - 判定の記録を注文に（`pc_orders.supplier_detect`）：ファイル名・見つけた名前・候補・選んだ仕入先とその決め方（file_name / file_content / manual / new）・人が変えたか。
  - **始め方**：何もないときは「発注ファイルがある（読み込むとAIが品番・数量・JAN・発注日・仕入先を読み取る）」と「ファイルがない・これから作る（品番で探す・行を手で追加）」の2つの入口。
  - **次は…**：読み込んだあとは、いま何をすればよいかを1行で（商品を追加／仕入先を登録・選ぶ／倉庫／JANが空の行は補充／準備ができたら保存と、保存後は注文画面で発注書を送ること）。準備ができたらその場に［発注を保存］。
- **発注からインボイスまでの流れ**（`PcFlowGuide`）：①発注 ②回信 ③正式発注 ④請求・支払 ⑤納品 ⑥在庫整理（パレット・パッキングAI）⑦出庫 ⑧インボイス作成（インボイスAI・書類）。それぞれ「何をするか」と「その画面へ →」。ダッシュボード・注文一覧（注文がまだないときは開いた状態）・新しい発注画面に表示。回信待ちなどの一覧では今の段階に印。

## AIの改善（harness²）：読み取りとパッキングの決まりを、チェックと採用で育てる（0252）

google-research/harness2（Harness²: Recursive Agent Harnessing for an Open World, Apache-2.0）の**方法**を取り入れた。
本体は Python 3.12・Vertex AI・OpenCode/Codex の実行環境・Docker を前提にしたエージェント研究用の仕組みで、Supabase のエッジ関数（Deno）では動かないため、コードは入れず、考え方を当システムの AI 呼び出しに組み込んだ。

- **改善ハーネス**：AI が守る決まり（Markdown）を版で持つ。`ai_harnesses`（kind = order_read：発注ファイルの読み取り）。パッキングは既存の `packing_rules` をそのまま使う（`ai_harness_current/list/save` が kind = packing のとき委ねる）。初版の読み取りの決まりは「手順（INV）」「業務の知識（DOM）」「検証で分かったこと（ファイルの事実）」の3つの節。
- **機械のチェック（正解なし）**：結果だけを見て確かめる。読み取り：明細が読めたか・その書類で読むべき数量の空き（2割を超えたらエラー）・JAN のチェック桁・同じ商品と数の重なり・表にある正しい JAN の読み漏れ。パッキング：パレットがあるか・発注数と積んだ数・条件の重さ（「500kg まで」など）を超えるパレット・重さ不明の商品。エラー 10 点・注意 1 点で数える（`_shared/harness.ts`）。
- **Propose–Probe–Compose**：チェックでエラーが出たときだけ、AI に決まりの直しを2方向で考えさせる（INV＝作業の進め方、DOM＝実務の知識。直す必要がなければ keep_base を返してよい）。直しはそれぞれ**同じファイル・同じ発注**でやり直して試し、問題点の少ないものを使う。同点なら今の決まりのまま（KEEP_BASE も正しい答え）。60 秒を過ぎていたら試さない。アプリから `harness: false` で止められる。
- **記録**：試した内容は `ai_harness_runs`（候補ごとの点数・チェック・理由、選んだもの、元の点数と最終の点数）。
- **人の採用で次の版**：直した決まりで読んだ結果を人が発注として保存したとき（`ai_harness_adopt`、その発注に `ai_harness_run_link` で結び付け、人が直した行の数も記録）、パッキング提案を採用したときに、勝った直しが決まりの次の版になる。採用されなければ決まりは変わらない。
- **アプリ**：新規発注で読み取った後に「AIのチェック: 問題なし（決まり vN）」または「harness²: 決まりを直してやり直しました（手順（INV）を採用・問題点 20 → 1）」と、確かめてほしい点を表示。パッキング提案の画面にも同じ表示。サイドメニュー「資料」に「AIの改善（harness²）」：読み取りの決まり・パッキングの決まり（手で書き直し可、版の履歴、.md 保存）・改善の記録（試した直し・理由・採用状況）。
- **関数**：procurement-read（読み取り）と packing-ai（propose / decide）を更新・デプロイ済み。

## 発注から納品・出庫までを一目で：案件の商品セットで照合・在庫と差分・35日アラートの対応（0253・0254）

**考え方**：発注のとき（Excel が多い）に、その案件の商品の範囲を先に確定させておく。納品書・請求書（PDF・OCR）を読むときは、何万件もあるカタログやナレッジから探すのではなく、**その案件で発注した商品（数十〜数百行）だけを候補として照合**する。

- **案件の商品セットで照合（procurement-read）**：アプリが案件の行（No・品番・JAN・メーカー・品名・発注数）を `expect` として渡す。AI は書類の各行を候補の No（`match_no`）に当て、一致した行は数量だけ書けばよい（出力が短くなるので速い）。候補にない行は「発注外」として全項目を読む。一致した行の JAN・品番・品名は案件の値で補う（`fillFromExpect`）。アプリはまず AI の照合結果を使い、なければ従来の品番・JAN 照合。JAN の Web 検索は**発注外の行だけ**に行う（発注済みの商品は発注時に確認済み）。
- **発注時の下調べを裏で**：発注を保存すると、その商品の JAN・品名・重さ・サイズをナレッジ→カタログ→Web の順に裏で調べてナレッジに覚える（`findJans`＝knowledge モードを数件ずつ繰り返す）。注文画面の「商品の下調べ」に JAN／重さの分かっている数（`pc_order_prep`）と「残りを調べる」。
- **在庫と納品の差（/stock、`pc_overview`）**：全案件（または1つの注文：`/stock?order=`）の行ごとの発注数・納品数・出庫数・出庫予定。アプリで同じ商品（JAN→品番→品名）を案件をまたいで合計し、在庫＝納品−出庫、引当前＝在庫−出庫予定、未納＝発注−納品。行を開くと案件ごとの内訳。「発注と納品の差」タブ：未納・一部納品・過剰・発注外・完納を色分けし、完納以外を先に表示。案件画面にも同じ差分（確定後または納品があるとき）。
- **35日アラート（`pc_alerts`）**：種類（未納 not_delivered／一部だけ short／未出庫 unshipped）、残数、注文した人、最後の対応を返す。ダッシュボードは種類ごとに「どうするか」の案内（まず仕入先に納期確認→来ないなら残を取り消す・再発注、など）と、各行の対応メニュー：催促した（1週間後にまた出る）・日付まで待つ・残を取り消す・再発注する・このままでよい・メモ。対応は `pc_alert_actions` に記録し（`pc_alert_act`・`pc_alert_actions_list`）、取り消し・再発注・対応済みはその種類のアラートから外れ、催促・待機は期限まで隠れる。
- **責任者への知らせ（0254）**：毎朝 09:13（JST、pg_cron `pc-overdue-notify`）に `pc_alerts_notify()` が、仕入れを管理する人（purchase_order.manage またはシステム管理者）へ `pc_notices` に1件（未確認のものは更新）を残す。アプリのベルの一番上に「【責任者へ】…件あります」と出て、「確認しました」で既読になりダッシュボードへ。倉庫アプリの notifications は種類が固定（チェック制約）なので使っていない。
- **品番の表記**：コメント・AI への指示文・DB 関数のコメントも「型番」→「品番」にそろえた（仕入先ファイルの見出しを見分ける正規表現には「型番」を残す）。

## 読み取り中の画面とAIの作業ログ・読み込み後に画面が止まった不具合（0255・0256）

- **画面が白→赤になった原因（アプリ）**：「JANを調べています」の進み具合の窓を閉じるとき、ページ側のナビゲーターで閉じていた。メニュー（シェル）の中ではページ専用のナビゲーターがあるため、**窓ではなく新規発注のページそのものが閉じられ**、画面が壊れていた。窓はアプリ全体のナビゲーター（rootNavigator）で閉じるよう直した（同じ書き方の商品ナレッジ・カタログ読み取りの窓も）。テストはシェルと同じ入れ子のナビゲーターで再現している。
- **商品ナレッジ検索の 500（0255）**：`knowledge_lookup` は未知の品番1件ごとにカタログを品番で探す（約0.16秒）。約50件を超える発注ファイルではデータベースの制限（8秒）を超えて全体が失敗していた。関数に5秒の持ち時間を設け、超えた分は既に分かっていること（ナレッジ・JANのカタログ）だけで答える（80件で約5秒）。読み取り関数側も10件ずつに分けて問い合わせる。
- **AIの作業ログ（0256）**：`ai_progress`（job ごとに1行、ステップを追記）と `ai_progress_add` / `ai_progress_get`。procurement-read は `job` を受け取ると、表・書類の受け取り、読み取りの決まりの版、照合の候補数、AIの読み取り中、読んだ行数（照合・発注外）、チェック結果、harness² の直しと結果、完了を順に書く。アプリの「読み取り中」の窓は 1.2 秒ごとにそれを取り、v1 と同じ端末風のログ（時刻・✓・スピナー）で流す。
- **読み取り中の窓**：幅 1000 以上の画面では幅 760・アニメーション 300px・ログ 200px に大きくした（スマホは従来どおり）。

## Excelは見出しで直接読む・品番（JANから）・確認できなかった行を赤枠と行番号で（0257・0258）

- **harness² で JAN が見つからなかった理由**：Excel の行は軽いモデル（AI設定の light_model）で読んでいた。98 行の長い表では 1 行あたりの出力が短くなり、**13 桁の JAN を書き落としていた**（読み漏れチェックで 89 件）。harness² は「決まり（指示文）」を直して同じモデルで読み直すため、モデルの出力の限界は直せない（直した決まりでも問題点は同じ）。Gemini のアプリは別の（より強い）モデルで、会話の中で検索もするため答えが出た。どちらも Gemini だが、**使うモデルと、表を1行ずつ書き写させるか会話で調べさせるか**が違う。
- **見出しで直接読む（AIなし）**：はじめの 15 行から、品番（品番・型番・商品コード…）か JAN（JAN・ジャパンコード・バーコード・EAN…）と、その段階の数量（発注数量・回答数・納品数…）の見出しがある行を探し、あればその列の通りに全行を読む（98 行で数ミリ秒、漏れなし）。合計・小計の行は除く。作業ログに「○行目を見出しとして…（品番=B列・JAN=C列…）」と出る。
- **AI で読むとき**：見出しが見つからない表だけ。表も書類用のモデル（document_model）で読み、AI が JAN を書き落とした行は、その行の Excel のセルから JAN を戻す。
- **Excel の行番号**：読んだ各行に元の Excel の行（row_no）を持たせ、明細の No 欄に「Excel n 行目」として出す。品番か JAN があるのにどの明細にもならなかった行を **読み取れなかった行（unread_rows）** として、行番号と総行数を表示し、作業ログにも書く。
- **品番（JANから）（0257・0258）**：`pc_order_lines` / `pc_lines` に `code_found`・`code_found_source`・`code_found_url`。`pc_codes_by_jan` が JAN からその商品の品番を、商品ナレッジ → 以前の Web 検索結果 → 仕入先の品番 → 過去の発注 → メーカーのカタログ（品番欄）の順に探し、ファイルの品番と比べる（同じ・似ている・違う）。見つからない JAN は Web（AI＋Google検索）で一度に 8 件ずつ調べ、結果は覚えておく（同じ JAN を二度調べない）。procurement-read の `codes_by_jan`。
- **確認の順番（アプリ）**：読み込み後、まず JAN から品番を探す（JAN は商品を一つに決めるため確実）。品番が一致すれば、その行は確認済み。確認できなかった行だけ、従来どおり品番から JAN を探す。
- **確認できなかった行**：JAN からも品番からも裏付けが取れなかった行は、明細表で**赤い背景と赤い枠**で示し、明細の上に「確認できなかった行 n 件」として Excel の行番号・品番・JAN を一覧にする（Excel を開かずに確かめられる）。JAN が別の品番の商品だった行も件数を知らせる。

## 確認の順番を品番→JAN優先に・見つからない行はより強いAIで再検索（0259：サーバーとアプリのみ、DB の変更なし。次のマイグレーションは 0260）

- **順番**：人は JAN より品番を書き間違えにくいため、読み込み後の確認は **まず品番から JAN**（商品ナレッジ → カタログ → AI がネットで）を調べ、ファイルの JAN と照らし合わせる。品番で確認できなかった行（JAN が見つからない・JAN が合わない）だけ、**JAN から品番**（0257）を調べる。
- **より強いAIで再検索**：それでも確認できない行は、AI設定の「書類用のモデル」（いまは gemini-3.8-flash。軽いモデルは gemini-3.1-flash-lite）でもう一度、品番→JAN、残りは JAN→品番 の順に調べる。procurement-read の `knowledge`・`codes_by_jan` に `strong: true` を付けると、検索に書類用のモデルを使い、30 日以内に調べて見つからなかった品番も調べ直す（1 回 6 件・3 件ずつ並行）。AI の記録（ai_calls）では task が `pc_knowledge_strong` / `pc_code_by_jan_strong`。
- **前の結果は消さない**：強いモデルでも見つからなかった行は、前に見つかったもの（JAN または品番）をそのまま残す。
- 進み具合の窓の見出しは「品番からJANを確認中」→「JANから品番を確認中」→「見つからなかった n 行を、より強いAIで調べ直しています」と変わる。最後まで確認できなかった行は、これまでどおり赤枠と Excel の行番号で示す。

## 強いAIは1行2回まで・ショップのAPIでJAN（AIなし）・書類（ONLYOFFICE）から読み込む（0260）

- **強いAIの上限**：確認できなかった行だけを、強いAI（書類用のモデル）に **1行につき最大2回**（品番→JAN を1回、まだなら JAN→品番 を1回）聞く。強いAIの段階は全体で **3分まで**（`pcStrongBudget`）。強いAIでも見つからなかった品番・JAN は `ai_strong_tries`（0260）に残し、**30日間は強いAIに聞き直さない**（miss `gave_up`「強いAIでも見つかりませんでした（30日間は調べ直しません）」）。通信・上限のエラーで答えが無かったものは残さない（次に聞ける）。1回に6件を同時に聞く（1回あたり約30〜70秒）。
  - 参考（このとき止めた試行）：強いAIは6回呼ばれ、平均32秒・最大68秒、トークンは合計で入力約8,000・出力約770。トークンは少ないが、時間がかかっていた。
- **ヨドバシ・ビックカメラの直接取得**：Supabase のサーバーからは、両サイトとも robots.txt を含めて接続の段階で拒否された（HTTP/2 のストリームエラー。ボット対策）。ページを読み取る（スクレイピング）方法は、サイト側で止められるうえ利用規約上も勧められないため採らない。
- **代わり：Yahoo!ショッピング 商品検索API（v3 itemSearch）**（`_shared/shop_jan.ts`）。公式のAPIで、店（ビックカメラ・Joshin・コジマなど）が出品した商品ごとに **商品名と JAN（janCode）** が返る。AI もトークンも使わず、1件 1 秒以内（API への配慮で1秒に1回ずつ）。
  - 品番→JAN：「メーカー 品番」（なければ品番だけ）で検索し、**商品名に品番がそのままの語として入っている**商品（`LP2RF-8EF-L` は可、色違いの `LP2RF-8EF-LB` は不可）の JAN を多数決。2つの JAN が同数なら決めない。
  - JAN→品番：JAN で検索し、その商品名にファイルの品番が入っていれば「同じ」と確認。
  - 順番：ナレッジ・カタログ → **ショップ（Yahoo!ショッピング）** → 軽いAI（ネット検索）→ それでもなければ強いAI。ショップで JAN が見つかった品番は AI に聞かない（重さ・サイズはあとで）。見つけた結果は商品ナレッジに残す（出どころ「ショップ（Yahoo!ショッピング）」）。
  - **設定**：Yahoo!デベロッパーネットワークでアプリケーションを登録して Client ID を取り、Supabase の Edge Function Secrets に `YAHOO_SHOPPING_APP_ID` として入れる。入れるまではショップは使わない（これまでどおりの流れ）。
- **書類（ONLYOFFICE）から読み込む**：注文の「ファイルを選ぶ」の横（始め方の欄と明細の上）と、ステップ画面の「ファイルを読み込む」の横にボタン。書類一覧（各書類の最新版）から、読み込める書類（Excel・CSV・PDF・画像）を選ぶと、保存されているファイルを取り出し、PC のファイルと同じ読み取りにかける。ONLYOFFICE で編集中のときは先に保存（Ctrl+S）すると、その版が読まれる。

## カタログの強化（公式サイト・URLで追加・404の知らせ・手入れ・品名検索）と ONLYOFFICE の作業用の書類（0261・0262）

- **メーカーの公式サイト・製品一覧**（`knowledge_sources`, kind `site`）：主要文具メーカー 27 社の公式の製品一覧 URL を登録（パイロット・ぺんてる・三菱鉛筆・ゼブラ・トンボ鉛筆・サクラクレパス・セーラー・プラチナ・コクヨ・キングジム・プラス・リヒトラブ・ナカバヤシ・マルマン・デザインフィル・ニチバン・スリーエム・シヤチハタ・オルファ・エヌティー・マックス・カール事務器・ソニック・クツワ・レイメイ藤井・サンエックス・サンスター文具）。メーカー名は「パイロット（PILOT）」のように英字も入れ、ファイルの英字のメーカー名とも結びつく。AI がそのメーカーの JAN を Web で調べるとき、まずこれらのサイトを見る（`knowledge_sites`、しまったものは使わない）。カミオジャパン・クーリア・クラックスは URL が無かったため未登録（「サイトを追加」で入れられる）。
- **URL で追加**（カタログ画面の「URLで追加」）：入れた URL の種類で自動的に分ける。mediapress（iCata）・meclib の閲覧ページ → Webカタログとして登録し JAN を読み取る（毎月読み直し）／`.pdf` → PDF カタログとして取り込み、そのまま JAN を読み取る／それ以外 → メーカーの公式サイト・製品一覧として登録。
- **リンクの確認と 404 の知らせ**：新しい関数 `catalog-links` が、登録した全ての Web カタログとサイトに実際にアクセスし、答え（HTTP の番号・つながらなかった理由）を `last_status`・`checked_at`・`check_error` に残す（`catalog_link_status_save`）。404・410 のもの（と、読み取りの時に HTTP 404 だった Web カタログ）はカタログ画面の一番上に赤枠で「アクセスできないカタログ・サイトが n 件」と一覧し、その場で直す・しまう・削除できる。サイトが拒否・無応答のときは「応答なし（確認できず）」で、404 とは分けて表示する。
- **手入れ（CRUD）**：Webカタログは名前・メーカーの編集、しまう／戻す、削除（読み取った JAN も消える。確認してから）。サイトは追加・URL／メーカー／シリーズの編集、しまう／戻す（`catalog_site_save`・`catalog_site_hide`・`jan_catalog_edit`）。PDF はこれまでどおり（編集・しまう）。
- **カタログの中を探す（絞り込み）**：`catalog_search_by`。「すべて／品名／品番／JAN」を選べ、品名は空白で区切った語が**すべて**入っている行を探す。メーカー（英字のメーカー名も `maker_aliases` でカタログ名につなぐ）と、カタログ 1 冊で絞り込める。カタログの文は比べやすい形（`line_key`、0262）でも持ち、検索は約 0.1 秒。
- **品名でも JAN を探す**：品番で見つからない行は、`catalog_name_candidates` が品名の語がすべて載っているカタログの行を、そのメーカーのカタログを先に探す（1 件 約 0.2 秒）。その中にファイルの JAN があれば「カタログに品名とこの JAN が載っています」として確認済みにする。無ければ、見つかった行を AI への参考（候補）として渡す（同じ商品とは限らないので、AI に品番・色・サイズを確かめさせる）。順番は ナレッジ・カタログ（品番）→ カタログ（品名）→ ショップ → AI。
- **ONLYOFFICE が「つながっていない」ように見えた理由**：ONLYOFFICE のサーバー（office.aitelin.com）は正常に応答していた（/healthcheck = true）。書類（pc_docs）が 0 件で、ONLYOFFICE 自体にはファイルを置く場所がない（ファイルは Chongko の「書類」にあり、ONLYOFFICE は編集だけをする）ため、一覧が空だった。ローカル（localhost）からでも問題はない（ONLYOFFICE はサーバー同士でファイルを受け渡す）。
- **作業用の書類**（`w<n>/` フォルダ、`pc_workspace_new`）：まだ注文・案件のない書類。「書類から読み込む」の窓に「新しい発注表をONLYOFFICEで作る」（読み取りが分かる見出しの空の Excel を作って ONLYOFFICE で開く）と「PCのファイルを書類に入れる」を追加。ONLYOFFICE で保存（Ctrl+S）すると新しい版になり、窓の一覧から選んで読み込める。版はフォルダごとに数える（`pc_doc_add`・`pc_doc_from_office`・`pc_docs_list`）。見出しの「希望」も数量の列として読む。
- **Yahoo!ショッピングの表示**：API の利用規約に合わせ、出どころを「Yahoo!ショッピング（Webサービス by Yahoo! JAPAN）」と表示する。

## 段階ごとの書類は最小限・使わない列は裏に保存・インボイスとパッキングリストを正式な体裁に（0263）

- **発注表の形を実際の注文ファイルに合わせる**: 新しい発注表（ONLYOFFICE で開くものも）は「注番・メーカー・品番・ジャパンコード・発注数量」の5列だけ。No. 列・商品名・重量・サイズ・補充元はもう出さない。注番＝識別コード（読み込み時は「注番」「識別」「識別コード」「区分」のどれでも識別コードとして読む）。
- **No. はダブらない**: 読み取りは「No.・№・番号・連番・行・行番号・#」の列を行番号として無視する。注番と No. が両方あっても、注番だけが識別コードになる。
- **各段階の書類はその段階に必要な列だけ**: 問い合わせ＝発注表の5列＋在庫・提供可能数・備考、正式発注＝5列＋提供可能数・返答数/確定数・備考。品名・重量・サイズは DB に持ち、必要な書類（パッキングリスト・インボイス）を作るときにだけ出る。
- **読み込んだ余分な列は裏に保存**: 見出しで読める表のうち、その段階で使わない列（色・入数・原産国・単位・HS など）は各行の `extra`（pc_order_lines / pc_lines、0263）に見出し名のまま保存し、注文→案件→出庫へ引き継ぐ。読み取りの作業ログに「この段階で使わない列は裏に保存します: …」と出る。インボイスは `extra` の「原産国」「単位」を使う。
- **数量の列は段階ごとの優先順**: 正式発注では「確定数」を「発注数量」より先に見る（返答なら返答数、回答なら提供可能数、問い合わせなら発注数量／希望）。
- **インボイス（Excel）**: 英語の正式な体裁。SHIPPER / CONSIGNEE の欄、Invoice No.・Date・条件（FOB 等）・支払・輸送手段・便名・積出港・仕向港・通貨の欄、英語品名・原産国・単位ごとにまとめた明細（単価＝金額÷数量、金額＝数量×単価の式）、合計（SUM 式）、金額の英語表記（SAY TOTAL … ONLY）、梱包数・正味重量・総重量・容積、備考、署名欄。2枚目「明細（社内用）」に商品ごとの日本語名・品番・JAN・案件・裏の項目。英語名・単価・荷送人・荷受人・条件などが空なら黄色。
- **インボイスの項目の入力と既定**: 出庫画面で「インボイス」を押すと項目を聞くダイアログ（その出庫の値→既定の値の順で入っている）。出庫に保存され（`pc_shipments.invoice`）、「次回からの既定にする」で番号・日付以外が既定（`pc_invoice_defaults`）になる。
- **パッキングリスト（Excel）**: 箱（パレット）ごと。C/No.・英語品名・品番・数量・N.W.（行ごと、単位重量×数量）・G.W.（量った重さ、なければ中身の合計で黄色）・L/W/H(cm)・CBM・容積重量（L×W×H/5000、船便は 1CBM=1,000kg）・課金重量（大きい方）を式で。箱の欄は箱の行をまとめてセル結合。合計、品名別の集計（SUMIF）、重量・容積のまとめ、署名欄。サイズは「56*38*33.5」「1100x1100x1500(mm)」などの書き方から cm に直す（300 超または mm 表記は mm）。2枚目に社内用の明細。
- 書式付き Excel は `core/export/xlsx_styled.dart`（罫線・結合・数値書式・A4 に幅を合わせる）。procurement-read v15。

## 注文をインスタンスとして先に作る・ONLYOFFICE で品番から JAN を埋める（0264・0265）

- **注文＝1つのインスタンス**: 「新しい注文」で「注文を始めて発注表を作る（ONLYOFFICE）」を押すと、その場で注文が作られ（番号 OD-…、状態「作成中」）、発注表はこの注文の書類（発注書）として作られて ONLYOFFICE で開く。以後、この注文の書類（発注表・問い合わせ・比較表・インボイス…）はすべてこの注文のもの。
  - ONLYOFFICE で入力してタブを閉じる → 数秒後にこの注文の発注表の次の版（v2, v3 …）になる → 「この発注表を読み込む」で明細に入る → 仕入先と倉庫を選んで保存すると、同じ注文に明細と仕入先ごとの案件が入り「作成中」でなくなる（`pc_order_create` に `order_id`）。
  - 作成中の注文は注文一覧に「作成中」と出て、押すと続きの画面（`/orders/new?draft=ID`）。注文の詳細にも「続きを作る」。中身のない作成中の注文は「作成中の注文を取り消す」で片付けられる（書類は残る）。
  - **スロットは1つ**: 1つの注文の1つの段階の書類は1つ（その版 v1, v2 … はすべて残る）。別の案を並べたいときは別の注文にする。`pc_docs.slot`（0264）は DB にあるが、アプリは常に 1 を使う（同じ段階を並べる必要が出たときの余地。上限 10）。
  - DB（0265）: `pc_orders.draft`、`pc_order_start(p)`、`pc_order_draft_close(p_id)`、`pc_order_create` は `order_id` があればその作成中の注文を満たす（2度目は `pc_order_not_draft`）。
- **ONLYOFFICE のプラグイン「品番から JAN を埋める」**（0264）: Excel を Chongko から開くと左に出る。ボタン1つで、JAN が空いている行の品番を Chongko に問い合わせ、分かっている JAN（ナレッジ→自社商品・仕入先コード・過去のファイル・カタログ・以前の Web 結果）だけを文字として入れる（薄い緑）。分からない行は黄色（Chongko に読み込むと Web などで調べる）。入っている JAN は書き換えない。
  - 鍵: エディタを開いた人・その書類だけに使える鍵を office-editor が作る。**開いてから 12 時間**。サーバーの秘密の鍵はエディタに置かない。office-jan（Supabase のログインなし、鍵を確かめる）→ `office_known_jans`（service role だけが呼べる。その人の権限で確かめ、何も書かず、Web にも聞かない）。
  - 12 時間を過ぎてもエディタでの編集と保存は続く。ボタンだけが「鍵の期限が切れています」と止まる。続けるには、タブを閉じる（次の版として保存される）→ Chongko でその注文の発注表を「ONLYOFFICEで開く（最新版）」→ 新しい鍵で 12 時間。同じファイルは何度でも開き直せる。
  - VPS: `deploy/cloudflare/onlyoffice-plugins/` を docker-compose で ONLYOFFICE に渡す（`docker compose up -d onlyoffice` で反映）。

## 取引（インスタンス）を最後まで: 未納品のキャンセルと完了（0266）

- **インスタンス＝1件の取引の環境**: 発注から仕入先とのやり取り・納品・出庫・パッキングリスト・インボイス・書類・変化の記録までが、注文番号ひとつにまとまる（注文の画面がそのホーム）。環境ごとサーバーや DB を分けたり、段階ごとに環境をコピーしたりはしない。中身を更新し、変化を記録する。
- **出庫は取引の外（共有）**: 1回の出庫に複数の取引の商品をまとめられる。各取引の画面には、その出庫のうち自分の商品の数だけが出る（`order_qty`）。基本は 1 取引 1 出庫。
- **未納品のキャンセル**: 注文の画面に「未納品（n 行）」— 仕入先ごとに 確定・納品・残り。「未納品をキャンセル」で、行ごとのキャンセル数（はじめは残り全部）と理由を入れる。確定数から引かれ（`pc_lines.cancelled_qty` に累計）、納品待ち・アラートの対象から外れ、修正履歴に「誰が・いつ・前→後・理由」が残る。仕入先の残りがなくなればその案件は「納品済み」。残りより多いキャンセルは断る（`pc_cancel_too_many`）。DB: `pc_lines_cancel(p)`。
- **取引の完了**: 確定した行がすべて出荷済み（届かなかった分はキャンセル済み）で、出庫が出荷されていれば、注文の画面に「この取引を完了にできます」と「完了にする」。完了しても書類と記録は残る（再開もできる）。

## キャンセルのご連絡・裏の変更記録・書類一式（輸出・税務）（0267・0268）

- **商品丸ごとの未納**: 何も届かなかった商品は「全数未納」と出て、残り（＝確定数の全部）をキャンセルできる。注文全体が届かずすべてキャンセルした取引は、出荷なしで完了にできる。
- **キャンセルのご連絡**: キャンセルすると、仕入先あての Excel（発注表と同じ 注番・メーカー・品番・ジャパンコード ＋ 確定数・納品数・キャンセル数・備考（全数未納）、理由・日付・注文番号/案件番号）がダウンロードされ、その仕入先の案件の書類として残る（ONLYOFFICE で開いて送れる）。
- **書類の小分類**（0267, `pc_docs.sub`）: 「その他」の書類のうち cancel_notice（キャンセルのご連絡）・export_permit（輸出許可通知書）・bl_awb（B/L・AWB）を別の書類として扱い、それぞれに版がある。アプリは kind を `other:<sub>` で送る。
- **裏の変更記録**（0268, `pc_changes`）: 注文の見出し・注文明細・出庫（インボイスの項目を含む）を変えると、誰が・いつ・変わった項目だけを前→後で残す（何も変わらない保存は残さない）。画面には出さない。`pc_order_changes(p_id)` が注文・その明細・その商品を運んだ出庫・案件の明細の修正履歴を時刻順に返し、書類一式の「変更記録」に入る。
- **書類一式（輸出・税務）**: 注文の画面の書類欄「書類一式（輸出・税務）」で ZIP を作って保存。
  - `00_目録_<注文番号>.xlsx`: 目録（各ファイルの区分・書類・日付・取引先・金額・番号・ファイル。電子取引の検索要件＝日付・金額・取引先に合わせた列）、要約、足りない書類（黄色）、変更記録、保存について。
  - `10_仕入/<案件>_<仕入先>/`: その案件の書類（最新版）、受け取った書類（各段階のファイル）、仕入先の請求書、支払の記録。
  - `20_輸出/<出庫番号>/`: インボイス・パッキングリスト（最新版）、輸出許可通知書、B/L・AWB。
  - `30_発注/`: 注文の書類（最新版）。
  - 足りない書類: 確定したのに請求書がない仕入先、出荷済みの出庫でインボイス・パッキングリスト・輸出許可通知書・B/L・AWB がないもの。
- **輸出許可通知書・B/L・AWB**: 出庫画面の「輸出許可通知書を入れる」「B/L・AWBを入れる」で出庫の書類として保存（通関業者・フォワーダーから受け取った PDF など）。出荷済みで輸出許可通知書がないと、出庫画面に一言出る。
- 税の前提（目録の「保存について」に記載）: 輸出の消費税の免税・還付には、税関の輸出許可通知書（輸出の証明）と、仕入の帳簿・適格請求書の保存が要る。保存は原則 7 年。電子で受け取った請求書は電子のまま、日付・金額・取引先で探せるように保存する。詳細は税理士・税務署に確認。

## 未納品の一覧（期日・問い合わせ）と出庫の先入れ先出し（0269）

- **未納品（期日つき）**: 注文一覧の「未納品」から。確定したのに届いていない商品を、仕入先と注文ごとに、期日（案件の希望日、なければ注文の希望日）・「あと n 日／n 日超過（赤）」・全数未納・最後の問い合わせ（日付・誰が・答え）とともに出す。期日の近い（過ぎた）ものが上。
  - 「問い合わせた（記録）」: 仕入先の答え（例: 12/20 入荷予定・廃番）と次に確かめる日（はじめは 1 週間後）を残す。その日まで 35 日アラートは静かになる（pc_alert_actions の remind）。
  - 「未納品をキャンセル」: 注文の画面と同じキャンセル（行ごとの数・理由）と、キャンセルのご連絡（Excel）。
  - 注文の画面の「未納品」にも仕入先ごとに期日と超過を出す。
  - DB: `pc_undelivered()`。
- **出庫の先入れ先出し**: 出庫画面の在庫は、同じ識別コードの同じ商品（JAN、なければ品番）を1行にまとめ、各注文の分を古い注文から「OD-1 3 → OD-2 5」と並べる。数を入れて積む（またはスキャン）と、古い注文の分から使う。`pc_stock` が注文の作成日時・希望日を返し、古い注文順に並べる。
- **識別コードと注文期日で選ぶ**: 識別コード欄（前から）で在庫をその識別コードに絞り、在庫が複数の注文にまたがるときは注文ごとのチップ（注文番号と希望日）で、出荷に使う注文を選ぶ（外した注文の分は使わない）。

## 期日は発注日＋35日・発注日と仕入先を発注表に・メモは軽く・注文期間で絞る（0270）

- **発注日はどこにあるか**: 注文ファイル（例: 20261127注文_新東光.xlsx）を調べた結果、表の中には日付も仕入先もなく、**ファイル名**（20261127・新東光）にだけある（Excel の保存日時も 2026-11-27 で一致）。読み込みでは、発注日を「表の上の発注日の欄 → ファイル名の8桁 → Excel の保存日時」の順に、仕入先を「表の上の仕入先の欄 → ファイル名・中身（0251）」の順に取る。
- **ONLYOFFICE の発注表**（とアプリが作る発注表）: 表の上に「発注日」「仕入先」の欄を足した（発注日は画面の発注日、はじめは今日。仕入先は選んだ仕入先）。読み込むとそこから発注日・仕入先が入る。表の列（注番・メーカー・品番・ジャパンコード・発注数量）は変えない。
- **期日＝発注日＋35日**（`pc_undelivered` の due、注文の画面の未納品も同じ）。残り7日を切ると赤、過ぎると赤の太字で「n 日超過」。未納品一覧には発注日も出す。35日アラートと同じ数え方。
- **メモは軽く**: 未納品一覧の「メモ」はひとことだけ（日付や次の確認日は聞かない）。口頭で伝えることが多いので、残したいときだけ。最後のメモがあるときだけ小さく出る。（pc_alert_actions の note。アラートは止めない）
- **注文期間で絞る**: 出庫画面の在庫に「注文期間」（発注日の範囲）を足した。注文ごとのチップと組み合わせて使う（期間の外の注文の分は使わない）。

## 作成日と発注日・期日の設定・権限の三段（0271）

### 作成日と発注日
- 発注表（ONLYOFFICE で作るもの・アプリが書き出すもの）の上の日付は **作成日**（その発注表を作った日）。まだ正式発注ではないため「発注日」とは書かない。
- **発注日** は正式発注（「確定」ステップ）を記録した日。確定がまだの注文は作成日を仮の発注日として扱う。
- 読み込んだ発注表の日付は「作成日」「発注日」どちらの見出しでも読む（シート上 → ファイル名 → Excel の更新日の順）。

### 期日の設定（システム設定）
- 期日 = 発注日（なければ作成日）＋ **期日の日数**（初期値 35）。期日の **赤表示の日数**（初期値 7）以内に入ると赤、過ぎると太字の赤。
- 両方とも `pc_settings` に保存し、左メニュー「ライブラリ → システム設定」（`/settings`）で変更する。画面と `pc_settings_set` はシステム管理者（権限 `system.settings`）だけ。範囲は期日 1〜365 日、赤表示 0〜90 日（範囲外は `pc_setting_range`）。
- `pc_due_days()` を未納品一覧（`pc_undelivered`）とダッシュボードの期日アラート（`pc_alerts_core`）が共通で使うため、設定を変えるとどちらにもすぐ反映される。

### 権限の三段
| 項目 | 現場（倉庫） | 発注・税務 | システム管理者 |
|---|---|---|---|
| 注文・案件の一覧と中身（商品・数量・作成日・発注日・期日・入荷予定） | 見る | 見る・作る | すべて |
| 未納品一覧（期日・赤表示）・メモ | 見る・メモを残す | ＋キャンセル | すべて |
| 入荷（納品）・在庫・出庫・パッキング（パッキングAI含む） | する | する | すべて |
| 発注表・回答・確定・請求支払の待ち一覧、インボイスAI、AI作業台 | 出さない | する | すべて |
| インボイス・比較表・請求/支払ファイル・輸出許可書・B/L・税還付の書類一式 | 出さない | する | すべて |
| システム設定（期日の日数など） | 出さない | 出さない | する |

- 現場＝ `purchase_order.view` と入荷/出庫の権限、発注・税務＝ `purchase_order.manage`、システム管理者＝ `system_admin` ロール（`system.settings`）。
- 今回の非表示は画面側。サーバー（RPC）は閲覧権限のある人に価格や書類の行を返すので、厳密に隠す場合は次の段階でサーバー側の絞り込みを加える。

## 照合で合わなかった行の直し方・手動の印・AIの作業窓（0272・0273）

### 行の直し方（人が決める）
- JAN と品番が合わない行・確かめられなかった行は、行の左の「この行を直す」（工具のアイコン）から直す。
  - **品番を優先**: 品番から見つかった JAN で、読み取った JAN を書き換える。品名（とメーカーが空なら）も品番から見つかったものにする。重さ・サイズは品番の商品ナレッジに入っている。
  - **JAN を優先**: JAN から見つかった品番で、読み取った品番を書き換える。新しい品番の JAN・品名・重さ・サイズは、続けてその行だけ AI で調べ直す。
  - **いま入っている内容で確定**: 手で JAN や品番を直したあと、その内容を正しいとして確定する。
  - **この行を AI で調べ直す**: その行だけを強いAIで調べ直す（品番 → JAN の順）。作業窓にポインターの動きと「いま何をしているか」のログが出て、終わったら結果を読んでから閉じる。
  - **元に戻す**: 読み取った値に戻す。
- JAN 列の「«」は「品番を優先」と同じ。

### 手動の印と保存
- 直した行には青い「手動」の印が付き、JAN・品番・品名の欄も青くなる。印にマウスを乗せると「どう直したか」と「読み取った値（JAN・品番）」が出る。
- 印は `pc_order_lines.fix` と `pc_lines.fix`（jsonb: kind = code / jan / manual, file_jan, file_code, file_name, at, by）に保存される。注文の明細から各案件の明細に写るので、納品・パッキング・インボイスなど後の段階はすべて直した行で進み、注文・案件の画面でも JAN の横に「手動」が出る。一時保存ではなく、案件が終わるまで（その後も）残る。
- 保存のとき、直した行の「品番 → JAN」は商品ナレッジに「人が確かめた」（verified, sources.jan = manual）として残し、次のファイルでは最初から見つかる（`knowledge_confirm`）。

### 強いAIの回数
- 30日間調べ直さない決まりはやめた（0273: `ai_strong_tried` は常に空）。無限に回らないように、強いAIはファイルを読み込んで確かめるときに 1 行につき品番で 1 回・JAN で 1 回まで（全体で最長 3 分）。その後は人が「この行を AI で調べ直す」を押したときだけ調べる。

### 待つときの表示
- Excel・CSV は見出しで直接読む（AIを使わない）ので、読み取り中はバーだけ（ポインターとログは出さない）。PDF・画像は従来どおり。
- 時間がかかるのは読み取り後の照合（品番 → JAN → 強いAI）と、行の調べ直し。この間は作業窓にポインターの動き・経過時間・進み具合・AIのログ（何件調べたか、どの行を強いAIに聞いているか、行ごとの結果）を出す。

## Excel を写す前に列を判断する（0274・procurement-read v16）

### 何が起きていたか
仕入先の回答ファイル（例: 件名・商品コード・ブランド名・品番・商品名・数量・単位・定価・見積単価・掛率・見積金額・行備考・JANコード・見出しなしの列）で、
見出しだけで機械的に写していたため、次の取り違えがあった。
- 左にある「商品コード」（卸の社内コード 506745 など）を品番にしていた → その数字で品番検索をして時間とトークンを使っていた。
- 「ブランド名」をメーカーと認識しなかった。「行備考」に入っている HL・BL（識別コード）を拾えなかった。
- 見出しのない列の「キャンセル」を捨てていた。品番「J3J2-BK ｸﾛ」の後ろの色の言葉もそのまま品番にしていた。

### いまの流れ（Excel・CSV）
1. 見出しの行を探す（品番 → 品番・メーカー品番・型番など。商品コード・製品コードは品番の見出しが無いときだけ）。
2. 各列の中身を数える（JAN として正しい割合・数字だけ・英字+数字・数値・HL のような記号・値の種類）。
3. AI（軽いモデル・1 回）に見出しと中身の例・割合を見せ、各列が「品番／仕入先の社内コード／JAN／メーカー／品名／識別コード／数量／単価／備考／その他」のどれかを判断させる。理由は作業ログに出る。
4. 機械のチェックで直す: JAN はチェック桁が合う列。数字だけの列は JAN の列があれば品番にしない（裏に保存し、品番は JAN から調べる）。HL・BL の列は見出しに関係なく識別コード。見出しのない書き込みの列は備考。
5. 判断した列のとおりに写す。品番の後ろの色の言葉（ｸﾛ・ｱｵ）は「品番の後ろの語」として裏に保存。使わない列（商品コード・単位・定価・掛率・金額・件名）も裏に保存。
6. 回答（answer）では「キャンセル・欠品・在庫なし・廃番・終売」などの書き込みがある行は「なし・0」。
- アプリ側: 品番の無い行（社内コードしかない行）は JAN から見つかった品番を黄色で補充し、それで確かめられた行は強いAIに回さない。

## 列は位置で決めない・仕入先の商品コードは使わない・識別コードは英字2文字・仕入先ごとの単価・掛率（0275・procurement-read v17）

### 列の決め方（ファイルごとに毎回）
- 何列目かでは決めない。見出しの行は見出しの言葉で探し、見つからなければ「下に JAN や品番らしい値が並ぶ行」を見出しとする。
- 各列の中身（JAN として正しい割合・英字+数字・英字2文字・値の種類など）と見出しを AI に見せて、どの列が何かを判断させる（AI には「列の位置で決めない」と指示）。
- その後、中身による機械のチェックで直す: JAN はチェック桁が合う列／識別コードは英字2文字が並ぶ列（見出しが行備考・注番・区分など何でも。単位・色・国などの列は除く）／品番は「品番・型番」の見出しの列、なければ品番らしい値が行ごとに違う列。

### 仕入先の商品コード
- 「商品コード・製品コード・社内コード・仕入先コード」などは相手の会社の番号なので、品番として使わない（AI が品番と言っても外す）。その列は使わない列として明細の裏に残るだけ。
- 当社で独自の商品コードを作る場合は別途設計する。

### 仕入先ごとの単価・掛率（ナレッジの機能）
- 仕入先のファイル（回答・正式発注・請求書など）から、単価・定価・掛率・単位を読み、保存時に `pc_supplier_prices` に記録する（`pc_prices_record`）。仕入先 × 商品（JAN、なければ品番+メーカー）ごとに、前回と変わったときだけ1行増える。
  - 新しい発注: 仕入先が1社のときだけ。各段階（回答など）: その案件の仕入先。記録は 発注・税務 の権限のときだけ。
  - 掛率は 0.49 / 49 / 49% のどれでも 0.49 として保存。掛率がなく定価と単価があれば計算する。「在庫なし」など数でない値は掛率にしない。
- 見る場所: 商品ナレッジ画面の「仕入先ごとの単価・掛率」（発注・税務 と システム管理者だけ。現場には出さない）。検索欄の品番・JAN・品名で探し、仕入先ごとに最新の単価・定価・掛率（前回より上がったら赤の↑、下がったら緑の↓）・単位・日付を表示。「前回・前々回」で過去の変化を開き、「これまでの変化をすべて」で全部を見る（`pc_prices_find`）。

## 一時保存・未処理の印・今ここと次にやることの色（0276）

### 一時保存
- 新しい発注の画面の右上「一時保存」で、表をそのまま（確認できなかった行・照合の結果・人が直した印・選んだ仕入先・読み込んだファイル名も）保存する。注文がまだなければ「作成中」の注文を作り、その注文に保存する（`pc_orders.wip`, `pc_order_wip_save`）。読み込んだファイルはこのとき注文の書類として保存する。
- 続きは 注文一覧の「作成中」の注文 →「続きから」で同じ画面が開き、表が戻る（赤枠の行もそのまま）。発注を保存すると一時保存の表は消える。

### 未処理の印
- 確認できていない行（品番でも JAN でも確かめられない／JAN が品番の JAN と違う、かつ人が直していない行）がある状態で「発注を保存」を押すと、「一時保存する」か「このまま発注を保存」かを聞く。
- このまま保存した行は `check_state = 'unconfirmed'`（注文の明細と案件の明細）。注文の画面に赤で「未処理項目あり（N 行）」と出て、明細の番号の横にも赤い「未処理」が付く。
- 「直す」で、発注のときと同じ1行の表（品番を優先・JAN を優先・手で確定・この行を AI で調べ直す）が開き、保存すると注文の明細と、その行から作った各案件の明細が一緒に直り、未処理の印が消える（`pc_order_line_fix`、直し方は fix に残る）。

### 色（赤・黄・青の3色だけ）
- 黄: 今ここ（流れの丸と「今ここ」の札）、次にやること（黄色の指差しアイコン＋少し右に寄せる）、新しい発注の「次は…」。
- 赤: 間違い・未処理（確認できなかった行、未処理項目あり、期日超え）。
- 青: 人が手で直したもの（手動の印）。

## 発注のあとも直せる・段階は何回でも・要らない注文の削除（0277）

一回の作業ですべてが揃うわけではないので、発注を保存したあとも続けて直せるようにした。

- **商品を編集**（注文の画面の「商品」欄の右上、または右上のメニュー）
  - 発注のときと同じ表で、品番・JAN・メーカー・品名・識別・数量を直せる。行を足す、× で外す、1 行ずつ AI に聞き直す、「JANと品番を確かめる」もできる。
  - 直した内容は仕入先ごとの案件の行にも写る（`pc_order_lines_edit`）。足した商品は、閉じていない仕入先すべてに「問い合わせ」として加わる。
  - 入荷・出荷が済んだ商品は鍵の印になり、外せない（`pc_line_has_goods`）。
  - 外した商品は `pc_order_lines.removed_at` に記録され、表・集計・再発注・仕入先の追加から外れる。行そのものは残る。
  - 変わった行だけを送る。未処理（赤）の行は、正しいと示されるか手動で確定するまで印が残る。
- **段階は何回でも記録できる**
  - 注文の「次にやること」に、閉じていない仕入先すべてが並ぶ。次の段階のボタンに加え「ほかの段階を記録・直す」から、回答・最終案・正式発注・請求・納品・メモをもう一度記録できる。
  - 分けて届いた回答や納品は届いた分ずつ記録し、間違えたときは同じ段階を記録し直して直す。進み具合（ステータス）は後戻りしない。
- **注文を削除**（右上のメニュー）
  - 入荷・出荷がまだの注文だけ削除できる（`pc_order_has_goods` で拒否）。理由を残せる。
  - 実際には消さず、`pc_orders.removed_at / removed_by / removed_reason` と `pc_cases.removed_at` を付けて閉じる（`pc_order_remove`）。
  - 削除した注文と案件は一覧に出ない。注文一覧の絞り込み「削除した注文」で見つかる。
  - 注文の画面の赤い帯の「元に戻す」で戻せる（`pc_order_restore`）。削除のときに閉じたものだけを開け直す。
- 入力中に行の赤枠が付いたり外れたりしても入力欄のフォーカスが外れないようにした（枠は常にあり、色だけ変える）。
- 長い注文（約100行）で「商品を編集」の開閉が遅く、戻るときに画面が重なって見えた件:
  - 原因は、表の全行（約800個の入力欄）を一度に描き、1文字ごとに全行を描き直していたこと。サーバー（`pc_order_get`）は約0.3秒で、主な原因ではない。
  - 編集画面の表は見えている行だけを描く（`PcLinesEditor(lazy: true)`）。新しい発注・各段階の表も、30行を超えると画面の約7割の高さの枠の中でスクロールし、見えている行だけを描く。
  - 画面の切り替えは短いフェード（0.12秒）にした。足した行は表の先頭に出る。
  - 注文の画面の商品の表は最初の30行を出し、残りは「残り N 行を表示」で出す。
  - テスト環境での計測（120行）: 編集画面を開くのが約5.5秒から約1.5秒、入力1回が約60ミリ秒。

## 品番とJANの見比べ: 書き写しを根拠にしない・確認が必要な行を3つに分ける（0278）

見比べの手順（変わらない）:
1. ファイルの品番から JAN を調べる（ナレッジ → 商品マスタ・仕入先の品番 → カタログ → 以前のWeb検索 → Web）。見つかった JAN とファイルの JAN を見比べる。
2. 品番から見つからない行は、ファイルの JAN から品番を調べる（`pc_codes_by_jan` → お店の掲載 → Web）。見つかった品番とファイルの品番を見比べる。

直したこと:
- **書き写しが自分を「正しい」と示していた。** `pc_codes_by_jan` は、見つからないとき過去の注文の行から品番を探していた。同じファイルを前に保存していた（OD-000027）ため、その書き写し（例: J3J2-WR と、1桁違いの JAN 4901681136282）が根拠になり、確認済みとして扱われていた。以前より確認が必要な行が減ったのはこのため。
  - 過去の注文の行は、人が確定した行（fix）か、品番から調べた JAN と一致した行だけを根拠にする。削除した注文の行は使わない。
  - ナレッジでも、JAN の出どころが注文ファイル（'order'）のものは根拠にしない。
- **JAN から品番を Web で調べるとき、ファイルの品番を AI に渡さない**（`jan_reverse.ts`）。渡すと、それをそのまま答えて「一致」になるおそれがあるため。（procurement-read v18 で反映。）
- **確認が必要な行のカード**は、表で赤くなっている行をすべて出す（これまでは「どちらからも見つからない行」だけで、JAN が食い違う行が漏れていた）。3つに分けて出す。
  - JAN が品番から調べた JAN と違う（調べた JAN も表示）
  - JAN から調べた品番がファイルの品番と違う（調べた品番も表示）
  - 品番からも JAN からも見つからない
  - 長い表では、チップを押すとその行までスクロールする。

## 読み取ったファイルの中身の判定と、確認結果のExcel（0279・procurement-read v18）

- **中身の判定**（`contentChecks`）: どのファイルも、見出しで読んでも AI で読んでも、検索の前に行ごとに中身を判定する。
  - JAN の桁数（8・13桁以外）、JAN のチェック桁が合わない（書き写しの誤り）。
  - 同じ JAN が別の品番に付いている、同じ品番に別の JAN が付いている。
  - 各行に `content` として付き、作業ログに「中身の判定: …」と出る。問題がなければ「問題なし」と出る。
  - 例: 20261127注文_新東光 の J3J2-WR（4901681136282）と J3J2-BL（4901681135223）は、どちらもチェック桁が合わない。
- **アプリ**: 中身の判定で引っかかった行は赤くなり、確認が必要な行のカードの先頭「ファイルの中身がおかしい」に出る。行番号にマウスを当てると理由が出る。JAN や品番を正しく打ち直すと消える。
- **確認結果を Excel で保存**（新しい発注・各段階の読み込み・商品を編集の画面）: `<ファイル名>_読み取りと確認の結果.xlsx`。
  - シート「全行」と「要確認の行」。
  - 列: No・Excel行・判定（確認済み／要確認／手動で確定／未確認）・分類と理由・品番（ファイル／いま）・JAN（ファイル／いま）・JAN（品番から調べた）と出どころ・品番（JANから調べた）と出どころ・メーカー・品名・識別・数量・中身の判定・人が確定した内容・補充した項目。
  - 上にファイル名・作成日時・行数・要確認の数・見比べ方。ファイルから変わった値・食い違う値・要確認の判定は黄色。
- 区切りの見出し（PcSection）は、ボタンが入りきらないときに折り返す（狭い画面でのはみ出しを防ぐ）。
- **商品名が見つからなかった行（参考）**: 品番か JAN はあるのに商品名が空の行を、赤いカードの下に青い枠で出す（エラーではなく、保存は止めない）。押すとその行へ移る。赤いカードに出ている行は重ねて出さない。確認結果の Excel の上の欄にも件数を出す。
  - 空になる理由: ファイルに商品名がなく、ナレッジ・カタログ・Web でも見つからなかったため。例の BZN200SLA は、JAN は以前の商品取り込みから分かったが名前はなく、12/11 の Web 検索でも見つからなかった。一度調べた品番は自動では繰り返し調べないので、必要なら「この行を直す → AIでもう一度」か手入力。

## 仕入先の回答（と以後の段階）は発注と見比べる・有無の「一部」と「未回答」

- **Web では調べない**: 回答・最終案・正式発注・納品の読み込みでは、品番から JAN を Web で調べない（発注のときに済んでいる）。
- **発注との見比べ**（カード「発注との見比べ」）: 読み込んだファイルの品番・JAN を、照合した発注の商品の品番・JAN と見比べる。
  - 品番が発注と違う（発注 X → ファイル Y）
  - JAN が発注と違う（発注 X → ファイル Y）
  - 発注にない商品（ファイルにだけある行）
  - このファイルになかった発注の商品
  - 違う行は表でも赤くなり、行番号にマウスを当てると理由が出る。すべて一致すれば青で「すべて一致しました（N 行）」と出る。
- **有無**: 回答の数が希望数より少なければ「一部」、0 なら「なし」、希望数以上なら「あり」。ファイルにキャンセル・欠品などの書き込みがあれば「なし」のまま。数を打ち直すと有無も変わる。
- **未回答**: ファイルのどの行とも照合されなかった発注の商品は、有無が「未回答」（これまでの「—」）。例: 同じ品番が発注に 2 行あり、回答には 1 行しかないとき、もう 1 行が未回答になる。
- **見比べの結果を Excel で保存**（回答・最終案・正式発注・納品の読み込み画面）: `<ファイル名>_発注との見比べ.xlsx`。シート「見比べ」（全行）と「違いのある行」。列は No・Excel行・見比べの結果（一致／品番が発注と違う／JANが発注と違う／品番とJANが発注と違う／発注にない商品／ファイルになかった（未回答））・品番（発注／ファイル）・JAN（発注／ファイル）・メーカー・品名・希望・有無（回答のみ）・この段階の数・差。違う値と結果、「一部」は黄色。

## 正式発注の提案（回答から）と、仕入先へ送る正式発注書（0280）

- **ボタン**: 仕入先の回答を記録したあと（状態が「回答あり」「回信修正」）、注文の「次にやること」の各仕入先と、案件の「次にやること」に「正式発注の提案」が出る（発注・税務の権限）。
- **提案の決め方**（`pcPropose`）:
  - あり → 希望数（提供可能数がそれより少なければ提供可能数）
  - 一部（または「あり」でも提供可能数が希望数より少ない） → 提供可能数すべて
  - なし・未回答 → 0。取り消し線を引いて下の区画へ
- **画面**: 上が「発注する商品（N 行・計 X 個）」、下が「発注しない商品（なし・未回答・取り消し）」。正式発注数は直せる（0 にすると下へ、下の行に数を入れると上へ）。希望数より少ない数は黄色。理由（あり／一部（提供可能 a / 希望 w）／なし／未回答／0 に直した／数を入れた）を各行に出す。
- **Excel で保存（仕入先へ送る）**: `<今日の日付>_正式発注書.xlsx`（例 20261214_正式発注書.xlsx）。上に案件番号・注文番号・仕入先・発注日・注記。列は 注番・メーカー・品番・ジャパンコード・発注数量・有無・提供可能数・正式発注数・理由。発注する商品と合計（太字）、その下に見出し「発注しない商品（取り消し）」（太字）と、取り消し線・灰色の行。希望数より少ない正式発注数は黄色。案件の書類にも残る。
- **正式発注書として登録**: 提案をそのまま正式発注（confirm）の段階として記録し、その Excel（日付の名前）をその段階の書類として残す。発注しない商品は確定数 0。
- Excel 出力に取り消し線の行（`XlsxSheet.struck`）と太字の行（`boldRows`）を足した。

## 正式発注のあとの追加・取り消し（一部キャンセル・商品ごとキャンセル）（0280）

- **ボタン**: 正式発注のあと（状態が「正式発注」「納品済み」）、注文と案件の「次にやること」に「正式発注を直す（追加・取り消し）」が出る（発注・税務の権限）。
- **画面**（`PcOrderChangeScreen`）: 上が「正式発注する商品」、下が「取り消した商品（キャンセル）」。
  - 数を減らす → その分を一部キャンセル（黄色、「キャンセル N」）。
  - 0 にする → 商品ごとキャンセル（取り消し線で下へ）。
  - 数を増やす → 「増やす +N」。
  - 「商品を追加」→ 品番・JAN・メーカー・品名・数を入れて足す。
  - 納品済みの数より少なくはできない（「○○ は納品済み N より少なくできません」）。
  - キャンセルの理由（例: 納期に間に合わない）を書ける。
- **保存すると**:
  1. 減らした分を `pc_lines_cancel` でキャンセルする（確定数から引き、キャンセル数として残し、修正履歴に理由を残す）。
  2. 足した商品を `pc_case_lines_add`（0280）でこの仕入先の案件にだけ足す（注文の行も足して結び付ける）。
  3. 増やした数と足した商品を、正式発注の段階としてもう一度記録する。
  4. 直した正式発注書（`<今日の日付>_正式発注書.xlsx`、取り消した商品は取り消し線）を出し、その段階と案件の書類に残す。
  5. キャンセルがあれば、キャンセルのお知らせ（`<今日の日付>_キャンセルのご連絡.xlsx`）も出して案件の書類に残す。
- 「Excelで保存（仕入先へ送る）」で、保存する前の今の形の正式発注書だけを出すこともできる。

## 言葉の見直し（日本語版・中国語版）

- **日本語**: 「回信」は中国語の言い方なので「返信」に統一（返信待ち・返信あり・仕入先の返信）。段階 3 の「回信修正」は、返信を受けて数量を調整し最終案を送る段階なので「最終案」（手順名は「最終案（数量の調整）」）。中国語の簡体字（JIS にない文字）は 0 件。
- **中国語**: 日本語をそのまま漢字にした言い方を、中国語の言い方にそろえた（239 か所）。
  - 发注 → 下单（正式发注 → 正式下单、发注书 → 订购单）
  - 请求书・请求 → 账单・请款（中国語の「请求」は「頼み」の意味）
  - 品番・货号・品号 → 型号（3 通りあったのを 1 つに）
  - 案件 → 采购单（中国語の「案件」は事件の意味）。案件编号 → 采购单号
  - 回信 → 回复、纳品 → 到货、注番 → 识别码、画面 → 页面、一览 → 列表、希望 → 需求、比较表 → 对比表、「作成中」→“草稿”
  - 記号: 「」→ “”、・ と · → 、、〜 → ～
- 3 か国語とも 1,222 の文言がそろっていて、訳のない文言はない。

## 最終案のまま正式発注に登録（ボタン一つ）

- 最終案（段階3）を記録した仕入先には、「次にやること」・注文の「次にやること」・段階を記録した後の案内の窓に「最終案のまま正式発注に登録」ボタンが出る（最終案に 1 個以上の数量がある時だけ）。
- 押すと確認の窓（何行・計何個か）を出し、「登録する」で最終案の数量をそのまま正式発注（段階4）として記録する。最終案で 0 の商品は発注せず、正式発注書の下側に取り消し線で載せる。
- 正式発注書は「今日の日付_正式発注書.xlsx」として作り、正式発注の段階の書類として残し、同時に保存（ダウンロード）する。理由の列は「最終案のとおり」「最終案で 0（発注しない）」。
- 数量を手で変えたい時は、これまでどおり「正式発注の提案」から変えて登録する。登録後の追加・キャンセルは「正式発注を直す」で行う。
- 最終案の段階の案内文を、このボタンを使う言い方に変えた（日本語・中国語・英語）。

## 社外用と社内確認用を分ける（商品台帳・PL/INV の社内確認）

- 考え方: 同じデータから「社外用」（相手に送る形だけ。今の参考ファイルの形）と「社内確認用」（見比べ・判定・理由。送らない）を作る。
- 商品台帳（社内確認）: 注文ごとに 1 行＝1 商品×仕入先で、希望 → 返信（有無・提供可能）→ 最終案 → 正式発注 → キャンセル → 納品 → パレット（予定）→ 出庫 を並べる。
  - 状態: 手配中・未納 N・在庫 N（未出庫）・出庫済み・キャンセル・発注せず・未手配。出庫済み・キャンセル・発注せずで問題がなければ「完了」。
  - 要修正（赤）: どの仕入先にも出していない／正式発注より多く納品／発注していない商品の納品／納品より多く出庫（パレットの予定を含む）。
  - 確認（黄）: 返信に載っていない（未回答）／正式発注が希望数より少なく他の仕入先にも出していない／返信で出せるのに発注していない／単価がなく請求と照合できない／JAN が品番の JAN と違う／品番・JAN 未確認。
  - 金額（仕入先ごと）: 正式発注×単価（税抜）と請求額（そのまま・10%・8% 込みのどれかに近いか）、支払額と請求額（返金を含めた合計）。二重払いはここで「合わない」になる。
  - 注文の画面にカード（件数と最初の 8 件）、「台帳を開く」で全体（要確認だけの絞り込み）、「社内確認Excelを保存」で `【社内確認】yyyymmdd_注文番号_商品台帳.xlsx`（要確認・全明細・合計と金額・変更履歴の 4 シート、要修正は赤・確認は黄）。
  - 書類には「比較表」の種類で、置き場所（slot）2 に版を分けて残す（DB の制約は変えない）。発注・税務の権限だけが見る。
- PL・INV: 社外用のファイルは相手に送るシート 1 枚だけにした（これまで同じブックにあった「明細（社内用）」は外した）。
  - ファイル名を今の決まりに合わせた: `yyyymmdd_金額_相手_売上高_PL.xlsx`／`_INV.xlsx`（金額は INV の合計、相手は宛先の 1 行目、無ければ出荷番号）。PDF の PL も同じ。
  - 出荷画面に「社内確認Excel」: `【社内確認】…_PL・INV.xlsx`。要確認（宛先なし・英語名なし・単価なし＝赤、重さなし・箱のサイズ/重さなし・箱番号の飛び・条件の空欄＝黄、PL/INV の合計）、INV の明細、PL の明細。
- 書類一覧: 各書類に「社外用」（青）「社内用（送らない）」（黄）「受け取り」（灰）の印を付け、絞り込めるようにした。
- Excel の書き出しで、黄に加えて赤の塗りを使えるようにした（`XlsxSheet.red`）。
- 次の段階: ⑤ 請求・支払（振込・返金の照合）、⑥ 納品明細の「行備考 BL 10E」と注文日で注文へ自動で結び付け、⑦⑨ PL・INV・請求書・輸出許可の金額照合、送る前の確認。

## ファイル名で「同じ案件」を見分ける（⑤ 請求・振込・返金、⑥ 納品明細の注文日、⑨ 輸出許可）

- ファイル名の決まりを読む部品（`doc_name.dart`）: 日付（複数・「と」「、」区切りも）、金額（マイナス＝返金）、相手、仕入/売上/売上高、語尾の種類（注文・注文回答・注文回答修正・納品明細・請求書・振込受付書・見積書・PL・INV・輸出許可通知書・B/L）、版（修正3・納品明細2）、「yyyymmddの返金」「残金」「（合計）」。区切りは `_` `₋` `＿` `-`。
- 同じ案件の見分け方: 語尾だけが違う書類は同じ案件。
  - 請求書と振込受付書: 金額と相手が同じ（日付は −7〜＋30 日のずれを許す）。1 回の振込で 2〜3 枚の請求書（合計が一致）、「残金」は請求より少ない振込、返金はマイナスと「の返金」。同じ返金のファイルが 2 つあれば知らせる。
  - PL・INV・請求書・輸出許可通知書: 金額が同じ（日付は 10 日以内）。
  - 注文・注文回答・修正・納品明細: 相手が同じで日付が重なる。
  - 相手は会社の種類（株式会社など）を除いて、片方がもう片方を含めば同じ（新東光 と 新東光通商株式会社）。英字とカナ（echomind と エコーマインド）は見分けられないので判定しない。
- 参考ファイル全件での確認（コミットしない一時テスト）: ⑤ の振込 15 件すべてが請求書と結び付いた（日付のずれ、2 枚まとめての振込 8,557,453＝5,140,380＋3,417,073、大阪玩具の残金 1,161,954）。同じ返金（−2,297,295、20261106 の返金）のファイルが 2 つあることを検出。⑨ では INV・請求書 7,179,100 に対して輸出許可通知書が 7,179,660（560 円違い）で、合わない 1 件を検出。42,796,642 は輸出許可が INV から 39 日後。
- 画面:
  - 各段階でファイルを選ぶと「ファイル名から: 日付・相手・種類・版」と、違う段階の書類・違う仕入先・記録済みより古い版・注文と違う日付（同じなら「同じ案件」）を表示。
  - 請求・支払: ファイル名の金額と日付を空欄に入れる。請求書と振込受付書が同じ取引か、欄の取り違え、ファイル名と入力した金額の違い、残金、返金、仕入先の違いを表示。
  - 納品の記録: 納品明細の各行の「注文日」（Excel の日付の数 46311 も読む）で、この注文の分と別の注文の分を行数で表示。
  - 出荷: 輸出許可通知書のファイル名の金額が INV の合計と違えば赤、日付が 10 日より離れていれば黄（出荷画面と社内確認Excel）。
  - 書類一覧: 「同じ案件の書類 N」で、日付・金額・相手が同じ書類だけに絞り込める。

## 納品明細の注文日・注番

- 「BL        10E」は文字のセル（全文が入っている）で、10E は新東光の注文番号（注文回答の件名「【10E】１０月１６日注文書」）。行備考を識別コード BL と注番 10E に分ける（`PcLine.withNoteCodes`、`注番` として裏に保存）。
- 注文日の列は数値 46311 に日付の書式（組み込みの 56 = m月d日）が付いていた。Excel の読み取りで、日付の書式のセルは表示どおりの日付（2026/10/16）で読むようにした（`xlsxDayFormat`・`xlsxDayText`。組み込み 14–17・22・27–36・50–58、y/d を含む独自の書式、年月日）。
- 納品の記録: 納品明細の行を「注文日＋注番」で分け、この注文（件名の【注番】または注文日が一致）の分と別の注文の分を行数で表示。
- 請求・支払は 1 件の請求に 1 件の支払いのまま。ファイル名からの食い違いは表示だけ。
- AIの記憶（Hindsight）は一度入れたが外した（次の「注文AI」に置き換え）。Hindsight は注文ごとの記録文を写して覚えるだけで、データベースそのものには聞けず、内容も写した時点で古くなるため。VPS の構成（memory・memory-db・memory-gate）、アプリの「AIに聞く（記憶）」、リポジトリの Edge Function `order-memory` は削除。本番の `order-memory` は中身を空にして 410 を返すだけにした（Supabase の画面の Edge Functions から削除してよい）。

## 注文AI（ダッシュボードで注文を聞く, 0281）

- 目的: 品番・JAN・品名・仕入先・時期などのあいまいな質問（「10月に頼んだ ABC-123 はいつ出荷した？」「4909999000014 の前回の単価は？」「テスト通商のぬいぐるみでまだ届いていないのは？」）に、データベースを直接見て答え、見に行く注文・出荷を示す。月や仕入先だけの一覧は既存のレポート・注文一覧で足りるので、明細の単位で答えるのが役目。
- 0281 `pc_ask_find(p)`（閲覧権限 `pc_can_view`、読むだけ）:
  - 探す条件: `codes`（品番は正規化して完全一致95・前方一致80・部分一致65、JAN は完全一致100、数字4桁以上は JAN の末尾60）、`words`（品名・英名・メーカー・品番に含まれる語。当たった割合で30〜80）、`suppliers`（法人格・記号を除いて部分一致）、`orders`（注文番号・案件番号・注番 10E・件名の語）、`ships`（出荷番号）、`from`/`to` と `date_of`（order=注文日 / answer / confirm / delivery / invoice=請求・支払 / shipment / any）。
  - 対象: 仕入先に送った明細（取り下げ・削除済みを除く）と、まだどの仕入先にも送っていない注文明細（状態 not_sent）。
  - 返すもの: 明細（注文・仕入先・案件・状態・品番・JAN・品名・希望/返信/正式/キャンセル/納品/出荷・単価・各段階の最初の日付・請求と支払・出荷（番号・日付・宛先・INVの荷受人・個数、取り消しを除く））、注文ごとのまとめ（最大30件）、品番/JAN を聞いたときは過去の単価（`pc_supplier_prices`、最大20件）、件数。
- Edge Function `order-ask`（新規 v1、verify_jwt）:
  1. AI設定の軽いモデルで、質問を探す条件に直す（今日の日付を渡し、「10月」は今日より後なら去年）。JAN・OD-/PC-/SH- 番号は質問から直接も拾う。
  2. 質問した人の権限で `pc_ask_find`。0件なら「日付」→「仕入先」の条件を外し、品名の語を品番としても探す（外したことは画面に表示）。
  3. 書類用のモデルで、見つかった行だけを根拠に、質問と同じ言語で答え（推測しない）、開くべき行を最大5つ選ぶ → 注文（注文がなければ案件）と、その行の出荷へのリンク。
  - AI が使えないとき（キー未設定・無料枠の上限）は、質問の語・品番・月で探した結果と注文へのリンクだけを返し、理由を表示。1回の質問で AI は2回まで。
- アプリ: ダッシュボードに「AIに注文を聞く」（例文つき）。答え、探した条件（チップ）、条件を外したときの説明、「見に行く」（注文・案件・出荷）、見つかった明細（最初は8件、全件表示、各行から注文へ）、過去の単価。
- 本番で確認: 権限のない呼び出しは 403。`pc_ask_find` は実データで、品番の部分一致・JAN・品名の語＋仕入先・期間外で 0 件・仕入先だけ、をそれぞれ確認。

## ステップ⑦でAIがパッキングを提案（0282）

- 出荷（パッキングリスト）の画面に「AIでパッキングを提案」。まだパレットに積んでいない在庫（選んだ注文・期間のもの）を、パッキングAI（packing-ai、既存）に渡して積み分けを提案させる。条件（重さ・高さ・積み方）を書いて頼める（前回の条件が最初から入る）。
- 注文画面の「次にやること」→「パッキングへ」（⑦）から開いたときは、画面を開くと同時に提案する（`/shipments/new?class=…&ai=1`）。
- 提案は使っているパレットの後ろに新しいパレットとして並び、理由・確認してほしいこと（数が合わない、重さ不明、条件の重さ超え）・参考にした事例の数・決まりの版を表示。「提案を取り消す」で元に戻す（AIには不採用と伝える）、「条件を変えてもう一度」。
- そのまま、または直して保存すると、採用として記録する。直した所はパッキングAIが見直し、パッキングの決まり（Markdown）に足して次の提案に生かす（既存の decide の仕組み）。出荷には提案の番号を残す（`pc_shipments.packing_proposal_id`、`pc_shipment_packing_link`）。
- 0282 今までの記録も参考に: 出荷済みの出荷はすべて、そのままパッキングの事例として扱う（ビュー `pc_packing_history`: 手で登録した事例＋出荷済みの出荷。出荷の事例の id は出荷 id のマイナス）。`packing_examples_for` はこのビューから、品番・メーカーの重なりの多い順に選ぶ。採用した提案から作った出荷は、採用時に事例として保存されるので二重にしない。
- 本番で確認: 出荷済みの出荷を一時的に作り（ロールバック）、その品番で `packing_examples_for` が出荷の事例（パレット・積んだ数）を返すこと。

## 注文一覧の未払い（0283）と、PLをONLYOFFICEで開く

- 0283 `pc_orders_list` の仕入先ごとに `unpaid`（請求があって払っていない額。支払額が請求より少なければその差。スキップした請求は除く）・`unpaid_bills`・`delivered`（納品の記録あり）・`pay_recorded`（請求・支払の記録が1つでもある）・`removed` を追加（DO ブロックで置き換え）。
- 注文一覧: 未払いのある注文は左に赤い帯と薄い赤の背景、「未払い 330,000円（仕入先）」の赤いラベル（金額のない請求だけなら「未払いの請求 N 件」）。納品はあるのに請求・支払が何も記録されていない注文は黄色の帯とラベル。一覧の件数の横に「未払い N 件」（押すと未払いの注文だけ）。
- 出荷（パッキングリスト）画面: 「パッキングリストをONLYOFFICEで開く」。新しい出荷や変更中ならまず保存し、PL（社外用の形）を作って出荷の書類（次の版）として残し、ONLYOFFICE で開く。保存した内容は次の版として戻る。ダウンロードは「パッキングリストをダウンロード（Excel）」と「PDF・印刷用」。まだパレットに何も積んでいないときは、その旨と「AIでパッキングを提案」の案内を表示。

## 段階の表の見える化・最終案の提案・請求の自動読み取り・ドラッグ＆ドロップ・通し番号（0284）

- 段階の表（最終案・正式発注・請求・納品・出庫）: その前の段階までの数と希望を比べ、注文しなかった行（提供不可・最終案なし・正式発注 0）は薄くして二重線、希望より減った行は ↘（赤）と薄い赤、増えた・返信で追加の行は ↗（青）と薄い青。表の上に件数つきの凡例。
- 最終案: 「提供可能をすべて受け入れる（AI提案）」で、最終案に提供可能な数をすべて入れる（提供不可・未回答は 0）。提案のカード（全数・一部のみ・提供不可・未回答の件数、読み取り・照合の食い違い）と、提案の Excel（提供可能 → 一部のみ（黄）→ 合計、その下に提供不可・未回答を取り消し線でまとめて。食い違い・メモは赤）。ダウンロードと ONLYOFFICE で開く（案件の書類・比較表 slot 3・社内用）。
- 請求書・支払: 請求書・振込控えはファイルを選ぶ（またはドロップする）とすぐ AI が読み取り（請求書番号・金額・日付・単価／振込は金額・日付）、読み取った欄は黄色で「AIが読み取り（違えば直す）」。直すと印が消える。「支払いは後で（請求だけ記録）」で支払なしで記録 → 注文一覧で未払い（赤）。振込控えは請求書と同じ読み取り（procurement-read の invoice）で金額と日付を使う。
- 未納品のキャンセル: 商品ごとのチェックボックス（複数行のときは最初は何も選ばない）、「すべて選ぶ」「全数未納だけ選ぶ」「選択を外す」、9 行以上は品番・JAN・品名で絞り込み、「選んだ N 件をキャンセル」。
- ファイル名: 整理で付けた「⑥_」などの段階の印を相手の名前と読まない。発注との見比べ: 「この注文にない商品（ファイルにだけある行）」「この注文の商品で、ファイルに載っていないもの」と言い換え、ファイルの行の 3 割未満しかこの注文と合わないときは「別の注文や別の仕入先のファイルでは」と赤で警告。
- ドラッグ＆ドロップ（ブラウザ版）: フォルダからファイルをドラッグすると置き場所が枠で表示され、ポインタの下の枠が濃くなる。各段階の読み込み・新しい発注の読み込み・請求書・振込控え・作業用の書類。置いた場所に枠がなく、画面に枠が 1 つだけならそこへ。
- 0284 案件の通し番号: 注文ごとのファイル（注文の書類、仕入先の各段階のファイル・請求書・振込控え・作った書類、出荷の書類＝最初の注文）に、来た順で通し番号（OD-000037-012）。`pc_file_numbers`（保存場所ごと）、`pc_orders.file_seq`、`pc_file_labels(paths)`（ないものはその場で番号を振る）、`pc_doc_add` は番号も返す。既存のファイルは来た順で番号を振った。ダウンロード（書類一覧・時系列のファイル・作ってすぐ保存する書類・書類一式 ZIP の中）は「番号_元の名前」。案件に保存しない書き出し（保存前の新しい出荷の PL、見比べの Excel など）は番号なし。

## 未納の決め方・納品予定リスト・画面のまとめ（0285）

- 期日: 未納品の期日は「最初の発注希望日」（注文の希望日 → 案件の希望日 → 正式発注の日の順）＋ 35 日（`pc_settings.due_days`、既定 35）。`pc_undelivered` の due と `pc_alerts_core` の基準日を 0285 で入れ替えた。
- 状態: 期日前は「入荷待ち（分割で後から来る見込み）」（黄）、過ぎたら「未納」（赤）。未納になると毎日の通知（pc-overdue-notify → pc_notices の overdue）とダッシュボードの 35 日アラートに出る。
- キャンセル一覧: 正式発注と納品の差は自動でキャンセル候補の一覧になる。未納と決まったものは最初から全部選ばれ、期日前は何も選ばれていない（どうしても先に止めたい行だけ選ぶ）。
- 納品予定リスト: ⑥ 納品で、今回届くはずの商品（正式発注 − 既納）を一覧にし、納品書の読み取りと照らし合わせる（全数・一部・今回なし・多い）。足りない分は期日前なら入荷待ち、過ぎていれば未納。予定リストは Excel で保存できる（書類 comparison スロット 4）。
- 画面のまとめ: 注文画面を「いまの状況／確認（社内用）／注文の内容／出荷・書類・記録」に分け、各欄の見出しを押すと畳める（アコーディオン）。商品・下調べ・書類・時系列・商品台帳は最初は畳んでいる。開け閉めはこのブラウザに覚える（`fold.<欄>`）。
- 左のメニュー: カテゴリーの見出しを押すと畳める（`nav.fold.<id>`）。畳んでいても、待ちの件数は見出しに出し、メニューの絞り込み中と今いる画面のカテゴリーは開いて見せる。

## 注文AIを品番・注文日で絞り込む（0286、order-ask v2）

- ダッシュボードの「AIに注文を聞く」に「品番・注文日で絞り込む」欄を追加。品番（いくつでも、スペース・カンマ区切り）と注文日の「から」「まで」を入れられる。
- 質問を書かなくても、品番・注文日だけで探せる（AIは使わない）。質問と一緒に入れたときは、AIが質問から作った条件の上に重ねる。
- 手で入れた品番と注文日は、見つからないときの「条件を外して探す」でも外さない（外すのは仕入先だけ）。品番を入れたときは、質問の品名の語では広げない。
- 絞り込んだときは最大 200 行まで返し、最初に 20 行を表示する（残りは「+N」）。各行を押すとその注文を開ける。
- 見つかった明細は「明細をExcelで保存」で保存できる。列は 注文・案件・仕入先・注文日・品番・JAN・品名・希望・正式・納品・出荷・単価・出荷の記録。上の行に絞り込みの条件を書く。
- edge: `order-ask` が `filter: {codes, from, to}` を受け取る（`_shared/order_ask.ts` の cleanFilter / withFilter、widenings(plan, fixed)）。DB 関数 `pc_ask_find` は変更なし（品番・日付の範囲・注文日はもともと扱える）。

## ダッシュボードのアラートを1行に・注文AIはシステム管理者だけ（0286 続き、order-ask v3）

- 35日アラート: 1件1行（日数・品番と品名・注文・案件・仕入先・希望日・担当・最後の対応・残数・対応メニュー）。種類ごとの説明も1行で、全文はマウスを乗せると出る。種類ごとに最初の10件、残りは「ほか N 件を表示」。
- 不具合修正: 同じ案件に同じ品名の行が2つあると、アラートの行のキーが重なって画面が赤いエラーになっていた（キーを案件・行ID・種類に）。
- 「AIに注文を聞く」（質問をAIが読む）はシステム管理者（system_admin）だけが試験的に使う。編集者・倉庫管理者には「注文を探す（品番・注文日）」だけが出る。
- サーバーでも、質問の付いた order-ask は `is_system_admin()` でないと 403。品番・注文日だけの検索は注文を見られる人なら誰でも使える。

## 状態で絞り込む（0287・0288、order-ask v4）と、最終案の未回答・数量0の見える化

- 「注文を探す」に状態の選択を追加: すべて／手配中（正式発注前）／未納・入荷待ち／納品済み／在庫（未出庫）／出庫済み。品番・注文日と組み合わせても、状態だけでも探せる。
- DB: `pc_ask_find` が `p->>'state'` を受け取る（0287: owed・delivered・stock・shipped、0288: asking）。判定は 未納 = 正式発注 > 納品、納品済み = 納品 > 0 かつ 納品 >= 正式発注、在庫 = 納品 > 出庫、出庫済み = 出庫 > 0 かつ 出庫 >= 納品 >= 正式発注、手配中 = 正式発注なし・納品なし。
- 本番データ（2026/12/18）: 手配中 74・未納 0・納品済み 90・在庫 90・出庫済み 0 行。
- 最終案・正式発注の表（段階の表）:
  - 未回答（仕入先の返事がない行）: 「提供可能」の欄に黄色の「未回答」タグ、No の横に ? 印、行を薄い黄色に。
  - 数量 0（最終案・正式発注で 0、提供不可）: 赤い二重線・行を薄く・数量の欄に赤い「0・注文しない」タグ、No の横に 禁止印。入力で 0 にした時点で変わる。
  - 表の上に件数のチップ（未回答 N 行／注文しない N 行／希望より減った／増えた）。押すと次のその行へ移る。
- ドラッグ＆ドロップ: Chromium で確認（ドロップ先の上・別の場所・対象外の形式）。対象外の形式は何もしない。

## パッキングの振り分けを画面の上に・パレットを高くしない（0289〜0291、packing-ai・procurement-read）

- 出荷画面（⑦）の上に「AIでパレットに振り分ける」欄。考えている間は秒数を出し、終わるとパレットごとに1行（品目数・個数・箱の数・高さ・重さ）。在庫の行には載せたパレット（P1・P2）を出す。
- 過去のPL（参考ファィル/ステップ⑦、27件・2,938箱）はすべて箱単位で、パレットの記録はない。そこから品番ごとの入数・箱サイズ（664品番）を `pc_carton_facts` に取り込んだ（`tools/reference_files/carton_facts.py`、複数箱の行は数量÷箱数）。箱の重さは比例配分なので参考値（kg_from = pl_ratio）。
- 箱の重さ = 商品の重さ（ナレッジ: カタログ・Web、正しい値）× 入数 ＋ ダンボールだけの重さ ＋ 梱包材（必要な商品だけ）。ダンボールが分からなければ箱のサイズ×板の重さ（既定 0.65kg/m²）で見積もる。
- 箱の情報を集める時点: ① 注文の後の下調べ（knowledge_find がカタログ・Webから外箱の入数・外寸・総重量も読む → pc_carton_learn、from=web）② 過去のPL ③ 出荷のとき「箱の情報」で入数・サイズ・ダンボール・梱包材を入れる（from=measured、いちばん優先）。優先は measured > web > pl。
- パレットの設定（pc_settings 'pallet'、「パレット・梱包の設定」で編集）: 高さの上限（既定 140cm、パレット込み）、1パレットの重さの上限 800kg、パレット自体 20kg、ラップ等 0.5kg、梱包材の標準 0.1kg/箱、ダンボール 0.65kg/m²。条件に「高さ120cmまで」と書けばそれが優先。
- packing-ai: 各行の箱数・体積・重さを見積もり、必要なパレット数（体積は 110×110×(高さ−15cm)×0.85）をAIに伝える。答えの各パレットの高さを計算し、高さのチェック（harness）にかけ、それでも超えるパレットは箱単位で自動的に分ける。
- 本番データで確認: 2026/12/18 の提案（150行・62,574個）はパレット2枚だった（高さを考えていなかった）。
- 「箱の情報」の「足りない分をAIで調べる」: packing-ai の mode "cartons" が、外箱の入数・外寸・総重量をWeb（メーカーのカタログ・公式サイト）で調べて pc_carton_learn（from=web）に入れる（1回30件まで）。ダンボールだけの重さはサイズからの見積もり。
- デプロイ: packing-ai v6（本番）。procurement-read v20（下調べで外箱も集める変更を反映）。ソース一式（約142KB）は一度に送れないため、`deno bundle --minify --platform deno procurement-read/index.ts` で1ファイル（約60KB、日本語はそのままの文字）にまとめて送った。中身はリポジトリのソースと同じで、次からも同じ手順で出せる。起動確認: 匿名キーで 403「not permitted」。
- 動作確認（12/18）: ①デプロイしたバンドルを手元で通信だけ差し替えて実行 → Gemini の外箱の答え（"1,000"・"30cm" の書き方も数値に直す）が、ユーザーのトークンで `pc_carton_learn`（from: web）に渡る。②本物の Gemini に同じ指示文で在庫6商品（文具）を調べさせた → 6件とも外箱は「載っていない」（carton: null・推測なし）で、保存されるものはなし。文具はネットにケースの外寸・総重量がほとんど載っていない。③保存側は本番 DB でユーザーとして実行して取り消し → Web の外箱は新規で保存され、過去PL より優先、実測は Web で上書きされない。外箱がネットで見つからない商品は、梱包画面の「外箱」でAIのおおよその調べ（packing-ai）か実測を入れる。

## 外箱がネットで見つからない商品は AI のおおよその見積もり（0292・packing-ai v7）

12/18 の確認で、文具はネットに外箱（ケースの入数・外寸・総重量）がほとんど載っておらず、下調べからは外箱が集まらないことが分かった。そこで、見つからない商品は自動で AI のおおよその見積もりに回す。

- **いつ**: 出荷の画面を開いたとき（予定・作成中の出荷だけ）。出荷する商品のうち、外箱が何も分かっていない商品（その商品にも同じシリーズにも記録がない）を、裏で自動で調べる。1回に30件まで。調べた商品は1週間は聞き直さない（ブラウザに日時を覚える）。パネルの下に「外箱が分からない商品 N 件を調べています」→「外箱: Webで N 件・AIの見積もり E 件を入れました」と出る。
- **順番**: まずカタログ・Web を検索（これまでどおり、推測なし）。それでも見つからない商品だけ、AI が商品の種類・1個の大きさと重さ（商品ナレッジ）から、ふつう出荷される外箱（入数・外寸・総重量）を見積もる（検索なし・1回の呼び出しでまとめて）。
- **見積もりの確かめ**: 1辺 5〜150cm、総重量 60kg まで。商品の大きさが分かれば「入数 × 商品の大きさ」が箱に収まるように入数を直す。重さが商品の重さ × 入数より軽ければ「商品の重さ × 入数 ＋ 段ボール」に直す。直したことは理由に書き足す。
- **保存**: `pc_carton_learn` に from 'estimate' で保存し、AI の理由を `note` 列に残す（`packing_carton_facts` も note を返す）。順位は 実測 3 ＞ Web 2 ＞ 過去PL 1（PLの重さ pl_ratio も 1）＞ AIの見積もり 0。見積もりは過去PL・Web・実測を決して上書きせず、Web や実測が後から来れば置き換わる。
- **表示**: 「外箱」の画面で出どころが「AIの見積もり」（黄色）、マウスを乗せると理由。AI のパッキング提案にも「（AIの見積もり・目安）」と付けて渡す。
- **確認**: DB は本番で取り消し付きのテスト（見積もりの新規保存・Web で置き換え・過去PLの入数/サイズ/重さは見積もりで変わらない・Web の後の見積もりは無視）。packing-ai はバンドルを手元で通信だけ差し替えて実行（Web なし → 過去PLのある商品は除いて見積もり → from estimate で保存）。本物の Gemini に同じ文具6商品を見積もらせた結果: 水彩毛筆セット 10個・30×25×20cm・3.5kg、A4ファイル 40冊・45×35×25cm、ボールペン 100本・35×25×15cm・2.5kg、コンパス 50個、サインペン 200本、メモ 100個（いずれも確かめを通過。保存はしていない）。
- **デプロイ**: packing-ai v7（`deno bundle --minify` で1ファイル約31KB）。起動確認: 匿名キーで 403「not permitted」。

## 入荷（仕入先ごとの納品書）と ③=④（0293・procurement-read v21）

案件が一つ一つで完結しない（仕入先が複数の注文をまとめて納品し、1枚の請求書・納品書で送ってくる）ため、入荷を「案件ごと」から「仕入先ごとの入荷書類」に変えた。まず入荷（納品書）側。請求書との突き合わせは次の段階。

- **③=④**: ③ 最終案を確定（返信を記録）した時点で正式発注の数（confirmed_qty）も同じ数になり、状態は「正式発注済み」。④ の取り込みはなくし、段階の表は 8 段階（③ の名前は「最終案・正式発注」）。メール（.eml）の反映も ③ で受ける。注文日は最初の注文希望の日付（仕入先にもそう統一）。ファイル名に使う段階名は変えていない。
- **DB（0293）**: `pc_receipts`（入荷番号 RC-000001…・仕入先・入荷日・書類番号・ファイル）、`pc_receipt_lines`（品番・JAN・数量・書類にあった注文日）、`pc_receipt_allocs`（どの注文明細に何個・根拠・確定か目星か）。関数 `pc_receipt_plan`（割り当て案）・`pc_receipt_save`（保存＝納品数へ）・`pc_receipt_move`（目星の確定・付け替え・余りの割り当て）・`pc_receipts_list`・`pc_receipt_get`、`pc_owed_lines`（仕入先・品番/JAN の未納明細、注文日の古い順）。
- **割り当ての決め方**（行ごとに上から）:
  1. 識別コードが書いてある → その注文（確定）
  2. 注文日が書いてある（日付の列、または日付だけのラベル行の下の行）→ その日の注文（確定）
  3. その品番の未納が1つの注文だけ → その注文（確定）
  4. 残数がぴったり同じ注文が1つ → その注文（目星）
  5. それ以外 → 注文日の古い順に埋める（目星）
  6. 未納を超えた分は「過剰」、どの注文にもない品番は「注文外」として残す（納品数には入れない）。
- **目星の扱い**: 目星もひとまず納品したことにする（納品数・在庫に入る）が、案件の画面の納品数に黄色で「（目星 N）」と出し、入荷の画面で「確定」か「別の注文へ」付け替えられる。付け替えは納品数も移す。
- **読み取り（procurement-read v21）**: 納品書・請求書から注文日も読む（注文日の列、Excel の日付シリアル、「2026/10/01 注文分」のような日付だけのラベル行で区切られた書き方、AI 読み取りでは注文日の語）。
- **画面**: 左のメニュー「倉庫」に「入荷（納品書）」。一覧 → 「入荷を記録」で仕入先・入荷日・書類番号・ファイルを選ぶと読み取り → 行ごとに割り当て案（確定は青、目星は黄、過剰・注文外は赤）→ 数・注文日を直して「割り当て直す」→ 保存。入荷の詳細では、行ごとに注文ごとの見比べ（希望・提供可能・最終案/正式・納品済み・残り）と今回の数を並べる。
- **確認**: 0293 は本番で取り消し付きのテスト（識別コード・注文日・1つだけ・同数・古い順・過剰・注文外、納品数・目星・状態・手順の記録、付け替え・確定）。アプリのテスト（入荷の新規・詳細の確定/付け替え/割り当て・一覧・案件の黄色表示）を含め flutter test 全件成功、analyze 問題なし、web ビルド OK。Deno のテスト（読み取りの注文日の列・ラベル行・日付シリアル）成功。procurement-read v21 は1ファイルにまとめてデプロイし、匿名キーで 403「not permitted」を確認。
- **お願い（運用）**: 仕入先に、納品書・請求書へ識別コードか注文日を書いてもらうと、目星が減って確定が増える。

## 注文日の決め方: ファイル名 → ファイルの中 → 上げた日

注文を作る画面で発注ファイルを読み込んだとき、注文日（最初の注文希望の日付）は次の順で決める（`presentation/order_day.dart` の `pcOrderDay`）。

1. **ファイル名の日付**（いちばん優先）: `20261009注文_….xlsx` の 8 桁。`2026-10-09`・`2026.10.9`・`2026_10_09`・`2026年10月9日` の書き方も読む。
2. **ファイルの中の日付**: 発注表の見出しの「発注日・注文日・作成日・日付」、読み取りで見つかった希望日・書類の日付。
3. **ファイルの作成日**: Excel の作成日（docProps/core.xml の created。作成日が最後の保存より 30 日以上古いときはテンプレートを写したものとみて最後の保存日）、PDF の CreationDate。上げた日より後の日付は信じない。
4. **ファイルを上げた日**: どれも見つからないとき。保存してある発注表を読み直すときは、その書類を上げた日。

- これまでは「発注表の見出し → 読み取りの日付 → ファイル名 → Excel の保存日」の順だったのを入れ替えた。
- 日付欄の下に、どこから取った日付か（ファイル名の日付から／ファイルの中の日付から／ファイルの作成日から／ファイルを上げた日）を出す。手で選び直すと消える。
- 本番の注文 9 件（2026/12/18）は、ファイル名の日付と記録された注文日がすべて一致しており、直すデータはない。
- テスト: 順番・テンプレートの作成日・PDF の作成日・ファイル名の日付の書き方（単体 5 件）、画面でファイル名の日付が中の日付より優先されること・出どころの表示。flutter test 全件成功、analyze 問題なし、web ビルド OK。

## 請求書は仕入先ごと（0294）

仕入先は複数の注文をまとめて 1 枚の請求書で請求してくる。入荷（0293）と同じ仕組みで、請求書の各行がどの注文の分かを割り当て、注文ごとに照らし合わせる。

- **保存の形**: 請求書は `pc_receipts`（kind = invoice）に、行は `pc_receipt_lines`（数量・単価・注文日・識別コード）、注文への割り当ては `pc_receipt_allocs` に残す。請求書には請求額（税込）・税額・支払期日と、一つの支払い（支払日・支払額・振込控え）を持たせた（一つの請求に一つの支払いのまま）。
- **割り当ての決め方**: 入荷と同じ順（識別コード → 注文日 → その品番の注文が 1 つだけ → 残りがぴったり同じ注文 1 つ（目星）→ 古い順（目星））。ただし相手は「正式発注のうちまだ請求されていない数」で、目星は **届いていてまだ請求されていない注文を先に**、その中で注文日の古い順。どの注文にもない品番は「注文外」、請求できる数を超えた分は「過剰」として残す。
- **請求書は納品に数えない**: 保存しても納品数・在庫・未納は変わらない（`pc_receipt_save` で kind invoice のときは納品の記録をしない）。付け替えは `pc_bill_move`（入荷用の `pc_receipt_move` は請求書には使えない）。
- **注文ごとの按分**: 請求額を、割り当てた商品の金額（請求書の単価、なければ注文の単価。どちらもなければ数量）の比で注文ごとに分け、各案件の「請求・支払」（`pc_invoices`、`bill_id` 付き）として作る。端数は最後の注文で合わせる。支払いも同じ比で分ける。これで注文一覧の未払い（0283）・段階の表示はそのまま動く。請求書から外れた注文の分は「外れた」として残す（未払いには数えない）。按分された案件の請求は案件の画面では直せず（`pc_invoice_save` が拒否）、開くと請求書の画面へ移る。注文の単価が空の明細には請求書の単価を入れる。
- **照らし合わせ**（請求書の画面と、保存前の割り当て案の両方）:
  - 請求額 と 明細の合計（数量 × 単価）: そのまま／＋消費税 10%／＋8% のどれかに合えば青、合わなければ赤。
  - 注文ごと: まだ届いていない分の請求（請求済み ＞ 届いた数）は黄（請求書が先に来ることがあるため）、正式発注より多い請求・注文の単価と違う単価は赤。
  - 「届いていてまだ請求されていない商品」（`pc_unbilled`）を仕入先ごとに出し、請求漏れが分かるようにした。
- **画面**: 左のメニュー「注文」に「請求書（仕入先）」。一覧（未払いは赤・支払済みは青）→「請求書を記録」で仕入先を選び、請求書のファイルを読み込むと番号・請求額・請求日・各行の数量と単価が入り、割り当て案と照合が出る → 直して保存。詳細では注文ごとの按分、支払いの記録（振込控えを読み取って金額と日付を入れる）・取り消し、目星の確定・付け替え・注文外の割り当て。案件ごとの請求画面の上に「複数の注文をまとめた請求書は請求書（仕入先）から」の案内。
- **確認**: 本番で取り消し付きのテスト（注文日なしの請求書で、届いていて未請求の注文 A が先に 10 個・残り 2 個が注文 B（目星）、1 つだけの品番は確定、注文外は残る／納品数は変わらず納品の記録 0 件／請求 2,420 円が 2,200 円・220 円に按分、支払いも同じ比／付け替えで 1,980 円・440 円に／入荷用の付け替えと案件側の直接編集は拒否／支払いを外すと未払いに戻る／割り当て案に正式・届いた・請求済み・単価が載る）。アプリのテスト（請求書の新規・詳細・一覧・未請求の一覧・照合の関数）を含め flutter test 全件成功、analyze 問題なし、web ビルド OK。

## 実際の請求書で見つかった問題の手直し（0295・procurement-read v22）

参考ファイル⑤の請求書 17 件（新東光・エコーマインドの PDF 16 枚、大阪玩具の Excel 1 件）と振込受付書を確かめ、読み違いのおそれを直した。

- **読み取りの指示文**（請求書・納品書）:
  - 注文日: 「注文日」の列に加え、明細左端の「月日」（年なしは書類の日付から補う）、備考の 8 桁の日付（「20261020 BL」）、日付だけの行。伝票ごとの見出しの日付（「26/11/02 10940916 売上」）・出荷日・納品予定日・請求日・入金日は注文日にしない。
  - 単価: 「定価・上代・希望小売価格」は単価ではない。単価の欄がなければ行の金額（amount）を読み、単価＝金額÷数量。「サービス・無償」は単価 0。
  - 数量は個数（バラの数）。ケース数の欄は数量にしない。入数は pack_qty。
  - 注番（10E・11A）は備考に「注番 10E」、識別コードは英字だけ（「BL 75」→ BL）。
  - 請求額は今回の請求金額（当月御請求額）。含まれる運賃・送料は freight、前回からの繰越は carry_over。
  - 明細でない行: 伝票合計・入金・振込・前月繰越・運賃・内金・差し引き。
  - 振込受付書なら振込金額（手数料・合計出金額ではない）と振込日。
- **表（Excel）の読み取り**: 請求書・納品書では「金額」「入数」の列を読む（金額÷数量で単価）。列の判断で「商品コード」の中身が JAN なら JAN。数量は個数の列を選ぶ。AI が品番・JAN の列を挙げなくても数量の列があれば AI の判断を使い、JAN は中身で補う（これまでは大阪玩具の表で AI の判断が丸ごと捨てられ、AI の読み取りに回っていた）。実物の大阪玩具の表で 76 行・単価 324 円など・明細 1,951,776 円 × 1.1 ＋ 運賃 15,000 円 ＝ 請求額 2,161,954 円と一致することを手元で確認。
- **DB（0295）**: 請求書に運賃（freight）と繰越（carry_over）。注文ごとの按分は請求額から繰越を除いた分で、支払いは繰越に先に充てる（取り消し付きのテストで確認: 請求 3,500 円・運賃 300 円・繰越 1,000 円・支払 2,500 円 → 2 注文に 1,250 円ずつ、支払 750 円ずつ）。
- **アプリ（請求書の画面）**:
  - 運賃・繰越の欄。請求額の照合はそれらを除いた額で。単価のない行は合計から外して「単価のない行 N 行」と表示（照合は消えない）。
  - 入数のある行は「個／ケース」を切り替えられる。個数で注文と合わない（多すぎ・注文外）とき、ケースでなら合えば自動でケースで数え（黄の注記）、単価も入数倍にする。保存時は備考に「入数 36・ケースで数えた（216 個）」。
  - 無償の品（単価 0）で注文にないものは黄の「無償の品（注文にない）」。
  - 「この書類で入荷（納品）も記録する」: ファイル名に「納品」があれば初めから選ばれ、保存すると同じ行で入荷も記録する（請求書兼納品明細）。
  - 支払い: 振込控えは PDF の文字から振込金額と日付を直接読む（AI を使わない。読めない PDF・画像は AI）。一部支払い済みの請求書なら残金として前回に足す。振込金額がこの請求書より多いときは、同じ仕入先の未払いの請求書から合計がちょうど合う組み合わせを選び、それぞれの請求額で支払いを記録する（1 請求 1 支払いのまま）。案件ごとの請求画面の振込控えも同じ読み方。
- **テスト**: Deno（読み取り 23 件: 金額から単価・無償・識別コード・運賃と繰越・指示文・大阪玩具形式の表）、Flutter 全 310 件（振込控えの文字の読み取り・行の並べ直し・合計の組み合わせ・単位の自動切り替え・請求書兼納品明細・複数請求の振込・残金）、analyze 問題なし、web ビルド OK。procurement-read v22 は 1 ファイルにまとめてデプロイし、匿名キーで 403 を確認。
- **まだのこと**: 本物の AI（PDF）での読み取りの試験は、この作業環境から Supabase に直接つなげないため未実施。注番での注文の照合、注文日の数日のずれの許容は未対応。

## 注番での照合と注文日のずれ（0296）

新東光は納品書・請求書の各行に自社の注番（10E・11A・11F …）を書き、「月日」は受付の日で当社の注文日と 1〜2 日ずれることがある。そこで割り当て（入荷・請求書の両方）を次のようにした。

- **注文の注番**: `pc_cases.order_code`。手で入れた値（案件の「案件を編集」の「注番（仕入先の注文番号）」）、なければ明細に残っている注文回答の件名の【10E】（`pc_case_order_code`）。入荷・請求書で注番の付いた行が 1 つの注文に確定で入ったら、その注文に注番がまだなく、同じ仕入先のほかの注文が同じ注番を持っていなければ、その注番を覚える。
- **割り当ての順**: ① 注番が合う注文（確定）→ ② 識別コード → ③ 注文日がぴったり → ④ 注文日が 3 日以内でいちばん近い注文（3 日以内の注文がそれ 1 つなら確定、2 つ以上なら目星。「注文日が N 日ずれた注文に当てました」）→ ⑤ その品番の注文が 1 つだけ → ⑥ 残りが同じ数（目星）→ ⑦ 古い順（目星）。注番が書いてあって合う注文がなければ「書類の注番に合う注文がありません」と出して次の決め方へ。
- 割り当ての根拠（basis）は今までの 6 種類のまま、何が合ったかを `pc_receipt_allocs.detail`（order_code・near_date）に残す。画面では「確定（注番）」「確定（注文日が近い）」のように出す。行の注番は `pc_receipt_lines.order_code`。
- アプリ: 読み取りの備考「注番 10E」「BL 10E」から行の注番を取り、割り当て案に渡す。行に「注番 11F」のチップ。案件の画面に注番を表示・編集（`pc_case_set_order_code`）。
- **確認**: 本番で取り消し付きのテスト（件名【１１F】から注番 11F を見つける／注番 11f の行は 11F の注文へ確定／11/13 の行は 11/12 の注文へ確定（11/18 は 5 日で範囲外）／10/18 の行は 10/16 と 10/20 が同じ 2 日で目星／知らない注番 11G は注記を出し 11/17 の行は 11/18 の注文へ確定、保存でその注文が注番 11G を覚える／手での注番の設定）。flutter test 全 313 件成功、analyze 問題なし、web ビルド OK。

## 単価は絶対に丸めない（0297・procurement-read v23）

実際の請求書を AI で読んだ試験で、単価 58.8・73.5・609.5 が 59・74・610 と丸めて読まれた行があった。単価はどこでも丸めない決まりにした（合計・平均などの計算値は丸めてよいが、単価は丸めない）。

- **DB**: `pc_lines.unit_price` と `pc_receipt_lines.unit_price` を numeric(14,2) から numeric（桁の制限なし）に変えた。既存 626 行の値は変わらないことを確認した（合計と id:単価 の md5 が同じ）。
- **読み取り**: プロンプトに「単価は書類に書かれた数字をそのまま写す。小数点以下も全部写し、絶対に丸めない」を入れた。読んだ単価が「金額÷数量」の割り切れる値（小数 6 桁まで）を丸めた・切り捨てた数なら、割り切れる値に戻し、行に「単価は 金額÷数量 の X（読み取りは Y: 丸められていたので直しました）」と残す（`price_read`）。単価が書かれていない行は、金額÷数量が割り切れるときだけその値を入れ、割り切れなければ空のまま（作った単価は入れない）。ログに「丸めて読まれた N 行を直しました」。
- **アプリ**: 単価の表示は `fmtPrice`（入っている小数をすべて出す: 58.8、609.5、12.345、1,200）。請求書の画面、注文回答、価格パネル、案件の画面。請求書の各行に読み取りの注記（黄）を出す。
- **Excel**: 単価のセルは小数が 2 桁より多いとき書式 `#,##0.00##########` で全部出す。インボイスは同じ品番の行の単価が 1 つならその単価、違えば金額÷数量を丸めずに出す（金額の合計は今までどおり 2 桁）。
- **実際の試験の結果**: 請求書 16 件の請求額はすべて正しく、明細のある 14 件（465 行）は Σ明細×1.1 がすべて合った。繰越額、注番、注文日、BL/HL、備考の JAN も読めた。金額を 10 倍に読んだ行が 1 行あった（単価は正しく、金額÷数量の違いで気付ける）。振替伝票は 11 件が正しく読め、4 件は Gemini の月の利用上限（429 monthly spending cap）で読めなかった。上限を上げるまで本番の AI 読み取りも止まる。返金の請求書の流れはまだない。
- **確認**: deno のテスト（_shared 196 件、読み取り 25 件）成功。flutter test 全 316 件成功、analyze 問題なし、web ビルド OK。procurement-read v23 は匿名キーで 403 を返す（起動 OK）。

## 二重払いの検出と資料（0298・0299）

実際の書類（エコーマインド 11/02・11/06・11/07・11/09）で、返金の請求書は「納品されなかった」のではなく二重払いだったと分かった。11/02 の請求 2,297,295 をその日に払ったが、11/06 の請求書ではその支払いが「御入金額 0」のまま繰越になり、請求額 3,411,683（繰越 2,297,295 ＋ 今回 1,114,388）をそのまま払ったため、2,297,295 を 2 回払った。11/07 の請求書が −2,297,295（払いすぎ）、11/09 に仕入先から返金を受けて 0 になった。

- **見つけ方（0298）**: 請求書に繰越があるとき、同じ仕入先の 1 つ前の請求書（日付が前で最も新しいもの）を見る。繰越のうち支払済みの額 = clamp(前の請求書の支払額 ＋ 繰越 − 前の請求書の額, 0, 繰越)（`pc_bill_carry_paid`）。まだ払っていなければ「繰越 X は支払済み。今回払うのは Y」（黄）。払った後は、支払いのうち今回の分を超えて繰越に当たった額から、まだ払っていなかった繰越を引いた額が二重払い（赤）。仕入先のあとの書類で、請求額がマイナス（払いすぎ）・御入金額がマイナス（返金）のものを証拠として付け、返金が二重払いに届けば解決（青）。`pc_double_pays({supplier_id?, bill_id?})`。
- **新しい列**: `pc_receipts.prev_amount`（前月御請求額）、`received`（御入金額。返金はマイナス）、`marks`・`payment_marks`（書類のどこに何が書かれていたか: `[{field, page, box: [x0, y0, x1, y1] 0..1000, value}]`）。
- **注文ごとの支払い**: 繰越のうち支払済みの分は二度払うものではないので、按分する支払額から外し、今回の分を超える分（二重払い）は注文に入れない。前の請求書の支払いを変えると、次の請求書の按分もやり直す。一覧と 1 件表示に `carry_paid` を付けた（0299）。払う額は請求額 − carry_paid、請求額が 0 以下の請求書（払いすぎ・返金の書類）は未払いにしない。明細のない請求書も保存できる。
- **読み取り**: プロンプトに前月御請求額・御入金額・マイナスの金額（−・▲・△）と、各項目の場所の枠（marks、AI の [ymin, xmin, ymax, xmax] を [x0, y0, x1, y1] に直す）を足した。振込受付書は PDF の文字の位置から、受取人・指定日・振込金額・手続状況の行を枠にする（AI なし）。
- **アプリ**: 請求書の一覧の上に二重払いのカード（黄: 支払い前、赤: 二重払い、青: 返金済み）、関わる請求書に「二重払い」の印。請求書の画面にも同じカードと、払う額の初期値を「今回の分だけ」に。「資料を作る」で PDF を作る: まとめ（二重に払った額・いまの状態・何が起きたか・計算・色の見方）、流れ（書類ごとの箱と矢印、エビデンス番号）、エビデンス（書類 1 枚ごとに 1 ページ。ファイル名の日付を黄、金額を赤か青の枠で囲み、書類の 1 ページ目の画像に番号付きの色枠、右に「見るところ」）。色は赤＝二重に払った額に関わるところ、青＝2 つ目の請求と仕入、黄＝日付・受取人・手続済。
- **試作**: 見つかった 1 件（2,297,295）の資料を実際の 6 枚の書類で作った（実データのためリポジトリには入れない）。
- **確認**: 本番で取り消し付きのテスト（支払い前の警告と今回払う額／今回の分だけ払うと二重払いなし・按分 1,100／全額払うと二重払い 2,200・按分は 1,100 のまま／払いすぎの書類／返金で解決／前の請求書の支払いを外すと次の按分が戻る／carry_paid が一覧と 1 件表示に出る）。deno のテスト（読み取り 26 件、型チェック込み）成功。flutter test 全 325 件成功、analyze 問題なし、web ビルド OK。読み取りは procurement-read v24 として本番に反映（1 ファイルにまとめてデプロイ、匿名キーで 403「not permitted」を確認）。前月御請求額・御入金額・マイナスの金額・枠の位置は v24 から読まれる。

## AI（Gemini）のキーの画面（0300）

- **どこ**: システム設定（左のメニュー「資料」→ システム設定）の下の「AI（Gemini）のキー」。システム管理者（system_admin）だけに出る。system.settings を持つだけの人には出ない。
- **DB（0300）**: `ai_keys_allowed()` を `is_system_admin()` に変えた。キーの一覧・登録・切り替え・編集・削除（ai_keys_list / ai_key_add_for / ai_key_use / ai_key_update / ai_key_retire）は、システム管理者のほかは「not permitted」で断る（会社管理者・user.manage も不可）。Edge Function がキーを読む `ai_active_key` / `ai_active_key_for`（service role 専用）は変えていない。
- **できること**: キーの登録（名前・キー・区分・モデル・メモ・用途＝読み取り/サイズ・重量の調べもの・すぐ使う）、読み取りに使うキー・調べものに使うキーの切り替え（サーバーのキー GEMINI_API_KEY に戻す／読み取りと同じにする）、接続テスト（import-plan の ai_ping に key_id を渡す）、名前・区分・モデル・メモの編集とキーの差し替え、削除（確認してから。Vault のキーも空にする）。
- **キーの扱い**: キーは登録・差し替えのときに一度だけ送り、入力欄は伏せ字。保存後は名前と末尾4文字しか返らない。チャットやメールに貼らないよう画面に書いた。
- **表示**: 使用中は青の枠と「読み取りに使用中」「調べものに使用中」。最後の呼び出しの結果（成功は青、上限・回数切れは黄、キーが無効などは赤）と、24時間の呼び出し回数・失敗回数。
- **費用の上限**は Google AI Studio の「費用の上限」で決める（アプリからは変えない）。
- **確認**: 本番で取り消し付きのテスト（システム管理者はキー 3 件が見える／倉庫管理者は not permitted）。flutter test 全 329 件成功（AI キーの画面 4 件: システム管理者だけに出る・切り替え・登録で末尾4文字だけ・接続テスト/編集/削除）、analyze 問題なし、web ビルド OK。

## 予備のキー（0301）

使っているキーがエラー・上限・無効で動かないときは、予備のキー（はじめは末尾 …mivA の元のキー、id 5）で同じ処理をやり直す。

- DB（0301・本番に適用済み）:
  - `ai_api_keys.is_fallback`（予備は 1 つだけ）。
  - `ai_key_tripped(id)`: そのキーの最後の呼び出しが 10 分以内に auth（無効）か quota（上限）で失敗していれば true。
  - その 10 分の間、`ai_active_key` / `ai_active_key_for` は選んだキーの代わりに予備を渡す（予備も同じなら渡さない）。10 分たつと選んだキーをまた試す。
  - `ai_fallback_key(except)`: エッジ関数用（service role のみ）。
  - `ai_key_spare(id)`: 予備を選ぶ（システム管理者のみ。null で予備なし。監査 `ai.key_spare`）。
  - `ai_keys_list` に `is_fallback` と `tripped` を追加。
- エッジ関数:
  - `_shared/ai_light.ts`（procurement-read が使う）と `_shared/document_reader.ts` の `gemini()` / `geminiSearch()` は、auth・quota・キーなしで失敗したら、その場で予備のキーで同じ呼び出しをやり直す。
  - 429 のときは、予備があれば待たずに予備へ。
  - 接続テスト（キーを名指し）は予備を使わない。
  - 呼び出しの中でのやり直しが入った版: procurement-read v25、order-ask v5、invoice-ai v5、packing-ai v8、import-plan v43。
  - catalog-links・office-editor は Gemini を呼ばないので再デプロイ不要。
  - ocr-delivery-note は一度見送ったが、確かめたうえで再デプロイした（「手書きの備考（0302）」を参照）。
- アプリ（設定 → AI のキー、システム管理者のみ）:
  - 「予備のキー：…」の表示。
  - 各キーに「予備」「エラー・上限中（10分）」のタグ。
  - 「予備にする」「予備をやめる」のボタン。
  - 使っているキーが止まっている間は、黄色で「… がエラー・上限のため、いまは予備の … を使っています」と表示する。
- テスト:
  - `ai_light_test.ts`（7 件）と `document_reader_spare_test.ts`（3 件）。
  - `ai_keys_test.dart` に予備の 1 件。
  - DB は巻き戻しのテストで確認済み。

## 手書きの備考（0302）

仕入先が請求書の備考欄にペンで書いた入金日（例「11月2日入金分」）を読み、二重払いの資料と画面に載せる。DB の変更はない（marks は jsonb のまま）。

- 読み取り（procurement-read）:
  - marks の各項目に note（書かれている文字）を足した。
  - 入金の行（payment）の note には、その行の備考を写す（手書きも読む）。
  - 新しい項目 memo は手書きの書き込み。手書きの文字だけを小さく枠で囲み、note に文字を、value に横の行の金額を入れる。
- アプリ:
  - PcMark に note と noteDay（「11月2日」「11/2」「2026/11/02」から日付。年は書類の日付から補い、書類より後の日付なら前の年）を足した。
  - PcDoublePay.paymentOf: 書き込みがどちらの支払いの話かを、日付（なければ金額）で決める。notes: 後の書類の書き込みの一覧。
  - 資料の枠の色: 1 回目の支払い（二重に払った分）の書き込みは赤、ほかは青。
  - 見るところの説明: 「入金 ¥2,297,295 … ＝ 2026/11/02 の 1 回目の振込 エビデンス 2」。手書きに枠があれば、入金の行には備考の文字を重ねて書かない。
  - まとめ: 「2026/11/07 の仕入先の請求書に、手書きで「11月6日入金分」¥3,411,683・「11月2日入金分」¥2,297,295 と書かれている。仕入先も 2 回の振込を両方とも受け取っている。」
  - 二重払いのカードにも、手書きの書き込みを一行ずつ出す（1 回目の支払いの分は赤）。
- 試したこと: 参考ファイルの 11/07 の請求書を、このプロンプトで本番と同じモデルに読ませた。2 行とも金額と手書きの日付を正しく読み、手書きの文字だけを囲む枠も合っていた。試した結果は保存していない。
- 既にある請求書は、読み直すと note・memo が入る。
- デプロイ: procurement-read v26、ocr-delivery-note v21（どちらも起動を確認）。
- ocr-delivery-note も現在のソースで再デプロイした:
  - 前回のデプロイ以降の読み取りの変更は import-plan で既に本番に出ているものと同じ。
  - Gemini と DB を偽物にした手元の通しの試験で、読み取り 2 回 → 記録 → 200 を確かめた。

## 二重払いの検査（0303）

請求書が上がってきた時と、支払いを記録した時に、二重払いの疑いを自動で調べる。見つかればすぐ画面に出し、払う前でも資料（PDF）を作れる。

- DB（0303）:
  - pc_pay_checks(p): 疑いの一覧。p に supplier_id・bill_id（その請求書に関わるものだけ）・with_ok（問題なしにしたものも含める）。purchase_order.view が要る。
  - 種類（kind）:
    - carry: 繰越に支払済みの額が入ったまま払った／払おうとしている（0298 の pc_double_pays と同じ）。
    - same_bill: 同じ請求書が 2 件ある（請求書番号が同じ、ファイル名が同じ、または請求日と金額が同じ）。片方だけ払っていれば warn、両方払っていれば twice。
    - over_paid: 請求額（繰越の支払済み分を除く）より多く払った。carry・same_bill に出たものは除く。
    - supplier_says: 仕入先の書類が払いすぎを示している（金額や繰越がマイナス、前回請求より多い入金）。ほかの疑いで説明がつくものは除く。
  - pc_pay_check_oks と pc_pay_check_ok(p): 確かめて問題ないものを「問題なし」にする（理由も残す）。purchase_order.manage が要る。ok:false で戻せる。行は消さず active で切り替える。
  - 巻き戻しの DB テストで、各種類・問題なし・戻す・権限なしを確かめてから本番に当てた。
- アプリ:
  - 請求書を登録した直後と、支払いを記録した直後に、その請求書を検査する。疑いがあればダイアログ（「二重払いの疑いがあります」）にカードを出し、その場で資料を作れる。なければ「二重払いの検査: 問題なし」。
  - 請求書の画面にも、その請求書の検査の結果（カードか「問題なし」）を出す。
  - 資料ボタンは払う前（warn）にも出す。資料の 1 ページ目と流れのページは種類ごとの説明にした（払う前は「二重に払うおそれのある額」と、払うべき額）。
  - カードに「問題なしにする」（purchase_order.manage の人だけ）。
- 本番にはまだ請求書がないので、実データでの画面の確認はまだ。
- エッジ関数の変更はない（DB とアプリだけ）。

## 二重払いの資料を裏で作る（0304）

二重払いの疑いが見つかったら、その資料（PDF）を裏で自動で作り、できたものをダッシュボードに出す。

- 作るのはアプリ（PDF のページ・フォント・枠はアプリで描いているため、サーバーでは作らない）。請求書を扱う権限（receiving.confirm か ship.complete、または purchase_order.manage）のある人のアプリが、画面を使っている間に裏で作る。
- いつ作るか:
  - ログインしてアプリを開いた時。
  - 請求書の登録・支払いの記録で疑いが見つかった時（0303 の検査のすぐ後）。
  - ダッシュボードを見た時（まだ作っていないものがあれば）。
- DB（0304）:
  - pc_pay_reports: 資料ごとの記録（作成中・作成済み・失敗、保存先、ファイル名、大きさ、理由）。疑いの内容の署名（sig）ごとに 1 件。
  - pc_pay_report_claim(p): 作る順番を取る。作成済み・作成中（10 分以内）・失敗して 10 分以内（または 3 回失敗）のものは取らない。p.again で人がもう一度作らせる。保存先は procurement-files の新しい w フォルダ。
  - pc_pay_report_done(p): できた（保存先）か、できなかった（理由）かを記録する。保存先は自分のフォルダだけ。
  - pc_pay_reports(): いまの疑いごとに最新の資料。current（いまの内容から作ったか）と stale（作成中のまま 10 分たったか）付き。
  - 支払いや返金などで疑いの内容が変わると、新しい資料を作り直す（古いものは「作り直しています」）。
  - 2 人のアプリが同時に作ることはない（順番取りで 1 人だけ）。アプリが閉じられて 10 分たてば、次の人のアプリが引き継ぐ。
  - 巻き戻しの DB テストで、順番取り・二重取りの防止・失敗と再作成・内容が変わった時の作り直し・引き継ぎ・権限なしを確かめてから本番に当てた。
- アプリ:
  - ダッシュボードに「二重払いの資料」の欄（疑いがある時だけ）。作成済みは「資料を保存」、作成中・作成待ち・失敗（理由と「もう一度作る」）を出す。「請求書を開く」でその請求書へ。
  - 資料ができたら、どの画面にいても「二重払いの資料ができました（仕入先）」と出し、「ダッシュボードで見る」で移れる。
  - 請求書のカードの資料ボタンは、裏でできた資料があればそれを保存する（なければその場で作る）。
- 本番にはまだ請求書がないので、実データでの確認はまだ。

## パッキングAIの進み具合・中止・実行ログ（0305）

**ねらい**: 出庫画面の「AIでパレット振り分け＆PL作成」が長くかかるとき、全体のどこまで進んだかを見せ、途中で中止でき、作れなかったときの理由をあとから見返して改善につなげる。

**DB（0305_packing_runs.sql）**
- `packing_ai_runs`: 1回の実行 = 1行。`job`（アプリが作る `pk-...`）、件名・品目数・個数・条件、`status`（running / done / failed / cancelled）、今の段階 `stage`、`stages`（段階ごとの時刻とメモ）、`error`・`error_stage`・`cause`、できた提案 `proposal_id` とパレット数、中止の依頼 `cancel_asked`。
- `packing_run_step(p)`: edge 関数が段階ごとに呼ぶ。戻り値は「中止を頼まれたか」。
- `packing_run_end(p)`: 終わり方を記録（先に記録された終わりは上書きしない。中止が頼まれていた失敗は cancelled として残す）。
- `packing_run_cancel(job)` / `packing_run_get(job)`（自分の実行のみ） / `packing_runs(p)`（一覧、失敗だけも可）。
- 5分以上更新がない running は `lost`（途中で止まった）として返す。どれも `packing_ai_can_edit` が必要。

**edge 関数（packing-ai）**
- 段階: 知識 → 箱 → 過去の例 → AI → 確認 → 組み直し（必要なときだけ） → 分割 → 保存。段階ごとに記録し、中止を頼まれていればそこで止める（409 `packing_cancelled`、何も保存しない）。
- 失敗の理由を分類（`_shared/packing_run.ts` の `packingFailCause`）: quota / key / timeout / no_pallets / save / ai_down / bad_answer / cancelled / other。
- 関数の制限時間（約150秒、超えると HTTP 546）の前に 135 秒で AI 待ちを打ち切り、「時間切れ」として記録する。

**アプリ**
- 出庫画面: 進行欄（全体の %、何段目か、今の段階、経過秒、段階の一覧）と「中止」ボタン。1.5 秒ごとに読みにいき、AI の段階は品目数から見込み時間を出して滑らかに進める。中止は通信をその場で切り、サーバーにも中止を伝える。
- 失敗・中止のあとは、提案ボタンの上に理由と「直し方」、「実行ログを見る」を出す。
- パッキングAI画面に「実行ログ」タブ（`/packing-ai?tab=runs`）: 失敗だけの絞り込み、実行ごとの段階・エラー全文、多かった理由の順に「改善案」。

**改善案（今後）**: 品目の多い出庫は 50 行ほどに分けて並行で提案し、あとで合わせる（関数の制限時間を超えない）。

## 仕入先の自動登録・似たファイルで分類・統合と分離（0306）／前のステップとの増減の印

### 仕入先
- ファイル名（例 `20261027注文_大阪玩具.xlsx`）やファイルの中から見つけた名前が仕入先にないとき、発注の画面では「大阪玩具（新しい仕入先・保存時に自動登録）」と出し、**保存のときに自動で仕入先を登録**する（`pc_supplier_add` の `auto`。`delivery_suppliers.auto_from` にファイル名と見つけた名前、備考「ファイルから自動登録」）。保存は止めない。名前を直す・登録済みに結びつける・自動で登録しない、も選べる。
- `pc_supplier_guess` はファイルの品番・JAN も受け取る。
  - 名前が近い（ひらがな／カタカナ・株式会社などを除いて2文字ずつの一致 0.6 以上）→ その仕入先（`similar_name`, 85）。保存時にその名前を別名として覚える。
  - 名前が少し近い（0.34 以上）かつ品番が3割以上同じ → その仕入先（`similar_name_file`, 82）。
  - ファイルに名前がなく、品番・JAN の半分以上がある仕入先の注文と同じ → その仕入先（`similar_file`, 70）。
  - 新しい名前でも、品番が多く同じ仕入先は「○○ の注文と同じ品番が 3/4 件 — ○○ にする」として出す（`similar`）。卸が違っても同じ商品を扱うことはあるので、名前が違うときは自動では寄せない。
- 「仕入先」画面（資料 › 仕入先, `/suppliers`）：自動登録の仕入先は黄色の枠。似た名前の仕入先はワンタップで統合。
  - **統合** `pc_supplier_merge`：`delivery_suppliers` を指す列すべて（外部キーを pg_constraint から）と、外部キーのない `pc_cases`・`pc_receipts`・`pc_supplier_prices`・`supplier_answers` の supplier_id（と supplier_name・supplier_key）を移す。動かした行は主キーと元の名前ごと `pc_supplier_merges.moved` に残す。同じものが移し先にあって移せない行は `kept` に残し元のまま。元の仕入先は `status inactive`・`merged_into`、名前は統合先の別名になる（次のファイルはそのまま統合先に分類）。
  - **分離** `pc_supplier_split`：選んだ注文の案件、その注文だけの請求書、その注文の仕入値、選んだ別名を、新しい仕入先（またはある仕入先）に移す。
  - **元に戻す** `pc_supplier_unmerge`：記録した行を元に戻す。あとに同じ仕入先で統合・分離したときは、そちらを先に戻す。
  - 統合・分離・元に戻すは発注を管理できる人（`pc_can_edit`）だけ。一覧・履歴は見られる人みな。
- 仕入先の選択肢から統合済み（inactive）は出さない。

### 前のステップとの増減（返信・最終案・正式発注・請求・納品・出庫）
- 表の「差」の列に、このステップの数を前のステップと比べた印を出す：↗ 増えた（青）、↘ 減った（赤）、欠品・0（赤、`remove_shopping_cart`）、回答なし（黄、ファイルにその行がない）。上に件数のチップ（押すとその行へ）。
- 前のステップ：返信は希望数、最終案は提供可能数（提供不可は 0）、正式発注は最終案、請求・出庫は正式発注、納品は正式発注から納品済みを引いた残り。納品書は注文が混ざるため、納品書にない行は印を付けない。

## 納品と請求の照合／自作のPLの読み込み

### 納品と請求の照合（請求書の画面）

- 請求書を読み込んだとき（新規）と、保存した請求書を開いたときの両方に「納品と請求の照合」カードを出します。
- 請求書の行を、注文ごとの「届いた数」と照らし合わせます。
  - **未納の品の請求**（黄）：請求した数のうち、まだ届いていない分の品数・個数・金額（税抜）。
    - 前払いの仕入先は届く前に全数を請求することがあるので、赤ではなく黄にしています。
    - 届いて納品として記録すると、青に変わります。
  - **注文より多い請求**・**単価が注文と違う**・**どの注文にもない品の請求**（赤）。
    - 単価0でどの注文にもない品（おまけ）は数えません。
  - すべて届いている場合は青で「未納の品は請求されていません（納品済みの分 ¥…・税抜）」と出します。
- 請求額と明細の合計（税抜・税10%・税8%）の照合は、これまでどおりカードの上に出ます。
- 「請求書兼納品明細」にチェックすると、その請求の品を納品として記録するので、未納の請求は数えません。
- 計算は `pcBillVsDelivery`（receipt.dart）、表示は `PcBillVsDeliveryCard`（bill_screen.dart）です。

### 自作のPLの読み込み（出庫・パッキングの画面）

- 出庫の画面に「自作のPLを読み込む」ボタンを置きました。Excel（.xlsx）か CSV を読みます。
- 列は見出しで見つけます。
  - 必須：品番（または JAN）と数量。
  - あれば使う：箱番号、パレット、品名、サイズ（35*27.5*15）、单箱重量。
  - 見出しの行は先頭80行までから探すので、INV と PL が1枚になったファイルも読めます。
  - 品番のない行の数量は、PL自身の合計として扱います。
  - 「箱数」「箱量」は箱の数なので、数量としては読みません。
- 品番の照合は、JAN → 品番そのもの → 末尾が一致する品番がひとつだけ（「TEST ABC01」と「ABC01」）の順です。
- 在庫には古い注文から載せます（先入れ先出し）。
  - パレットの列があればその番号に、なければすべてパレット1に載せます。
  - 今の振り分けがあるときは、置き換えてよいかを先に聞きます。
  - AIの提案が出ていれば、取り下げてから読み込みます。
- 読み込んだ結果を表示します。
  - 載せた数と、PLの合計との一致（青／赤）。
  - 箱の数と重さの合計。
  - 在庫にない品番、どの品か決まらない品番（赤）。
  - 在庫の残りより多い行（黄。あるだけ載せます）。
- ファイルは、この出庫の PL（packing_list）として書類に保存します。新しい出庫なら、保存したときに保存します。
- 1行が1箱の行は、入数・サイズ・箱の重さをパッキングAIの箱の実績（`pc_carton_learn`）に覚えさせます。
- 参考ファィルの実際の PL（約40ファイル）で、見出しと合計の読み取りを手元で確かめました。結果はコミットしていません。

## パッキングの作り方の見直し（0307）／自作のPLを複数読み込む

### AIを自動で始めない
- 一覧からパッキング（出庫の新規作成）を開いても、AIの振り分けは自動では始まりません。
  手で載せる・自作のPLを読み込む・「AIで振り分け」を押す、のどれかを選びます。

### 失敗を減らす作り方（計算の下書き＋AIは手直しだけ）
- 失敗の主な原因は、AIに全品目・全パレットを一度に書かせていたことでした
  （時間切れ、または途中で切れた・空の答え）。
- 新しい順番: 知識 → 箱 → 事例 → **下書き（計算）** → AI → 確認 → 検査 → 分割 → 保存。
  - 下書きは計算だけで作り、必ずすべての数を載せます。識別コードごとにパレットを分け、
    重いメーカー・重い品を先のパレットに、体積・重さ・高さの上限まで詰めます（1秒かかりません）。
  - AIには「下書きを良くする移動」（line_no・from・to・qty・reason）だけを答えてもらい、
    移動は1つずつ検査してから行います（ない数・ない移す先・書き方の誤りは行わず、理由を残します）。
  - 移動の数は整数で、line_no・from・to・qty は必須にしました（すべて省略可にしていたときは、
    壊れた答えが返ることがありました）。
  - 下書きと手直し後の点数を比べ、良い方を提案にします。
- AIの選び方（「AIで振り分け」の画面で選ぶ・前回の選択を覚える）:
  - おまかせ: Gemini → うまく行かなければ Claude → それもだめなら下書きのまま（理由を表示）。
    移動がすべて使えなかったときも「うまく行かなかった」として次を試します。
  - Gemini だけ／Claude だけ／計算のみ（AIを使わない）。
- 提案には、どれで作ったか（計算・Gemini・Claude）と、試した順・かかった秒数・移動の数・
  失敗の理由が付き、画面に表示されます。

### Claude のキー（試験中）
- AI設定（システム管理者のみ）に「Claude のキー（試験中）」を追加しました。キーは Vault に入れ、
  表 `ai_claude_keys` には名前・末尾・モデルだけを置きます。新しい有効なキーを使います。
- Edge Function だけがキーを読めます（`ai_claude_key()` は service_role のみ）。
- Claude の呼び出しも `ai_calls` に記録します（モデル名で Gemini と区別）。AI設定に24時間の回数と失敗数を表示します。

### 自作のPLを複数まとめて読み込む
- 「自作のPLを読み込む」で、ファイルを複数選べます。1つのときは今までどおりです。
- 複数のときは、どちらかを選びます。
  - 1つの出庫にまとめる: パレット番号はファイルの順に続けて付けます（1つ目が 1〜2 なら 2つ目は 3〜）。
    どのファイルもこの出庫の PL として保存します。
  - ファイルごとに出庫: 1つ目はこの画面の出庫、2つ目からは新しい出庫（予定）を作り、
    それぞれのファイルをその出庫の PL として保存します。大きな商品で、1つの発注を
    2つ以上のパレット・出庫に分けるときに使います。
- 在庫は古い発注から取り、前のファイルが取った分は次のファイルでは使いません
  （予定の出庫が持っている在庫は、ほかの出庫の在庫から引かれます）。1つの出庫に複数の発注、
  1つの発注を複数の出庫、のどちらもできます。
- 結果の画面には、ファイルごとに載せた数・パレット・在庫にない行・品が決まらない行・
  残りより多い行と、作った出庫を開くボタンを出します。読めなかったファイルも名前を出します。

## 曖昧検索の「画像あり」版（0308・試験中）

品番検索（注文入力の「品番で探して追加」）とカタログの中の検索に、写真から選べる「画像あり」を足した。今までの一覧は「画像なし」としてそのまま残し、検索欄の上のボタンで切り替える（最初は「画像なし」。選んだほうをブラウザが覚え、両方の画面に効く）。

- **画像あり**：同じ候補を写真のタイルで出す。写真を押すと、品番検索では行に追加、カタログ検索ではそのカタログを開く。品番を入れないときは、写真のある商品を新しい順に出す（`pc_photo_gallery`）。「写真のあるものだけ」で絞れる。拡大もできる。
- **写真の出どころ**（`jan_photos.source`）
  - `file`：Excel の行に貼られた写真。注文や返信の Excel を読み込んだときに裏で登録する。保管済みの Excel は「保管済みのExcelから写真を集める」でまとめて読む。
  - `web`：品名を調べたときのページの写真（0179 の仕組み）。「写真をWebで探す」を押したときだけ探す（自動では探さない）。見つからなかった JAN は二度探さない。
  - `hand`：人が入れた写真（タイルのカメラのボタン）。
  - 商品マスタの写真（`product_images`）は、JAN の写真がないときに使う。
  - 優先は 手で入れた写真 ＞ Excel ＞ Web。
- **Excel の写真の読み方**（`xlsx_pictures.dart`）：WPS の「セル内の画像」（`=DISPIMG`、`xl/cellimages.xml`）と、シートに重ねた画像（高さの6割以上がその行にあるものだけ。何行にもまたがるロゴや印は取らない）。行に JAN がちょうど1つあるときだけ、その JAN の写真とする。1枚が4つ以上の JAN に使われていれば商品の写真とみなさない。Excel 365 の「セルに配置した画像」（`xl/richData`）はまだ読まない。
- **jan-catalog**：`POST /photos/keep {source, from_name, items:[{jan, data}]}`（1回10枚・1枚2MBまで、JAN の検査数字と画像の中身を確かめる）。写真を見るのは商品画像か仕入を見られる人、探す・入れるのは注文を編集できる人か商品を管理できる人。

## Description（英語の一般名称）・商品の樹形図・PL の確認と学習（0309・0310）

### Description が抜けないようにする
- 品番ごとに「何の品物か」（種類）を覚えます。種類の英語名が PL・インボイスの Description of Goods です。
  決める順番: 人が決めたもの → 過去の PL → AI → 商品名の言葉（ボールペン・替芯 …）→ 同じシリーズ。
- 注文の明細に入った時点で、データベースが自動で英語名を入れます（空のときだけ。人の入力は変えません）。
- それでも空の行は、PL（Excel・ONLYOFFICE・PDF）・インボイスを作るときと「出庫する」のときに AI へ聞いて入れます。
  AI には当社がこれまで使った名称の一覧を渡し、同じ品物には同じ綴りを使わせます。
  残ったときは、出庫の確認画面に件数を黄色で出します。
- 同じ品物の綴りの揺れ（例: MAKER → Marker）は `goods_kinds.aka` で同じ種類にまとめます。

### 商品の樹形図（メニュー「商品の樹形図」 `/goods`）
- 上位カテゴリー → 種類（Description）→ 商品 の木です。品番・JAN・商品名・Description で絞り込めます。
- 商品を押すと商品のページ（`/goods/品番`）へ行きます: 写真・Description・外箱・重さ・入っている注文（押すと案件へ）・
  載っているカタログ。上のカテゴリーを押すと、樹形図のその場所へ戻ります。
- 種類の分からない商品は一番上に黄色でまとめて出ます。商品のページで種類を選ぶか、新しい種類を作ります。
- 種類の名前・上位カテゴリーは、鉛筆の印から直せます（その種類の明細の Description もまとめて変わります）。
- 「過去の PL だけの商品も出す」で、注文にまだない商品も見られます。Excel にも出せます。

### AI の提案を保存前に確認する
- 提案の下の「Excel で確認」「ONLYOFFICE で確認」。どちらも出庫の予定は保存しません
  （ONLYOFFICE は作業用の書類として開きます。そこで直した内容は出庫には戻りません。直すときは画面か、
  直したファイルを「自作のPLを読み込む」で読み込みます）。
- シートは3枚: パレットごとの PL／箱ごと（自社書式）／確認すること（Description・入数・重さが無い商品と直し方）。
- 「箱ごと」は、過去の PL と同じ 箱番号・箱量・品名・品番・数量・サイズ・容積・重量 の並びです。
  満杯の箱を先に、端数は同じパレットの中で詰め合わせます（黄色 = 分からない所）。

### 完了した PL をまとめて学習（パッキングAI → 事例）
- 終わった PL（Excel）を何枚でも選べます。AI は使わず、見出しで読みます。
  - 1品だけの箱から入数・サイズ・重さ（いちばん多いもの）。詰め合わせの箱からは覚えません
    （以前は詰め合わせの1行目を1箱の入数と覚えることがあり、直しました）。
  - 品名の列から Description。PL そのものは事例に（同じファイル名は2度入れません）。
- パレットの列が無い PL は「箱ごとの事例」とし、AI には同じ箱に入れた組み合わせだけを参考にさせます。

### Claude だけを選んでキーが無いとき
- 以前は AI に何も聞かず計算の下書きのままでした。今は Gemini で手直しし、そのことを画面に出します。

## 段階ごとの参考ファイルと試験用の案件

- `参考ファィル/試験用（TEST）/` に、架空の案件を2つ、①発注から⑨インボイスまで段階ごとに置いた。
  - TEST-001: 増減・欠品・廃番のある返信、2回に分かれた納品、請求と振込が一致。
  - TEST-002: 未納36個、未納分まで入った請求、同じ納品分をもう一度請求（二重請求の疑い）。
  - 2つの案件を1つの出庫にまとめた PL（「パレット」の列あり）と INV。
  - 正しい結果は `TEST_答え.xlsx`。
- 各段階の `あればいい_…xlsx` は、今の実物には無いが、あると計算や照合が良くなるファイルの見本。
- 作り直しは `tools/reference_files/test_cases.py`。
- 実際の取引のファイルを入れた参考フォルダは、リポジトリには置かない。

## 輸出の書類一式と還付用の一覧（0311・0312）

インボイスは注文ごとではなく、1回の輸出（出庫・輸出申告）ごとに1枚。1つの輸出に複数の注文が入るのが普通なので、注文を分けるのではなく、輸出から仕入へたどれるようにした。

- **出庫の画面「輸出の書類一式（注文・請求書との対応表）」**: ZIP。`00_対応表_<出庫番号>.xlsx`（輸出の概要・対応表・注文ごと・仕入先ごと・目録・足りない書類・保存について）と、輸出の書類、入っている注文ごとの発注の書類、その輸出に商品が入っている仕入先の書類だけを入れる。複数の注文で共有する請求書は1回だけ入れる。注文を1つでも読めなければ作らない（欠けた対応表を完全なものに見せないため）。
- **対応表**: 1行ずつ、Description・品番・出荷数・注文番号・案件番号・仕入先・請求書番号・請求日・支払日・仕入単価（丸めない）・仕入金額。元の注文や請求書がない欄は黄色。
- 輸出許可通知書の金額（ファイル名から）が仕入の合計より低いときは、概要に注意を書く。
- **出庫一覧「還付用の一覧（期間）」**: 期間を選ぶと Excel。輸出の一覧・輸出先ごとの合計・仕入の一覧・仕入先ごとの合計（多い順。還付申告に関する明細書の並びに合わせた）・足りない書類。発注の編集権限がある人だけ。
- **DB 0311 `pc_tax_purchases(from, to)`**: 期間の請求書。複数の注文にまたがる請求書は1回だけ数える（案件ごとの分け前では数えない）。繰越額は引く。請求日のない請求書も出す（期間に入るか人が確かめる）。
- **DB 0312 `pc_supplier_reg_no`**: 仕入先の画面のメニュー「登録番号を入れる」（T＋13桁。桁が違えば保存しない）。一覧の登録番号の欄に出る。
- 注文ごとの「書類一式」には、同じ輸出にほかの注文の商品も入っていることを要約に書く。
- 期間は請求日で分けている。控除の時期は原則として商品を受け取った日なので、境目は納品日で確かめる。経費（運賃・家賃など）はこのシステムにないので入らない。
- テスト: `export_tax_test.dart`、`shipment_screen_test.dart`。

## インボイス単価を手で直す（0313）

- インボイスの単価は、何もしなければ仕入原価と同じ。出庫ごとに、商品ごとの単価を手で上書きできる（`pc_shipments.invoice_prices`、商品の行 id → 単価）。仕入の単価（`pc_lines.unit_price`）は変わらない。変更は出庫の履歴に残る。
- 出庫画面の「インボイス単価を直す」で開く。1品ずつ入力するほか、一括で「この単価にする」「仕入原価 × 倍率」「仕入原価に戻す」「Excel から貼り付け（品番または JAN と単価）」。対象は、チェックした商品、なければ表示中の商品（英語名や検索で絞り込める）。「1つ前に戻す」あり。
- 単価は丸めない。倍率の計算は十進のまま（49 × 1.1 = 53.9）。
- 手で直した商品は、同じ Description でも単価が違えばインボイスで別の行になる。入れた単価がそのまま印字される。直していない商品は従来どおり（同じ Description はまとめ、単価は金額 ÷ 数量）。
- インボイス、社内確認、還付用の資料のインボイス合計、AI インボイスがこの単価を使う。輸出の追跡表には仕入単価とインボイス単価の両方が並ぶ。
- 仕入原価より安い商品は黄色で知らせる（止めない）。
- 保存は `pc_shipment_prices`（発注の編集権限）。出庫済みでも直せる。取消した出庫は不可。すでに作ったインボイスは変わらないので、作り直す。

## 試験版の2画面と、ボタンの整理（0314）

- 今の画面とメニューは残したまま、メニューの一番上に「試験版」を置き、2画面を並べた。どちらの画面で記録しても同じデータ。
- **書類を入れる**（`/inbox`）: 種類を気にせず、何個でもまとめて置ける。ファイル名、分からなければ中の文字（Excel の先頭の行、文字のある PDF の1ページ目）から、種類・仕入先・どの注文／出庫かの候補を出す。AI は使わない。人が直してからボタンを押すと、今までの画面（新しい発注、段階の記録、納品書、請求書）がファイル入りで開き、そこで読み取り・確認・保存する。保存すると一覧に戻り「記録しました」と行き先が出る。
  - PL・INV・輸出許可通知書・B/L は、選んだ出庫の書類として残すだけ（PL の中身を出庫に取り込むのは、今までどおり出庫画面の「自作のPLを読み込む」）。
  - 候補が1つに決まらないときは「目星です」と黄色で出す。画像だけのファイルや名前で分からないファイルは、人が種類を選ぶ。
  - 一覧はアプリを開いている間だけ残る（再読み込みすると消える）。
- **お金の流れ**（`/money`）: 振込 → 請求書 → 注文 → 状態 を1つの表で見る。1回の振込で払った請求書は1つの枠にまとまる。「要確認」「未払い」で絞り込める。
  - 赤 = 払いすぎ、期日を過ぎた、明細と金額が合わない、注文にない商品、請求書が決まっていない振込の残り。黄 = 未払い、請求済みで未納、注文は目星、金額未入力。青 = 一致。
  - 振込控えを入れると、同じ仕入先の未払いの請求書から、合計が金額と合う組み合わせ（±1円）を出す。1通りなら選んだ状態、複数なら「候補が複数あります」と出して人が選ぶ。合うものがなければ、手で選ぶか「請求書なしで残す」。組み合わせは振込日に近い未払い14件までで探す。
  - 次の請求書に繰り越された前の請求書は、未払いに二重に数えない。
- 振込の記録（`pc_transfers`、`pc_transfer_items`）: 1回の送金がどの請求書をいくら払ったか。取り消しや選び直しは印を付けて残し、請求書の支払額も戻す。同じ日・同じ金額の振込は、記録する前に確認する。以前からの支払いは「支払済み（振込の記録なし）」と出る。
- **直した不具合**: 請求書画面の「支払いを記録」で1回の振込を複数の請求書に分けるとき、ほかの請求書は「残り」で選ばれるのに「全額」で記録されていた（一部支払い済み・繰越ありのとき多く記録される）。残りの額で記録するようにした。ここからの支払いも振込として残る。候補が複数あるときは自動で選ばない。
- **ボタンの整理**: 1つの場所に主なボタンは1つ。同じ目的の作り方・見方はプルダウン、たまに使う操作は ⋮ にまとめた（`core/ui/menu_button.dart`）。
  - 出庫: 「PLを作る・確認」（Excel、ONLYOFFICE、PDF、自作の読み込み）、「INVを作る・確認」（Excel、単価、AI、社内確認）、「届いた書類を入れる」（輸出許可、B/L）、⋮（英語名、輸出の書類一式）。上の ⋮ に予定の取り消し。AI の振り分けのボタンは1つにし、箱の情報・パレットの設定・AI でのやり直しは ⋮。
  - 新しい発注・段階の記録: 「ファイルを読む」（このパソコン／書類）、⋮（行を追加、Excel に保存 など）。
  - パッキングAI・インボイスAI: 採用が主なボタン、直して採用・見送りは ⋮。

## ほかの画面のボタンの整理（プルダウンと ⋮）

試験版と同じきまり（1つの場所に主なボタンは1つ、選択肢はプルダウン、たまに使う操作は ⋮）を、残りの画面にも当てた。できることは減らしていない。

- 注文の「次にやること」: 仕入先ごとに、主なボタンと出力する書類だけ。⋮ に「正式発注を直す」「ファイルなしで進める（飛ばす）」とほかの段階の記録。「最終案のまま正式発注に登録」ができるときは、それが主なボタンになり、次の段階の記録は ⋮。
- 仕入先ごとの案件の「今」: ほかの段階の記録（5個のボタン）は「ほかの段階を記録・直す」のプルダウン。直す・飛ばすは ⋮。
- 書類: 各行は「ONLYOFFICEで編集」と ⋮（ダウンロード、新しい版をアップロード）。ONLYOFFICE で開けないファイルは、ダウンロードを出したまま。絞り込み（種類、社外用・社内用）は2つのプルダウンで、選んだものがボタンに出る。
- 請求書・納品書: 行の「別の注文へ」と、支払いの取り消しは ⋮。「このまま確定」は出したまま。
- 未納のキャンセル: 「まとめて選ぶ」（すべて、全数未納だけ、外す）。商品台帳の Excel、正式発注を直す画面の保存、作成中の注文の取り消し、商品を直す画面の確認2つ、仕入先の自動登録の「名前を直す」「自動で登録しない」は ⋮。
- 商品（樹形図）: すべて開く・閉じるは ⋮。商品情報: 「登録する」（カタログ・サイト、手で登録）と ⋮（関連する画面）。
- インボイス単価: 貼り付け、仕入原価に戻すは ⋮。AI の事例: ファイルを開く・外すは ⋮。
- AI設定: 「使い道を変える」（読み取り、調べもの、予備）と ⋮（変更、外す）。
- そのままにした所: 発注一覧とカタログの絞り込み、確認の窓、ボタンが1〜2個の場所。

## 注文の画面をタブに分ける

ボタンを ⋮ に移しただけでは、注文の画面は流れ・未処理・やること・未納品・台帳・仕入先・商品・出庫・書類・経過が縦1列に並んだままだった。画面の作りを変えた。

- 上のタブで分ける:「やること」（流れ、未処理、次にやること、未納品、完了）、「商品」（表、商品台帳、下調べ）、「仕入先・注文の内容」、「出庫・書類」、「経過」。開いたときは「やること」。未処理の行数はタブに赤い数字で出る。
- 注文番号の下に、仕入先と識別コードを出す。
- 未処理項目は1行にし、行は「直す行を選ぶ」のプルダウンから選ぶ（品番がなければ商品名）。商品の表の「未処理」の印からも、今までどおり直せる。
- 未納品は、期日を過ぎたものがあれば開いておき、まだ期日前（または期日が分からない）なら畳んでおく。
- 削除した注文・作成中の注文の知らせは、どのタブでも上に出る。

## 請求書の照合と、納品→請求の順番（0315）

- **順番**: 請求書・支払は納品と同時か納品後が多いので、流れを「…最終案・正式発注 → 納品 → 請求・支払 → 在庫整理…」にした（`PcStage`・`pcOrderStages`・`pcCaseStages`・`pcNextStep`・注文一覧の点・流れの案内）。請求書が先に届いたときは「ほかの段階を記録・直す」から記録できる。
- **請求書の照合**（請求書・支払の画面。`domain/bill_match.dart`・`bill_match_table.dart`）: 商品ごとに 正式発注・納品・請求数・単価 を並べ、結果を文で出す。
  - 赤: 届いていない分の請求、正式発注より多い、注文と違う単価、注文にない商品、同じ商品に単価が2つ、請求金額と明細の合計が合わない
  - 黄: 納品前の請求（納品の記録がまだ1つもない）、届いた数より少ない請求、無償の品
  - 青: 一致
  - 読み間違いは請求数・単価をその場で直す。品番の読み間違いで「注文にない」になった行は ⋮ から正しい商品として数えるか、外す。単価は丸めない。ONLYOFFICE での編集はこの段階には置かない。
- **保存**: 請求書が書いていた内容を `pc_invoices.reading`（0315）に残す。先に来た請求書は、納品を記録すると自動で比べ直し、合わなければ案件と注文の「次にやること」に赤で出す。同じ案件のほかの請求書の数も足して見る。
- **Excel の請求書**: 表の外にある請求書番号・請求日・請求元・ご請求額を見出しの言葉で読む（`sheetBillHeader`。AI は使わない）。小計・消費税・前月御請求額は請求額にしない。
- **ファイル名**: 「TEST-002」「OD-000060」のような番号は金額にも相手の名前にもしない。
- **お知らせ**: ボタン付きの SnackBar は指定しないと自動で消えない（Flutter の既定）。`persist: false` にし、次の段階の画面を開くときに前のお知らせを消す。

## 納品の確認（未納を探す）と、入荷日を予告しない書き方（0316）

分割納品では、残りがいつ届くかは誰にも分からない。それまでの画面は「期日 … まで入荷待ち（分割で後から届く見込み）」と書いており、届く日を知っているように読めた。

- **書き方**: 「まだ届いていない（次の入荷日は未定）」とだけ言う。注文日から 35 日（設定で変更）は届く日ではなく、社内で仕入先に確認する「確認の目安日」。過ぎると赤になる。納品ステップの枠・注文の未納品・キャンセルの窓・Excel（「納品照合リスト」に改名）・設定を日英中とも直した。
- **探す画面**: メニュー「倉庫作業 → 納品の確認（未納）」（`/orders/undelivered?q=…&show=…`）。品番・JAN・商品名・仕入先・注文番号・案件番号・識別コードで探す（空白で区切るとすべてを含むもの。全角半角とハイフンの違いは無視）。
- **絞り込みのルール**（選ぶと画面にも1行で出る。数字は検索語に当てはまる件数）:
  - まだ届いていない: 納品 < 確定。完了した注文・案件は除く
  - 目安日を過ぎた: 上のうち、注文日 + 目安の日数 を過ぎたもの
  - あとから届いた: 案件の1回目の納品では足りず、その後に全部そろったもの
  - キャンセルした: キャンセル数があるもの
  - すべて: 確定数かキャンセル数がある商品すべて
- 各商品に「いつ何個届いたか」を出す（`pc_steps` の納品記録から。入荷の付け替えも差し引く）。
- **入り口**: 納品を記録した直後の窓（届いていない商品があるとき）、注文の未納品の欄、注文一覧のボタン、メニュー。
- DB: `pc_delivery_search(p)`（閲覧権限が必要）。以前の `pc_undelivered` は入荷画面が使うのでそのまま。

## 表を先に: 小さい画面でも表が見えるように（折りたたみ）

ノートPCの画面では、表の上の説明やカードで表が見えなくなっていた。表を画面いっぱいに出し、ほかは表の上の1行の小さなボタンにまとめた。

- 共通部品 `TableFirst` / `FoldItem`（`lib/core/ui/table_first.dart`）。ボタンには件数と色（赤＝直す、黄＝確かめる）。押すとその1つだけが開き、別のものを押すと前のは閉じる。開いた部分は画面の高さの42%までで、中でスクロールする。
- 使う画面:
  - 返信・最終案・納品（`step_screen.dart`）: まだ届いていない／提案／要確認／発注との見比べ／メール／確認の目安日／読んだファイル／日時・メモ／使い方。
  - 請求書・支払（`invoice_screen.dart`）: 照合の結果／請求書の情報／支払／複数の注文の請求書。いちばん大事な1行は、開かなくても出す。表の見出しは固定。
  - 新しい発注（`order_new_screen.dart`）: 商品が1行でも入ると表の画面になる。仕入先・倉庫・日付／要確認／品番で探して追加／発注書／AI／読んだファイル／進み方。仕入先が決まらなかったときは、その部分が自動で開く。
  - 納品の確認（`undelivered_screen.dart`）: 1商品1行の表。注文ごとに折りたためる。3件までは開いて出し、多いときは見出しだけ。
- 表の列: どの行にも値がない列は出さない。幅が足りないときは商品名の列から縮め、数の列が画面の外に出ないようにする。
- 試験: `table_first_test.dart`（1280×680 で表が見えること、1つずつ開くこと、空の列、電話の幅）。試験で折りたたんだ中を見るときは `openPanel(tester, id)`。

## ダッシュボードに未納の案件・納品の表の列を減らす

- 納品の表では「JAN（品番から）」「品番（JANから）」を出さない（値があっても）。納品は発注と照らし合わせるもので、Web で調べた JAN とは比べない。ほかの段階では、値がある行があるときだけ出す。
- ダッシュボード（`lib/features/home/presentation/owed_section.dart`）:
  - タイル「未納の案件」: 案件の数と品目の数。目安日を過ぎた案件があれば赤、なければ黄。押すと「納品の確認」。
  - 一覧: 1案件1行（仕入先・注文番号／品目・残り／残っている品番と数／確認の目安日）。目安日の早い順に5件まで。押すとその注文の未納の商品が開く。折りたためる。
  - データは 0316 の `pc_delivery_search`（state=open）。届く日は分からないので出さない。納品を記録すると更新される。
- 試験: `owed_section_test.dart`、`table_first_test.dart`。

## パレットのサイズ・重さの計算・運賃の重さ（0317・0318）

- パレットは、いつも使うサイズ（はじめは 1100×1100mm）で始まる。システム設定の「パレット・段ボール」か、
  出庫の画面のサイズ欄から、別のサイズ（縦・横・重さ・名前）を登録し、いつも使うサイズも変えられる
  （`pc_settings` の `pallet`、キー `sizes`）。AIの振り分けはいつも使うサイズで計算する。
- 段ボールの種類（`carton_types`）は任意。登録すると「箱の情報」で選ぶだけでサイズと重さが入る。
  重さが空欄ならサイズから見積もる。
- パレットの重さは、載せている商品から画面でその場で計算する（`pallet_load.dart`、`pallet_plan.ts` と同じ考え方）。
  商品を別のパレットへ移す・数を変える・外すと変わる。手で入れた重さは残し、計算の値を黄色で並べ、ボタンで計算に戻せる。
- 1個の重さが分からない商品は、箱1つの重さから出す。半端な箱は、入っている分だけの重さで数える
  （前は満杯の重さで数えていた）。重さも箱も分からなければ1箱5kgの仮の値で、黄色で知らせる。
- 出庫ごとに「運賃の対象になる重さ（パレットを除く）」を、パッキングリストの上・出庫の確認・出庫の一覧に出す。
  パレット込みの重さと容積（航空便 1m³=200kg、船便 1m³=1,000kg の容積重量）も並べる。
  パレットとラップの重さは `pc_pallets.tare_kg`、手で入れたかは `kg_set` に残る。
- PL の Chargeable は、G.W. からパレットとラップを引いた重さと容積重量の大きいほう。G.W. はパレット込みのまま。
- 高さのないサイズ（1100×1100mm だけ）は、CBM が出せないため、書類の点検で黄色のまま。

## 仕入先ごとの箱（0319）

- 同じ品番でも、仕入先が違うと箱（入数・サイズ）が違うことがある。箱を見た記録を仕入先ごとに `pc_carton_seen` に残す。
  元は、過去の PL（1箱に1品番だけの行）、仕入先の回答の入数、箱の情報で手で入れた値の3つ。
  品番全体の値は、前からの `pc_carton_facts` に残る。
- その仕入先が「いつも使う箱」は `pc_carton_by` が記録から選ぶ。手で入れた値が先、次に、見た箱数がいちばん多い入数。
- 出庫の画面・パレットの重さ・自社書式の PL・AIの振り分けは、行の仕入先の箱で計算する
  （アプリは `PcCarton.forSupplier`、AI側は `cartonFor`。決め方は同じ）。その仕入先の記録がなければ、品番全体の値を使う。
- 仕入先で箱が違う品番は、パレットの行・箱の情報・商品の詳細に黄色で短く出す。
  入数が同じで各辺の差が3cm以内なら、測り方の差とみて「同じ箱」とする（縦横の置き方の違いも同じ箱）。
- PL には仕入先が書かれていない。PL をアップロードして在庫に当てたときは、当たった在庫の仕入先で残す。
  在庫に当てない過去の PL では、その品番を納品した仕入先が1社だけなら、その仕入先とする。2社以上なら「仕入先不明」で残す。
- 過去の PL から取り出した実際の記録は DB にだけ入れ、リポジトリには置かない。

## PLは箱だけ・容積の見積もり・水性/油性・商品の一括移動（0320）

- **PLは箱だけが標準**: `housePl` はパレットに関係なく箱を作り（識別コードが違う商品は同じ箱に入れない）、箱番号は通しにする。
  パレット番号は画面の中だけに残す（後で「どの箱をどのパレットに置くか」を付けるため）。Excel・ONLYOFFICE・PDF・INV・社内確認・
  INVのAI案のどれにもパレットの列は出さない。例外は「AIのパレット振り分け案」のファイル（振り分けそのものを直して戻す用）。
- **PLの列**: C/No.・No. of Cartons（箱量）・Description・Item No.・Q'TY・N.W.・G.W.・Size・M3・Ink（ペンがある時だけ）。
  詰め合わせの箱は中の商品を行で並べ、箱の欄は結合する。合計・品名ごとの合計は計算式。分からない値・見積もりは黄色。
  INV の Total Packages・N.W.・G.W.・Measurement と、画面の運賃の重さ・箱数・容積は同じ箱から出す。
- **容積**: サイズが分かる箱は 縦×横×高さ。分からない箱は `pc_carton_volume`（品番の先頭が同じ商品の1個あたり容積の中央値）× 個数、
  それも無ければ標準の箱 0.03 m³。`packing_carton_facts` が `m3_pc`・`m3_like` を返し、アプリ（`pcLineLoad`）と
  `pallet_plan.ts`（`estimateLine`）が同じ計算をする。
- **水性・油性**: 表 `goods_ink`（手入力 `hand`・過去PL `pl`）。無ければ商品名の言葉、次に同じシリーズから（`goods_ink_of`）。
  油性ボールペンは日本の輸出統計で番号が分かれるので、INV の品名も Ballpoint Pen (Oil-based) / (Water-based) に分ける。
  替芯・シャープペン・その他の文房具では聞かない。出庫の「PLを作る・確認」→「水性・油性を確認」、または商品の画面で選ぶ。
- **一括移動**: パレットの中の商品にチェック → 画面の下の「パレットをまとめて変更」（新しいパレットも可）。

## 出庫の画面も「表を先に」

- 出庫の画面（`shipment_screen.dart`）も `TableFirst` にした。表＝パレットごとの商品。上に1行で、運賃の対象になる重さ・箱数・容積。
- 折りたたみ: 在庫から積む（残り n 商品）／AIで振り分け／出庫（倉庫・日付・送り先・メモ）／重さ・容積（重さ不明は赤、見積もりは黄）／
  注文・書類（出庫したのに輸出許可通知書がないと赤で「輸出許可通知書がまだ」）／進み方 n/5。
- 最初に開く所: まだ何も積んでいないときは「在庫から積む」（⑦からは「AIで振り分け」）。積んである出庫は全部閉じていて、表だけ。
  AIを動かすと「AIで振り分け」が自動で開き、進み具合と中止が見える。AIは自動では始まらない。
- ボタン: パレットを追加・INVを作る・PLを作る（主）・⋮（AIでパッキングを提案、英語名、輸出書類一式）。届いた書類を入れるのは「注文・書類」の中。
- `FoldItem.fills`（検索欄を残して一覧だけスクロール）と `TableFirst.share`（表が空のうちは開いた部分を広く）を追加。
  ボタンの行数が増えるスマホでも、残りの高さを分け合うのではみ出さない。スマホでは「予定を保存」はアイコン。
- 試験: `shipment_fold_test.dart`（1280×680 とスマホの幅）。

## 箱をどのパレットに置くか（社内用）

- 出庫の画面のパレットの表を「商品で見る／箱で見る（n箱）」で切り替える。箱で見ると、パレットごとに箱番号・中身・サイズ・重さ。
  同じ中身の箱は「箱 1-9（9箱）」と1行にまとめ、開くと1箱ずつ選べる。番号を「1-9, 12」と打って選ぶこともできる。
- 選ぶと下に「置くパレットを選ぶ」（新しいパレットも）。箱を移すと中身の数量もそのパレットに移り、重さは計算し直す。
- 1箱の中身が2つ以上のパレットに分かれているときは赤で知らせ、「多いほうのパレットにまとめる」で直す。入数が不明の商品は箱を数えられないので、その商品ごと動かす。
- 箱番号はパレットに関係なく決まる（案件・行の順）。前は積んだ順だったので、保存して開き直すと番号が変わることがあった。
- データ: 数量は今までどおり `pc_shipment_lines`（パレット・商品・数量）。どの箱かは `pc_shipments.carton_pallets`（0321: 箱の中身による鍵 → パレット番号）。
  数量と合わなくなった分は使わず、数量から並べ直す（`carton_place.dart`）。`pc_shipment_save` は送られたときだけ書き換える。
- PL・INV・確認用のExcelにはパレットを入れない。「社内用の表（Excel）」は別のファイル。
- パレットの箱数・重さ・高さは、PLと同じ箱から計算する（`palletLoadOf`）。前は商品ごとの端数を1箱ずつと数え、1個の重さで計算していたので、
  箱数と高さが多く、重さがPLの合計と合わなかった。今はパレットの合計＝PLの総重量＝運賃の重さ。分かれている箱は、重さの割合で両方に入れる。
- 0318 より前にAIが作った出庫（予定のまま）の重さは手入力ではないので、計算し直す（前は固定され、箱を移しても変わらなかった）。サイズが空なら標準のサイズ。
- 試験: `carton_place_test.dart`。

## パッキング担当エージェント・パレットの理由・覚えたこと（0322）

- **理由**: パレットごとに「なぜこの分け方か」を出す（`pallet_reason.dart` の `palletReasons`）。今のパレットの中身から計算するので、
  AI・計算・手作業のどれで積んでも、後から直しても事実と合う。言うこと: 識別コードを分けている／混ざっている、メーカーと重さの割合、
  大きさのわりに重い・軽い、高さが上限に近い・あと何cm、同じ識別コードの他のパレットと1枚に収まる、識別コードが違うので分けた、
  他のパレットと分けて載せた商品、AIが移した商品とその理由、AIの案のあとに載せ替えた商品。
  出る所: パレットの見出しの「理由」、「パッキング担当（AI）」の中のパレット一覧、社内用の表（Excel）。PL・INV・確認用のExcelには出さない。
- **計算の案**: 1箱に満たない端数を1商品1箱と数えていたのをやめ、詰め合わせとして数える（`estimateLine`: 箱数は小数、`step` は入数）。
  パレットの枚数・高さが実際の PL に近くなった。
- **エージェント**（`packing_agent.ts` の `runAgent`）: AIが移す案を出す → コードが当てはめて箱数・高さ・重さを計算 → 数字をAIに返す →
  もう一度、を最大4回。商品の数は絶対に変わらず、上限を超える並べ方・識別コードを混ぜる動きは戻す。Gemini と Claude のどちらでも動く。
- **聞く・頼む**（`mode: ask`、`PackingAgentBox`）: 積んだ後、言葉で理由を聞いたり「P5とP7をまとめて」と頼める。何も保存しない。
  前後の箱数・重さ・高さを見て「この通りに移す」を押すと画面のパレットに入り、「予定を保存」で保存される。
  頼んだ後にパレットが変わっていたら使えない。1箱が2枚に分かれたときは多いほうへまとめる。
- **覚えたこと**（表 `packing_lessons`）: 1件1文。人が直した所からAIが取り出す（採用時 `decide`、出庫時 `learn` = 採用後に載せ替えた分）。
  1回目は「候補」、別の案で2回目に出たら「使用中」になり、次の提案から使う。人は パッキングAI →「覚えたこと・決まり」で
  使う・使わない・文を直す・教える。聞く欄で「これからは…」と言うと「覚えさせる」ボタンが出る。
  決まり（Markdown）は、直した所からは書き換えなくなった。新しい版になるのは、人が書き直したときと、改善ハーネス（0252）が
  直した決まりで作った案を人が採用したときだけ。
- **成績**: 直近5回の案のうち、そのまま使われた個数の割合（`diff.kept`）と、その前の5回。パレット番号が違うだけのものは直しと数えない（`samePallets`）。
- 試験: `pallet_plan_test.ts`・`packing_agent_test.ts`・`packing_ai_test.ts`・`packing_agent_test.dart`・`packing_ai_test.dart`。

## 総重量にパレットを含めるか（0323）

- 出庫の画面の上の「総重量」に「パレットの重さを含める」のチェックボックスを付けた。出庫ごとに選び、「予定を保存」で残る（`pc_shipments.weight_with_pallets`）。
  最初は含めない。もう一方の重さも横に小さく出す。出庫の確認・出庫の一覧・INVのAI案に渡す総重量も選んだほうになる。出庫済みでは変えられない。
- PL・INV の G.W. はどちらを選んでも箱の重さの合計のまま（パレットは載せない）。
- その下に小さい文字で「パレット1枚 n kg ＋ ラップ n kg（変更はここ、またはシステム設定 → パレット・段ボール）」。押すと設定が開く。
- 設定が読めないときの初期値を、木製の 20 kg から、実際に使うプラスチックの 2 kg に変えた（アプリと `pallet_plan.ts`）。
- 試験: `pallet_load_test.dart`。

## 3Dの積み付け（0324）

- 出庫の画面の「3Dで動かす」で、箱をパレットに積んだ様子が別のタブに出る（`mobile/web/stack3d`、素の HTML/JS + three.js）。
  箱は出庫の画面から `postMessage` で渡す。サーバーには何も送らず、表示も計算も見ている人のブラウザだけで行うので、VPS の負担は
  ファイルの配信だけ（圧縮時で画面 約0.2MB、物理エンジン 約1.6MB。後者は「崩れるか試す」を最初に押したときだけ読む）。変化がないときは描き直さない。
- **できること**: 箱をつかんで動かす（端に吸い付き、下の物の上に乗る。抜いた箱の上は下がる）、90°回す（R）、別のパレット・新しいパレットへ移す、
  元に戻す（Ctrl+Z）、計算で積み直す、積む順番を1箱ずつ見る、崩れるか試す。箱を寝かせることはしない（天地が分からないため）。
- **赤で知らせること**: 高さ・重さの上限、識別コードの混在、下の支えが足りない箱（上に乗った重さも含めた重心で見る）。
- **高さ**: 実際の箱を1つずつ積んだ高さ。出庫の画面とAIの計算も同じ積み方で出す（0325）。
- **崩れるか試す**（`shake.js`、Rapier）: 1秒置いてから前後左右に引く（弱0.15G・ふつう0.3G・強0.5G）。摩擦は0.45。ラップなし、箱のつぶれは入れない。目安。
- **サイズの登録がない箱**: 見積もった体積を 4:3:2.5 の形にして点線の枠で出す。箱番号を数えられない商品の箱は、まとめて同じパレットに動く。
- **出庫に入れる**（0325 からは動かすたびに自動）: 移った箱は `moveCartons` で中身ごとパレットを移る。3Dを開いた後に箱が変わっていたら受け取らない。「予定を保存」で
  位置が `pc_shipments.carton_stack`（箱のキー → [パレット, x, y, z, 向き]、cm）に残り、次に開くと同じ形になる。出庫済みは見るだけ。
  PL・INV には出さない。スマホ・PC のアプリ版にはタブがないので、ブラウザ版で使う。
- あわせて直した: 箱を移したあと、商品の行の数量欄が前の数のままだった（`_PackQtyField`）。
- 試験: `node --test tools/stack3d/*_test.mjs`、`stack3d_test.dart`。

## 高さの見積もりを3Dに合わせる・3Dと出庫の同期（0325）

- **高さは箱を1つずつ積んで出す**: 前は「体積 ÷（底面積 × 0.85）」で、実際の箱（すき間は3割前後）より10〜30cm低く出ていた。3Dの積み方
  （`stack.js` の `arrange`）を速く書き直し（20倍以上）、同じ計算を3か所で使う。
  - 3Dの画面: `stack.js`。AI・計算での振り分け: `pallet_plan.ts` が `stack.js` をそのまま読み込む。アプリ: `carton_stack.dart`（同じ計算の Dart 版）。
  - 時間で打ち切らないので、同じ箱なら必ず同じ高さになる。3つが合うことは `tools/stack3d/heights.json`（`heights_make.mjs` で作る合成データ）で
    Dart の試験が確かめる。**`stack.js` の積み方を変えたら、`carton_stack.dart` も変え、`heights_make.mjs` を動かし直す**。
  - 3Dで置いた位置（`carton_stack`）が残っていれば、その積み方の高さ。1枚に200箱を超えるときだけ体積から（すき間28%）。
- **計算での振り分け**（`packDraft`・`splitTall`）: 体積で詰めてから積んでみて、上限を超えたら減らして積み直す。上限を超える案は出なくなる代わりに、
  パレットの枚数は増えることがある。1回の依頼で長く探すのは16回まで（1回 約60ms）。
- **安定を優先した積み方**: 前は低く積むことを優先し、下の箱からはみ出したり、重い箱が軽い箱の上に乗ったりしていた。今は置き場所を選ぶとき、
  底の98%以上に支えがある・四隅の下に箱がある・下の箱が自分の8割以上の重さ・隣の箱に寄りかかれる、の順に外れるほど大きく減点し、
  重い箱を下にして重心を下げる（減点の大きさは `stack.js` の `BARE`〜`ALONE`）。実際の箱を揺らす試験（0.3G）で動く箱は半分以下になり、
  高さの増え方は1枚あたり平均1〜3cm。手で置いて底の15%以上がはみ出したときも「下の支えが足りない箱」と知らせる。
- **「安定に積み直す」**（3Dの画面、`steady.js`）: 決め方1つでは、ある荷物は安定し、別の荷物は前より動きやすくなる（強さを変えて揺らすと分かる）。
  そこで1枚につき最大8通りに積み、それぞれを `shake.js` で 0.2・0.3・0.4G で揺らし、動く箱がいちばん少ないものを選ぶ（弱い揺れで動く箱ほど重く数える）。
  今の置き方も候補に入れるので、押して前より不安定になることはない。上限を超えない積み方があればそちらを優先する。1枚 約0.2〜3秒。
  途中でやめると何も変わらない。サーバーは使わない。最初に開いたときの積み方と、アプリ・AIの高さの計算は、これまでの決め方のまま。
- **3Dと出庫の画面の同期**: 3Dで動かすと、0.2秒後に出庫の画面へ入る（`stack3d-put`）。出庫の画面で箱・パレット・設定を変えると3Dに出る
  （`stack3d-plan` を送り直す。箱をつかんでいる間は、離してから）。3Dの「保存」（`stack3d-save`）は出庫の「予定を保存」と同じ。
  新しい出庫（まだ番号がない）だけは、出庫の画面で保存する。箱の移動は PL の箱番号・中身を変えない（PL・INV にパレットの列はない）。
- **高さの上限を許可して超える**: 上限を超えたパレットに「確認して許可」。許可すると赤い警告が黄色の「許可ずみ」になり、上限の枠線は残る。
  `pc_pallets.tall_ok`。パッキング担当AIも、許可したパレットの高さは問題にしない。パレットのサイズを変えると許可は消える（もう一度確かめる）。
- **パレットのサイズを変えたとき**: その大きさで箱を積み直し、収まるか・上限を超えるか・パレットより大きくてはみ出す箱があるかをすぐ知らせる
  （出庫の画面・3Dの画面の両方。3Dでもサイズを選べる）。サイズを書いている途中は標準のサイズで計算する。
- 試験: `carton_stack_test.dart`、`stack3d_test.dart`、`pallet_plan_test.ts`、`tools/stack3d/*_test.mjs`。

## 識別コードが違う商品を同じパレットに載せる（0326）

- 前は、識別コード（HL・BL など）が違う商品は必ず別のパレットだった。1箱しかないコードがあると、その1箱だけで1枚になっていた。
- **設定**（「パレット・梱包の設定」、`pc_settings` 'pallet' の `mix_codes`）:
  - `fit` = 1枚に収まるなら混ぜる（既定。何も設定していないときも）。コードごとに分けたあと、2枚の荷物が**全部**1枚に収まる
    （積んだ高さと重さの上限の中）ときは1枚にする。収まらないときは分けたまま。
  - `never` = 必ず分ける（前と同じ）。
- 計算: `packDraft(…, mix)` の `shareCodes`。少ないパレットから順に、いちばん詰まっていて載せられるパレットへ。
- AI: `fit` のときは、パレットごとまとめる（merge）ことだけ違うコードへできる。商品を1つずつ混ぜるのは、人がはっきり「混ぜてよい」と頼んだときだけ。
  AIが読む「パッキングの決まり」の「違う商品はパレットを分ける」は、「設定のとおりにする」に変えた（新しい版。人が書き直していれば触らない）。
- 画面: `fit` のときは、混ざっていても警告にせず、一緒に載せていると伝えるだけ。まとめられる2枚があれば「理由」で知らせる。`never` のときは前と同じ赤・黄の知らせ。
- 試験: `pallet_plan_test.ts`、`packing_agent_test.ts`、Flutter の `packing_agent_test.dart`・`packing_ai_step_test.dart`。

## 0327 1つの案件を最初から最後まで通して分かった直し

過去の1案件を、注文希望から支払いまで実際の処理で通し、見つかったものを直した。0327 は本番に適用済み。読み取りの変更も procurement-read v29 で反映済み。

- **請求書の按分**: 登録していない注文の行が混ざった請求書で、請求額の全部を分かっている注文に付けていた。今は、その注文の行の分だけを付ける（例: 1,000円の行が3つ、税込3,300円、うち1行は注文にない → 1,650円ずつではなく 1,100円ずつ）。支払いの按分も同じ。
- **納品書の単価**: 注文の行に単価がまだ無ければ、納品書の単価を書かれたまま入れる（丸めない）。請求書が来る前でもインボイスの単価が空にならない。
- **識別コードと注文日の両方がある行**: 同じ識別コードの注文の中で、その日の注文に付ける（前は古い注文から）。3日以内のずれは一番近い日。どの日とも合わなければ「目星」にする。
- **読み取り（procurement-read）**:
  - 「売上数」「売上単価」「売上金額」「上代単価」「注文NO」の見出しを、AIなしでも読む。注文NO の8桁の日付は注文日、英字2文字は識別コード。
  - 「002---ABC-1」の前の番号は品番に含めない。
  - 同じ商品・同じ数でも、注文日か識別コードが違えば重なりと言わない。
  - 回答書の線で消された行は「無し・0」、定価と原価率は書かれたまま残す（単価には入れない）。

- **社内確認の「重さの分からない商品」**: 箱の重さが分かっていてPLに重さが出る商品は数えない。2枚のパレットに分かれた商品は1行。

## インボイス単価を「定価の○％」で一括変更

「インボイス単価を直す」の一括変更で、もとにする値段を選べる（「定価の％」か「仕入原価 × 倍率」。最後に選んだ方を覚える）。DBの変更はない。

- 「定価の％」に 50 と入れて「単価を入れる」を押すと、選んだ商品（選んでいなければ表示中の商品）の単価が、定価 × 50% になる。49.5 のような小数もよい。**単価は丸めない**（定価150円の49.5%は74.25円）。
- 定価は、その注文の書類にあった列（定価・上代など）を使う。無ければ、仕入先の価格の記録から同じJAN（JANが無ければ同じ品番）の一番新しいもの。どちらにも無い商品は変えずに、品数を知らせる。
- 仕入原価が分からない商品にも単価を入れられる。
- 定価が箱・ダース・パック単位の商品は、定価の横に単位と入数を出し、一括変更のときに品番を並べて知らせる。
- その商品があるときだけ出るプルダウンで「箱・ダースのまま」（初めはこちら）か「1本あたりに直す」を選ぶ。1本あたりは、ダース＝12、グロス＝144、箱などは品名の「10本入り」から割る。割り切れない単価と、入数がわからない商品は、丸めずにそのまま残して知らせる。
- **仕入先の数量がダース数のときに単価だけを1本あたりにすると、金額が12分の1になる**ので、直した商品の品番と注意を必ず出す。

## PL・INVの単位を英語の略語に統一

PL（Excel・PDF）、社内確認用の「箱ごと」シート、INV、AIのINV案の単位を、同じ略語で書く。変換の表は `procurement/domain/units.dart` の1か所だけ。

| 略語 | 書類にある書き方 |
|---|---|
| PCS | ﾎﾝ・本・ｺ・個・ｻﾂ・冊・ﾏｲ・枚・ﾀﾞｲ・台・P |
| DOZ | D・DZ・ダース |
| GRS | GS・グロス |
| SET | セット・ｸﾐ・組 |
| PRS | 足・双・対 |
| BOX | 箱 |
| PK | パック・袋 |
| ROL | 巻・ロール |
| CTN | ケース・CT |

- PLは「Q'TY」の右に「Unit」の列がある（前は見出しが「Q'TY (PCS)」で、ダース数も PCS と読めた）。
- **違う単位の数は足さない**。単位が1つなら合計を1つ、2つ以上なら単位ごとに合計を出す（INVは「45 PCS + 30 DOZ」の行）。
- 書類に単位がない商品は、インボイスの条件の「単位」、それも無ければ PCS。
- 英語に直せない単位は書かれたまま黄色にし、出庫前の確認に赤で出す。ダースや箱で数えている商品があることも、確認に黄色で出す。
- 数量・単価・重さは変えない（ダースを本数に直すことはしていない）。

## 輸出入のQ&A

輸出入の決まりを、注文や出庫とは別の画面（メニュー「資料」→「輸出入のQ&A」）で調べる。出庫の画面では ⋮ から上に重ねて開き、入力中の内容は消えない。

- 中身は `mobile/assets/data/trade_qa.json` の1か所。ジェトロの貿易・投資相談Q&Aと、税関のカスタムスアンサーを読んで、書いてあることだけを短くまとめた。1問ごとに、元のページ、ページの更新月、読んだ日、最後の確認先を持つ。元のページに書いていないことは「書かれていない」と書く。
- 見出しは8つ（書類、箱と輸送、規制、中国側、HSコード・原産地、取引条件、代金と消費税、輸入と返品）で、たたんである。言葉を入れると、当てはまる質問だけを出す。
- 「AIに聞く」（`trade-ask`、役割が付いている人は全員。役割のないアカウントは使えない）は、この一覧だけをもとに答える。送るのは質問の文だけで、注文・単価・取引先は送らない。もとの質問が示されていない文と、もとにも質問にもない数字を含む文は、サーバーで捨てる。Gemini が使えないときは、Claude のキーがあれば Claude で試す。
- 読んでから半年を過ぎた質問には、確かめ直すように表示する。

直すとき:

1. `node tools/trade_qa/sync.mjs --check` で、元のページが消えていないか、更新されていないかを見る。
2. `trade_qa.json` を直し、`checked` を読んだ日にする。
3. `node tools/trade_qa/sync.mjs` で AI 用の写し（`_shared/trade_qa_data.ts`）を作り、`trade-ask` をデプロイし直す。写しが古いと Deno のテストが落ちる。

## 過去のファイルで確かめた読み取りの直し

手元の過去ファイルを段階ごとに読み、前の段階（注文→回答→納品→PL→請求）と数量・金額を突き合わせて直したもの。DB の変更はない。

読み取り（`_shared/procurement_read.ts`）で、名前や形が違っていても同じものとして扱うもの:

| ファイルにあるもの | 扱い |
|---|---|
| 希望数量（CT）・注文CT数 と 入数 | 個数は CT × 入数。CT の列を個数にしない。入数がなく CT だけの行は、個数が決まらないと知らせる |
| 商品コード に JAN、項目・商品 に品番、`003---品番` | 中身を見て JAN・品番として読む |
| 数字だけの品番 | その行の JAN に含まれるか、JAN のない行にあれば品番として残す |
| 確定数・回答数 | 回答の数。空欄は注文の数のままにして、返事待ちと知らせる |
| 在庫 ×・終売・未発売・受注停止・入荷未定 など | 0（なし）。もとの言葉は備考に残す |
| 商品名の「廃番」と、すぐ下の 代替品 | 廃番の行は 0、代替品の行を数える。両方は数えない |
| 納品明細の 欠品・後送 | 行に印を付け、届いた数を確かめるように知らせる |
| 納品明細のマイナスの数（返品） | 書いてあるとおりに読み、知らせる。入荷に記録すると納品の数から引く（0328） |
| サービス | 単価 0 |
| 表の下の 総合計・運賃・内金・差引 | 商品の行にしない。金額と運賃は請求書の見出しに入れる |
| 同じシートの2つ目の表（見出しの繰り返し） | 続けて読む |
| ファイルに書かれた合計と、読んだ行の合計の違い | 知らせる |

ブック（`file_rows.dart`）: 先頭のシートではなく、欲しい表のあるシートを読む（提出用を優先し、原本・使い方は後回し）。表のあるシートが2つ以上あるとき、または確かめることがあるときは、読んだあとに確認の窓を出し、別のシートで読み直せる。

自社の PL（`own_pl.dart`）: 合計数量 を分数量より優先、长・宽・高 の3列、1行に何箱もあるときの重さの割り振り、箱番号の範囲（`2-Z5` は範囲ではない）、混載の箱。品番のない PL は、同じブックの INV と数量の並びが9割以上そろうときだけ品番を移す。どちらとも決められない行は空のままにし、数を知らせる。

書類の見分け（`inbox.dart`）: ファイル名で分からないときは、列の見出しと言葉（申告種別、国際複合一貫輸送、箱番号と重量 など）で決める。

## 0328 返品（納品数から引く）

納品書・請求書のマイナスの数を返品として扱う。前は入荷の画面で0個になり、納品の数が多いまま残っていた。

- `pc_receipt_lines.back` が返品の印。`qty` は0以上のまま持ち、納品と請求の集計で引く。
- 割り当て案（`pc_receipt_plan`）は、数がマイナスの行を `pc_returnable_lines` から選ぶ。納品書なら「納品 − 出荷」、請求書なら請求済みの数が上限。注文日や識別コードが書いてあればその注文、なければ新しい納品から目星をつける。同じ紙で届いて返した分も差し引く。
- 記録すると、その注文の「納品」の履歴にマイナスで残り、納品数が減って未納に戻る。代わりが来ないときは注文の画面で取消にする。
- 出荷した分より下には引けない（`pc_return_too_many`）。引く注文が見つからない分は、赤で残す。
- 請求書の返品の行は、請求済みの数・注文ごとの按分・明細の合計から引く。返品を引いた納品と比べて「届いていない分の請求」と誤って出ない。
- 画面では数量に `-200` のように入れても返品になる。

## 0329 その他の項目（読み取った列を残して見せる）

仕入先のファイルには、ステップに必要な列のほかに「見積NO」「納品書番号」「出荷予定」などがある。前は、画面に出ない・後の同じ名前の列に上書きされる・入荷と請求では保存されない、という抜けがあった。

- 列は仕入先ごとに増やさない。計算や検索に使う項目だけを専用の列にし、残りは見出しと値の組として1つの入れ物（jsonb）に入れる。
- ステップごと: `pc_steps.snapshot` の各行に `extra` を持つ。そのファイルの、その行の値だけ。`金額`・`入数`・`注文日`・`備考` もここに入る。`pc_lines.extra` はこれまでどおり最新の値（PL・INV・単位の計算が使う）。
- 納品書・請求書: `pc_receipt_lines.extra`（足した列はこれ1つ）。入荷からできる「納品」の履歴にも写す。
- 0個でも備考がある行（欠品など）は残す。納品の検索・数量には影響しない。
- 1行60項目、1項目300文字まで（`pc_file_extra`）。
- 画面: 案件と注文の表は、項目がある行の番号の横に印を出し、押すとステップごとに見える。列は増やさない。読み取り直後の表にも同じ印。入荷と請求の行は、備考は常に見え、その他は「その他の項目 n」を開く。入荷にも読み取りの注意を出す。
- 0329 より前の記録はどのステップの値か分からないので、「以前に読み取った項目」として出す。

## 同じ商品が何行もあるファイルの読み込み

実際のファイルで返品とその他の項目を通して試したときに見つけた不具合と、その直し。DB の変更はない（アプリのみ）。

- **不具合**: 同じ品番が注文に 2 行（識別コード違い、または追加注文）あり、回答にも 2 行あるとき、読み取った行は品番だけで照合され、2 行とも最初の注文行に入っていた。後の行が前の行を上書きし、もう一方の注文行は空のままになる。
- **直し**（`pcPlaceRows`、`procurement.dart`）: ファイルの行を注文の行へ 1 対 1 で振り分ける。順は、読み取りが示した行 → ファイルの並び順（行数が同じで、どれも頼んだ数以内のとき）→ 識別コードと数 → 数 → 識別コード → 残り。
- **注文の行より多い行**: 足しても頼んだ数以内なら合計する。超えるなら入れず、「同じ商品の行が余っています」を赤で出す（別の注文の分であることが多い）。数は人が決める。
- 合計した行の「その他の項目」は「 / 」でつないで残す。
- 案件ごとの請求書の画面も同じ振り分けを使う。注文をまたぐ入荷・請求書（`pc_receipt_plan`）は DB 側で残りの数を見て割り当てているので、もとから影響はない。
- 以前に保存した記録は直らない。必要なら回答のファイルを読み直す。
- テスト: `test/features/procurement/same_product_rows_test.dart`

## 予定外の入荷（0330）

欠品と回答された品があとから届く、同じ伝票が2つのファイルに載る、注文にない品が混ざる——こうした予定外の入荷を、
**届いた事実のまま記録し、予定とのずれを見えるようにする**。列はあとで困らないように先に用意し、値がないものは画面に出さない。

- **予定は書き換えない。** 要望・回答・確定の数は、何が届いても変わらない。割り当てごとに「その時の予定（`promised`）」と
  「それまでの納品（`before_qty`）」を残すので、あとで注文を直しても「当時は欠品だった」ことが消えない。
- **読んだ行をそのまま残す。** `pc_receipt_lines.raw` に読み取った行を丸ごと、共通の意味を持つ列
  （伝票番号・伝票日付・単位・入数・金額）は仕入先ごとの見出しの違いを吸収して専用の列に入れる。他の見出しは今までどおり `extra`。
  単価は書かれたまま（丸めない）。
- **行き先がなかった入荷**（欠品・一部欠品・回答前・キャンセル後・完了した注文）は、その注文の行へ「目星」で当てる。
  完了した注文も納品を受け取れるが、完了のまま。書類の注番・識別コード・注文日と食い違う注文には当てない。
- **同じ伝票**（仕入先・伝票番号・商品・数量が同じ）が前の入荷にあれば、行は残すが納品数には入れない。
  本当に別の納品なら「別の納品として数える」。
- **商品は品番で決める。** JANは、その品番を持つ注文がないときだけ使う（JANの列が1行ずれたファイルで別の商品に入るのを防ぐ）。
  品番とJANが食い違う割り当ては必ず目星。品番のない行どうしを「同じ品番」と見なす不具合も直した。
- **注文にない品**は、注文の新しい行として足せる（注文した数は空のまま、「注文にない商品」の印が残る）。
- **印**（`flags`）はサーバーが付ける。赤: 同じ伝票が登録済み・注文にない・注文より多い・JANが違う。
  黄: 品番が違う・金額が数量×単価と合わない・欠品だったが入荷・回答より多い・完了／キャンセル後に入荷・回答前に入荷・単価が違う。
  青: 返品・無償・数量0・読み取りから数を直した。赤と黄は「確認済み」にするまで、入荷の一覧とダッシュボードに残る。
- 届いた品は、欠品と回答されていても請求書に割り当てられる。

**データの照合**（`pc_integrity`、入荷の一覧の ⋮）は、納品数＝手順の履歴＋直した履歴、出庫数＝出庫の記録、
納品書の割り当て≦行の数、出庫≦納品、を計算し直して比べる。見るだけで何も変えない。合わないときだけダッシュボードに出る。

## 不足の書類（0331）

記録はあるのに裏付けの書類がないものを、記録そのものから毎回計算して知らせる。手で付ける一覧ではないので、書類が入れば自動で消える。

- 対象: 納品明細（届いた数のうち明細がない分）、請求書（最後の納品から支払期日の日数を過ぎても請求書にない分）、ファイルのない請求書、振込控え、輸出許可書、B/L・AWB（出荷から7日後）。
- 状態: 未依頼（黄）→ 依頼中（青）→ 返事がほしい日を過ぎた（赤）。過去の案件などは「資料なしで了承」（理由を残す）。その後に明細のない数が増えたら、また表示する。
- 操作の記録は `pc_need_acts` に足すだけで、書き換えない。`pc_needs_notify` が毎朝、変化があったときだけお知らせを出す。
- 画面「不足の書類」（/needs）: 仕入先ごと。「依頼文を作る」で文・商品一覧のExcel・返事がほしい日を用意する（送信はしない）。「書類を入れる」は種類に合う場所へ入れる。ダッシュボードと注文の画面にも出る。
- あとから届いた納品明細: すでに手で数えた分は「入力済みの分の明細」（`pc_receipt_allocs.proof`）として裏付けるだけで、数は増やさない。超えた分だけ新しい納品になる。判断は伝票の日付（数を入れた日以前なら入力済みの分）。日付がなければ、その商品に未納がないときだけ入力済みの分とする。
- 判断は人が変えられる: 登録前は「この明細の数え方」、登録後は行の ⋮（`pc_receipt_proof`）。
- `count` を送らない古いアプリでは、これまでどおりすべて新しい納品として数える。
- `pc_integrity` は「明細の合計が納品数を超えていないか」も見る。

## Rollout discipline

- One concern per migration; each reversible in intent (inactivate, not destroy).
- After each: `flutter analyze` clean, `flutter test` green, and a DB smoke check
  via the Supabase RPC. Commit per step with a clear message.
