# frozen_string_literal: true

RSpec.describe Reminders::DispatchJob do
  include ActiveJob::TestHelper
  include ActiveSupport::Testing::TimeHelpers

  around do |example|
    adapter = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :test
    travel_to(Time.zone.parse("2026-12-01 08:00:00"), &example)
  ensure
    ActiveJob::Base.queue_adapter = adapter
  end

  def borrowing_due_on(date, **)
    create(:borrowing, borrowed_at: Time.zone.parse("#{date - 30} 10:00:00"), **)
  end

  describe "#perform" do
    it "enqueues a deliver job for the due borrowing" do
      borrowing = borrowing_due_on(Date.new(2026, 12, 4))

      expect { described_class.perform_now }
        .to have_enqueued_job(Reminders::DeliverJob).with(borrowing, "three_days_before")
    end

    it "enqueues only the due borrowing" do
      borrowing_due_on(Date.new(2026, 12, 4))
      borrowing_due_on(Date.new(2026, 12, 5))
      borrowing_due_on(Date.new(2026, 12, 1), returned_at: Time.zone.parse("2026-11-20 12:00:00"))

      expect { described_class.perform_now }.to have_enqueued_job(Reminders::DeliverJob).exactly(1).times
    end
  end
end
