# frozen_string_literal: true

RSpec.describe "GET /api/v1/books", type: :request do
  subject(:list_books) { get api_v1_books_path, as: :json }

  it "returns ok" do
    list_books

    expect(response).to have_http_status(:ok)
  end

  it "returns an empty page" do
    list_books

    expect(response.parsed_body["data"]).to eq([])
  end

  it "returns pagination meta for an empty page" do
    list_books

    expect(response.parsed_body["meta"]).to eq(
      "current_page" => 1,
      "items_per_page" => 20,
      "total_count" => 0,
      "total_pages" => 1
    )
  end

  context "when there are records" do
    let(:borrowed_book) { create(:book) }
    let(:available_book) { create(:book) }
    let(:borrowing) { create(:borrowing, book: borrowed_book) }

    it "returns a book that is not borrowed" do
      available_book

      list_books

      expect(response.parsed_body["data"]).to contain_exactly(book_json(available_book, borrowed: false))
    end

    it "returns a borrowed book" do
      borrowing

      list_books

      expect(response.parsed_body["data"]).to contain_exactly(book_json(borrowed_book, borrowed: true))
    end

    it "returns every book with its own borrowed flag" do
      borrowing
      available_book

      list_books

      expect(response.parsed_body["data"]).to contain_exactly(
        book_json(borrowed_book, borrowed: true),
        book_json(available_book, borrowed: false)
      )
    end
  end

  context "when the client asks for a page" do
    subject(:list_page) { get api_v1_books_path(page: 2, items: 1), as: :json }

    before do
      create(:book, serial_number: "000001")
      create(:book, serial_number: "000002")
    end

    it "returns that page of books" do
      list_page

      expect(response.parsed_body["data"].pluck("serial_number")).to eq([ "000002" ])
    end

    it "returns links for that page" do
      list_page

      expect(response.parsed_body["links"]).to eq(
        "first" => books_page_url(1),
        "last" => nil,
        "prev" => books_page_url(1),
        "next" => nil
      )
    end

    it "returns meta for that page" do
      list_page

      expect(response.parsed_body["meta"]).to include(
        "current_page" => 2,
        "items_per_page" => 1,
        "total_count" => 2,
        "total_pages" => 2
      )
    end
  end

  context "when items is above the maximum" do
    before { create(:book) }

    it "caps the page size at 100" do
      get api_v1_books_path(items: 500), as: :json

      expect(response.parsed_body["meta"]["items_per_page"]).to eq(100)
    end
  end

  context "when the page is past the end" do
    before { create(:book) }

    it "returns range not satisfiable" do
      get api_v1_books_path(page: 9), as: :json

      expect(response).to have_http_status(:range_not_satisfiable)
    end

    it "returns an invalid page error" do
      get api_v1_books_path(page: 9), as: :json

      expect(response.parsed_body["errors"]["base"]).to include("invalid page range")
    end
  end

  def books_page_url(page)
    api_v1_books_url(page:, items: 1, host: request.host)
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
