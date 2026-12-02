# Hard Rules for RSpec
- each example checks one behavior (one assertion concern); split tests instead of bundling multiple expectations
- extract shared example groups to `spec/support/shared_examples/` when the same behavior is repeated across models (e.g. a shared concern); keep model-specific specs local — do not force shared examples without real duplication
- shared examples take only what must differ (e.g. attribute name); infer factory from `described_class` when possible; fixed example values stay inside the shared example, not caller params
- in specs, rely on FactoryBot defaults and traits for associations; override associations only when the scenario requires explicit control (e.g. DB constraints), not out of habit
- in a request spec, when an example group checks a validation error and the record is not persisted, add `include_examples "does not persiste the book"` instead of rewriting that example
- the model spec describes every validation rule and its message
- a service spec expects the model command (`create!` or `destroy!`) to have been called; it does not repeat model validation messages
- an abstract service spec also stubs that command to raise and expects `.call` to raise the same exception
- a request spec uses real records for the success path and checks status plus JSON shape for one failure; when the model spec already owns that rule, the request may stub the service
