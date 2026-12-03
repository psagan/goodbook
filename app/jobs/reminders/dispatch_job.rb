# frozen_string_literal: true

module Reminders
  class DispatchJob < ApplicationJob
    queue_as :default

    def perform
      DispatchService.call.each do |kind, borrowings|
        borrowings.find_each do |borrowing|
          DeliverJob.perform_later(borrowing, kind)
        end
      end
    end
  end
end
