# frozen_string_literal: true

RSpec.shared_examples "fetch service" do |model_class|
  let(:factory_name) { model_class.model_name.param_key.to_sym }

  it "resolves #{model_class} from the service namespace" do
    expect(described_class.model_class).to eq(model_class)
  end

  it "returns every #{model_class}" do
    record = create(factory_name)

    expect(described_class.call).to contain_exactly(record)
  end
end
