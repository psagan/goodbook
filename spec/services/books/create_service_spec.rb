# frozen_string_literal: true

RSpec.describe Books::CreateService do
  subject(:service) { described_class.new(params:) }

  let(:params) { attributes_for(:book) }
  let(:model) { class_double(Book) }

  before do
    allow(service).to receive(:model).and_return(model)
    allow(model).to receive(:create!)
  end

  it "creates the record with create!" do
    service.call

    expect(model).to have_received(:create!).with(params)
  end
end
