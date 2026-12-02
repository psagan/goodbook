# frozen_string_literal: true

RSpec.describe Books::DeleteService do
  subject(:service) { described_class.new(serial_number:) }

  let(:serial_number) { attributes_for(:book)[:serial_number] }
  let(:record) { instance_double(Book) }
  let(:model) { class_double(Book) }

  before do
    allow(service).to receive(:model).and_return(model)
    allow(model).to receive(:find_by!).with(serial_number:).and_return(record)
    allow(record).to receive(:destroy!)
  end

  it "destroys the record with destroy!" do
    service.call

    expect(record).to have_received(:destroy!)
  end
end
