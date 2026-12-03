# frozen_string_literal: true

RSpec.describe Reminders::DispatchService do
  include ActiveSupport::Testing::TimeHelpers

  subject(:due) { described_class.call }

  around { |example| travel_to(Time.zone.parse("2026-12-01 08:00:00"), &example) }

  def borrowing_due_on(date, **)
    create(:borrowing, borrowed_at: Time.zone.parse("#{date - 30} 10:00:00"), **)
  end

  def loaded
    due.transform_values(&:to_a)
  end

  describe ".call" do
    context "when the book is due in three days" do
      let!(:borrowing) { borrowing_due_on(Date.new(2026, 12, 4)) }

      it "includes the early reminder" do
        expect(loaded).to eq("three_days_before" => [ borrowing ], "on_due_date" => [])
      end
    end

    context "when the book is due tomorrow" do
      let!(:borrowing) { borrowing_due_on(Date.new(2026, 12, 2)) }

      it "includes the early reminder" do
        expect(loaded).to eq("three_days_before" => [ borrowing ], "on_due_date" => [])
      end
    end

    context "when the book is due in four days" do
      before { borrowing_due_on(Date.new(2026, 12, 5)) }

      it "includes nothing" do
        expect(due.values).to all(be_empty)
      end
    end

    context "when the book is due today" do
      let!(:borrowing) { borrowing_due_on(Date.new(2026, 12, 1)) }

      it "includes the due date reminder" do
        expect(loaded).to eq("three_days_before" => [], "on_due_date" => [ borrowing ])
      end
    end

    context "when the book is overdue" do
      let!(:borrowing) { borrowing_due_on(Date.new(2026, 11, 30)) }

      it "includes the due date reminder" do
        expect(loaded).to eq("three_days_before" => [], "on_due_date" => [ borrowing ])
      end
    end

    context "when the book was returned" do
      before { borrowing_due_on(Date.new(2026, 12, 1), returned_at: Time.zone.parse("2026-11-20 12:00:00")) }

      it "includes nothing" do
        expect(due.values).to all(be_empty)
      end
    end

    context "when the early reminder was already sent" do
      let!(:borrowing) { borrowing_due_on(Date.new(2026, 12, 4)) }

      before { create(:reminder, borrowing:, kind: :three_days_before) }

      it "includes nothing" do
        expect(due.values).to all(be_empty)
      end
    end

    context "when the due date reminder was already sent" do
      let!(:borrowing) { borrowing_due_on(Date.new(2026, 12, 1)) }

      before { create(:reminder, borrowing:, kind: :on_due_date) }

      it "includes nothing" do
        expect(due.values).to all(be_empty)
      end
    end

    context "when only the early reminder was sent and the book is due" do
      let!(:borrowing) { borrowing_due_on(Date.new(2026, 12, 1)) }

      before { create(:reminder, borrowing:, kind: :three_days_before) }

      it "includes the due date reminder" do
        expect(loaded).to eq("three_days_before" => [], "on_due_date" => [ borrowing ])
      end
    end
  end
end
