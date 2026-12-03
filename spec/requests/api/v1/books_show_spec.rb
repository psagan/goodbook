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

    expect(response.parsed_body).to eq(book_json([]))
  end

  context "when the book has borrowings" do
    let(:reader) { create(:reader, card_number: "000456", name: "Ada Lovelace", email: "ada@example.com") }
    let(:borrowed_at) { Time.zone.parse("2026-11-01 10:00:00") }
    let!(:older) do
      create(:borrowing, :returned, book:, borrowed_at: Time.zone.parse("2026-01-01 10:00:00"))
    end
    let!(:newer) { create(:borrowing, book:, reader:, borrowed_at:) }

    it "returns the newest borrowing first" do
      show_book

      expect(response.parsed_body).to eq(
        book_json([ borrowing_json(newer), borrowing_json(older) ], count: 2)
      )
    end

    context "when the client asks for a page" do
      subject(:show_book) { get api_v1_book_path(serial_number, page: 2, items: 1), as: :json }

      it "returns that page of history" do
        show_book

        expect(response.parsed_body).to eq(
          book_json(
            [ borrowing_json(older) ],
            links: {
              "first" => history_page_url(1),
              "last" => nil,
              "prev" => history_page_url(1),
              "next" => nil
            },
            page: 2,
            items: 1,
            count: 2,
            pages: 2
          )
        )
      end
    end
  end

  context "when the book does not exist" do
    let(:serial_number) { "000999" }

    it "returns not found" do
      show_book

      expect(response).to have_http_status(:not_found)
    end

    it "returns a not found error" do
      show_book

      expect(response.parsed_body).to eq("errors" => { "base" => [ "not found" ] })
    end
  end

  def book_json(history, links: empty_links, page: 1, items: 20, count: history.size, pages: 1)
    {
      "serial_number" => book.serial_number,
      "title" => book.title,
      "author" => book.author,
      "borrowings" => {
        "data" => history,
        "links" => links,
        "meta" => {
          "current_page" => page,
          "items_per_page" => items,
          "total_count" => count,
          "total_pages" => pages
        }
      }
    }
  end

  def borrowing_json(borrowing)
    {
      "borrowed_at" => borrowing.borrowed_at.as_json,
      "returned_at" => borrowing.returned_at.as_json,
      "due_on" => borrowing.due_on.as_json,
      "reader" => {
        "card_number" => borrowing.reader.card_number,
        "name" => borrowing.reader.name,
        "email" => borrowing.reader.email
      }
    }
  end

  def empty_links
    { "first" => nil, "last" => nil, "prev" => nil, "next" => nil }
  end

  def history_page_url(page)
    api_v1_book_url(serial_number, page:, items: 1, host: request.host)
  end
end
