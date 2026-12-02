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
- each example checks one behavior (one assertion concern); split tests instead of bundling multiple expectations
- extract shared example groups to `spec/support/shared_examples/` when the same behavior is repeated across models (e.g. a shared concern); keep model-specific specs local — do not force shared examples without real duplication
- shared examples take only what must differ (e.g. attribute name); infer factory from `described_class` when possible; fixed example values stay inside the shared example, not caller params
- in specs, rely on FactoryBot defaults and traits for associations; override associations only when the scenario requires explicit control (e.g. DB constraints), not out of habit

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
