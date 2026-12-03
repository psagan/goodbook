# frozen_string_literal: true

module Borrowings
  class CreateService < ::CreateService
    private

    def custom_payload
      {
        book: Book.find_by!(serial_number: params.fetch(:serial_number)),
        reader: Reader.find_by!(card_number: params.fetch(:card_number)),
        borrowed_at:,
        due_on: borrowed_at.to_date + Borrowing::LOAN_PERIOD
      }
    end

    def borrowed_at
      Time.current
    end
  end
end
