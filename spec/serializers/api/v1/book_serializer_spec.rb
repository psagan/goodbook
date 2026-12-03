# frozen_string_literal: true

RSpec.describe Api::V1::BookSerializer do
  subject(:payload) { described_class.new(book).as_json }

  let(:book) { build(:book) }

  it "returns the public book fields" do
    expect(payload).to eq(
      serial_number: book.serial_number,
      title: book.title,
      author: book.author
    )
  end

  context "when borrowed is selected" do
    let(:borrowed) { false }

    before do
      allow(book).to receive(:has_attribute?).with(:borrowed).and_return(true)
      allow(book).to receive(:read_attribute_for_serialization).and_call_original
      allow(book).to receive(:read_attribute_for_serialization).with(:borrowed).and_return(borrowed)
    end

    it "adds borrowed as false when the book is available" do
      expect(payload).to include(borrowed: false)
    end

    context "when the book is on loan" do
      let(:borrowed) { true }

      it "adds borrowed as true" do
        expect(payload).to include(borrowed: true)
      end
    end
  end

  context "when a borrowings page is passed" do
    subject(:payload) { described_class.new(book, borrowings:).as_json }

    let(:borrowings) { instance_double(Api::V1::PaginatedCollection, as_json: { data: [] }) }

    it "adds that page" do
      expect(payload[:borrowings]).to eq(data: [])
    end
  end
end
