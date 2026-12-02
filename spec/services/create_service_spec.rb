# frozen_string_literal: true

RSpec.describe CreateService do
  subject(:create_record) { service_class.call(params:) }

  let(:service_class) { Books::GenericCreateService }
  let(:params) { { serial_number: "000321", title: "Dune", author: "Frank Herbert" } }

  before { stub_const("Books::GenericCreateService", Class.new(described_class)) }

  it "persists the model inferred from the namespace" do
    expect { create_record }.to change(Book, :count).by(1)
  end

  it "returns the created record" do
    expect(create_record).to have_attributes(params)
  end
end
