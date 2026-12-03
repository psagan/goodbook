# frozen_string_literal: true

RSpec.describe Reminders::DeliverService do
  include ActiveSupport::Testing::TimeHelpers

  subject(:deliver) { described_class.call(borrowing:, kind:) }

  let(:kind) { "three_days_before" }
  let(:reader) { create(:reader, email: "ada@example.com") }
  let(:book) { create(:book, title: "Dune", serial_number: "000123") }
  let(:borrowing) { create(:borrowing, book:, reader:, borrowed_at: Time.zone.parse("2026-11-04 10:00:00")) }
  let(:sent_at) { Time.zone.parse("2026-12-01 08:00:00") }

  around { |example| travel_to(sent_at, &example) }

  describe ".call" do
    it "stores the reminder" do
      expect { deliver }.to change(Reminder, :count).by(1)
    end

    it "stores the send time" do
      deliver

      expect(Reminder.last.sent_at).to eq(sent_at)
    end

    it "stores the mail payload" do
      deliver

      expect(Reminder.last.payload).to include(
        "to" => "ada@example.com",
        "subject" => 'Return "Dune" by 2026-12-04',
        "body" => a_string_including("Dune")
      )
    end

    it "logs the payload" do
      allow(Rails.logger).to receive(:info)

      deliver

      expect(Rails.logger).to have_received(:info).with(include("ada@example.com"))
    end

    it "delivers the email" do
      expect { deliver }.to change { ActionMailer::Base.deliveries.size }.by(1)
    end

    context "when the reminder was already sent" do
      before { create(:reminder, borrowing:, kind:) }

      it "does not store a second reminder" do
        expect { deliver }.not_to change(Reminder, :count)
      end

      it "does not deliver again" do
        expect { deliver }.not_to change { ActionMailer::Base.deliveries.size }
      end
    end

    context "when the book was returned" do
      let(:borrowing) do
        create(
          :borrowing,
          :returned,
          book:,
          reader:,
          borrowed_at: Time.zone.parse("2026-11-04 10:00:00")
        )
      end

      it "does not deliver" do
        expect { deliver }.not_to change { ActionMailer::Base.deliveries.size }
      end
    end

    context "when the insert loses a race" do
      let(:loaded) { Borrowing.includes(:book, :reader).find(borrowing.id) }

      before do
        scope = Borrowing.open
        allow(Borrowing).to receive(:open).and_return(scope)
        allow(scope).to receive(:includes).with(:book, :reader).and_return(scope)
        allow(scope).to receive(:find_by).with(id: borrowing.id).and_return(loaded)
        reminders = loaded.reminders
        allow(loaded).to receive(:reminders).and_return(reminders)
        allow(reminders).to receive(:exists?).and_return(false)
        allow(reminders).to receive(:create!).and_raise(ActiveRecord::RecordNotUnique)
      end

      it "returns nil" do
        expect(deliver).to be_nil
      end
    end
  end
end
