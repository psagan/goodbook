# frozen_string_literal: true

RSpec.describe FetchService do
  subject(:service) { service_class.new(**args) }

  let(:service_class) { Books::GenericFetchService }
  let(:args) { {} }
  let(:model) { class_double(Book) }
  let(:records) { instance_double(ActiveRecord::Relation) }

  before do
    stub_const("Books::GenericFetchService", Class.new(described_class))
    allow(service).to receive(:model).and_return(model)
    allow(model).to receive(:all).and_return(records)
  end

  it "returns all records" do
    expect(service.call).to eq(records)
  end

  context "when selects names a private method" do
    let(:args) { { selects: :borrowed } }
    let(:selected) { instance_double(ActiveRecord::Relation) }

    before do
      service_class.class_eval do
        private

        def select_borrowed
          @query = query.where(borrowed: true)
        end
      end
      allow(records).to receive(:where).with(borrowed: true).and_return(selected)
    end

    it "applies that select" do
      expect(service.call).to eq(selected)
    end
  end

  context "when selects names a missing method" do
    let(:args) { { selects: :missing } }

    it "returns all records" do
      expect(service.call).to eq(records)
    end
  end

  context "when an identifier is given" do
    let(:args) { { identifier: "000123" } }
    let(:record) { instance_double(Book) }

    before { allow(records).to receive(:find_by!).and_return(record) }

    it "finds one record by id" do
      service.call

      expect(records).to have_received(:find_by!).with(id: "000123")
    end

    context "when find_by! raises" do
      before { allow(records).to receive(:find_by!).and_raise(ActiveRecord::RecordNotFound) }

      it "raises that exception from call" do
        expect { service.call }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
