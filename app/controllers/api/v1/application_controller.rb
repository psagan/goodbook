# frozen_string_literal: true

module Api
  module V1
    class ApplicationController < ::ApplicationController
      include Pagy::Method

      rescue_from ActiveRecord::RecordInvalid, with: :render_record_invalid
      rescue_from ActiveRecord::RecordNotDestroyed, with: :render_record_not_destroyed
      rescue_from ActiveRecord::RecordNotUnique, with: :render_record_not_unique
      rescue_from ActiveRecord::RecordNotFound, with: :render_record_not_found
      rescue_from ActionController::ParameterMissing, with: :render_parameter_missing
      rescue_from Pagy::RangeError, with: :render_page_out_of_range

      private

      def render_record_invalid(exception)
        render_errors(exception.record.errors, status: :unprocessable_content)
      end

      def render_record_not_destroyed(exception)
        render_errors(exception.record.errors, status: :unprocessable_content)
      end

      def render_record_not_found(_exception)
        render_errors({ base: [ "not found" ] }, status: :not_found)
      end

      def render_record_not_unique(_exception)
        render_errors({ base: [ I18n.t("errors.messages.taken") ] }, status: :unprocessable_content)
      end

      def render_parameter_missing(exception)
        render_errors({ base: [ exception.message ] }, status: :bad_request)
      end

      def render_page_out_of_range(_exception)
        render_errors({ base: [ "invalid page range" ] }, status: :range_not_satisfiable)
      end

      def render_errors(errors, status:)
        payload = errors.respond_to?(:messages) ? errors.messages : errors
        render json: { errors: payload }, status:
      end

      def page_of(records, each_serializer:)
        PaginatedCollection.new(records, pagy: @pagy, each_serializer:, page_url: method(:page_url))
      end

      def page_url(page)
        options = { page:, only_path: false }
        options[:items] = params[:items] if params[:items].present?
        url_for(options)
      end
    end
  end
end
