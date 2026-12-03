# frozen_string_literal: true

RSpec.describe Borrowing do
  subject(:borrowing) { build(:borrowing) }

  describe "validation" do
    it { is_expected.to be_valid }

    it "requires borrowed_at" do
      borrowing.borrowed_at = nil

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:borrowed_at]).to include("can't be blank")
    end

    it "requires due_on" do
      borrowing.due_on = nil

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:due_on]).to include("can't be blank")
    end

    it "requires due_on to be 30 days after borrowed_at" do
      borrowing.due_on = borrowing.borrowed_at.to_date + 1.day

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:due_on]).to include("must be 30 days after borrowed_at")
    end

    it "rejects returned_at before borrowed_at" do
      borrowing.returned_at = borrowing.borrowed_at - 1.hour

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:returned_at]).to include("must be on or after borrowed_at")
    end
  end

  it_behaves_like "a unique database index", { book: -> { create(:book) } }

  describe ".open" do
    let(:open_borrowing) { create(:borrowing) }

    before do
      create(:borrowing, :returned)
    end

    it "includes only borrowings without a return date" do
      expect(described_class.open).to contain_exactly(open_borrowing)
    end
  end

  describe "#open?" do
    it "is true when returned_at is nil" do
      expect(borrowing).to be_open
    end

    it "is false when returned_at is set" do
      borrowing.returned_at = Time.current

      expect(borrowing).not_to be_open
    end
  end
end
