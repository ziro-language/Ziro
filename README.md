# Ziro

Ziro is a statically typed language that compiles to native programs for Linux and Windows. It is a general language, with servers, APIs and HTML pages built into its standard library.

```zi
import Std.Http.{HttpServer, Request, Response, Router};

fn hello(Request req): Result<Response> {
    name := req.queryParam("name") ?? "Ziro";
    return Ok(Response::text("Hello, ${name}!"));
}

fn main(): Result<void, Error> {
    Router router = new Router();
    router.get("/", hello);
    return HttpServer::listen("127.0.0.1", 8080, router);
}
```

```
$ zi run server.zi
$ curl "http://127.0.0.1:8080/?name=Ada"
Hello, Ada!
```

- **One command, one file.** `zi build` writes a native program of a megabyte or two, with nothing to install beside it.
- **Types are worked out for you.** `x := 7` is an `int`. Mistakes are found before the program runs.
- **Errors are values.** A function that can fail returns a `Result`, and the compiler asks what to do with it. `try` passes the error on.
- **No surprise nulls.** Only a type with a `?`, such as `string?`, can hold `null`, and the compiler makes you handle it first.
- **Many things at once.** `spawn` starts a task and `wait` collects its answer, on every core, without `async`.
- **A library for servers.** HTTP, WebSockets, TLS, JSON, sessions, databases, mail and logging come with it. A web framework, MySQL, Redis and an ORM are packages.

## Install

**Windows** (PowerShell):

```
irm https://raw.githubusercontent.com/ziro-language/Ziro/main/scripts/install.ps1 | iex
```

**Linux** (x86-64):

```
curl -fsSL https://raw.githubusercontent.com/ziro-language/Ziro/main/scripts/install.sh | sh
```

The script downloads the newest version, checks its SHA-256 and installs `zi` for your user. Then open a new terminal:

```
zi --version
```

To install by hand, take `zi-windows-x64.exe` or `zi-linux-x64` from the [releases](https://github.com/ziro-language/Ziro/releases), rename it to `zi.exe` or `zi`, and put it in a folder on your `PATH`.

## Documentation

- [Getting started](docs/getting-started.md)
- [The language](docs/language.md)
- [The standard library](docs/stdlib.md)
- [Commands](docs/cli.md)
- [zi.toml](docs/zi-toml.md)
- [Packages](docs/packages.md)
- [What changed in each version](CHANGELOG.md)

[`examples/api`](examples/api) is a small JSON API. [`examples/webapp`](examples/webapp) is a small site with routes, pages, forms and tests.

## Problems and ideas

Ziro is young, and until 1.0 a new version may change how existing code behaves. Tell us in an [issue](https://github.com/ziro-language/Ziro/issues) when something is wrong, missing or hard to understand. An error message that misled you counts.

Please report a security problem privately, under "Security" and "Report a vulnerability".

## Licence

Ziro is free to use, also for commercial work, and the programs you write with it are yours. You may pass on unchanged copies. Changing Ziro itself is reserved to its author. The examples are free to copy and change. See [LICENSE](LICENSE).

This repository holds the releases, the documentation and the examples. The compiler's source is not public.
