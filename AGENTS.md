# Hard Rules
- code must meet SOLID rules
- code must meet DRY rules (single source of truth)
- code must be clean and easily understendable by human (developer's friendly) - so you must use best community practices: Sandi Metz 

## Business Logic
- we keep models and controllers thin
- business logic is in app/services

## Testing
- we use RSpec for tests
- always write tests for writte code

## external API 
- this project exposes public, json API
- erros in API are handled by exceptions based flow
- we properly test each endpoint