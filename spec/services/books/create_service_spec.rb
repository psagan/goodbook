# frozen_string_literal: true

RSpec.describe Books::CreateService do
  it_behaves_like "create service", Book
end
