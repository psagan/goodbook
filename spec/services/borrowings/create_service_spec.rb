# frozen_string_literal: true

RSpec.describe Borrowings::CreateService do
  include ActiveSupport::Testing::TimeHelpers

  subject(:create_borrowing) { described_class.call(params:) }

  let(:params) { { serial_number:, card_number: } }

  let(:book) { create(:book, serial_number: "000123") }
  let(:reader) { create(:reader, card_number: "000456") }
  let(:serial_number) { book.serial_number }
  let(:card_number) { reader.card_number }
  let(:borrowed_at) { Time.zone.parse("2026-11-01 10:00:00") }

  around { |example| travel_to(borrowed_at, &example) }

  it_behaves_like "create service", Borrowing

  describe ".call" do
    it "creates an open borrowing" do
      expect { create_borrowing }.to change(Borrowing, :count).by(1)
    end

    it "sets the loan for 30 days" do
      expect(create_borrowing).to have_attributes(
        book:,
        reader:,
        borrowed_at:,
        due_on: Date.new(2026, 12, 1),
        returned_at: nil
      )
    end

    context "when the book does not exist" do
      let(:serial_number) { "000999" }

      it "raises not found" do
        expect { create_borrowing }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context "when the reader does not exist" do
      let(:card_number) { "000999" }

      it "raises not found" do
        expect { create_borrowing }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context "when the book is already borrowed" do
      before { create(:borrowing, book:) }

      it "raises a uniqueness error" do
        expect { create_borrowing }.to raise_error(ActiveRecord::RecordNotUnique)
      end
    end
  end
end
