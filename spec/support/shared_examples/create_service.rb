# frozen_string_literal: true

RSpec.shared_examples "create service" do |model_class|
  subject(:service) { described_class.new(params:) }

  let(:params) { attributes_for(model_class.model_name.param_key) }
  let(:model) { class_double(model_class) }

  it "resolves #{model_class} from the service namespace" do
    expect(described_class.model_class).to eq(model_class)
  end

  describe "#call" do
    before do
      allow(service).to receive(:model).and_return(model)
      allow(model).to receive(:create!)
    end

    it "creates the record with create!" do
      allow(service).to receive(:custom_payload).and_return(params)

      service.call

      expect(service).to have_received(:custom_payload)
      expect(model).to have_received(:create!).with(params)
    end
  end
end
