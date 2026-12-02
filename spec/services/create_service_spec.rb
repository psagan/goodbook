# frozen_string_literal: true

RSpec.describe CreateService do
  subject(:service) { service_class.new(params:) }

  let(:service_class) { Books::GenericCreateService }
  let(:params) { { serial_number: "000321", title: "Dune", author: "Frank Herbert" } }
  let(:model) { class_double(Book) }

  before do
    stub_const("Books::GenericCreateService", Class.new(described_class))
    allow(service).to receive(:model).and_return(model)
    allow(model).to receive(:create!)
  end

  it "creates the record with create!" do
    service.call

    expect(model).to have_received(:create!).with(params)
  end

  context "when create! raises" do
    before { allow(model).to receive(:create!).and_raise(ActiveRecord::RecordInvalid) }

    it "raises that exception from call" do
      expect { service.call }.to raise_error(ActiveRecord::RecordInvalid)
    end
  end
end
