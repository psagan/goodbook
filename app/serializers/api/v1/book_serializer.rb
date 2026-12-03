# frozen_string_literal: true

module Api
  module V1
    class BookSerializer < ActiveModel::Serializer
      attributes :serial_number, :title, :author
      attribute :borrowed, if: :borrowed_selected?

      def borrowed_selected?
        object.has_attribute?(:borrowed)
      end
    end
  end
end
