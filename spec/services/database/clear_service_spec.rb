# frozen_string_literal: true

RSpec.describe Database::ClearService do
  before { create(:reminder) }

  describe ".call" do
    it "removes every library record" do
      described_class.call

      expect([ Book, Reader, Borrowing, Reminder ].map(&:count)).to all(eq(0))
    end

    it "keeps the tables" do
      described_class.call

      tables = ActiveRecord::Base.connection.tables

      expect(tables).to include("books", "readers", "borrowings", "reminders")
    end
  end
end
