# frozen_string_literal: true

RSpec.describe "POST /api/v1/books", type: :request do
  subject(:create_book) { post api_v1_books_path, params:, as: :json }

  let(:params) { { book: book_attributes } }
  let(:book_attributes) { { serial_number: "000123", title: "Dune", author: "Frank Herbert" } }

  shared_examples "does not persiste the book" do
    it "does not persist the book" do
      expect { create_book }.not_to change(Book, :count)
    end
  end

  context "with valid attributes" do
    it "returns created" do
      create_book

      expect(response).to have_http_status(:created)
    end

    it "returns the book without the internal id" do
      create_book

      expect(response.parsed_body).to eq(
        "serial_number" => "000123",
        "title" => "Dune",
        "author" => "Frank Herbert"
      )
    end

    it "persists the book" do
      expect { create_book }.to change(Book, :count).by(1)
    end

    it "accepts attributes without a book root" do
      expect {
        post api_v1_books_path, params: book_attributes, as: :json
      }.to change(Book, :count).by(1)
    end

    it "ignores a client supplied id" do
      post api_v1_books_path, params: { book: book_attributes.merge(id: 9_999_999) }, as: :json

      expect(Book.find_by!(serial_number: "000123").id).not_to eq(9_999_999)
    end
  end

  context "when title is blank" do
    let(:book_attributes) { super().merge(title: "") }

    it "returns unprocessable entity" do
      create_book

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns the title error" do
      create_book

      expect(response.parsed_body["errors"]["title"]).to include("can't be blank")
    end

    include_examples "does not persiste the book"
  end

  context "when the body is empty" do
    let(:params) { {} }

    it "returns bad request" do
      create_book

      expect(response).to have_http_status(:bad_request)
    end

    it "names the missing parameter" do
      create_book

      expect(response.parsed_body["errors"]["base"].join).to include("book")
    end
  end

  context "when book is null" do
    let(:params) { { book: nil } }

    it "returns bad request" do
      create_book

      expect(response).to have_http_status(:bad_request)
    end
  end

  context "when the database rejects a duplicate serial number" do
    before do
      allow(Books::CreateService).to receive(:call).and_raise(ActiveRecord::RecordNotUnique.new("duplicate key"))
    end

    it "returns unprocessable entity" do
      create_book

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns a taken error" do
      create_book

      expect(response.parsed_body["errors"]["base"]).to include("has already been taken")
    end
  end
end
