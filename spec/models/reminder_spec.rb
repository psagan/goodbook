# frozen_string_literal: true

RSpec.describe Reminder do
  subject(:reminder) { build(:reminder) }

  describe "validation" do
    it { is_expected.to be_valid }

    it "requires an allowed kind" do
      reminder.kind = "soon"

      expect(reminder).not_to be_valid
      expect(reminder.errors[:kind]).to include("is not included in the list")
    end

    it "allows only one reminder of each kind per borrowing" do
      borrowing = create(:borrowing)
      create(:reminder, borrowing: borrowing, kind: :on_due_date)
      reminder.borrowing = borrowing
      reminder.kind = :on_due_date

      expect(reminder).not_to be_valid
      expect(reminder.errors[:kind]).to include("has already been taken")
    end

    it "requires payload subject" do
      reminder.payload = { "to" => "reader@example.com", "body" => "Please return the book." }

      expect(reminder).not_to be_valid
      expect(reminder.errors[:payload].first).to include("subject")
    end

    it "requires payload body" do
      reminder.payload = { "to" => "reader@example.com", "subject" => "Return your book" }

      expect(reminder).not_to be_valid
      expect(reminder.errors[:payload].first).to include("body")
    end
  end

  it_behaves_like "a unique database index", { borrowing: -> { create(:borrowing) }, kind: :on_due_date }

  it "rejects an unknown kind in the database" do
    reminder.kind = "soon"

    expect { reminder.save(validate: false) }.to raise_error(ActiveRecord::CheckViolation)
  end
end
