# frozen_string_literal: true

RSpec.describe Borrowings::FetchService do
  it_behaves_like "fetch service", Borrowing

  describe "#call" do
    context "when selects is for_book" do
      subject(:fetched_borrowings) { described_class.call(**params) }

      let(:params) { { selects: :for_book, params: { book: } } }
      let(:book) { create(:book) }

      it "returns borrowings for that book" do
        own = create(:borrowing, book:)
        create(:borrowing)

        expect(fetched_borrowings).to contain_exactly(own)
      end

      it "returns the newest borrowing first" do
        older = create(:borrowing, :returned, book:, borrowed_at: Time.zone.parse("2026-01-01 10:00:00"))
        newer = create(:borrowing, book:, borrowed_at: Time.zone.parse("2026-02-01 10:00:00"))

        expect(fetched_borrowings.map(&:id)).to eq([ newer.id, older.id ])
      end

      it "loads the reader with the borrowings" do
        create(:borrowing, book:)

        expect(fetched_borrowings.first.association(:reader)).to be_loaded
      end
    end
  end
end
