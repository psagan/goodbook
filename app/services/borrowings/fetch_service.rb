# frozen_string_literal: true

module Borrowings
  class FetchService < ::FetchService
    private

    def select_for_book
      @query = query.where(book: params.fetch(:book)).includes(:reader).order(borrowed_at: :desc)
    end
  end
end
