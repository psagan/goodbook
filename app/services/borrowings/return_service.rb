# frozen_string_literal: true

module Borrowings
  class ReturnService < ApplicationService
    def initialize(serial_number:)
      @serial_number = serial_number
    end

    def call
      borrowing.update!(returned_at: Time.current)
      borrowing
    end

    private

    attr_reader :serial_number

    def borrowing
      @borrowing ||= Book.find_by!(serial_number:).borrowings.open.sole
    end
  end
end
