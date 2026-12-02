# frozen_string_literal: true

RSpec.describe DeleteService do
  subject(:service) { service_class.new(serial_number:) }

  let(:service_class) { Books::GenericDeleteService }
  let(:serial_number) { attributes_for(:book)[:serial_number] }
  let(:record) { instance_double(Book) }
  let(:model) { class_double(Book) }

  before do
    stub_const("Books::GenericDeleteService", Class.new(described_class))
    allow(service).to receive(:model).and_return(model)
    allow(model).to receive(:find_by!).with(serial_number:).and_return(record)
    allow(record).to receive(:destroy!)
  end

  it "destroys the record with destroy!" do
    service.call

    expect(record).to have_received(:destroy!)
  end

  context "when destroy! raises" do
    before { allow(record).to receive(:destroy!).and_raise(ActiveRecord::RecordNotDestroyed) }

    it "raises that exception from call" do
      expect { service.call }.to raise_error(ActiveRecord::RecordNotDestroyed)
    end
  end
end
