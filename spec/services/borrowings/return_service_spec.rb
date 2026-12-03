# frozen_string_literal: true

RSpec.describe Borrowings::ReturnService do
  include ActiveSupport::Testing::TimeHelpers

  subject(:return_borrowing) { described_class.call(serial_number:) }

  let(:book) { create(:book, serial_number: "000123") }
  let(:serial_number) { book.serial_number }
  let(:returned_at) { Time.zone.parse("2026-11-20 12:00:00") }

  around { |example| travel_to(returned_at, &example) }

  describe ".call" do
    let!(:borrowing) { create(:borrowing, book:, borrowed_at: Time.zone.parse("2026-11-01 10:00:00")) }

    it "returns the open borrowing" do
      expect(return_borrowing).to eq(borrowing)
    end

    it "sets the return time" do
      return_borrowing

      expect(borrowing.reload.returned_at).to eq(returned_at)
    end

    context "when the book does not exist" do
      let(:serial_number) { "000999" }

      it "raises not found" do
        expect { return_borrowing }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context "when the book has no open borrowing" do
      let!(:borrowing) { create(:borrowing, :returned, book:) }

      it "raises not found" do
        expect { return_borrowing }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
