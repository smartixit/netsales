# NetSales Billing Center Rebuild

**Status:** Phase 0 — architecture and product contract  
**Scope:** Flutter mobile app, Network Workspace, billing self-service  
**Base:** `main` at `fc5e7ac5b2bddb326c0fb65446d8e9ba1b5ce879`  
**Backend policy:** Preserve existing Laravel billing contracts unless a verified contract defect is found.

## 1. Product outcome

Rebuild the billing workspace as a cohesive **NetSales Billing Center** for a B2B network owner. This is a product and architecture rebuild, not a spacing pass or a restyle of the current card collection.

The experience must make the following questions immediately clear:

1. Which plan is active, and what is its lifecycle state?
2. What will renew, and when?
3. Is an invoice due, and what action is valid now?
4. Which entitlements and usage limits are included?
5. What has happened financially across invoices, payments, credits, and refunds?
6. Which legal and billing-account details control future invoices?

The visual system should use progressive disclosure, a clear financial hierarchy, contextual actions, responsive composition, and meaningful empty/loading/error states. Stripe Billing and Chargebee are references for lifecycle visibility and self-service task coverage; Shopify's subscription UX guidance is a reference for plan-choice hierarchy and disclosure. Their visual identity or implementation must not be copied.

## 2. Scope and explicit non-goals

### Included

- Network-owner billing workspace in the mobile app.
- Billing account selection and account details.
- Plans, pricing cycles, subscriptions, trial eligibility, entitlements, usage.
- Invoice list/details and invoice-payment submission.
- Statement, payments, credit notes, refunds.
- Billing reports entry point and integration with the existing report workflow.
- RTL/LTR, light/dark, small-phone through tablet layouts, accessibility, motion, and interaction states.

### Excluded unless a verified dependency requires it

- Platform-scope billing administration; it remains a Windows dashboard concern.
- POS-scope billing or retail/voucher inventory.
- Replacing the Laravel billing engine, changing billing policy, or duplicating server-side eligibility logic in Flutter.
- Rebuilding the independent report/document engine or moving report state into the billing workspace controller.
- Reorganizing unrelated feature modules or running unrelated test suites.

## 3. Current implementation audit

The following problems are architectural and behavioral, not merely visual:

| Area | Current evidence | Rebuild consequence |
|---|---|---|
| Workspace composition | `billing_workspace_screen.dart` delegates most composition to `billing_workspace_content.dart`. | Recompose by domain task and responsive information hierarchy, not by nesting more generic cards. |
| State ownership | `BillingController` currently coordinates account scope, tabs, all collections, filters, cursor paging, statement, details, and mutations. | Split state by cohesive workflows and lifecycle. Keep a small workspace coordinator only where coordination is truly needed. |
| Domain contracts | `BillingRepository` and `BillingUseCases` expose multiple `BillingPayload` results and `Map<String, dynamic>` query arguments. | Domain APIs must express billing concepts with typed inputs, results, and entities. |
| Presentation transport leakage | `BillingCursorPageState` owns raw map rows and parses pagination response keys. Several billing widgets read response keys directly. | Transport parsing belongs in data models/data sources. Presentation consumes typed state only. |
| Dialog orchestration | `billing_dialogs.dart` owns form controllers, validation, mapping, and flow decisions for several operations. | Each substantial form/action flow gets a dedicated presentation controller or state object; widgets render state and emit intent. |
| Existing typed foundation | Billing entities and data models already exist for accounts, plans, subscriptions, invoices, payments, credits, refunds, entitlements, and trial eligibility, but they are not consistently used end-to-end. | Reuse and complete the correct models; do not create a second representation of the same business concept. |
| Reporting lifecycle | `BillingReportsController` and the report route are already separate. | Preserve that boundary. Reports remain an independent workflow. |

The rebuild must not assume that every existing entity is complete. Each model is to be checked against the actual API response contract before it is promoted as the presentation contract.

## 4. Non-negotiable business and financial invariants

These rules are acceptance criteria, not implementation preferences.

### Money and currencies

- Amounts used for calculations and payment submission remain integer minor units. No floating-point conversion for money.
- Currency and its decimal precision travel with each invoice/payment. Never format an invoice using the billing account's default currency when the invoice has its own currency.
- Statements remain separated by currency. Do not produce a synthetic grand total across unlike currencies.
- Keep the existing exact-decimal parsing behavior and verify it with targeted unit tests.

### Invoice payment

- The API's `can_submit_payment` and `available_to_submit_minor` values are authoritative. The app must not infer eligibility from status or recompute the allowed amount from displayed totals.
- A submitted payment request remains pending review until the server confirms its review outcome. It is not a paid invoice.
- Proof attachment is required only when the selected server-provided payment method requires proof.
- Retain the API idempotency contract. Prevent duplicate submission from repeated taps and preserve the exact server success message.
- A successful payment request must refresh the invoice and payment information without silently masking a refresh failure.

### Subscription lifecycle and entitlement state

- Trial eligibility, trial policy snapshots, renewal/period dates, cancellation eligibility, entitlement mode, and usage/quota snapshots come from the server.
- Use server-provided time and lifecycle values for cancellation decisions. Flutter may present them; it must not invent a competing policy engine.
- Distinguish feature availability from quota. Display the server's entitlement snapshot faithfully.
- Keep subscription events and usage history scoped to the selected subscription.

### Context isolation and failure handling

- Every request is bound to the selected Network and Billing Account context. A response from a previous selection must never overwrite the new selection.
- Account changes invalidate account-bound collection, details, payment-method, and statement state.
- Loading, refresh, pagination, error, empty, and mutation states must be explicit and deterministic. No stale data should be presented as current after a failed scope transition.
- Keep the existing Network Workspace and NETWORK_OWNER access boundary.

## 5. Target information architecture

The workspace retains five task-oriented destinations. This preserves useful existing capabilities while changing the hierarchy and experience:

### Overview

A deliberate financial command surface, not a dashboard made of many equal cards.

- A dominant current-subscription area: plan, state, renewal/trial information, and one context-aware primary action.
- A clearly prioritized amount-due area when an actionable invoice exists; hide payment actions when the server says submission is unavailable.
- A compact entitlement/usage view that answers what is included and what is being consumed.
- A short recent-financial-activity stream with direct navigation to the full records.
- Account context is visible, but must not compete visually with the subscription and due-invoice priorities.

### Subscription

- Current subscription lifecycle and next important date.
- Plan catalogue and price-cycle comparison with a clear recommended/selected state only when the server supplies that meaning.
- Trial eligibility and policy explanation.
- Entitlements and quota usage.
- Subscription activity timeline.
- Contextual purchase, cancellation, or management actions. Every action reflects current server state.

### Invoices

- Searchable/filterable invoice history with status, amount, currency, due date, and actionable state.
- Invoice details with line items, subtotal, discount, tax, total, payments, credits, refunds, and balance.
- Payment submission is a focused flow with the available amount, payment-method requirements, proof upload where applicable, clear review expectations, and duplicate-submission protection.

### Financial Activity

- Statement grouped by currency.
- Unified chronology for payments, credit notes, and refunds, with explicit type/status.
- Each record opens a clear detail view.
- Never flatten the statement into incomparable currency totals.

### Billing Account

- Legal identity and tax data.
- Billing address and payment terms.
- Default currency.
- Billing contacts and their invoice-delivery roles.

**Reports** remain a distinct route and controller. The Billing Center may expose the report entry point, but must not make the report workflow dependent on the workspace controller's lifecycle.

## 6. Target architecture

Keep GetX and the repository's established Clean Architecture boundaries.

### Data layer

- Remote data sources own endpoint invocation and transport request construction.
- Data models own JSON parsing, validation of response shape, and conversion to domain entities.
- Pagination envelopes and cursor extraction are parsed here, not in presentation state.
- Map/JSON objects are allowed at the transport boundary only.
- Preserve API response messages and convert failures to the established `AppException` contract.

### Domain layer

- Entities describe stable business concepts.
- Typed query objects represent filters, search, date ranges, and cursor requests.
- Typed page results represent rows plus cursor metadata.
- Repositories expose domain entities/results, not `BillingPayload`, HTTP maps, or API-shaped maps.
- Use cases are cohesive by capability: accounts/contacts, catalogue/pricing, subscriptions/trials, entitlements/usage, invoices, payments, and financial activity.
- Business rules that are truly client-side (for example exact decimal input parsing) belong in domain services; server-owned policy does not get recreated here.

### Presentation layer

- Controllers own state and orchestration for one cohesive workflow.
- A workspace coordinator may coordinate selected account, tab/navigation, and child workflow refreshes; it must not absorb all domain state.
- Subscription, invoice/payment, financial activity, and billing-account state must be independently understandable and testable.
- Form controllers own form state, field validation, and the creation of typed commands. Dialogs/sheets render state and report user intent only.
- Widgets remain declarative and presentation-only. No API-key lookups, raw map decoding, money rules, lifecycle decisions, request orchestration, or mutable form state inside widgets.
- Avoid a controller per small widget. Split by lifecycle and use-case cohesion, not by visual fragments.
- Use the existing design system, GetX bindings, app exception handling, shared state views, and mutation lifecycle conventions.

### Dependency direction

`presentation -> domain <- data`

Data implements domain repositories. Presentation never imports data models or data sources. No transport type crosses into domain or presentation.

## 7. Visual and interaction design principles

The visual direction is a premium B2B finance product with a distinct NetSales identity.

- Establish a strong typographic and spatial hierarchy: one dominant focal region, a secondary decision region, then supporting information.
- Use layered surfaces and controlled depth rather than repeating the same bordered card for every data group.
- Use the brand emerald intentionally for state/action emphasis, supported by calm neutral surfaces and strong semantic contrast.
- Make status, renewal timing, amount due, usage pressure, and next action scannable at a glance.
- Use progressive disclosure for detailed policy, invoice line-items, and financial metadata.
- Prefer meaningful timelines, comparison layouts, currency-aware amounts, usage meters, and contextual action groups over generic icon grids.
- Design each section responsively: wide screens can use balanced split regions; narrow screens must preserve hierarchy and action priority without horizontal overflow.
- Respect RTL at the layout and semantic-navigation level; isolate numeric identifiers, amounts, and dates with appropriate text direction.
- Light and dark themes must have intentional surface contrast. Do not use fixed color literals where semantic theme tokens exist.
- Motion should communicate transitions and state changes, not decorate every element. Respect reduced-motion/accessibility settings where available.
- Every screen must include designed loading, refreshing, empty, error, disabled, submitting, and success/recovery states.

## 8. Execution sequence and PR boundaries

Each phase is delivered on a new branch from the latest `main`, with one focused PR. No phase is merged without review/approval.

| Phase | Deliverable | Exit gate |
|---|---|---|
| 0. Architecture and contract baseline | This blueprint, endpoint/response inventory, current behavior matrix, and acceptance scenarios. | No unverified API assumptions; all existing business invariants and routes are catalogued. |
| 1. Typed domain/data foundation | Typed queries, typed cursor pages, completed models/mappers, focused repository contracts and use cases. | Domain/presentation contain no generic payload or transport maps for migrated capabilities; model contract tests pass. |
| 2. Presentation state boundaries | Cohesive workflow controllers, typed states, form-flow state, account/network scope isolation. | No stale cross-account responses; deterministic refresh/pagination/mutation behavior; no orchestration in widgets. |
| 3. Billing Center shell and design system composition | New responsive workspace composition and interaction hierarchy. | RTL/LTR and light/dark verified at target widths; loading/error/empty states designed. |
| 4. Subscription vertical slice | Overview subscription state, plan selection, trial, entitlements, usage, lifecycle timeline. | Server-owned lifecycle and entitlement scenarios pass. |
| 5. Invoice and payment vertical slice | Invoice history/details and payment submission flow. | Currency/minor-unit/idempotency/proof/review invariants pass. |
| 6. Financial activity and account vertical slice | Statement, payments, credit notes, refunds, contacts, account profile. | Multi-currency statement and account mutation scenarios pass. |
| 7. Reports integration and removal of legacy paths | Existing independent reports workflow integrated visually; obsolete billing implementation removed. | No duplicate pathways or dead compatibility layers remain. |

The phases may be combined only when changes share one coherent migration boundary. They must not be combined merely to reduce PR count.

## 9. Verification strategy

Run only checks relevant to the files changed in each PR.

- Unit tests for model mapping, typed queries/pages, amount parsing, lifecycle presentation policy, and repository behavior.
- Controller tests for refresh races, account/network changes, cursor loops, duplicate actions, and mutation recovery.
- Widget tests for the changed workflow's real interactions, not only constructor snapshots.
- Targeted analyzer/formatter and billing-specific tests for the changed paths.
- Responsive checks at 320, 375, 768, 1024, and 1440 logical pixels where applicable.
- RTL/LTR, light/dark, keyboard insets, accessibility labels/contrast, and loading/error/empty states.
- Review the final diff for domain/presentation maps, widgets with business logic, duplicate state owners, unused legacy flows, and unrelated-file changes.

Do not run unrelated application tests just to increase test count. Do not claim local Flutter execution unless the Flutter toolchain actually ran. CI status must be reported from the PR's checks, not assumed.

## 10. Phase 0 decisions

1. The mobile Billing Center is for the Network Workspace and Network Owner only.
2. Laravel remains the source of truth for billing policy and financial eligibility.
3. Existing API contracts are preserved unless a specific response/contract defect is demonstrated with source evidence and a targeted backend test.
4. Existing domain entities/models are audited and completed, not blindly duplicated.
5. Billing reports remain independently scoped and disposed.
6. The current five user-facing destinations remain the initial IA; their composition and interaction model are rebuilt.
7. Implementation starts with typed domain/data contracts and a vertical slice, not visual polish on top of the current generic-map architecture.
