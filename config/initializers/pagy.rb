# frozen_string_literal: true

# Page size stays 20. Clients ask for a page with `page` and a size with `items`.
Pagy::OPTIONS[:limit] = 20
Pagy::OPTIONS[:limit_key] = "items"
Pagy::OPTIONS[:page_key] = "page"
Pagy::OPTIONS[:client_limit] = 100
Pagy::OPTIONS[:raise_range_error] = true
