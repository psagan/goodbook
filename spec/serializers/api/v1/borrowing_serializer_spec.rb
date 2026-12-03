# frozen_string_literal: true

RSpec.describe Api::V1::BorrowingSerializer do
  subject(:payload) { described_class.new(borrowing).as_json }

  let(:reader) { build(:reader, card_number: "000456", name: "Ada Lovelace", email: "ada@example.com") }
  let(:borrowed_at) { Time.zone.parse("2026-11-01 10:00:00") }
  let(:borrowing) { build(:borrowing, reader:, borrowed_at:, returned_at: nil) }

  it "returns the borrowing and the reader" do
    expect(payload).to eq(
      borrowed_at: borrowed_at,
      returned_at: nil,
      due_on: Date.new(2026, 12, 1),
      reader: {
        card_number: "000456",
        name: "Ada Lovelace",
        email: "ada@example.com"
      }
    )
  end
end
