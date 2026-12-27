# The standard library

The library ships inside the compiler and is written in Ziro.

Every file can use these without an import: `Console`, `Panic`, `List`, `Map`, `Set`, `Array`, `Bytes`, the number, `Char` and `String` helpers, `Platform`, `Hash`, `Result`, `Task`, `Job`, `dump`, and the interfaces and errors the language itself uses (`Error`, `Disposable`, `Iterable`, `Hashable`, `ParseError`, `Panicked`, `Cancelled`).

Everything else is imported from its area:

| Area | Types |
|---|---|
| `Std.Io` | `File`, `Directory`, `Path`, `IoError`, `IoErrorKind`, `ByteBuffer`, `Utf8Error` |
| `Std.Process` | `Process`, `Env`, `EnvName`, `Child`, `Captured`, `Cmd` |
| `Std.Tasks` | `Tasks`, `Channel`, `ChannelClosed`, `Group` |
| `Std.Http` | `HttpServer`, `Router`, `Request`, `Response`, `HttpClient`, `WebSocket`, `Cookie`, `Sessions`, `Html`, `Url`, `HttpLimits` |
| `Std.C` | `CLibrary`, `CName`, `CHandle` |
| `Std.Encoding` | `Base64`, `Hex`, `Deflate` |
| `Std.Crypto` | `SecureRandom`, `Password`, `AesGcm`, `Sha256`, `Hmac` and more |
| `Std.Math` | `Math`, `Random`, `Uuid` |
| `Std.Log` | `Log`, `LogLevel` |
| `Std.Time` | `Clock`, `DateTime`, `Date` and time zones |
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

## List

`xs := [1, 2, 3]` is a `List<int>`; `int[]` is the same type.

| Member | Meaning |
|---|---|
| `length()`, `isEmpty()` | Size. |
| `get(i)`, `set(i, v)` | Read and write one item. |
| `push(v)`, `pop()` | Add or remove at the end. |
| `unshift(v)`, `shift()` | Add or remove at the start. |
| `slice(start, end)` | A new list with part of the items. |
| `reverse()`, `clear()` | Change the list in place. |
| `map(f)`, `filter(f)`, `reduce(initial, f)` | Build a new list or value. |
| `forEach(f)`, `any(f)`, `all(f)`, `find(f)` | Walk the items. |
| `toSet()` | The items as a `Set`. |

## Map and Set

Keys must be `Hashable`: `int`, `bool` and `string` are.

| Member | Meaning |
|---|---|
| `Map.set(key, value)`, `get(key)`, `has(key)`, `remove(key)` | `get` returns `V?`. |
| `Map.keys()`, `values()`, `length()` | Keys come in the order they were added. |
| `Set.add(item)`, `has(item)`, `remove(item)` | `add` returns `false` if the item was already there. |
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

## Process

In `Std.Process`.

| Member | Meaning |
|---|---|
| `Process::args()` | The arguments after the program name. |
| `Process::exit(code)` | Ends the program. |
| `Process::run(["program", "arg"])` | Starts a program, waits, and returns its exit code. |

### Settings from the environment

A class can hold what a program needs from its environment:

```zi
import Std.Process.{Env, EnvName};

class Settings {
    @EnvName("DATABASE_URL") public string databaseUrl;
    @EnvName("PORT") public int port = 8080;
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

`spawn` starts a call as a task. A `Task<T>` has `wait()`, which returns a `Result`, and `cancel()`. `waitAtMost(5000)` waits five seconds at most and then stops the task. A task that is not kept (`spawn send(mail);`, or `group.spawn(send(mail));`) writes its error or panic to the log. `Channel<T>` (in `Std.Tasks`) passes values between tasks with `send`, `receive` and `close`.

## Sessions

In `Std.Http`. `sessions.load(req)` gives the visitor's session, and `sessions.save(session, response)` keeps the changes; without it they are lost.

```zi
Session session = try sessions.load(req);
session.set("user", "7");                                    // a text
session.setObject("cart", cart);                             // anything with a JSON form
Cart cart = session.getObject<Cart>("cart") ?? new Cart();
return sessions.save(session, Response::redirect("/"));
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
- The library is loaded at the first call. A missing library or function panics with its name.
- C must not keep `Bytes` or text after the function returns, and cannot call back into Ziro.
- Close what the library opens: a `CHandle` is an address, which the garbage collector leaves alone.
- While a C function runs, other tasks on the same thread wait, and a time limit takes effect once it returns.
- On Linux, text that C itself prints (`printf`) can be lost at the end of the program unless C is told to write it out (`fflush`).
- A package needs the `native` permission. On Linux, a program that calls C needs the system's C library (glibc); other programs stay free of it.
