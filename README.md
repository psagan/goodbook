# README

Architectural and design decisions for this project.

## Quick start and manual testing

Prepare the database, start the server (`bin/rails server`), then try the API on `http://localhost:3000`.

Create a book:

```bash
curl -X POST http://localhost:3000/api/v1/books \
  -H "Content-Type: application/json" \
  -d '{
    "book": {
      "serial_number": "000123",
      "title": "Dune",
      "author": "Frank Herbert"
    }
  }'
```

Delete a book by `serial_number`:

```bash
curl -X DELETE http://localhost:3000/api/v1/books/000123 \
  -H "Content-Type: application/json"
```

## Decisions

### Database structure
- Primary keys use `bigint` instead of UUID. The app is internal-facing: the public identifier is already the book serial number or the reader library card number. Internal numeric ids are not exposed for guessing, so UUIDs would not add security in exchange for larger, slower indexes on foreign keys and joins.
- books `serial_number` and reader `card_number` are not treated as PK (Primary Key), they are treated as technical numbers given by library. Let's keep PK as a standard incremented pg key. `serial_number` and `card_number` generation are not under scope of this task. They are `strings` to allow specific format like `000001`.
- Book related fetch or destroy methods are using unique book's `serial_number` instead of the database id. Library staff already know this number, so the API does not expose the internal primary key. The column stays a unique string, which keeps leading zeros such as `000123`. It is safe as a public identifier because it is unique, stable, and not reassigned. Show, destroy, and borrow/return all use the same number.

### API Design
- I've decided to use versioned API under V1 directory. It's good to made such decision on the beginning for future API development.
- API workflow is based on exception handling and returingn proper error message based on exception details.