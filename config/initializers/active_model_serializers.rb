# frozen_string_literal: true

# Flat object for one record and a plain array for a list.
# The json_api adapter would change that public shape.
ActiveModelSerializers.config.adapter = :attributes
