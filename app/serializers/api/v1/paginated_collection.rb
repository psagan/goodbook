# frozen_string_literal: true

module Api
  module V1
    class PaginatedCollection
      def initialize(records, pagy:, each_serializer:, page_url:)
        @records = records
        @pagy = pagy
        @each_serializer = each_serializer
        @page_url = page_url
      end

      def as_json(*)
        {
          data: serialized_records,
          links: links,
          meta: meta
        }
      end

      private

      attr_reader :records, :pagy, :each_serializer, :page_url

      def serialized_records
        ActiveModelSerializers::SerializableResource.new(records, each_serializer:).as_json
      end

      def links
        {
          first: link_unless_current(1),
          last: link_unless_current(pagy.pages),
          prev: pagy.previous ? page_url.call(pagy.previous) : nil,
          next: pagy.next ? page_url.call(pagy.next) : nil
        }
      end

      def link_unless_current(page)
        page == pagy.page ? nil : page_url.call(page)
      end

      def meta
        {
          current_page: pagy.page,
          items_per_page: pagy.limit,
          total_count: pagy.count,
          total_pages: pagy.pages
        }
      end
    end
  end
end
