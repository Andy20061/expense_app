Expense Claims — Student Society Budget Manager
-
  It is a simple web app for CUHK student societies to track event expenses and manage their budget — without messy spreadsheets or lost receipts. This app is built with Ruby on Rails

## Final Membership

| Student ID | Name |
|---|---|
| 1155234924 | HUANG TSZ HIN |

*(Solo project. All design, implementation, testing, and deployment by the above.)*

---

## Topic

A **multi-tenant SaaS expense-claim and budget-management platform** for CUHK student societies.

Each society is an isolated tenant with its own members, claims, and budget. Members submit expense claims; officers review and approve or reject them; the society budget is adjusted automatically. The platform replaces the spreadsheets-and-chat-messages workflow currently used by most societies, which suffers from lost receipts, accidental double-deductions, and undetected budget overruns.

**Target users:** CUHK student societies — specifically their **members** (who pay out-of-pocket) and **officers** (who manage the budget).

---

## Implemented Features

### Authentication and Roles
- Email/password sign-in with `has_secure_password` (bcrypt hashing)
- Two roles enforced server-side: **member** and **officer**
- Session carried by a signed, encrypted cookie; logout clears the session

### Claim Lifecycle
- Four states: `submitted`, `approved`, `rejected`, `revised`
- **Members** can:
  - Submit a new claim (title, positive amount, receipt reference)
  - Revise their own **rejected** claims
  - View all claims in their own society
- **Officers** can:
  - Approve or reject submitted/revised claims
  - View the society budget and approved total
- **Approved claims are locked** — no field can be edited once approved

### Business Rules (all server-enforced)
- **No self-approval:** an officer cannot approve their own claim
- **Budget deducts exactly once:** approval decrements the budget via a guarded `after_update` callback; re-approval is blocked by the state machine
- **Budget cannot go negative:** three layers of defence — model validation, callback, and a database `CHECK (budget >= 0)` constraint
- **Tenant isolation:** every claim lookup goes through `scoped_claims` (`Claim.where(society_id: current_user.society_id)`); a member of Society A requesting Society B's claim gets **404 Not Found** (not 403 — to avoid leaking existence)

### Listing and Filtering
- Claim list scoped to the current society
- Filter by state and keyword (title search)

### Testing and CI
- **RSpec** unit and request specs — **89.74% line coverage** (SimpleCov gate at 80%)
- **Cucumber** acceptance tests — 3 scenarios, 26 steps, all passing
- **GitHub Actions** runs `db:test:prepare → rspec → cucumber` on every push and pull request

---

## Known Limitations

| Limitation | Detail |
|---|---|
| **Receipts are text references, not file uploads** | The receipt field is a string (e.g. a reference number). ActiveStorage would be the natural upgrade. |
| **No concurrency lock on budget updates** | Approval uses a model callback, not a `SELECT … FOR UPDATE`. Under simultaneous approvals, two officers could theoretically read the same budget. A `Claim.transaction` with `Organization.lock` would close this gap. |
| **Roles are seeded, not UI-managed** | There is no "promote to officer" flow. Roles are set in `db/seeds.rb`. |
| **Demo data resets on every deploy** | `db/seeds.rb` calls `delete_all` first, keeping demo accounts predictable across redeploys. Production is a demo, not a durable store. |
| **Single-society membership** | Each user belongs to exactly one society (via `users.society_id`). Multi-society membership would require a `memberships` join table. |
| **No pagination** | The claim list loads all rows for a society. Fine for demo scale; would need `paginate` at real scale. |

---

## Runtime Versions

| Component | Version |
|---|---|
| Ruby | 3.3.8 |
| Rails | 8.0.x |
| SQLite3 (dev/test) | 2.x |
| PostgreSQL (production) | 16 |
| RSpec | 7.x |
| Cucumber | 9.x |
| SimpleCov | 0.22.x |
| Node (for asset pipeline, if required) | 18+ |

Pin Ruby via `.ruby-version` (already committed). The CI workflow uses `ruby/setup-ruby@v1` which reads this file.

---

## Demo Video
- https://www.youtube.com/watch?v=OHIJYBQClxU
---
## Setup

### Prerequisites
- Ruby 3.3.x (`ruby -v`)
- Rails 8.0.x (`rails -v`)
- SQLite dev libraries: `sudo apt install libsqlite3-dev build-essential`
- Git

### Install

```bash
git clone https://github.com/Andy20061/Expense_app.git
cd Expense_app
bundle install

---


