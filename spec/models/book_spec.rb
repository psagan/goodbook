# frozen_string_literal: true

RSpec.describe Book do
  subject(:book) { build(:book) }

  describe "validation" do
    it { is_expected.to be_valid }

    it_behaves_like "a model with a six digit code", :serial_number

    it "requires title" do
      book.title = ""

      expect(book).not_to be_valid
      expect(book.errors[:title]).to include("can't be blank")
    end

    it "requires author" do
      book.author = ""

      expect(book).not_to be_valid
      expect(book.errors[:author]).to include("can't be blank")
    end
  end

  it_behaves_like "a unique database index", { serial_number: "900001" }

  it "is not destroyed when it has a borrowing" do
    persisted_book = create(:book)
    create(:borrowing, book: persisted_book)

    expect(persisted_book.destroy).to be(false)
  end

  it "reports dependent borrowings" do
    persisted_book = create(:book)
    create(:borrowing, book: persisted_book)
    persisted_book.destroy

    expect(persisted_book.errors[:base]).to include(
      "Cannot delete record because dependent borrowings exist"
    )
  end
end
