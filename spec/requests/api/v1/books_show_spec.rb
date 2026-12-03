# frozen_string_literal: true

RSpec.describe "GET /api/v1/books/:serial_number", type: :request do
  subject(:show_book) { get api_v1_book_path(serial_number), as: :json }

  let(:book) { create(:book) }
  let(:serial_number) { book.serial_number }

  it "returns ok" do
    show_book

    expect(response).to have_http_status(:ok)
  end

  it "returns the book" do
    show_book

    expect(response.parsed_body).to eq(
      "serial_number" => book.serial_number,
      "title" => book.title,
      "author" => book.author
    )
  end

  context "when the book does not exist" do
    let(:serial_number) { "000999" }

    it "returns not found" do
      show_book

      expect(response).to have_http_status(:not_found)
    end

    it "returns a not found error" do
      show_book

      expect(response.parsed_body["errors"]["base"]).to include("not found")
    end
  end
end
