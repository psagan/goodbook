# frozen_string_literal: true

RSpec.describe "DELETE /api/v1/books/:serial_number", type: :request do
  subject(:delete_book) { delete api_v1_book_path(serial_number), as: :json }

  let(:book) { create(:book, serial_number: "000123") }
  let(:serial_number) { book.serial_number }

  context "when the book can be deleted" do
    it "returns no content" do
      delete_book

      expect(response).to have_http_status(:no_content)
    end

    it "removes the book" do
      book

      expect { delete_book }.to change(Book, :count).by(-1)
    end
  end

  context "when the book cannot be destroyed" do
    before do
      book.errors.add(:base, "cannot destroy")
      allow(Books::DeleteService).to receive(:call).and_raise(
        ActiveRecord::RecordNotDestroyed.new("Failed to destroy the record", book)
      )
    end

    it "returns unprocessable content" do
      delete_book

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns the record errors" do
      delete_book

      expect(response.parsed_body["errors"]["base"]).to include("cannot destroy")
    end
  end

  context "when the book does not exist" do
    let(:serial_number) { "000999" }

    it "returns not found" do
      delete_book

      expect(response).to have_http_status(:not_found)
    end

    it "returns a not found error" do
      delete_book

      expect(response.parsed_body["errors"]["base"]).to include("not found")
    end
  end
end
