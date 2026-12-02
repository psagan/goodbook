# frozen_string_literal: true

module Api
  module V1
    class BooksController < ApplicationController
      def create
        book = ::Books::CreateService.call(params: book_params)

        render_json(book, status: :created, only: %i[serial_number title author])
      end

      def destroy
        ::Books::DeleteService.call(serial_number: params[:id])

        head :no_content
      end

      private

      def book_params
        params.require(:book).permit(:serial_number, :title, :author)
      end
    end
  end
end
