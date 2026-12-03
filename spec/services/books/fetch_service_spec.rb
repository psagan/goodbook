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
      subject(:fetched_books) { described_class.call(selects: :borrowed) }

      let!(:available_book) { create(:book) }
      let!(:borrowed_book) { create(:book) }
      let!(:returned_book) { create(:book) }

      before do
        create(:borrowing, book: borrowed_book)
        create(:borrowing, :returned, book: returned_book)
      end

      it "loads only the serializer columns" do
        expect(fetched_books.map { |book| book.attributes.except("id", "borrowed") }).to contain_exactly(
          columns_for(available_book),
          columns_for(borrowed_book),
          columns_for(returned_book)
        )
      end

      it "selects borrowed from the open borrowing" do
        expect(borrowed_by_serial_number).to eq(
          available_book.serial_number => false,
          borrowed_book.serial_number => true,
          returned_book.serial_number => false
        )
      end

      def columns_for(book)
        {
          "serial_number" => book.serial_number,
          "title" => book.title,
          "author" => book.author
        }
      end

      def borrowed_by_serial_number
        fetched_books.index_by(&:serial_number).transform_values { |book| book.read_attribute(:borrowed) }
      end
    end
  end
end
