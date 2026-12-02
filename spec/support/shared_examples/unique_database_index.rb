# frozen_string_literal: true

RSpec.shared_examples "a unique database index" do |attributes|
  it "rejects a duplicate #{attributes.keys.join(' and ')} in the database" do
    factory = described_class.model_name.param_key.to_sym
    shared = attributes.transform_values { |value| value.is_a?(Proc) ? instance_exec(&value) : value }

    create(factory, **shared)
    duplicate = build(factory, **shared)

    expect { duplicate.save(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
  end
end
