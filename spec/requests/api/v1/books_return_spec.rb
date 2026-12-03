# frozen_string_literal: true

RSpec.describe "POST /api/v1/books/:serial_number/return", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  subject(:return_book) { post return_api_v1_book_path(serial_number), as: :json }

  let(:book) { create(:book, serial_number: "000123") }
  let(:reader) { create(:reader, card_number: "000456", name: "Ada Lovelace", email: "ada@example.com") }
  let(:serial_number) { book.serial_number }
  let(:borrowed_at) { Time.zone.parse("2026-11-01 10:00:00") }
  let(:returned_at) { Time.zone.parse("2026-11-20 12:00:00") }

  around { |example| travel_to(returned_at, &example) }

  context "when the book is borrowed" do
    before { create(:borrowing, book:, reader:, borrowed_at:) }

    it "returns ok" do
      return_book

      expect(response).to have_http_status(:ok)
    end

    it "returns the closed borrowing" do
      return_book

      expect(response.parsed_body).to include(
        "returned_at" => returned_at.as_json,
        "due_on" => "2026-12-01",
        "reader" => hash_including("card_number" => "000456")
      )
    end

    it "sets the return time" do
      return_book

      expect(book.borrowings.open).to be_empty
    end
  end

  context "when the book is not borrowed" do
    it "returns not found" do
      return_book

      expect(response).to have_http_status(:not_found)
    end
  end

  context "when the book does not exist" do
    let(:serial_number) { "000999" }

    it "returns not found" do
      return_book

      expect(response).to have_http_status(:not_found)
    end
  end
end
