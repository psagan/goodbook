# frozen_string_literal: true

RSpec.describe "GET /api/v1/books", type: :request do
  subject(:list_books) { get api_v1_books_path, as: :json }

  it "returns ok" do
    list_books

    expect(response).to have_http_status(:ok)
  end

  it "returns an empty list" do
    list_books

    expect(response.parsed_body).to eq([])
  end

  context "when there are records" do
    let(:borrowed_book) { create(:book) }
    let(:available_book) { create(:book) }
    let(:borrowing) { create(:borrowing, book: borrowed_book) }

    it "returns a book that is not borrowed" do
      available_book

      list_books

      expect(response.parsed_body).to contain_exactly(book_json(available_book, borrowed: false))
    end

    it "returns a borrowed book" do
      borrowing

      list_books

      expect(response.parsed_body).to contain_exactly(book_json(borrowed_book, borrowed: true))
    end

    it "returns every book with its own borrowed flag" do
      borrowing
      available_book

      list_books

      expect(response.parsed_body).to contain_exactly(
        book_json(borrowed_book, borrowed: true),
        book_json(available_book, borrowed: false)
      )
    end
  end

  def book_json(book, borrowed:)
    {
      "serial_number" => book.serial_number,
      "title" => book.title,
      "author" => book.author,
      "borrowed" => borrowed
    }
  end
end
