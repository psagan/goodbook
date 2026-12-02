# frozen_string_literal: true

RSpec.describe Books::DeleteService do
  it_behaves_like "delete service", Book
end
