# frozen_string_literal: true

RSpec.shared_examples "delete service" do |model_class|
  subject(:service) { described_class.new(identifier:) }

  let(:identifier) { attributes_for(model_class.model_name.param_key)[:serial_number] }
  let(:record) { instance_double(model_class) }
  let(:model) { class_double(model_class) }

  it "resolves #{model_class} from the service namespace" do
    expect(described_class.model_class).to eq(model_class)
  end

  describe "#call" do
    before do
      allow(service).to receive(:model).and_return(model)
      allow(model).to receive(:find_by!).with(serial_number: identifier).and_return(record)
      allow(record).to receive(:destroy!)
    end

    it "destroys the record with destroy!" do
      service.call

      expect(record).to have_received(:destroy!)
    end
  end
end
