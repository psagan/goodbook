# frozen_string_literal: true

module Reminders
  class DeliverJob < ApplicationJob
    queue_as :default

    def perform(borrowing, kind)
      DeliverService.call(borrowing:, kind:)
    end
  end
end
