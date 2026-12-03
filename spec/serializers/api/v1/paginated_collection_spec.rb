# frozen_string_literal: true

RSpec.describe Api::V1::PaginatedCollection do
  subject(:payload) { described_class.new([], pagy:, each_serializer: Api::V1::BookSerializer, page_url:).as_json }

  let(:page_url) { ->(page) { "/books?page=#{page}" } }
  let(:pagy) { instance_double(Pagy::Offset, page:, pages: 3, previous:, next: 3, limit: 20, count: 41) }
  let(:page) { 2 }
  let(:previous) { 1 }

  it "returns an empty data array" do
    expect(payload[:data]).to eq([])
  end

  it "returns the ek pagination links" do
    expect(payload[:links]).to eq(
      first: "/books?page=1",
      last: "/books?page=3",
      prev: "/books?page=1",
      next: "/books?page=3"
    )
  end

  it "returns the ek pagination meta" do
    expect(payload[:meta]).to eq(
      current_page: 2,
      items_per_page: 20,
      total_count: 41,
      total_pages: 3
    )
  end

  context "when the page is the first page" do
    let(:page) { 1 }
    let(:previous) { nil }

    it "nulls first and prev" do
      expect(payload[:links]).to include(first: nil, prev: nil)
    end
  end
end
