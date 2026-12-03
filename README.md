# README

Architectural and design decisions for this project.

## Quick start and manual testing

Start the API and PostgreSQL:

```bash
docker compose up
```

The API is then on `http://localhost:3000`.

To run it on the host instead, prepare the database, start the server (`bin/rails server`), and use the same address.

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

List books. `borrowed` is true when the book has an open borrowing. The list is one page (`page`, `items`; default 20, max 100):

```bash
curl http://localhost:3000/api/v1/books
curl "http://localhost:3000/api/v1/books?page=2&items=5"
```

Fetch one book by `serial_number`, together with one page of its borrowing history. `page` and `items` apply to that history:

```bash
curl http://localhost:3000/api/v1/books/000123
curl "http://localhost:3000/api/v1/books/000123?page=2&items=5"
```

Borrow a book for 30 days. The reader is identified by `card_number`:

```bash
curl -X POST http://localhost:3000/api/v1/books/000123/borrow \
  -H "Content-Type: application/json" \
  -d '{
    "reader": {
      "card_number": "000456"
    }
  }'
```

Return that book. The open borrowing is the one for this `serial_number`:

```bash
curl -X POST http://localhost:3000/api/v1/books/000123/return \
  -H "Content-Type: application/json"
```

Delete a book by `serial_number`:

```bash
curl -X DELETE http://localhost:3000/api/v1/books/000123 \
  -H "Content-Type: application/json"
```

## Decisions

### Code design
- To keep controllers and models thin I implemented services - which are responsible for single operation like creat, update, delete, fetch.

### Database structure
- Primary keys use `bigint` instead of UUID. The app is internal-facing: the public identifier is already the book serial number or the reader library card number. Internal numeric ids are not exposed for guessing, so UUIDs would not add security in exchange for larger, slower indexes on foreign keys and joins.
- books `serial_number` and reader `card_number` are not treated as PK (Primary Key), they are treated as technical numbers given by library. Let's keep PK as a standard incremented pg key. `serial_number` and `card_number` generation are not under scope of this task. They are `strings` to allow specific format like `000001`.
- A book is borrowed when it has an open borrowing (`returned_at` is null). Only the list of books exposes that flag. At most one open borrowing per book is guaranteed by the partial unique index.
- Book related fetch or destroy methods are using unique book's `serial_number` instead of the database id. Library staff already know this number, so the API does not expose the internal primary key. The column stays a unique string, which keeps leading zeros such as `000123`. It is safe as a public identifier because it is unique, stable, and not reassigned. Show, destroy, and borrow/return all use the same number.

### Return reminders
An open loan lasts 30 days. Every day at 08:00 (`Europe/Warsaw`) a job sends two reminders for books that are still out: one while the due date is 1–3 days away, and one on the due date or later. The next run catches a missed day. The message states the real due date. Each book is its own job, so one failure does not stop the others. A reminder already stored for that loan is skipped.

The app does not send real email. The payload (`to`, `subject`, `body`) is written to the log and stored on `reminders`. In development, Letter Opener opens the message in a browser. In a container without a desktop that window may not open; the file still lands in `tmp/letter_opener`, and the payload stays in the database. Production does not deliver mail. Run `bin/jobs` so the daily schedule fires.

### API Design
- I've decided to use versioned API under V1 directory. It's good to made such decision on the beginning for future API development.
- API workflow is based on exception handling and returingn proper error message based on exception details.
- Book index and the borrowing history on a single book are paginated with [Pagy](https://github.com/ddnexus/pagy). A page is `{ data, links, meta }`. `links` has `first`, `last`, `prev`, and `next` (`null` when that page does not apply). `meta` has `current_page`, `items_per_page`, `total_count`, and `total_pages`. Query params are `page` and `items` (default 20, max 100). A page past the end returns 416.
- `GET /api/v1/books/:serial_number` returns the book and one page of its borrowing history together. The history is a second query with the reader preloaded, not a join onto the book row. Records stay flat objects from the attributes adapter. This is the pagination envelope used by JSON:API collections, not a full JSON:API document.

### AI
- I use AI for speedup development and codebase exploration.
- To shape how AI generates results I created multiple, nested AGENTS.md files which are updated incrementaly during development (new observations and rules are
added to dedicated file). 
- I own the architecture and each strategic decision in the code. AI is used to generate boirelplate code (eg: specs). I have the rule: that I must understand everything what is generated by LLM - if something isn't clear I adjust it or ask for correction (then add proper rule in AGENTS.md).

## What's missing

There is no endpoint to create a reader, but `docker compose exec web bin/rails db:seed` fills the database with books and readers, including card `000456` from the borrow example. `docker compose exec web bin/rails db:clear` removes those records and leaves the tables in place.