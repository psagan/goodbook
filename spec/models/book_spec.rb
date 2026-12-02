# frozen_string_literal: true

RSpec.describe Book do
  subject(:book) { build(:book) }

  it { is_expected.to be_valid }

  it_behaves_like "a model with a six digit code", :serial_number
  it_behaves_like "a unique database index", { serial_number: "900001" }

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
