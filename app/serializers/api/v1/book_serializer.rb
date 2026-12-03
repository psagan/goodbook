# frozen_string_literal: true

module Api
  module V1
    class BookSerializer < ActiveModel::Serializer
      attributes :serial_number, :title, :author
      attribute :borrowed, if: :borrowed_selected?
      attribute :borrowings, if: :borrowings?

      def borrowed_selected?
        object.has_attribute?(:borrowed)
      end

      def borrowings
        instance_options[:borrowings].as_json
      end

      def borrowings?
        instance_options[:borrowings].present?
      end
    end
  end
end
