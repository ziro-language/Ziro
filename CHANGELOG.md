# Changelog

What each version of Ziro brings, the newest first. Until 1.0 a new middle number (0.7 to 0.8) may change how existing code behaves: look under "Changed" before you update.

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
