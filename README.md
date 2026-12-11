Expense Claims — Student Society Budget Manager
-
  It is a simple web app for CUHK student societies to track event expenses and manage their budget — without messy spreadsheets or lost receipts. This app is built with Ruby on Rails

Puropose
-

### Business Rules (all server-enforced)
- **No self-approval:** an officer cannot approve their own claim
- **Budget deducts exactly once:** approval decrements the budget via a guarded `after_update` callback; re-approval is blocked by the state machine
- **Budget cannot go negative:** three layers of defence — model validation, callback, and a database `CHECK (budget >= 0)` constraint
- **Tenant isolation:** every claim lookup goes through `scoped_claims` (`Claim.where(society_id: current_user.society_id)`); a member of Society A requesting Society B's claim gets **404 Not Found** (not 403 — to avoid leaking existence)
