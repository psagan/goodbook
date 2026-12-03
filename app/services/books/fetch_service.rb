# frozen_string_literal: true

module Books
  class FetchService < ::FetchService
    private

    def lookup_attribute
      :serial_number
    end

    def select_borrowed
      @query = query
        .joins(<<~SQL.squish)
          LEFT OUTER JOIN borrowings
            ON borrowings.book_id = books.id
           AND borrowings.returned_at IS NULL
        SQL
        # Select only the columns the serializer renders, so other unused columns are not loaded into memory.
        .select(Arel.sql("books.serial_number, books.title, books.author, (borrowings.id IS NOT NULL) AS borrowed"))
    end
  end
end
