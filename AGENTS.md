# Hard Rules
- never commit the code - only human can do it
- code must meet SOLID rules
- code must meet DRY rules (single source of truth)
- code must be clean and easily understendable by human (developer's friendly) - so you must use best community practices: Sandi Metz 
- before finishing (and before human commit) verify with brakeman and RuboCop; run `bundle exec rubocop -A` then `bundle exec rubocop` so autocorrectable style issues are fixed and the tree is clean

## Business Logic
- we keep models and controllers thin
- business logic is in app/services

## Testing
- we use RSpec for tests
- always write tests for writte code

## Public API 
- this project exposes public, json API
- erros in API are handled by exceptions based flow
- we properly test each endpoint

## Solutions used
### Database
- postgresql
- strong data integrity based on db level checks like proper indices

### Jobs
- solid queue
- all jobs must be indepondent 
