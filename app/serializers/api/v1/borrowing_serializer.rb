# frozen_string_literal: true

module Api
  module V1
    class BorrowingSerializer < ActiveModel::Serializer
      attributes :borrowed_at, :returned_at, :due_on

      belongs_to :reader, serializer: ReaderSerializer
    end
  end
end
