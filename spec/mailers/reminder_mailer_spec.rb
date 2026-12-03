# frozen_string_literal: true

RSpec.describe ReminderMailer do
  let(:book) { create(:book, title: "Dune", author: "Frank Herbert", serial_number: "000123") }
  let(:reader) { create(:reader, name: "Ada Lovelace", email: "ada@example.com") }
  let(:borrowing) { create(:borrowing, book:, reader:, borrowed_at: Time.zone.parse("2026-11-01 10:00:00")) }

  describe "#three_days_before" do
    subject(:mail) { described_class.with(borrowing:).three_days_before }

    it "sets the subject" do
      expect(mail.subject).to eq('Return "Dune" by 2026-12-01')
    end

    it "names the book in the body" do
      expect(mail.body.encoded).to include("Dune", "Frank Herbert", "000123", "2026-12-01")
    end
  end

  describe "#on_due_date" do
    subject(:mail) { described_class.with(borrowing:).on_due_date }

    it "sets the subject" do
      expect(mail.subject).to eq('"Dune" is due on 2026-12-01')
    end

    it "names the book in the body" do
      expect(mail.body.encoded).to include("Dune", "Frank Herbert", "000123", "2026-12-01")
    end
  end
end
