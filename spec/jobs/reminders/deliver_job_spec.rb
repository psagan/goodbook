# frozen_string_literal: true

RSpec.describe Reminders::DeliverJob do
  describe "#perform" do
    subject(:perform) { described_class.perform_now(borrowing, kind) }

    let(:borrowing) { build_stubbed(:borrowing) }
    let(:kind) { "on_due_date" }

    before { allow(Reminders::DeliverService).to receive(:call) }

    it "calls the deliver service" do
      perform

      expect(Reminders::DeliverService).to have_received(:call).with(borrowing:, kind:)
    end
  end
end
