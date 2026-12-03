# frozen_string_literal: true

module Books
  class DeleteService < ::DeleteService
    private

    def lookup_attribute
      :serial_number
    end
  end
end
