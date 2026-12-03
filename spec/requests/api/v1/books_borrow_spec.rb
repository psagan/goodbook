# frozen_string_literal: true

RSpec.describe "POST /api/v1/books/:serial_number/borrow", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  subject(:borrow_book) { post borrow_api_v1_book_path(serial_number), params:, as: :json }

  let(:book) { create(:book, serial_number: "000123") }
  let(:reader) { create(:reader, card_number: "000456", name: "Ada Lovelace", email: "ada@example.com") }
  let(:serial_number) { book.serial_number }
  let(:params) { { reader: { card_number: reader.card_number } } }
  let(:borrowed_at) { Time.zone.parse("2026-11-01 10:00:00") }

  around { |example| travel_to(borrowed_at, &example) }

  context "when the book can be borrowed" do
    it "returns created" do
      borrow_book

      expect(response).to have_http_status(:created)
    end

    it "returns the borrowing and the reader" do
      borrow_book

      expect(response.parsed_body).to eq(
        "borrowed_at" => borrowed_at.as_json,
        "returned_at" => nil,
        "due_on" => "2026-12-01",
        "reader" => {
          "card_number" => "000456",
          "name" => "Ada Lovelace",
          "email" => "ada@example.com"
        }
      )
    end

    it "persists the borrowing" do
      expect { borrow_book }.to change(Borrowing, :count).by(1)
    end
  end

  context "when the book is already borrowed" do
    before { create(:borrowing, book:) }

    it "returns unprocessable content" do
      borrow_book

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "does not persist another borrowing" do
      expect { borrow_book }.not_to change(Borrowing, :count)
    end
  end

  context "when the reader does not exist" do
    let(:params) { { reader: { card_number: "000999" } } }

    it "returns not found" do
      borrow_book

      expect(response).to have_http_status(:not_found)
    end
  end

  context "when the book does not exist" do
    let(:serial_number) { "000999" }

    it "returns not found" do
      borrow_book

      expect(response).to have_http_status(:not_found)
    end
  end

  context "when the reader is missing" do
    let(:params) { {} }

    it "returns bad request" do
      borrow_book

      expect(response).to have_http_status(:bad_request)
    end
  end
end
