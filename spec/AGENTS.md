# RSpec
- each example checks one behavior (one assertion concern); split tests instead of bundling multiple expectations
- extract shared example groups to `spec/support/shared_examples/` when the same behavior is repeated across models (e.g. a shared concern); keep model-specific specs local — do not force shared examples without real duplication
- shared examples take only what must differ (e.g. attribute name); infer factory from `described_class` when possible; fixed example values stay inside the shared example, not caller params
- in specs, rely on FactoryBot defaults and traits for associations; override associations only when the scenario requires explicit control (e.g. DB constraints), not out of habit
