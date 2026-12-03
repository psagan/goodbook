# frozen_string_literal: true

module Api
  module V1
    class BooksController < ApplicationController
      def index
        @pagy, books = pagy(:offset, ::Books::FetchService.call(selects: :borrowed))

        render json: page_of(books, each_serializer: BookSerializer)
      end

      def show
        book = ::Books::FetchService.call(identifier: params[:id])
        @pagy, borrowings = pagy(:offset, ::Borrowings::FetchService.call(selects: :for_book, params: { book: }))

        render json: book,
               serializer: BookSerializer,
               borrowings: page_of(borrowings, each_serializer: BorrowingSerializer)
      end

      def create
        book = ::Books::CreateService.call(params: book_params)

        render json: book, serializer: BookSerializer, status: :created
      end

      def destroy
        ::Books::DeleteService.call(serial_number: params[:id])

        head :no_content
      end

      def borrow
        borrowing = ::Borrowings::CreateService.call(
          params: { serial_number: params[:id], card_number: reader_card_number }
        )

        render json: borrowing, serializer: BorrowingSerializer, status: :created
      end

      def return_book
        borrowing = ::Borrowings::ReturnService.call(serial_number: params[:id])

        render json: borrowing, serializer: BorrowingSerializer
      end

      private

      def book_params
        params.require(:book).permit(:serial_number, :title, :author)
      end

      def reader_card_number
        params.require(:reader).require(:card_number)
      end
    end
  end
end
