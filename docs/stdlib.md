# The standard library

The library ships inside the compiler and is written in Ziro.

Every file can use these without an import: `Console`, `Panic`, `List`, `Map`, `Set`, `Array`, `Bytes`, the number, `Char` and `String` helpers, `Platform`, `Hash`, `Result`, `Task`, `Job`, `dump`, and the interfaces and errors the language itself uses (`Error`, `Disposable`, `Iterable`, `Hashable`, `ParseError`, `Panicked`, `Cancelled`).

Everything else is imported from its area:

| Area | Types |
|---|---|
| `Std.Io` | `File`, `Directory`, `Path`, `IoError`, `IoErrorKind`, `ByteBuffer`, `Packed`, `Utf8Error` |
| `Std.Process` | `Process`, `Args`, `Option`, `Argument`, `Env`, `EnvName`, `Child`, `Captured`, `Cmd` |
| `Std.Tasks` | `Tasks`, `Shared`, `Cache`, `Channel`, `ChannelClosed`, `Group` |
| `Std.Http` | `HttpServer`, `Router`, `Request`, `Response`, `HttpClient`, `WebSocket`, `Cookie`, `Sessions`, `Html`, `Url`, `HttpLimits` |
| `Std.Text` | `Regex`, `RegexMatch`, `RegexError`, `Csv`, `CsvName`, `CsvReader`, `CsvWriter`, `CsvError` |
| `Std.C` | `CLibrary`, `CName`, `CHandle` |
| `Std.Encoding` | `Base64`, `Hex`, `Deflate`, `Gzip` |
| `Std.Crypto` | `SecureRandom`, `Password`, `AesGcm`, `Sha256`, `Hmac` and more |
| `Std.Math` | `Math`, `Random`, `Uuid` |
| `Std.Log` | `Log`, `LogLevel` |
| `Std.Time` | `Clock`, `DateTime`, `Date` and time zones. Named zones such as `Europe/Berlin` come from the system on Linux and are carried by the program on Windows |
| `Std.Reflect` | `Type`, `Value`, `ValueKind`, `FieldInfo`, `FieldError`, `Labeled`, `Callable` |
| `Std.Runtime` | `Os`, `Mem`, `Atomic`, `Threads`, `Gc`: the layer under the library, for library writers |

```zi
import Std.Io.{File, Path};

fn main(): void {
    Console::printLine(File::exists("no-such-file").toString() + " " + Path::extension("notes.txt"));
}
```
```text
false txt
```

If a file uses a type it does not import, the compiler's message names the import to add. These names are free for your own types, and `import Std.Io.File as DiskFile;` settles a clash in one file.

## Console

| Member | Meaning |
|---|---|
| `Console::print(text)` | Writes text. |
| `Console::printLine(text)` | Writes text and a line break. |
| `Console::printError(text)`, `Console::printErrorLine(text)` | The same on standard error. |
| `Console::readLine()` | One line of input without its line break, or `null` at the end of the input. |

## Numbers, booleans and characters

| Member | Meaning |
|---|---|
| `Int::parse(text)`, `Float::parse(text)` | A `Result` holding the number, or an error that says why the text is not one. |
| `n.toString()` | Works on `int`, `uint`, `float`, `bool` and `char`. |
| `Char::isLetter(c)`, `isDigit`, `isLetterOrDigit`, `isWhitespace` | Character tests. |

## String

| Member | Meaning |
|---|---|
| `s.length()` | The number of characters. |
| `s.byteLength()` | The number of UTF-8 bytes. |
| `s.byteAt(i)` | The byte at index `i`. |
| `s.byteSlice(start, stop)` | The bytes from `start` up to `stop`, as a string. |

### Patterns

A `Regex` is a pattern that texts are compared with and searched for. A text written where a `Regex` is expected is one. The compiler checks it, and a `\` is written once.

```zi
import Std.Text.{Regex, RegexMatch};

fn main(): void {
    string text = "from 2026-12-24 to 2027-01-02";
    Regex date = "(\d{4})-(?<month>\d\d)-(\d\d)";

    Console::printLine(date.matches(text).toString());
    if (RegexMatch first = date.find(text)) {
        Console::printLine("${first.text()} is in month ${first.named("month")} of ${first.group(1)}");
    }
    foreach (date.findAll(text) as d) { Console::printLine(d.group(3)); }
    Console::printLine(date.replaceWith(text, fn(d) => "${d.group(3)}.${d.named("month")}."));
}
```
```text
true
2026-12-24 is in month 12 of 2026
24
02
from 24.12. to 02.01.
```

| Member | Meaning |
|---|---|
| `r.matches(text)` | Whether a piece of the text fits. For the whole text the pattern begins with `^` and ends with `$`: `"^\d+$"`. |
| `r.find(text)` | The first piece that fits, or `null`. |
| `r.findAll(text)` | Every piece that fits. |
| `r.replace(text, by)` | The text with every such piece replaced. `by` goes in as it is, with no meaning for `$1`. |
| `r.replaceWith(text, fn(m) => ...)` | The same, with a function that says what comes in its place. |
| `r.split(text)` | The pieces between those that fit. |
| `m.text()`, `m.group(1)`, `m.named("year")` | What was found, and what a group of it found: `""` when the group took no part, which `m.has(1)` tells. |
| `Regex::parse(text)` | A pattern from elsewhere, such as a settings file. A `Result`, since it may be wrong. |
| `Regex::quote(text)` | The pattern that fits exactly this text. |

A pattern is made of these:

| Written | Fits |
|---|---|
| `.` `[a-z]` `[^a-z]` | Any character but a line break; one of these; one that is none of these |
| `\d` `\w` `\s` | `0-9`; `a-z`, `A-Z`, `0-9` and `_`; white space. `\D`, `\W` and `\S` are all others. |
| `\p{L}` `\p{Lu}` `\p{Ll}` `\p{Nd}` | Letters of every language; capital ones; small ones; digits. `\P{L}` is all others. |
| `a\|b` `(ab)` `(?<name>ab)` `(?:ab)` | One or the other; a group; a group with a name; brackets that are no group |
| `*` `+` `?` `{3}` `{2,}` `{2,5}` | Any number of times; once at least; once at most; 3 times; twice at least; 2 to 5 times. A `?` behind it takes as few as possible. |
| `^` `$` `\b` `\B` | The start and the end of the text; the edge of a word; no such edge |
| `(?i)` `(?m)` `(?s)` `(?x)` | Capital and small letters are the same; `^` and `$` fit at every line; `.` takes line breaks; spaces and `# comments` in the pattern mean nothing |

A value in a pattern stands for itself, whatever characters it has:

```zi
import Std.Text.Regex;

fn valueOf(string settings, string name): string {
    Regex line = "(?m)^${name} *= *(.*)$";
    foreach (line.findAll(settings) as found) { return found.group(1); }
    return "";
}

fn main(): void { Console::printLine(valueOf("a.b = 1\naxb = 2", "a.b")); }
```
```text
1
```

A search takes time in proportion to the length of the text, so nobody can keep a server busy with a text made for it. `(?=...)` and `\1` from other languages are not possible for that reason.

### Tables: CSV

`Csv` reads and writes tables as spreadsheets and databases export them. The first line names the columns, and each goes to the field with its name, whatever the case and with or without spaces:

```zi
import Std.Text.{Csv, CsvName};

struct Product {
    public string name;
    public decimal price;
    @CsvName("In stock") public int? stock;

    public constructor(this.name, this.price, this.stock);
}

fn main(): Result<void> {
    List<Product> products = try Csv::into<Product>("Name;Price;In stock\nPen;1.50;20\n\"Ink; blue\";7;\n");
    foreach (products as p) { Console::printLine("${p.name}: ${p.price}, ${p.stock ?? 0} left"); }
    Console::print(Csv::from(products));
    match (Csv::into<Product>("name,price\nPen,cheap\nInk,\n")) {
        Ok(all) => { }
        Err(e) => { Console::printLine(e.message()); }
    }
    return Ok();
}
```
```text
Pen: 1.50, 20 left
Ink; blue: 7, 0 left
name,price,In stock
Pen,1.50,20
Ink; blue,7,
line 2: price: "cheap" is not a number
  line 3: price is empty
```

| Member | Meaning |
|---|---|
| `Csv::into<T>(text)` | The rows as objects or structs, or an error that names each wrong cell with its line. |
| `Csv::from(list)` | A table of objects. |
| `Csv::parse(text)`, `Csv::write(rows)` | The rows as they are, each a `List<string>`. |
| `CsvReader::open(path)` | Reads a file row by row, for files of any size: `while (Product p = try reader.read<Product>())`. |
| `CsvWriter::create(path)` | Writes one row by row: `try writer.add(product)`, and `try writer.close()` at the end. |

Between the cells may stand a comma, `;`, a tab or `|`: the reader takes what the first line has most of, or what you give it. When writing, `separator: ';'` sets it. A text that begins with `=`, `+`, `-` or `@` and is no number gets a `'` in front, because a spreadsheet would run it as a formula, and it may come from a visitor; `formulas: true` leaves it out. `forExcel: true` puts a mark in front by which Excel reads letters such as é right.

## List

`xs := [1, 2, 3]` is a `List<int>`; `int[]` is the same type.

| Member | Meaning |
|---|---|
| `length()`, `isEmpty()` | Size. |
| `get(i)`, `set(i, v)` | Read and write one item. |
| `push(v)`, `pop()` | Add or remove at the end. |
| `unshift(v)`, `shift()` | Add or remove at the start. |
| `slice(start, end)` | A new list with the items from `start` up to, but not including, `end`. Without `end` it goes to the end of the list. |
| `reverse()`, `clear()` | Change the list in place. |
| `map(f)`, `filter(f)`, `reduce(initial, f)` | Build a new list or value. |
| `forEach(f)`, `any(f)`, `all(f)`, `find(f)` | Walk the items. |
| `toSet()` | The items as a `Set`. |
| `fixed()` | A copy that never changes, a `FixedList`, which tasks can share. |

A `FixedList` has the same methods for reading, and `toList()` for a copy that can change.

## Map and Set

Keys must be `Hashable`: `int`, `bool` and `string` are.

| Member | Meaning |
|---|---|
| `Map.set(key, value)`, `get(key)`, `has(key)`, `remove(key)` | `get` returns `V?`. |
| `Map.keys()`, `values()`, `length()` | Keys come in the order they were added. |
| `Set.add(item)`, `has(item)`, `remove(item)` | `add` returns `false` if the item was already there. |
| `Map.fixed()` | A copy that never changes, a `FixedMap`, which tasks can share. |
| `Set.toList()`, `length()` | Size and contents. |

## Files

In `Std.Io`. `File` methods return a `Result`, so use `try` or `match`.

| Member | Meaning |
|---|---|
| `File::readText(path)`, `writeText(path, text)`, `appendText(path, text)` | Whole-file helpers. |
| `File::exists(path)`, `File::delete(path)` | Check and remove. |
| `File::open(path)`, `create(path)`, `append(path)`, `createNew(path)` | Open a file. Use with `using`. |
| `file.readLine()`, `readAll()`, `write(text)`, `writeLine(text)`, `close()` | Work with an open file. |

`IoError` has a `kind`, the `path` and a `message()`. A string holds only UTF-8, so reading other bytes as text gives the kind `IoErrorKind::NOT_TEXT`; `File::readBytes` reads any file.

`Packed` reads files that travel inside the program. `pack = ["words.txt", "public"]` in `zi.toml` puts them there at `zi build`; under `zi run` the same call reads them where they are:

```zi
Bytes words = try Packed::read("words.txt");
List<string> names = try Packed::files("public");
```

## Process

In `Std.Process`.

| Member | Meaning |
|---|---|
| `Process::args()` | The arguments after the program name. |
| `Process::exit(code)` | Ends the program. |
| `Process::run(["program", "arg"])` | Starts a program, waits, and returns its exit code. |

### The command line

A class can hold what a program is started with. `@Option` marks what is given by name, `@Argument` what is given by its place:

```zi
import Std.Process.{Args, Argument, Option};

/// Copies a folder.
class Backup {
    /// The folder to copy.
    @Argument public string folder;
    /// Where the copy goes.
    @Option public string to;
    /// Says what it copies.
    @Option("v") public bool verbose = false;
    /// What to leave out.
    @Option public List<string> skip = [];
}

fn main(): Result<void> {
    // Args::into<Backup>() reads what the program was started with.
    Backup b = try Args::from<Backup>(["photos", "--to=/mnt/disk", "-v", "--skip", "drafts"], "backup");
    Console::printLine("${b.folder} to ${b.to}, ${b.verbose}, without ${b.skip.get(0)}");
    match (Args::from<Backup>(["--help"], "backup")) { Ok(o) => { } Err(e) => { Console::printLine(e.message()); } }
    return Ok();
}
```
```text
photos to /mnt/disk, true, without drafts
Copies a folder.

Usage: backup <folder> --to <text> [options]

  <folder>           The folder to copy.

Options:
      --to <text>    Where the copy goes. (required)
  -v, --verbose      Says what it copies.
      --skip <text>  What to leave out. (can be given several times)
  -h, --help         Shows this.
```

A field without a value is required, and one with a `?` is `null` when it is not given. `dryRun` is `--dry-run`. Fields can be texts, numbers, `decimal`, `bool`, `Date`, `DateTime` and enums, whose members are written small: `DARK_BLUE` is `dark-blue`. A `List<string>` takes several.

`Args::into` shows the help for `--help` and `-h` and ends the program. When something is missing or wrong it gives an error that names all of it, so with `try` in `main` the program ends with that. For commands, as in `shop orders --open`, look at the first argument yourself and give the rest to `Args::from<Orders>(rest, "shop orders")`.

### Settings from the environment

A class can hold what a program needs from its environment:

```zi
import Std.Process.{Env, EnvName};

class Settings {
    @EnvName("DATABASE_URL") public string databaseUrl;
    @EnvName("PORT") public int port = 3123;
}

fn main(): Result<void> {
    Settings settings = try Env::into<Settings>();
    Console::printLine(settings.port.toString());
    return Ok();
}
```

A field without a value is required. When variables are missing or wrong, the program stops and names each of them, never what they hold:

```
error: the settings are not complete:
  DATABASE_URL is missing
  PORT is not a whole number
```

On your own computer the variables can be in a file named `.env`, in the folder you start the program in, one `NAME=value` on each line. Variables of the system win over it. `Process::env("PORT")` reads both too. Keep `.env` out of git, since it holds passwords.

## Tasks

```zi
fn square(int n): int {
    return n * n;
}

fn main(): void {
    t := spawn square(9);
    match (t.wait()) {
        Ok(v) => Console::printLine(v.toString()),
        Err(e) => Console::printLine(e.message()),
    };
}
```
```text
81
```

`spawn` starts a call as a task. A `Task<T>` has `wait()`, which returns a `Result`, and `cancel()`. `waitAtMost(5000)` waits five seconds at most and then stops the task. A task that is not kept (`spawn send(mail);`, or `group.spawn(send(mail));`) writes its error or panic to the log. `Channel<T>` (in `Std.Tasks`) passes values between tasks with `send`, `receive` and `close`; `receiveWithin(500)` gives `null` when nothing came in half a second.

A task gets only what cannot change. `Shared<T>` holds what several tasks change, with `use`, `update`, `get` and `set`: see [What tasks share](language.md#what-tasks-share).

### Values kept for some time

A `Cache` keeps in memory what is slow to get, for all tasks:

```zi
import Std.Tasks.Cache;

fn slowRate(string currency): Result<float, Error> {
    Console::printLine("asking for ${currency}");
    return Ok(1.08);
}

fn main(): Result<void> {
    Cache<string, float> rates = new Cache<string, float>(seconds: 300, most: 1000);
    foreach (0..3 as i) {
        float rate = try rates.load("USD", fn() => slowRate("USD"));
        Console::printLine(rate.toString());
    }
    return Ok();
}
```
```text
asking for USD
1.08
1.08
1.08
```

| Member | Meaning |
|---|---|
| `new Cache<K, V>(seconds: 60, most: 10000)` | Keeps each value for 60 seconds and at most 10,000 of them. When there is no more room, those go that were used longest ago. |
| `c.has(key)` | Whether there is a value that is not too old. A `Cache<int, string?>` also remembers a `null`, such as for a user who does not exist, and `has` tells it from nothing. |
| `c.load(key, fn() => ...)` | The value, and when there is none, what the function gives, which is kept. When many tasks ask at once, the function runs once and the others wait for it. An `Err` goes to all of them and is not kept. |
| `c.get(key)` | The value, or `null`. |
| `c.set(key, value)`, `c.remove(key)`, `c.clear()` | Puts one in, takes one out, takes all out. |

After a change, `remove` what was made from it: `users.remove(id)`. A value that was just being made then goes to those who wait and is not kept. What a cache holds must not change, as for all that tasks share: `Cache<string, FixedList<int>>`, not `List<int>`.

## HTTP server

In `Std.Http`. The package `web` has more: middleware, checked input, folders of files.

```zi
import Std.Http.{HttpServer, Request, Response, Router};

fn main(): Result<void> {
    Router router = new Router();
    router.get("/hello/:name", fn(Request req) => Ok(Response::text("Hello, ${req.param("name") ?? ""}")));
    try HttpServer::listen("127.0.0.1", 3123, router);
    Console::printLine("The server has stopped.");
    return Ok();
}
```

### How a server ends

At the first Ctrl+C the server takes no more requests. Those under way get 10 seconds to finish, WebSockets are closed with the code 1001, and then `listen` returns: put behind it what has to be done at the end, such as `db.close()`. SIGTERM, which systemd, Docker and `kill` send, does the same, and so does closing the window. A second Ctrl+C ends the program at once.

`stop = 30` under `[http]` in `zi.toml` gives requests 30 seconds; the variable `HTTP_STOP` or `HttpLimits.stopMillis` does it too. Docker and systemd end a program by force after a time of their own, 10 and 90 seconds. Whatever the program does after its servers have stopped may take 10 seconds. Under `zi run --watch` Ctrl+C ends the program at once.

### Uploads

```zi
UploadedFile? photo = req.file("photo");
if (photo == null) { return Ok(Response::status(422)); }
try photo.save("photos/${id}.jpg");
```

A small file is in memory. From 1 MB on it goes to a temporary file while it arrives, so its size does not matter to the program. What was not saved is deleted once the request is answered.

| Method | What it gives |
|---|---|
| `file.save(path)` | Puts it there. A large one is moved, which takes no time on the same disk. |
| `file.size()` | Its size in bytes. |
| `file.start(12)` | Its first bytes, to see what kind of file it really is. |
| `file.content()` | All of it as `Bytes`. |
| `file.fileName`, `file.contentType` | What the browser says. Do not trust either: choose the name on your disk yourself. |

A form with files may have 50 MB. `upload = "2 GB"` under `[http]` in `zi.toml` allows more, and every other body may have 10 MB (`HttpLimits.maxBodyBytes`). A larger request gets a 413, and the log says which setting refused it. When a form is over 1 MB, `req.body()` is empty, since its files went to the disk.

### Downloads

```zi
return Response::file(req, "invoices/${invoice.id}.pdf", download: "invoice.pdf");
```

`Response::file` sends a file from the disk piece by piece. The browser can ask for a part of it, so a download that broke off goes on where it was and a video can be wound forward. It also asks whether its copy is still good. Without `download` the browser shows the file. The path must come from the program, never from what a visitor sent.

`response.forRange(req)` does the same for an answer that is in memory; give it an `ETag` header when the content can change.

### HTTPS

```zi
TlsConfig tls = TlsConfig::server(try TlsIdentity::fromFiles("shop/fullchain.pem", "shop/privkey.pem"))
    .withIdentity(try TlsIdentity::fromFiles("blog/fullchain.pem", "blog/privkey.pem"));
try HttpServer::listenTls("0.0.0.0", 443, router, tls);
```

- **Several domains:** the server shows the certificate that is for the name the visitor asks for, and the first one when none is. The names come from the certificates.
- **Renewal:** when certbot writes new files, connections from then on use them, a few seconds later at most. When the new files do not work, the server keeps the old certificate and writes a warning to the log.
- **Certificates for clients:** `tls.withClientCertificates(try TrustStore::fromPem(text))` lets in only clients that show a certificate which one of these roots issued. With `required: false` the others come in as well, and `req.clientCertificate()` is `null` for them. For calls to such a server, `HttpClient::withTls((try TlsConfig::client()).withIdentity(own))` shows yours.
- Visitors who come back go on from their last connection, which saves most of the work. Nothing has to be set for that, and servers that ask for certificates do not do it.

## Sessions

In `Std.Http`. `sessions.load(req)` gives the visitor's session, and `sessions.save(session, response)` keeps the changes; without it they are lost.

```zi
Session session = try sessions.load(req);
session.set("user", "7");                                    // a text
session.setObject("cart", cart);                             // anything with a JSON form
Cart cart = session.getObject<Cart>("cart") ?? new Cart();
return sessions.save(session, try Response::redirect("/"));
```

`getObject` gives `null` when there is nothing, or when an older version of the program kept something that no longer fits the class; the log then gets a warning. Keep little in a session: what changes elsewhere, such as a user's rights, belongs in the database.

## Logging

In `Std.Log`.

```zi
Log::info("order shipped", ["order": 17, "total": 49.5]);
Log::error("payment failed", e);
```

```
13:47:02 INFO  order shipped  order=17 total=49.5
13:47:09 ERROR payment failed  error="card declined"
```

`debug`, `info`, `warn` and `error` write a line to standard error. While an HTTP request is handled, its lines carry the request's id. `[log]` in [zi.toml](zi-toml.md) and `LOG_LEVEL`, `LOG_FILE` and `LOG_JSON` in the environment change what is written and where.

## C libraries

In `Std.C`. A class with `@CLibrary` lists functions of a library written in C, and they are called like any other:

```zi
import Std.C.{CHandle, CLibrary, CName};

@CLibrary("sqlite3", linux: "libsqlite3.so.0")
class SqliteC {
    @CName("sqlite3_libversion") public fn version(): string;
    @CName("sqlite3_open") public fn open(string path, Bytes db): int32;
    @CName("sqlite3_close") public fn close(CHandle db): int32;
}
```

`@CLibrary("sqlite3")` is the file `libsqlite3.so` on Linux and `sqlite3.dll` on Windows; `linux:` and `windows:` name another. A function without a body is one of the library's; it is always static, so you call `SqliteC::version()`. `@CName` gives the function's name in C when yours differs.

| In C | In Ziro |
|---|---|
| `int` | `int32` |
| `long long`, `int64_t` | `int` |
| `size_t`, `uint64_t` | `uint64` |
| `short`, `unsigned char`, ... | `int16`, `uint8`, ... |
| `double`, `float` | `float`, `float32` |
| `bool` | `bool` |
| `const char*` | `string`, or `string?` where it can be `NULL` |
| a pointer to memory C fills or reads | `Bytes` |
| any other pointer | `CHandle`, or `CHandle?` where it can be `NULL` |

Mind `long`: it has 64 bits on Linux and 32 on Windows.

A function that gives a pointer back through a parameter (`sqlite3 **db`) takes 8 bytes to write it in:

```zi
Bytes place = new Bytes(8);
int32 code = SqliteC::open("shop.db", place);
CHandle? db = CHandle::from(place);
```

- The types must match the library's documentation. Nothing can check them, and a wrong one can crash the program or damage its memory.
- The library is loaded at the first call. A missing library or function panics with its name. `@CLibrary("sqlite3", missing: "On Ubuntu: sudo apt install libsqlite3-0")` adds a line that says what to do.
- C must not keep `Bytes` or text after the function returns, and cannot call back into Ziro.
- Close what the library opens: a `CHandle` is an address, which the garbage collector leaves alone.
- While a C function runs, other tasks on the same thread wait, and a time limit takes effect once it returns.
- On Linux, text that C itself prints (`printf`) can be lost at the end of the program unless C is told to write it out (`fflush`).
- A package needs the `native` permission. On Linux, a program that calls C needs the system's C library (glibc); other programs stay free of it.
