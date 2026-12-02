# frozen_string_literal: true

RSpec.describe Api::V1::ApplicationController, type: :controller do
  controller(Api::V1::ApplicationController) do
    def show
      render_json(Book.find(params[:id]), status: :ok, only: params[:only])
    end
  end

  let(:book) { create(:book, serial_number: "000123", title: "Dune", author: "Frank Herbert") }

  it "returns every attribute when no fields are given" do
    get :show, params: { id: book.id }

    expect(response.parsed_body.keys).to contain_exactly(
      "id", "serial_number", "title", "author", "created_at", "updated_at"
    )
  end

  it "returns only the named fields" do
    get :show, params: { id: book.id, only: %w[title] }

    expect(response.parsed_body).to eq("title" => "Dune")
  end
end
