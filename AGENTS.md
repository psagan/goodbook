# Hard Rules
- never commit the code - only human can do it
- code must meet SOLID rules
- code must meet DRY rules (single source of truth)
- code must be clean and easily understendable by human (developer's friendly) - so you must use best community practices: Sandi Metz 
- before finishing (and before human commit) verify with brakeman and RuboCop; run `bundle exec rubocop -A` then `bundle exec rubocop` so autocorrectable style issues are fixed and the tree is clean

## Updating README.md
- if providing new endpoint - please update readme with curl example in 'Quick start and manual testing' division.

## Business Logic
- we keep models and controllers thin
- business logic is in app/services

## Queries
- do not introduce N+1 queries; load related rows with includes or a join
- a boolean method ends with `?`
- a list-only value that comes from another table is selected in the fetch service; the serializer adds it only for that action

## Testing
- we use RSpec for tests
- always write tests for writte code

## Public API 
- this project exposes public, json API
- the JSON shape of a record lives in an active_model_serializers serializer, not in the controller
- use the attributes adapter, so one record stays a flat object
- a paginated collection is `{ data, links, meta }`; `data` holds the flat records. `links` has `first`, `last`, `prev`, and `next` (`null` when that page does not apply). `meta` has `current_page`, `items_per_page`, `total_count`, and `total_pages`. Query params are `page` and `items` (default 20, max 100). A page past the end returns 416
- erros in API are handled by exceptions based flow
- we properly test each endpoint

## Solutions used
### Database
- postgresql
- strong data integrity based on db level checks like proper indices

### Jobs
- solid queue
- all jobs must be indepondent 
