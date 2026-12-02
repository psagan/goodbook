# RSpec
- each example checks one behavior (one assertion concern); split tests instead of bundling multiple expectations
- extract shared example groups to `spec/support/shared_examples/` when the same behavior is repeated across models (e.g. a shared concern); keep model-specific specs local — do not force shared examples without real duplication
- shared examples take only what must differ (e.g. attribute name); infer factory from `described_class` when possible; fixed example values stay inside the shared example, not caller params
- in specs, rely on FactoryBot defaults and traits for associations; override associations only when the scenario requires explicit control (e.g. DB constraints), not out of habit
- in a request spec, when an example group checks a validation error and the record is not persisted, add `include_examples "does not persiste the book"` instead of rewriting that example
- the model spec describes every validation rule and its message
- a service spec has a success case and one failure where `model.create!` is stubbed with `and_raise`; it does not repeat model validation messages
- a request spec has one real success and one real validation failure (status and JSON shape); it does not repeat every model rule and it does not stub the model
