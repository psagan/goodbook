# frozen_string_literal: true

module Api
  module V1
    class ApplicationController < ::ApplicationController
      rescue_from ActiveRecord::RecordInvalid, with: :render_record_invalid
      rescue_from ActiveRecord::RecordNotDestroyed, with: :render_record_not_destroyed
      rescue_from ActiveRecord::RecordNotUnique, with: :render_record_not_unique
      rescue_from ActiveRecord::RecordNotFound, with: :render_record_not_found
      rescue_from ActionController::ParameterMissing, with: :render_parameter_missing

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

      def render_json(entity, status:, only: nil)
        options = only.nil? ? {} : { only: }
        render json: entity.as_json(options), status:
      end

      def render_errors(errors, status:)
        payload = errors.respond_to?(:messages) ? errors.messages : errors
        render_json({ errors: payload }, status:)
      end
    end
  end
end
