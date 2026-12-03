# frozen_string_literal: true

# Optional demo data. Run on demand with `bin/rails db:seed`.
# Book 000123 is left out so the README curl can create it.

readers = [
  { card_number: "000456", name: "Ada Lovelace", email: "ada@example.com" },
  { card_number: "000457", name: "Grace Hopper", email: "grace.hopper@example.com" },
  { card_number: "000458", name: "Alan Turing", email: "alan.turing@example.com" }
]

# 25 books: the default page holds 20, so the list has a second page.
books = [
  { serial_number: "100001", title: "The Left Hand of Darkness", author: "Ursula K. Le Guin" },
  { serial_number: "100002", title: "Neuromancer", author: "William Gibson" },
  { serial_number: "100003", title: "Kindred", author: "Octavia E. Butler" },
  { serial_number: "100004", title: "The Dispossessed", author: "Ursula K. Le Guin" },
  { serial_number: "100005", title: "Snow Crash", author: "Neal Stephenson" },
  { serial_number: "100006", title: "Parable of the Sower", author: "Octavia E. Butler" },
  { serial_number: "100007", title: "Dune Messiah", author: "Frank Herbert" },
  { serial_number: "100008", title: "Foundation", author: "Isaac Asimov" },
  { serial_number: "100009", title: "Hyperion", author: "Dan Simmons" },
  { serial_number: "100010", title: "The Handmaid's Tale", author: "Margaret Atwood" },
  { serial_number: "100011", title: "Never Let Me Go", author: "Kazuo Ishiguro" },
  { serial_number: "100012", title: "The Fifth Season", author: "N. K. Jemisin" },
  { serial_number: "100013", title: "Ancillary Justice", author: "Ann Leckie" },
  { serial_number: "100014", title: "Station Eleven", author: "Emily St. John Mandel" },
  { serial_number: "100015", title: "Piranesi", author: "Susanna Clarke" },
  { serial_number: "100016", title: "Circe", author: "Madeline Miller" },
  { serial_number: "100017", title: "The Name of the Wind", author: "Patrick Rothfuss" },
  { serial_number: "100018", title: "A Wizard of Earthsea", author: "Ursula K. Le Guin" },
  { serial_number: "100019", title: "The Hobbit", author: "J. R. R. Tolkien" },
  { serial_number: "100020", title: "Frankenstein", author: "Mary Shelley" },
  { serial_number: "100021", title: "Dracula", author: "Bram Stoker" },
  { serial_number: "100022", title: "Do Androids Dream of Electric Sheep?", author: "Philip K. Dick" },
  { serial_number: "100023", title: "Contact", author: "Carl Sagan" },
  { serial_number: "100024", title: "The Martian", author: "Andy Weir" },
  { serial_number: "100025", title: "Project Hail Mary", author: "Andy Weir" }
]

readers.each do |attrs|
  Reader.find_or_create_by!(card_number: attrs[:card_number]) do |reader|
    reader.name = attrs[:name]
    reader.email = attrs[:email]
  end
end

books.each do |attrs|
  Book.find_or_create_by!(serial_number: attrs[:serial_number]) do |book|
    book.title = attrs[:title]
    book.author = attrs[:author]
  end
end
