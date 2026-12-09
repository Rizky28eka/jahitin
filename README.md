<div align="right">

**English** · [Bahasa Indonesia](README.id.md)

</div>

# Jahitin: orders, measurements and tailor wages in one app

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](#tech-stack)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)](#tech-stack)
[![Go](https://img.shields.io/badge/Go-00ADD8?style=flat-square&logo=go&logoColor=white)](#tech-stack)
[![WhatsApp](https://img.shields.io/badge/WhatsApp-25D366?style=flat-square&logo=whatsapp&logoColor=white)](#tech-stack)

Jahitin manages one tailoring or garment business: customer measurements, orders per model, production stages, fitting schedules, fabric and accessory stock, per-piece wages, and deposits and final payments. The owner records a customer and their measurements, creates an order from the chosen model and collects a deposit. The system creates a task per stage (cut, sew, finish), reserves fabric and accessories, schedules fittings, then computes tailor wages from completed tasks. The final payment is recorded at collection.

**Product form:** an Android app for the owner and tailors that works offline, with a sync service (PocketBase) on the business's own server.

## Table of contents

- [Background](#background)
- [Roles and permissions](#roles-and-permissions)
- [Features](#features)
- [Benefits](#benefits)
- [Design reference](#design-reference)
- [Architecture](#architecture)
- [Tech stack](#tech-stack)
- [Data model](#data-model)
- [Key flows](#key-flows)
- [Security and reliability](#security-and-reliability)
- [Testing](#testing)
- [Development phases](#development-phases)
- [Customization](#customization)
- [Status](#status)
- [Getting started](#getting-started)
- [Author](#author)

## Background

Customer measurements are written in a notebook or a chat and lost when the customer returns. Orders are scattered, production stages are known only by asking, fittings clash, fabric runs out unnoticed, tailor wages are computed by hand and often disputed, and deposits mix with daily money.

Tailors work on the move and often without a computer, but nearly all have an Android phone. Stored measurements make returning customers easy to serve again, and recorded per-piece wages reduce disputes.

## Roles and permissions

One client per installation, not multi-tenant: one tailoring business owns an installation. Roles are access control inside that one business, enforced on the server by PocketBase's access rules. Hiding a screen in the app is never the control.

| Role | Who | Can | Cannot |
| --- | --- | --- | --- |
| **Owner** | The business owner | Everything: models and prices, wage rates, stages, fabric and stock, deposit and cancellation rules, tailors, advances, wage periods, reports, backups, settings | Edit or delete the audit log, or edit a wage period that is already paid (a correction is a new adjustment) |
| **Cashier / admin** | Counter or office staff | Register customers and measurements, create and edit orders, take deposits and final payments, schedule fittings, message customers, see order status and stock, see reports without wage data | Change prices, wage rates or rules, see tailors' wages and advances, cancel an order after cutting without the owner |
| **Tailor** | Cutter, sewer or finisher | See and update only their own tasks, mark a stage done, record actual fabric used at cutting, see the measurements and notes on their worksheet, see their own wage summary and slips | See other tailors' tasks or wages, see customer phone numbers or payments, change an order, skip or reopen a stage |

Sensitive actions (a model change after cutting, a cancellation after cutting, a price override, a wage adjustment, a stock correction above a set value) need the owner and are written to the audit log with who, what, why and when.

## Features

**Customers and measurements**
- Named measurement profiles (for example "shirt", "kebaya") with a measuring date and values in centimetres, with a sketch that shows which measurement is which, so a tailor and a cashier mean the same thing.
- Measurement version history: old measurements are not overwritten, so an old order still points to the measurements at the time it was made, and a customer who gained or lost weight gets a new version.
- Measurements can be copied to a new order and adjusted for that order only, with the change shown beside the profile.
- Special notes (sloping shoulder, longer left arm) appear on the tailor's worksheet and carry over to new orders for the same customer.
- Customer contact is optional beyond a name and a phone number, and a phone number is used only to message about their own orders.

**Orders and models**
- One order may hold several items, each from one model in the gallery or a custom request with reference photos.
- A base price per model plus extras (embroidery, lining, large size, rush) and discounts, with the total and the minimum deposit shown before confirming.
- Bulk uniform orders: one model, a table of sizes per person (name, size, quantity), a quantity per size, and one stage list per size group; late additions after cutting are refused or become a new order.
- A model change after the cutting stage is refused or charged according to the owner's chosen rule.
- A promised ready date computed from the stage lead times and the current workload, which the owner can move; changing it records a reason, and the customer is told.

**Production stages**
- Fixed stages: cut, sew, finish, ready for collection; each stage is assigned to one tailor, and an order can have different tailors per stage.
- The tailor opens a task (or scans the order's code) and taps done; the time is recorded. Two devices cannot complete the same task twice.
- A stage cannot be skipped; sending a stage back (a revision) requires a reason and appears in the history.
- A deadline per order with a warning when a tailor's load exceeds the daily capacity, and a late list for the owner.
- A defect found at finishing can return the item to sewing without losing the wage already earned for the first pass, and the repeated work follows the owner's wage rule.

**Fitting schedule**
- Fitting slots per day with a fixed duration and a limit per slot; the system stops double booking.
- Reminders to the customer over WhatsApp; the customer may change the time up to a cut-off; a no-show is recorded and the slot can be reused.
- A fitting result (fits, fix) becomes a revision task that adds a stage without changing wages already paid, and it can reschedule a second fitting.

**Fabric and accessory stock**
- Fabric stock in metres per roll or cut piece, with a minimum level and a supplier; accessories (zips, buttons, thread) in units.
- Usage per item is computed from the standard per model and size, then corrected with the actual usage the tailor records at cutting, so the standard improves over time.
- Fabric is reserved when an order is confirmed; if short, the order is marked awaiting materials and the shortfall goes to a purchase list. Two orders cannot reserve the same last metres.
- Customer-supplied fabric is recorded separately, with its measured length and condition, and does not enter the business's stock.
- Remnants above a configured length can be kept as stock instead of written off.

**Tailor wages**
- A rate per piece per item type and per stage, with special rates per tailor, and a rate that applies for bulk orders.
- Wages are computed from tasks done in the period; a task returned for a defect can be deducted by the owner's rule, with the reason on the slip.
- A weekly or fortnightly summary, tailor advances deducted from the payout, and a shareable slip (image or text) the tailor can check.
- Completed tasks are locked once the period is paid; a correction is recorded as an adjustment in the next period, with a reason.
- A tailor sees only their own wages, task by task, so a dispute can be settled from the list instead of from memory.

**Payment and gallery**
- A minimum deposit percentage, final payment at collection, and cash or transfer payments recorded manually or through an adapter; a collected order with an unpaid balance is flagged.
- Cancellation after cutting: the deposit is not fully refunded, per the owner's policy, and the refund calculation is shown before confirming.
- A model gallery with photos, base price and fabric needs; a model can be hidden without deleting history.
- Reports: revenue, late orders, fabric usage and waste, wages per tailor, deposits held and customer receivables.

**Administration**
- Roles and tailors can be added or deactivated; a deactivated tailor keeps their history but cannot sign in.
- Export of customers, orders and wages to CSV, and a daily backup with a documented restore.
- An append-only audit log filtered by user, action and date.

## Benefits

**For the owner:** measurements are not lost, stages and workload are visible, fabric is controlled and wages are computed fairly and can be explained.

**For tailors:** a clear worksheet, a wage record they can check, and fewer arguments at payday.

**For customers:** the order is recognised without re-measuring, fitting schedules are clear and completion estimates can be trusted.

## Design reference

Follows `../../refrensi-design/web/landing-gauchere-fashion.png`. What the image shows: a plain white background with black-and-white photos, a giant brand headline in dense bold letters, a small all-caps text menu (COLLECTIONS, ABOUT, SEARCH, CART), a "NEW ARRIVALS" section with a "SEE ALL" link with an arrow, and a collage of sharp-cornered photos with no shadows. Used for Jahitin: the model gallery takes the photo-collage layout and the editorial bold headline, a black-and-white palette with a single accent colour for stage status, and text links with arrows for actions. The tailor's work screens are denser and larger for legibility and do not copy the display typography.

## Architecture

```mermaid
flowchart LR
    A["Flutter app<br/>owner, cashier, tailors"] --> B["Local SQLite"] -- "sync" --> C["PocketBase (Go)"]
    C --> D[("SQLite")]
    C --> E["File storage"]
    C -. "adapters" .-> F["WhatsApp, payment"]
```

## Tech stack

Users have mid-range Android phones in a workshop with unreliable signal, and the data is small. The business is small, so the server must be cheap and easy to restore.

| Layer | Technology | Why |
| --- | --- | --- |
| App | Flutter (Android) with local SQLite | Records stages and measurements without signal, then syncs when connected. |
| Backend | PocketBase (Go, SQLite) | One binary with auth, API, access rules and file storage; light on a small VPS and easy to back up. |
| Database | PocketBase's built-in SQLite, one per client | Enough for one business; not multi-tenant. |
| Sync | A local change queue with per-stage conflict resolution | Two devices do not overwrite the same task. |
| Files | PocketBase file storage | Model photos and order reference photos. |
| Integration | WhatsApp and payment through adapters | Can be switched off by configuration. |
| Quality | flutter analyze and flutter test | One command, run in CI. |

## Data model

User, Customer, MeasurementProfile, MeasurementVersion, Model, Order, OrderItem, BulkSizeRow, Stage, Task, Tailor, WageRate, WagePeriod, WageAdjustment, Advance, FittingSlot, Fabric, Accessory, StockMovement, Reservation, Payment, SyncOperation, AuditLog.

## Key flows

- **Order:** `awaiting deposit`, `confirmed`, `cut`, `sewn`, `finished`, `fitting` (if any), `ready for collection`, `paid and collected`. Branches: `revision` from fitting back to sewing, `awaiting materials`, `cancelled` (deposit policy) and `late` (warning).
- **Task:** `assigned`, `in progress`, `done`; completing a task creates a wage record and a stock usage correction, and every status change goes into the audit log.
- **Sync:** a change is queued on the device with a unique id, sent when connected and acknowledged; a duplicate is ignored, and two devices changing the same task are resolved by the rule of the stage (first completion wins, the other is flagged for review).
- **Wage period:** `open`, `computed`, `paid` and then locked; later corrections go into the next period as adjustments.
- **Fitting:** `scheduled`, `done` with a result, or `no-show`; a result of "fix" creates a revision task.
- **Reservation:** fabric is `reserved` at confirmation, `consumed` at cutting with the actual usage, and `released` on cancellation.

## Security and reliability

- Access rights per role are checked on the server; a tailor sees only their own tasks and wages.
- Measurement and contact data is limited to the roles that need it.
- Money is stored as integer rupiah, never floating point.
- The audit log is append-only; a paid wage period and recorded payments are corrected only by new entries.
- Daily backup of the SQLite file to encrypted storage, with a restore test.
- The app is safe if disconnected mid-sync: changes are resent idempotently, and a task is never lost when the app closes.
- A lost or replaced phone loses access when the owner deactivates its user.

## Testing

- Unit tests for wage calculation (rates, deductions, advances, adjustments), fabric usage and deposits.
- Sync-conflict tests with two devices on the same task, and a duplicate upload.
- Offline tests: hours of work without signal, then sync.
- A concurrency test for reserving the last fabric.
- The order flow to full payment including fitting revisions and cancellation after cutting.
- Permission tests for every role against every collection and rule.
- Restore from backup.

## Development phases

1. Customers, measurements, the model gallery and orders with deposit.
2. Production stages, tailor tasks and fabric stock.
3. Fitting schedule, per-piece wages, advances and slips.
4. Bulk uniform orders, reports and automatic reminders.

## Customization

Business name, logo and colours; the model list and prices; stages; wage rates; the deposit percentage; model-change and cancellation rules; fitting slots and cut-off; reminder timing; and message templates, all through configuration.

## Status

The project skeleton is installed: a Flutter Android app (`app/`) with a passing starter test and CI, and a `pocketbase/` folder reserved for migrations and hooks. Features are not implemented yet.

Not verified: the app has not been built into an APK or run on a phone or emulator, and PocketBase is not installed or configured in this repository, so no collection, access rule or sync has been tried.

## Getting started

### Requirements

- Flutter 3.44+ (Dart 3.12+)
- PocketBase is needed later, not for the skeleton (download the binary from the project's release page)

### 1. App

```bash
cd app
flutter pub get
flutter run                  # needs an Android emulator or device
```

### 2. Server (later)

```bash
cd pocketbase
./pocketbase serve           # after placing the PocketBase binary in this folder (not tested yet)
```

### Tests

```bash
cd app && flutter analyze && flutter test
```

### Deployment

Run PocketBase on the business's VPS behind a reverse proxy and build the Android release with `flutter build apk`. Containerisation is done by hand on the VPS and is not part of this repository.

## Author

**Rizky Eka Haryadi**  
[GitHub](https://github.com/Rizky28eka) · [LinkedIn](https://www.linkedin.com/in/rizky28eka/) · [Portfolio](https://heyeka.io)
