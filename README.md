# README

Architectural and design decisions for this project.

## Decisions

### Database structure
- Primary keys use `bigint` instead of UUID. The app is internal-facing: the public identifier is already the book serial number or the reader library card number. Internal numeric ids are not exposed for guessing, so UUIDs would not add security in exchange for larger, slower indexes on foreign keys and joins.
- books `serial_number` and reader `card_number` are not treated as PK (Primary Key), they are treated as technical numbers given by library. Let's keep PK as a standard incremented pg key. `serial_number` and `card_number` generation are not under scope of this task. They are `strings` to allow specific format like `000001`.

### API Design
- I've decided to use versioned API under V1 directory. It's good to made such decision on the beginning for future API development.
- API workflow is based on exception handling and returingn proper error message based on exception details.