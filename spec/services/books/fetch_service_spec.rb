# frozen_string_literal: true

RSpec.describe Books::FetchService do
  it_behaves_like "fetch service", Book

  describe "#call" do
    context "when an identifier is provided" do
      let(:book) { create(:book) }

      it "finds the book by serial number" do
        expect(described_class.call(identifier: book.serial_number)).to eq(book)
      end

      it "raises when the serial number does not exist" do
        expect { described_class.call(identifier: "000999") }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context "when fetching all records" do
      subject(:fetched_books) { described_class.call(**params) }
      let(:params) { {} }

      let!(:available_book) { create(:book) }
      let!(:borrowed_book) { create(:book) }
      let!(:returned_book) { create(:book) }

      before do
        create(:borrowing, book: borrowed_book)
        create(:borrowing, :returned, book: returned_book)
      end

      context 'when no additional params' do
        it "returns all books" do
          expect(fetched_books).to contain_exactly(available_book, borrowed_book, returned_book)
        end
      end

      context 'when selects are provided' do
        let(:params) { { selects: :borrowed } }
        let(:selected_attribute_keys) { %w[serial_number title author borrowed] }

        it "returns books with borrowed flag" do
          attributes = fetched_books.map { |book| book.attributes.slice(*selected_attribute_keys) }

          expect(attributes).to contain_exactly(
            columns_for(available_book, borrowed: false),
            columns_for(borrowed_book, borrowed: true),
            columns_for(returned_book, borrowed: false)
          )
        end

        def columns_for(book, borrowed: false)
          {
            "serial_number" => book.serial_number,
            "title" => book.title,
            "author" => book.author,
            "borrowed" => borrowed
          }
        end
      end
    end
  end
end
