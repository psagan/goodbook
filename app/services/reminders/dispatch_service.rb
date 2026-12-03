# frozen_string_literal: true

module Reminders
  class DispatchService < ApplicationService
    def call
      Reminder.kinds.each_key.index_with { |kind| borrowings(kind) }
    end

    private

    def borrowings(kind)
      sent = Reminder.where(kind:).where(reminder_for_same_borrowing)

      Borrowing.open
        .where(due_on: due_on_for(kind))
        .where.not(sent.arel.exists)
    end

    def due_on_for(kind)
      case kind
      when "three_days_before" then three_days_before_due_on
      when "on_due_date" then on_due_date_due_on
      end
    end

    def three_days_before_due_on
      today = Date.current
      (today + 1.day)..(today + 3.days)
    end

    def on_due_date_due_on
      ..Date.current
    end

    def reminder_for_same_borrowing
      Reminder.arel_table[:borrowing_id].eq(Borrowing.arel_table[:id])
    end
  end
end
