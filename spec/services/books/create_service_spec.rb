# frozen_string_literal: true

RSpec.describe Books::CreateService do
  subject(:create_book) { described_class.call(params:) }

  let(:params) { { serial_number: "000123", title: "Dune", author: "Frank Herbert" } }

  it "creates and returns the book" do
    expect(create_book).to be_persisted.and have_attributes(params)
  end

  it "raises the model validation error" do
    service = described_class.new(params:)
    model = class_double(Book)
    allow(service).to receive(:model).and_return(model)
    allow(model).to receive(:create!).and_raise(ActiveRecord::RecordInvalid)

    expect { service.call }.to raise_error(ActiveRecord::RecordInvalid)
  end
end
