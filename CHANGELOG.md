# Changelog

What each version of Ziro brings, the newest first. Until 1.0 a new middle number (0.7 to 0.8) may change how existing code behaves: look under "Changed" before you update.

## 0.14.2

- **Fixed:** a package that reads a line or a key with `Console::readLine` or `Console::read` was said to use the network, since 0.14.0. It needs no permission for that.
- **Fixed:** `zi remove oauth` and `zi update oauth` said that there is no such package when it calls itself `OAuth`, as the one that `zi add oauth` brings does.

## 0.14.1

- **Fixed:** building a program could end with "panic: the range ... is out of bounds" when a label such as `@Length(3, 20)` of the package `web` stood further down in its file than the file that declares the attribute is long. 0.14.0 brought this to the attributes of packages; those of a program had it before.

## 0.14.0

- **`null` in lists, maps and results:** `List<int?>`, `List<string?>`, `Map<string, int?>`, `Result<int?>`, and the same with several types, `List<int|string>` and `Result<int|string>`. A `null` is an element like the others, `list.withoutNulls()` leaves them out, and `map.has(key)` tells a `null` that is there from a missing key. JSON reads and writes them, `==` compares two `int|string`, a `Task` can give an `int?`, and a `Cache<int, string?>` remembers what was not found (`cache.has(key)`). Sorting a list with `null` in it, a `null` as a key, and a `Channel` or an `Iterator` of them are errors that say why.
- **`"${n ?? "none"}"` works when `n` is a number,** and so does `"${ok ? 5 : "five"}"`: inside `${ }` of a text or a page the two sides may be of different types, since each becomes text. Everywhere else, and in SQL, they still need one type.
- **A panic names the place first,** then the function: `#0  src/Shop/Pick.zi:6:29  Pick<int>.first()`. Generic code has its types with it. `zi run` and `zi test` give the path from the folder you started them in, also `../src/main.zi`, so a click in the editor's terminal opens it. The log, `panicked.trace()` and the `calls` of the JSON log look the same way.
- **Friendlier tips** under the compiler's messages, all in one voice.
- **A panic shows the calls inside packages too,** such as `vendor/web/src/App.zi:101:120`. They were left out. Up to 35 steps are shown, it was ten, and the line after them says how many more there are.
- **Unknown names:** "Unknown name 'total' in this scope.", "Unknown function 'counts'.", "Unknown type 'Mathh'.". A tip says when the name belongs to a block that has ended, and a misspelled field or method of the class gets its "Did you mean 'this.size'?".
- **`Map<string, int> m = [];`** says that `[:]` is the empty map, and `n.toFloat()`, `text.toInt()` and the like say how it is done here: `n as float`, `Int::parse(text)`.
- **No false "out of memory" any more.** `File::readText`, `readAll`, `Console::readLine` and folder listings stopped a program at 16 MB, and `readBytes` at 1 GB. They read what there is now, as long as the computer has memory for it. When the system refuses more memory, a program first uses up and collects what it has itself before it gives up.
- **Other tasks go on while `Console::readLine()` waits.** They stood still until someone pressed Enter. When several tasks read, each line goes to one of them, the first to who asked first.
- **Lines of standard input got lost** when two tasks read them on two threads.
- **Many more tasks on Windows:** a waiting task sets aside 96 KB there in place of 256, and gets more when it needs it.
- **Faster:** `String::join`, `replace`, `lines`, `toLower` and `toUpper`, long lines of a file (a line of 64 MB took 10 seconds), and starting a program with very many arguments. Counting words with `split`, `toLower` and a map takes half the time it did, as do all maps with texts for keys; `CsvReader.read<T>()` and unpacking gzip take about 60% of it, `CsvReader.next()` and packing gzip less too, and packed text is 3% smaller.
- **A function with thousands of variables** says "stack overflow" in a task when they do not fit. The program crashed.
- **More arguments than Linux passes to a program** are an `Err` of `Process::start`, and -1 from `Process::run`.

## 0.13.0

**Changed, look before you update:** an uploaded file has a method where it had a field: `try file.content()` in place of `file.content`, since a large one is read from the disk. `file.save(path)` and `req.file("photo")` are as they were.

- **Servers end well.** At the first Ctrl+C, at SIGTERM (systemd, Docker, `kill`) and when the window closes, a server takes no more requests, gives those under way 10 seconds, says goodbye to its WebSockets, and `listen` returns: what stands behind it, such as closing the database, runs. The second Ctrl+C ends the program at once. `stop` under `[http]` in `zi.toml` changes the 10 seconds.
- **Uploads of any size:** files in a form go to a temporary file from 1 MB on, while they arrive, and what is not saved is gone after the request. A form may have 50 MB, or what `upload = "2 GB"` under `[http]` says. A request that is refused for its size is in the log, with the setting to change.
- **`Response::file(req, path)`** sends a file from the disk, whatever its size. A download that broke off goes on where it was, a video can be wound forward, and a browser that has the file already is told so. With `download: "invoice.pdf"` it is saved under that name. `response.forRange(req)` does the same for content in memory, and `ContentType::of("logo.png")` names the kind of a file.
- **Several certificates on one server:** `TlsConfig::server(shop).withIdentity(blog)` uses the one that is for the name the visitor asks for.
- **Renewed certificates are taken while the server runs:** `TlsIdentity::fromFiles` notices when certbot has written new files.
- **Faster reconnects over TLS 1.3:** who comes back goes on from the last connection, without certificates and signatures. `HttpClient` and the database clients do so too.
- **HTTPS takes a fraction of the work:** the arithmetic of RSA, P-256, P-384 and X25519, and SHA-256 and SHA-512, are written in assembly now, with the newer instructions of a processor where it has them. A signature with an RSA key of 2048 bits takes 1 ms instead of 19, one with P-256 under 0.1 ms instead of 4.5. That goes for servers, `HttpClient`, database connections with TLS and `Sha256` in your own code. `bench/tls` compares servers over HTTPS with Go, Node.js and nginx.
- **Large answers over HTTPS go out twice as fast:** the data is encrypted in the place it is sent from. It was copied seven times before.
- **Certificates for clients:** `tls.withClientCertificates(roots)` lets in only who has a certificate from you, and `req.clientCertificate()` says who it is. A client shows its own with `TlsConfig::client()` and `withIdentity`.
- **`zi run` and `Process::run`** leave Ctrl+C to the program they run, so a server under `zi run` ends well too.
- **A page hears at once that its WebSocket has ended.** It waited until the server's handler was done.
- **The id of a request** has 12 characters in place of 8.
- **The page of `zi run --trace` shows a request as soon as it is done.** It asked every 0.7 seconds; now one connection stays open and `zi` sends what is new.
- **`zi upgrade`** says what is wrong with a version that does not exist or is not one, and how to come back from one that has no `zi upgrade` yet.
- **Named time zones on Windows:** `TimeZone::named("Europe/Berlin")` works there now, with the same rules as on Linux. A program that uses it carries the tz database (2026f), which makes it about 130 KB larger.
- **An `int` becomes a `decimal` by itself**, wherever a value goes: `decimal total = count;`, arguments, results, lists. It was only so in calculations. `n as decimal` works too.
- **`slice` of lists and `Bytes`** goes to the end when the second position is left out, as that of strings does.
- **`int a;`** says that the variable needs a value, and which one would suit the type.

## 0.12.0

**Changed, look before you update:** what a visitor, a file or a database sends can no longer cause a panic in these places. They give a `Result` now, so add a `try`:

- `Password::hash` and `Password::bcrypt`: a password with the character 0 in it.
- `response.withHeader`, `addHeader`, `expireCookie` and `Response::redirect`: a line break in a name, value or URL. A handler can return them as they are: `return Response::redirect("/");` in place of `return Ok(Response::redirect("/"));`.
- **What tasks share must not change.** `spawn` checked that already, and now everything else that runs in several tasks does too: a route's handler, a WebSocket's, what a `Channel` passes on, and what opens a database connection. A handler that adds to a list in its controller lost entries without a word; now it is an error that names the field and shows what to write. For most programs that is `FixedList<string>` for a list that stays as it is, or `Shared<List<Order>>` for one that changes. A `var` field that is only set in the constructor needs its `var` taken away. `Json`, `Response`, `Cookie` and `Bytes` can change too, so they no longer go to other tasks (`Bytes` with `.fixed()`).
- `json.push` and `json.set`: a value that is not an array or object. New JSON is easier to write as a literal, `Json reply = ["id": 17, "tags": tags];`, or from a list or map with `Json::from`.

- **Patterns:** `Regex date = "(\d{4})-(\d\d)-(\d\d)";` with `matches`, `find`, `findAll`, `replace`, `replaceWith` and `split`, from `Std.Text`. The compiler checks a pattern in the code, and a `\` in it is written once. The time a search takes grows with the length of the text and nothing else, so no text can keep a server busy.
- **`zi upgrade`** puts the newest release of Ziro in the place of the one you have, after comparing it with the sums of the release and trying whether it runs. `zi upgrade 0.12.0` takes a certain version.
- **`zi` says when a newer version is out,** in one line at the end of a command and once a day at most. It looks in the background, so no command waits for it. Without a terminal and on build servers it does not look, and `ZI_NO_UPDATE_CHECK=1` switches it off.
- **Command line options:** `Args::into<Backup>()` fills a class from what the program was started with: `@Option public string to;` is `--to`, `@Option("v")` is `-v` too, and `@Argument` takes a place. `--help` comes by itself, from the `///` comments of the fields, and what is missing or wrong is named all at once.
- **CSV:** `Csv::into<Product>(text)` reads a table into objects by the names in its first line, `Csv::from(products)` writes one, both from `Std.Text`. Wrong cells are named with their lines, a separator other than the comma is found out, and texts that a spreadsheet would run as a formula are made harmless. `CsvReader` and `CsvWriter` go through files of any size.
- **`Cache`** in `Std.Tasks` keeps values in memory for some time: `users.load(id, fn() => findUser(id))`. When many requests want the same one, it is got once and the others wait for it.
- **A `Result<User, DbError>` goes where a `Result<User, Error>` is wanted.** It took `Ok(try findUser(id))`. That goes for every error: one that extends another, and several such as `IoError|ShopError`, which are an `Error` outside of a `Result` too.
- **Functions inside generic code know its types:** in a class `Box<V>`, `fn(V a): V { V b = a; ... }` said that `V` is unknown.
- **`Env::into` fills enums,** by the name of a member, and `float32` fields.
- **`Shared<T>`** in `Std.Tasks` holds a value that several tasks change: `visits.update(fn(int n) => n + 1)`. One task has it at a time, so no change gets lost, and the value stays inside. A task that would wait while it has one, for a query or another task, panics.
- **`FixedList`, `FixedMap` and `FixedBytes`** never change, so any number of tasks can read them: `FixedList<string> origins = ["https://a.com"];`, or `list.fixed()`.
- **`shared fn(Request): Response`** is the type of a function that several tasks can run, for those who write packages, and `shared interface` asks the same of every class that implements it.
- **Functions can take and give a value that may be missing:** `fn(int): User? find = ...`. It was an error.
- **`zi new shop`** starts a project: a program, a web app with pages (`--web`), one that answers with JSON (`--api`), a program with a window (`--desktop`) or a package (`--package`). Without an option it asks. Each runs at once and has a test.
- **`zi run --watch`** puts the code you save into the running program, which keeps what it has in memory: sessions, open WebSockets, connections. Where the new code would not fit, as when a class got other fields, the program starts anew and `zi` says why. In a web app the open pages load again by themselves, also when a stylesheet or a script was saved.
- **`zi run --trace`** shows where the time goes: a line under each request in the terminal, and a page at `http://localhost:3124` with a time line of your functions, database calls, requests to other servers and waits. It says when a request sends the same query over and over.
- **Debugging in Visual Studio Code:** a click beside a line sets a breakpoint, F5 starts. The program stops there with its variables to open, their fields and items too, and goes on line by line, into a function or out of it. It stops at every panic as well, with the message, before the task ends. Breakpoints work in pages, can have a condition, and can write a message in place of stopping. `zi debug` is what editors run for it.
- **`Gzip`** in `Std.Encoding` reads and writes the format of `.gz` files, which HTTP uses too: `Gzip::compress(data)`, and `Gzip::expand(data, max)`, which stops at a size you give.
- **`HttpClient` asks for compressed answers and unpacks them,** so JSON from other servers arrives in a third of the bytes or less. `withLimits` counts the bytes after unpacking. A request with its own `Accept-Encoding` gets the answer as it came.
- **`Deflate` compresses about three times as fast,** to the size `gzip` reaches.
- **`response.withBody(bytes)`** gives a response another body, for middleware.
- **Lists sort by themselves:** `prices.sort()`, `names.sorted()`, `prices.sort(descending: true)`. `items.sortBy(fn(i) => i.price)` sorts by what you name, `sortedBy` gives a copy. Numbers, texts, dates, enums and classes with `compare(Other other): int` have an order. `sort(fn(a, b) => ...)` stays for any other.
- **`[0..5]` makes a list of a range,** and `...` puts another list or map into a literal: `[...prices, 50]`, `["port": 3123, ...defaults]`. `foreach (0..5 as i)` still makes no list.
- **A `foreach` whose body adds to or removes from the list it goes through is an error now** (ZI4063): elements were skipped without a word. `break` or `return` right after the change is fine, and so is removing from a map.
- **Files inside the program:** `pack = ["public", "migrations"]` in `zi.toml` puts them in at `zi build`, so that one file is all you hand out. `Std.Io.Packed` reads them, and so do `app.files` of `web` and the migrations of `orm`.
- `zi build`, `zi run` and `zi test` say what is wrong in `zi.toml`. They built without its settings before, and only `zi check` said why.
- **Desktop programs:** the package `desktop` shows the pages of a `web` app in a window of its own, drawn by the installed Edge or Chrome. `zi new notes --desktop` starts one, with `sqlite` for its data.
- **`console = false`** in `zi.toml`: a Windows program that opens no console window.
- **SQLite:** the package `sqlite` opens a database that is one file, with no server to run: `Db db = try Sqlite::open("shop.db");`. `orm` works with it from its next version on.
- **`db.close()`** closes the connections of a database.
- **A `decimal`, `Date` or `DateTime` field can be filled from a text** such as `2026-12-30 09:15:00`, for databases without such types.
- **`channel.receiveWithin(500)`** waits half a second at most.
- **`@CLibrary(..., missing: "...")`** says what to do when a C library is not installed. Calls into C are a fifth faster.
- **`spawn work(fn() => ...)`** took no function written in the call, even for a parameter that is a `shared fn`.
- **A class can have a static decimal:** `public static decimal VAT = 7.5;`.
- **Reading JSON into a struct with a list, a map or an object in it** stopped the compiler with a panic. It works now, and a field that is missing gives an error with its name.
- **Two small writes to a socket and a read no longer take 40 ms.** The system held the second write back until the other side confirmed the first. This applied to every TCP connection where a message goes out in parts.
- **`zi build` replaces a program that is running** on Linux, such as a server you update. It said "cannot write". What runs goes on with the old code until you start it again.
- **`zi check` reports a `main` with a wrong return type** in a project. It said `ok`, and `zi build` gave the error.
- **A database pool lends the connection that came back last first.** A page with seven queries one after the other opened seven connections; it now needs one. The same goes for `Pool`.
- **`zi run` and `zi build` outside of a project** say that the folder has no `zi.toml`, and a mistyped option of `zi run`, such as `--trase`, is an error. The program got it as an argument.
- **An error about the value in `Ok(value)`** marks the value, so that the light bulb puts `try` in the right place.
- **`zi doc`** makes a website from the `///` comments of a project, with a page for each type and a search. `zi doc File::readText` shows the documentation of a name in the terminal, from the project, its packages or the library.
- **`zi fmt`** gives code one look: indentation, spaces, the `{` of a body, empty lines, and imports, which it sorts and clears of those the file does not use. Line breaks stay where you put them, and in pages the HTML stays as it is. `zi fmt --check` only lists what is untidy, for a build server. Editors offer it as "Format Document".
- **The light bulb puts problems right:** it imports a name that is missing, changes a name to the one that was meant, adds the missing cases to a `match`, writes the methods of an interface that a class lacks, and puts `try` in front of a `Result`. Imports that a file does not use are faded, with a fix that removes them, and "Organize Imports" sorts them as `zi fmt` does.
- **Editors rename and find all uses:** F2 gives a variable, field, method, type, enum member, label or page a new name everywhere in the project, in pages too. A file that has the name of its class moves along, and so does a page. The project is compiled with the new name first: when it would not work, or would mean something else, nothing changes and the editor says why. Shift+F12 lists all uses of a name.
- **Hovers for labels and for the names of arguments,** and F12 on them.
- **An editor reported errors for pages in `Views/` beside `src/`** although the program was built without any. It now reads the same files as `zi build`.
- **F12 could go to a word in a label or a comment** in place of the declaration.
- **Editors list the names that can stand at the cursor:** the fields and methods of a value after its dot, what a class has after `::`, the cases that a `match` still lacks, the parts of an import, labels after `@`, and by themselves the variables around, the functions and types of the program and the library, keywords, and blocks for `if`, `foreach`, `while`, `match`, `fn`, `class` and a test. Each has its type and its documentation. Taking a function writes its brackets, and a box shows its parameters and which one comes next. Taking a type that is not imported yet writes the import. It works in code that is only half written, and in pages.
- **An editor could lose the language server** over a `<` in unfinished code.
- **Several names in one declaration:** `var int width = 0, height = 0;` and `public string name, email;`, for variables and fields of one type.
- **`condition ? a : b`** chooses between two values: `user != null ? user.name : "guest"`. Several can follow each other: `n > 100 ? "large" : n > 10 ? "medium" : "small"`.
- **Functions in one line:** `fn offset(): int => (this.page - 1) * this.size;` for a function or method that is one expression. For `void` a call or an assignment stands behind the `=>`: `fn hit(): void => this.count++;`.
- **`if (string site = req.header("Origin"))`** looks a value up, and runs the body when it is not `null`, with `site` as a plain `string`. More conditions follow behind `&&`: `if (string site = req.header("Origin") && site != "")`. `while` can do the same.
- **`match` works on numbers, texts, characters, bools and decimals,** with several values in an arm and with ranges: `match (score) { 0..50 => "low", 50..=100 => "good", -1, -2 => "absent", _ => "not a score" }`. It took only enums, `Result` and unions. An enum can have several members in an arm too, and a value that may be `null` an arm for `null`. A match has to cover every value, and an arm that can never be reached is an error. With many numbers or texts it finds the arm in a few steps: with 128 numbers up to nine times as fast as one test after the other.
- **`match` without a value** chooses by conditions, in place of a long `else if`: `match { weight > 100 => "large", weight > 10 => "medium", _ => "small" }`.
- **The install commands no longer seem to hang.** They show how far the download is, go on where it stopped when the connection breaks, and download nothing when that version is installed already. Windows PowerShell asked a security question in the middle, which is gone. Installing also works while an editor uses `zi`. On Windows, `zi` works at once in the window it was installed from.
- **"Did you mean ...?"** When a name does not exist, the message names the one that is spelled almost like it: variables, functions, fields, methods, types, imports, enum members, named arguments, keywords (`retrun x;`), and the commands and options of `zi` itself. It knows what other languages call some things (`xs.add`, `s.length`, `boolean`, `print`), and says `this.total` when only `this.` is missing. When nothing is close, it says nothing.
- **One mistake gives fewer errors:** a missing comma between two arms of a `match` gave an error for every word up to the end of the function, `Task<void>` gave dozens without a place (a task without a result is a `Job`, as the message now says), a misspelled first word of a declaration gave one error for every word that followed, and an unknown type gave a second one for the empty list it was declared with.
- **`zi why ZI4002`** explains the code of an error or a warning, with a wrong and a right example. There is an explanation for every code, and the last line under errors names the command.
- **`zi why <package>`** says why the project has a package: whether `zi.toml` lists it, which packages need it, where it comes from, what it is allowed to do and what for, and which files import it.
- **Editors show the tips** under the message of an error.
- **Compile errors show the code.** Under each error is its line with a mark under the wrong part, and for many a tip with the code to write: how to read a number from text, what to do with a value that may be null, how a function is declared. The first line of an error is as before. `zi run`, `zi build` and `zi test` show ten errors that way and the rest in a line each, `zi check` all of them.
- **What other languages write gives one error with Ziro's way to say it:** `for (;;)`, `let`, `const`, `try { } catch`, `throw`, `===`, `?.`, `and`, `{1, 2}`, `x: int`, a function without a return type. Most of these gave several errors that did not help.
- **A constructor without a body** that fills no field is one error with a tip. It was a dozen.
- **A word of the language as a name** (`int class = 5;`) is one error, also when the name is used further on. It could be ten.
- **Adding a text that may be null** says what to do about the null. It advised something that does not work.
- **Fewer errors that follow from another one:** after a character that means nothing, a string that does not end, an argument with a wrong name, or a class whose fields have no values. An error about a name behind a dot stands at that name.
- **Panics say more.** The message has the values (`index 4 is out of bounds: the list has 0 items`), `zi run`, `zi test` and programs built with `--debug` show the line of code with a mark under the part that failed, and every call is listed with its function and column. A program from `zi build` without `--debug` still holds none of your code.
- **The log lists the calls** that led to a panic in a request or a task, each on its own line, or as `calls` in JSON. The error is only the message now, without "the task panicked".
- **`Panicked.trace()`** gives that text. The entries of `Panicked.places` have the column too: `main.zi:4:16`.
- **JSON is read and written without a tree in between:** `json.into<T>()` and `Json::from(value)` go straight between the text and your objects. A server that reads and answers 50 objects handles about 70% more requests per second. Reading single values by hand (`json.get("name")`) costs somewhat more than before.
- **Tighter loops:** going through a list takes about a fifth less time and writing to one a third less. Programs are smaller, and the compiler builds itself in a tenth less time.
- **A number too large for a `float32` field is an error** when it comes from JSON, a form or a database. It was a panic.
- **Large objects are found room for at once.** Everything over 4 KB made the program look through all of its free memory, again and again while it was being tidied. Free memory is now sorted by size. The compiler builds large projects in a third less time.
- **Shorter pauses for programs that keep much in memory:** while the collector looks for what is still in use, helper threads look with it, one for each worker. A server with 400,000 objects in memory answers about a quarter more requests per second on two cores, and its slowest 1% take 32 ms in place of 57. Below 4 MB nothing changes. The compiler builds itself in a tenth to a fifth less time, as very long lists are looked through in parts.
- **`json.toBytes()`** gives a JSON value as bytes. A JSON answer is copied less often.
- **With `--single-thread` the tasks take turns too:** one that computed for long held up all the others. A second thread only watches the clock; your code still runs on one.
- **A program with several threads could crash, very rarely:** when a task ended just as another thread began to tidy the memory, what a third task was using could be freed.
- **A task could get lost, and the program waited for it for ever.** It took two requests to let go of the main thread within a few millionths of a second, so it was rare, and only happened to tasks that compute for a long time.
- **Three rare faults in programs with several threads:** a thread going on after a collection could miss that the next one had begun already, and run while its memory was being looked through; a task could be moved off its thread while it held a lock that all threads share; and a task past its time limit could be stopped in the middle of the library's code.

## 0.11.0

- **Sessions keep objects:** `session.setObject("cart", cart);` and `session.getObject<Cart>("cart")`, which is `null` when there is none, or when it was kept by an older version of the program and no longer fits. The log then gets a warning.
- **`ByteBuffer` takes more, with fewer copies:** `pushInt`, `pushTextRange`, `pushBuffer`, `copyTo`, and `new ByteBuffer(500)` when the size is known.

### Faster, in less memory

Measured with a small web app and a MySQL database, on two cores.

- **A server takes a small part of the memory it took:** 32 MB with 500 clients loading a page at once, where 0.10.0 took over 700 MB, and 9 MB with 50 clients on a plain route, where it took 46 MB. The variables of a function share their places on the stack, so a waiting task needs 4 KB. The collector no longer lets the program grow to three times what it holds, unless collecting would take much of its time. And requests that are done are no longer kept alive by the lists they waited in.
- **Memory goes back to the system.** A program that has had nothing to do for a second collects and gives back what it does not need: that server is at 4 MB again soon after its clients leave. It used to stay at its largest until it ended.
- **Pages and JSON are answered 1.5 to 1.9 times as fast,** and with 500 clients the slowest answers take a fifth of the time (90 ms in place of 509). Text and bytes are copied in blocks and fewer times, an answer leaves half the garbage, small maps look a key up without a table, and the route is found without making anything on the way.
- **A request that has a database connection goes first** when both it and others can run, and so does an answer that is ready to be sent.
- **A value sent to a `Channel` wakes one task,** the one that has waited longest. It used to wake all that waited, which took most of the time when hundreds did.
- **`zi build` takes about a quarter less time** for a large project, and less memory.

## 0.10.0

Update if you run a web server: an answer with 204 or 304 could spoil the next one on the same connection.

### New

- **Pages: HTML in files of its own.** `Views/Posts/show.zhtml` is HTML with `${values}`, `@if` and `@foreach` in it, and becomes a function: `Response::html(show(post))`. Pages are checked and compiled with the program, values are escaped for where they stand, and a page can have a `@layout`. See "Pages" in the language guide.
- **`return`, `break` and `continue` after `??` and as the body of a `match` arm:** `string line = Console::readLine() ?? break;` and `Err(e) => return 0,`. The match may give a value.
- **An assignment as the body of an arm or a lambda:** `Ok(n) => total += n,` and `Err(e) => failed++,`.
- **`zi run` and `zi build` without a path** take the project in the current folder, as `zi test` and `zi check` do.
- **`Ok([])`, `Ok([:])` and `Ok(7.50)`** take their type from the `Result` that is expected. An empty list needed a variable of its own.
- **A `decimal` parameter can have a default with a fraction:** `decimal rate = 7.5`.
- **A function that may be `null` can be called once it was checked,** such as one from a map: `op := ops[sign]; if (op != null) op(3, 4);`.
- **`assertEquals` and `assertNotEquals` take any two values that fit together:** `assertEquals(5, order.total)` for a `decimal`, enums, and values that may be `null`. Lists, maps and sets are equal when they hold the same, and failures show texts in quotes.
- **Generic functions find the type from all arguments:** a number in the source takes the type of the other argument, and of two types the wider one is used.
- **`Ok()` in a `match`** is the success of a `Result<void>`, like `Ok` without the parentheses.
- **`%` and `%=` work with `decimal`:** `10.50 % 3` is `1.50`, exactly.

### Changed

- **`zi check` checks the code and the tests,** and takes a single file too. It only read `zi.toml` before, so a project with errors in it could be "ok".
- **The failure of a task that nothing waits for goes to the log:** `spawn send(mail);` as a statement of its own used to lose an `Err`, and a panic too. A task that is kept in a variable says nothing by itself, as before.

### Better messages

- **A panic says where it happened:** the file and line, and the calls that led there, in optimised programs too. For a task, the line is in the error's message, and all of them are in `Panicked.places`. A failed test in `zi test` shows its line. Programs run as fast as before and grow by a few KB.
- **A port that cannot be opened is named:** `cannot listen on 127.0.0.1:80: permission denied`.
- **The editor warns when a variable hides another one:** `{ int y = 7; }` makes a new `y`, where `y = 7;` may have been meant. `zi build` and `zi run` stay quiet.
- **Removing a folder that is not empty says so,** in place of "the file operation failed".
- **A missing `;` or `)` is reported where it is missing,** at the end of its line. The message used to point at the start of the next one.

### Fixed

- **Generic structs can be compared and kept in lists:** `Pair<string, int>[]` did not compile.
- **A lambda can declare a variable with the name of one outside it.** The compiler took it for the outer one, and refused it when that was a `var`.
- **Tasks that compute use all cores.** Two such tasks on two cores took as long as one after the other: both were moved to the same worker. A task moves only when a worker is free; otherwise it takes turns where it is.
- **Answers with 204 and 304 have no body.** `Response::status(204)` sent its text after the head, and a browser that used the connection again took it for the next answer.
- **`return Ok(try save());`** for a `Result<void>` crashed the compiler. It is an error now that says what to write.
- **`logQueries` doubles the quotes in values,** so a value cannot look like a part of the query.

## 0.9.0

Update if you run a web server, show user text in pages, read files or JSON from strangers, or use HTTPS.

### Security

- **`Html` did not escape everything.** With spaces around `=`, an empty value before the address, a scheme split over two values, an apostrophe in a comment or a lone `<`, a value could run as script. `data` is now checked like `href`.
- **One request could stop a web server from taking new connections**, when the system ran out of them. It now logs that and goes on. A panic closes its connection.
- **Requests that two servers can read differently are refused:** two ways to give the length, an unknown `Transfer-Encoding`, a signed length, two hosts, and odd characters in names. So are paths with `..` or control characters.
- **A header value with a line break panics** (`withHeader`, `addHeader`), so text from a user cannot add headers to a response.
- **Small requests could cost a lot of time or memory:** forms with many fields, uploads with odd boundaries, endless trailers, a body sent very slowly, map keys chosen to collide.
- **The HTTP client waits no longer than its time limit** for a server that sends a little at a time, and refuses two different lengths.
- **A TLS read ends when its time limit does.** Data that came a byte at a time inside one record started it again, for servers and clients.
- **A promised body takes no memory until it comes.** A few hundred clients that announced large bodies and sent nothing could hold 134 MB of a server.
- **The HTTP client refuses header lines with a NUL, a lone carriage return or an odd name,** and trailers over 64 KB.
- **Mail:** a lone carriage return is sent as a line break, and a reply that is no reply is an error.
- **`zi install` removes only folders that hold the package it put there.** A `zi.sum` from someone else could name a folder outside `vendor/`.
- DNS gives up on time when wrong answers keep coming.
- **A TLS 1.3 connection could be cut short unnoticed.** Someone on the network could forge the message that says "I'm finished", and the data ended early without an error. Now it is an error.
- **A server could keep a client busy for hours** with certificates that all seem to have issued each other. Checking a chain now verifies 32 signatures at most.
- **The time limit of a handshake is for the whole of it.** It started again with every byte.
- Records without anything in them end the connection. Before, they could keep a core busy for as long as they came.
- After a record that was changed on the way, every later read fails. A program that read on could miss a piece of the data.
- RSA keys with an exponent over 64 bits, even, or 1 are refused.

### Faster

- **HTML pages build 3 times as fast.** Finished pieces are no longer read again each time they go into a larger one.
- **Maps with text keys are twice as fast,** and storing into any map hashes the key once instead of twice.
- `Bytes.getInt64` is one instruction, and checking that bytes are text goes eight at a time.

### Added

- **`Std.Crypto.SecureRandom`**, for values nobody can guess: `token()`, `bytes(n)`, `text(6, "0123456789")` for codes and passwords, `between`, `below`, `pick` and `shuffle`.

### Changed

- **`Std.Math.Random` has no secure functions any more**, so the two cannot be mixed up. `Random::secureBytes(n)` is now `SecureRandom::bytes(n)`, `Random::secureInt(a, b)` is `SecureRandom::between(a, b)`, and `Random::token()` is `SecureRandom::token()`. `Random::secure()` is gone.
- `File.readText`, `readLine` and `readAll` give the error `IoErrorKind::NOT_TEXT` for a file that is not UTF-8. Read such files with `readBytes`.
- Removing a folder with everything in it removes a link, never what it leads to.
- Code nested over 100 deep, or a chain over 250 long, is the error ZI3014. The compiler crashed on it before.

### Fixed

- **A program that kept making large values could grow without need.** The collector looked for free room only at the start of the heap, and took new memory when it found none there. One loop went from 580 MB to 60 MB.
- `File.readLine` could panic on a file that is not text.
- A map with numbers that all end in the same bits took ever longer to fill.
- Busy tasks could all end up on one thread while others had nothing to do, when that thread was slow to wake.
- A request with a non-ASCII header could panic.
- Deeply nested JSON could crash, when reading or writing it.
- The compiler and the editor no longer crash on broken source.
- A web server keeps going when a connection is reset before it is taken.
- ECDSA signatures are read only in their one right form.
- `AesGcm.decryptWith` gives an error for an empty nonce instead of a panic.
- A TLS 1.2 server mentions point formats only to clients that asked, so strict clients connect.
- TLS errors reach the other side with the right name, such as `bad record MAC`.

## 0.8.1

Update if you run a server on 0.8.0.

### Fixed

- **A list, map or set kept what was taken out of it.** After `pop`, `shift`, `removeAt`, `clear` or `remove` the object stayed in memory until its place was used again. A server kept about 500 finished requests on each thread that way, and everything they had made.

### Faster

- Printing a number such as `19.5` takes about a fifteenth of the time, and reading one about a thirtieth. A server that answers with JSON that has prices in it handles about twice as many requests. Numbers that need 16 or 17 digits, such as the result of `0.1 + 0.2`, take as long as before.

## 0.8.0

For servers that stay up: limits for every request, a log, live connections, and builds in less than half the time.

### Changed

- **A request may take 30 seconds.** After that the visitor gets a 503 and the handler is stopped. Set another limit with `timeout` under `[http]` in `zi.toml`, `HTTP_TIMEOUT`, or for one route: `router.get("/report", report, timeout: 120)`. 0 is no limit.
- **A file `.env` in the folder a program starts in is read.** `Process::env` finds its values too. Variables of the system win.
- **A handler that fails is written to the log**, with the time and the id of the request.
- In a cancelled task, `send` and `receive` of a `Channel` fail only when they would have to wait.
- On Windows a task has 192 KB of stack to use (240 KB before); the rest is kept for the system's functions.

### New

- **WebSockets**: `router.socket("/chat", handler)` on a server, `WebSocket::connect(url)` as a client, with compression if you ask for it.
- **Logging**: `Log::info("order shipped", ["order": 17])` in `Std.Log`, as readable lines or JSON, to the screen and to a file for each day. `[log]` in `zi.toml` sets it up.
- **Memory limits**: `memory = "64 MB"` under `[http]`, `HTTP_MEMORY`, or `memory: 256` on a route. A request that holds more is stopped. Off until you set it.
- **Time limits for any task**: `task.waitAtMost(5000)`.
- **Settings from the environment**: `Env::into<Settings>()` fills a class whose fields name their variables with `@EnvName("PORT")`, and names everything that is missing or wrong at once.
- **C libraries**: a class with `@CLibrary("sqlite3")` lists the functions of a library written in C. Packages need the `native` permission for it.
- **JSON for your own types**: `Json::from(order)` and `json.into<Order>()`; `@NotInJson` leaves a field out. Where JSON is expected, a list or map literal is enough: `Response::json(["id": 17, "tags": ["new"]])`.
- `Std.Encoding.Deflate` compresses and expands. `Std.Tasks.Pool` lends things that only one task may use at a time.
- The body of a `using` can be one statement without braces.

### Faster

- `zi build` takes less than half the time for a small program, and a mistake is reported about ten times sooner.
- Reading and writing JSON takes about a third less time.

### Fixed

- A task that computes no longer holds up the others on its thread: short tasks go first, and every task gets its turn.
- A program could freeze when a task was interrupted at the moment its thread began to collect garbage.
- A program could freeze when it ran out of memory. Now the task that asked for the memory fails and the others go on.
- The heap could not grow much past 2 GB.
- On Windows, a program could crash at random when a task called a function of the system.
- On Windows, starting threads took about 15 ms each, and read-only files could not be deleted.

## 0.7.0

- **Short constructors**: `public constructor(this.name, this.age = 18);` fills the fields of the same names.
- **A null check holds for fields that cannot change**: after `if (order.customer != null)`, `order.customer.name` compiles.
- A field can be named as a value: `Order::customer`.
- What the packages `orm`, `web` and `mysql` need: lists in `Sql` literals, `db.logQueries()`, `NotFound`.
- A folder with its own `zi.toml` is no longer part of the project around it.

## 0.6.0

- `+=`, `-=`, `*=`, `/=`, `%=`, `x++` and `x--`, as statements.
- **Functions and methods are values by name**: `prices.map(double)`, `router.get("/", home)`.
- `Result<T>` is short for `Result<T, Error>`.

## 0.5.0

- Routes that take the rest of a path, `"/files/*path"`, and `router.otherwise(handler)` for everything without a route.
- `request.address()`, `File::modified`.
- The package `web`: middleware, groups of routes, static files, checked input, and protection against forged requests and too many requests.

## 0.4.0

- **Packages**: `zi add`, `zi install`, `zi update` and `zi remove`. A package is a Git repository with a tag for each version.
- **Permissions**: a package reaches the network, files, other programs or the environment only if your `zi.toml` allows it. The compiler checks.
- **MySQL left the library** and is the package `mysql`: `zi add mysql`.
- `if`, `else`, `while` and `foreach` take one simple statement without braces.

## 0.3.0

- **Modules**, and imports for everything outside a small core: `import Std.Io.File;`.
- **Tasks run on all processor cores.**
- HTTP server and client, TLS 1.2 and 1.3, sessions, forms and uploads, mail.
- Databases (`Std.Db`), `decimal`, texts over several lines with `"""`, and the literals `Html`, `Url`, `Cmd` and `Sql`, which keep values from being read as code.
- `dump(value)` shows any value with its type.

## 0.2.0 and 0.1.0

The first versions: the language, the compiler for Linux and Windows, and the core of the library.
