# Commands

```
zi <command> [options]
```

| Command | What it does |
|---|---|
| `zi new <name>` | Starts a project in a new folder. |
| `zi run [file\|folder] [-- args]` | Builds, runs and removes the program. |
| `zi run --watch` | The same, and what you save goes into the running program. |
| `zi run --trace` | The same, and shows where the time of each request goes. |
| `zi build [file\|folder]` | Writes an executable to the current folder. |
| `zi check [dir\|file]` | Reports the problems of a project or a file without building it. |
| `zi test [folder\|file]` | Runs the tests in the project's `test/` folder. |
| `zi fmt [dir\|file]` | Tidies the code: indentation, spaces and imports. |
| `zi doc` | Makes a website from the `///` comments of the project. |
| `zi doc <name>` | Shows the documentation of a name in the terminal. |
| `zi add <address>[@version]` | Adds a package. |
| `zi install` | Fetches the packages `zi.toml` lists. |
| `zi update [name]` | Moves packages to their newest version. |
| `zi remove <name>` | Removes a package. |
| `zi why <code>` | Explains the code of an error or a warning, such as `ZI4002`, with an example. |
| `zi why <package>` | Says why the project has a package, what it may do and which files use it. |
| `zi lsp` | Runs the language server for editors. |
| `zi debug` | Lets an editor stop the program, step through it and show its variables. |
| `zi upgrade [version]` | Puts the newest Ziro in the place of this one. |
| `zi version` | Prints the version. `zi -v` and `zi --version` do the same. |
| `zi help [command]` | Lists the commands, or explains one. `zi <command> --help` does the same. |

## new

`zi new shop` makes a folder `shop` with a small project in it that runs and has a test. It asks which kind of project, or takes the answer as an option:

| Option | What you get |
|---|---|
| `--program` | A program that prints a line. |
| `--web` | A web app with a page, a layout and a stylesheet: controllers in `src/Modules/`, the paths in `src/Routes/`, pages in `Views/`, files for the browser in `public/`. |
| `--api` | A web app that answers with JSON, without pages. |
| `--desktop` | A program with a window: a small app that keeps notes, with the packages `web`, `desktop` and `sqlite`. |
| `--package` | Code for other projects, without a main function, with a README. |
| `--allow network,files` | For `--web`, `--api` and `--desktop`: lets the packages do this without asking. |

`--web`, `--api` and `--desktop` add their packages as `zi add` does, which takes `git` and a connection. If that fails, the project is there all the same, and `zi add` with the names it prints completes it.

A name has letters, digits, `-` and `_`, and starts with a letter. When a file or folder with that name exists, `zi new` changes nothing. It writes a `.gitignore` and does not make a repository.

## build

`zi build` takes one file or a folder. A folder means every `.zi` file under it. A folder with a `zi.toml` is built as that project, with its modules and `[runtime]` settings. Without a path, `zi build` and `zi run` take the project in the current folder.

| Option | Meaning |
|---|---|
| `-o`, `--output <file>` | The name of the executable. Without it, the name of the first file or of the folder. |
| `--target linux\|windows` | The system to build for: by default the one `zi` runs on. Both are x86-64. |
| `--debug` | Builds without optimisation. |
| `--workers N` | At most `N` worker threads beside the main one. By default there is one for each other core. |
| `--single-thread` | Runs every task on the main thread, where they take turns. |

## run

`zi run` builds into a file named `.zi-run` (`.zi-run.exe` on Windows) in the current folder, starts it with the arguments after `--`, and deletes it. The exit code of `zi run` is the program's. If the program cannot start, `zi run` prints a message and exits with 1.

It takes `--debug`, `--workers` and `--single-thread` as `zi build` does.

`zi run --watch` goes on until Ctrl+C, and what you save goes into the running program. When a `.zi` file, a page or `zi.toml` is saved, it builds the changed code and puts it in place of the old one while the program runs. What the program has in memory stays: sessions, a cart, open WebSockets, database connections. Code that is running at that moment finishes as it was, and the next call takes the new code. While the code has errors, the program goes on as it is.

```
$ zi run --watch
zi: watching: what you save goes into the running program. Ctrl+C ends it.
http://localhost:3123
zi: HomeController.zi changed
zi: in place after 380 ms
zi: Cart.zi changed
zi: started anew after 420 ms: the fields or methods of Cart changed
```

The program starts anew, from the beginning and with nothing in memory, when the new code would not fit what is there. `zi` says why:

- a class has other fields, or other methods that can be overridden or that an interface asks for,
- an enum has other members or values,
- code changed that runs only while the program starts, such as `main` or a new route,
- a function changed that never ends, such as a `while (true)` in a task,
- `zi.toml` changed.

In a web app the pages in your browser load again by themselves after each change. Saving a `.css`, `.js` or `.svg` file does that too. For this, `zi run --watch` adds a small script to HTML pages that a GET request asked for. `zi build` and a plain `zi run` add nothing. Tests and `.env` are not looked at.

`zi run --trace` shows where the time goes. Under each request of a web app the terminal says how long it took and what took the most of it:

```
$ zi run --trace
zi: tracing: http://localhost:3124 shows where the time goes
http://localhost:3123
zi: 200 GET / 6.9 ms: 7 queries 3.3 ms, PostController::comments 1.6 ms, PostController::index 1.6 ms, the same query 6 times
zi: 200 GET /posts/1 0.48 ms: 1 query 0.39 ms
```

The page at `http://localhost:3124` lists the last 500 requests. A click on one shows its time line, with a row for each level of calls and a lane for each task, and a table of what ran, how many times, and how long it took with and without what it called. It has:

- the functions and methods of your project, without lambdas and the code of packages,
- database calls, with their values, and the wait for a free connection when the pool has none,
- requests to other servers,
- waits: `Tasks::sleep` and waiting for another task.

Each of them is there when it took 0.1 ms or more. A note says when one request sends the same query five times or more with other values. What runs outside of a request, such as `main`, has an entry of its own, so `--trace` works for a program without a server too.

The page is only for your own computer, since the values in queries may be private. It stays after the program has ended, until Ctrl+C. When port 3124 is taken, `zi` says so and the terminal lines go on. `--watch` and `--trace` work together. A program runs somewhat slower with `--trace`, because each call of a function reads the clock twice; `zi build` and a plain `zi run` have none of it.

## debug

`zi debug` is what an editor runs to debug a program, over the Debug Adapter Protocol. In Visual Studio Code with the Ziro extension, click to the left of a line number to set a breakpoint, then press F5. In a project it runs the project, otherwise the open file.

When the program stops, everything in it stands still: other requests and tasks wait too. The editor shows

- the functions that led there, for the task that stopped and for each of the others,
- the variables that can be seen on that line, with their fields and items to open, also in a function in the middle of the list,
- the value of a name, a field or an item under the mouse, in the Watch list and in the debug console: `order.customer.name`, `parts[2]`, `total > 100`. The debugger only looks at values. It calls no functions, since a call could change something.

The program stops

- at a breakpoint, in `.zi` files and in pages. A right click on one gives it a condition, such as `id == 17`, or a message to write in place of stopping, such as `the total is {total}`,
- after a step: over the line (F10), into the function it calls (F11), or out of this one (Shift+F11). A step stays in its task,
- at every panic, before the task ends, with the message. "Panics" under Breakpoints turns that off,
- on Pause, at the next line that runs.

The folder `.vscode` may have a `launch.json`; without one F5 works as well:

```json
{
    "version": "0.2.0",
    "configurations": [
        { "type": "ziro", "request": "launch", "name": "Shop", "program": "${workspaceFolder}", "args": ["--port", "8080"] }
    ]
}
```

`program` is a project's folder or a file, `args` what the program gets, `cwd` the folder it runs in, and `console` is `integratedTerminal` (the default) or `internalConsole`, the debug console, which cannot take input.

The program is built without optimisation, so it runs slower than with `zi run`. A program that takes part in no debugging has nothing of this in it.

## check

```
$ zi check hello
ok: hello 0.1.0 (1 module(s))
```

It reads `zi.toml`, the code and the tests. It exits with 0 when the project is valid, and with 1 when it has problems or when `[compiler] requires` names a newer `zi` than the one you run.

## test

`zi test` builds the project with its `test/` folder, runs every test and prints one line for each, then a summary. A test is a function marked `@Test` in a file under `test/`. It fails when it panics, as the checks of `Std.Test` do, or when it returns an `Err`.

`--filter text` runs only the tests whose name contains the text. Given a file, `zi test` runs the tests in it. The exit code is 0 when every test passed, else 1. `zi build` and `zi run` leave `test/` out.

## fmt

`zi fmt` gives the code of a project one look. Without a path it goes through all `.zi` files and `.zhtml` pages below the current folder, apart from `vendor/` and folders whose name starts with a dot. It prints the names of the files it changed.

```
zi fmt                 the project in this folder
zi fmt src/main.zi     one file
zi fmt --check         change nothing, list what is untidy and exit with 1
```

`zi fmt --check` is for a build server.

What it does:

- Four spaces for each level. What a condition or a list of parameters goes on with on the next line gets eight, so that it does not look like the body.
- Spaces around operators, behind commas and in front of `{`; none inside brackets, in `Map<string, int>` or in `int|null`.
- The `{` of a body goes on the line it belongs to.
- One empty line where there are several, and none at the start or the end of a block.
- Imports are sorted: capitals first, so types stand before functions. An empty line or a comment starts a new group. Imports whose name the file does not use are taken out.
- Comments behind code that stood under each other do so afterwards.

What it leaves to you: where a line ends, whether a short body stands on one line, and how long a line is. In a page only the Ziro parts change: `@import`, `@page`, `@layout`, `@if`, `@foreach` and `${ }`. The HTML stays as it is.

It has no settings. The result is read again and must have the same code and comments as before, or the file is left alone. A file with errors is left alone too, and its errors are shown.

In VS Code, "Format Document" does the same, and with `"editor.formatOnSave": true` every save does.

## doc

`zi doc` makes a website from the `///` comments of the project in the current folder: a page for each type, one for the functions of each folder, and a search over all names. The `README.md` is the first page. The result lies in the folder `doc`, or in the one behind `-o`, as plain files that open without a server and can be put on any.

```
zi doc
zi doc -o site
zi doc File::readText
```

A package shows what is `public`. A program, which has a `main.zi`, also shows what its files share with each other. `--all` takes the rest too.

The comments are Markdown. A name in backquotes, such as `` `Item` `` or `` `Item::total` ``, becomes a link when the project has it, and so does `@see Item`. `@param name text`, `@return text` and `@example` have their usual meaning.

`zi doc` writes only into a folder that is empty, new, or made by it, and takes away the pages of types that are gone.

With a name it prints the documentation in the terminal: of the project, its packages or the library. `zi doc File`, `zi doc Std.Io.File` and `zi doc File::readText` work, and `zi doc string.split` for the methods of the built-in types.

## Packages

`zi add` takes the address of a git repository, such as `github.com/someone/paystack`. A name alone, such as `mysql`, is one of Ziro's own packages. Without a version it takes the newest one. For a package you have already, it changes the version.

| File | What it holds | Commit it? |
|---|---|---|
| `zi.toml` | the packages you asked for | yes |
| `zi.sum` | the hash of each package; one whose files do not match is refused | yes |
| `vendor/` | the packages themselves; `zi install` fetches them again | no |

A package that uses the network, files, other programs or the environment says so, and is added only on your yes. `--allow network,files` answers beforehand.

`zi why` tells about a package you have: whether `zi.toml` lists it, which other packages need it, what it is allowed to do and what for, and which of your files import it.

```
$ zi why mysql
mysql 0.3.1, from github.com/ziro-language/mysql

  Your zi.toml lists it.
  Also needed by: reports 1.2.0

  Allowed: network (to reach the database server)
           files (to read a certificate)
  Used in: src/Users/Store.zi, src/main.zi
```

`zi update` stays within the same first number: from 1.4.2 to 1.9.0, never to 2.0.0. For a new major version, use `zi add` with that version. `zi remove` also takes out the packages that only the removed one needed.

## upgrade

`zi upgrade` puts the newest release in the place of the `zi` you have, wherever that is:

```
$ zi upgrade
Downloading zi 0.13.0: 11.5 of 11.5 MB
zi 0.12.0 is now zi 0.13.0, in /home/ada/.local/bin/zi
```

`zi upgrade 0.12.0` takes that version, which may also be an older one. The download is compared with the `SHA256SUMS` of the release and has to run on your computer first. When anything goes wrong, the `zi` you have stays.

Once a day `zi` looks by itself whether there is a newer version, and says so at the end of a command: `Ziro 0.13.0 is out, and this is 0.12.0: zi upgrade`. No command waits for it. It does not look without a terminal or on a build server (where `CI` is set), and `ZI_NO_UPDATE_CHECK=1` in the environment switches it off.

## Editors

`zi lsp` is the language server, which the VS Code extension starts by itself. In a project it gives:

| In VS Code | What it does |
|---|---|
| Errors and tips while you type | As from `zi check`. |
| Hover | The type and the documentation of a name. |
| Completion | The names that can stand at the cursor, with the import when one is needed, and the parameters of a call. |
| F12 | Goes to the declaration, also in the library. |
| Shift+F12 | Lists all uses of a name. |
| F2 | Gives a name a new one everywhere in the project, in pages too. A file that has the name of its class moves along. When the program would not work with the new name, nothing changes. Comments and texts stay as they are. |
| Ctrl+. (the light bulb) | Imports a missing name, corrects a misspelled one, adds missing cases to a `match`, writes the missing methods of an interface, puts `try` in front of a `Result`, removes imports that are not used. |
| Format Document | As `zi fmt`. |
| Organize Imports | Sorts the imports and removes those that are not used. |

A field that is renamed also has a new name in JSON, in forms and in a database, since those go by the names of fields.

## Error messages

```
hello.zi(3,17): error ZI4002: Cannot convert 'string' to 'int'.

  3 |     int count = input;
    |                 ^^^^^

  Read the number out of the text: Int::parse(input). You get a Result, because not every text is a number.

For more: zi why ZI4002
```

The first line has the file, the line, the column, the code of the error, and what is wrong. Below it is the line of code with a mark under the part that is wrong, and a tip when there is an obvious way to put it right. `zi run`, `zi build` and `zi test` show the first ten errors like this and a line for each of the others; `zi check` shows all of them in full. In a terminal, errors are red and warnings yellow; set `NO_COLOR` to turn that off.

`zi why` explains the code, in the terminal and without a project:

```
$ zi why ZI4002
ZI4002: a value has the wrong type

Ziro never turns a value into another type when something could get lost or go
wrong. It says so here, and you say how.

Wrong:  int count = "5";
Right:  int count = try Int::parse("5");
```

Editors show the message and the tip.

When a name does not exist and another is spelled almost like it, the message names that one:

```
hello.zi(3,27): error ZI4001: Unknown name 'cuont' in this scope. Did you mean 'count'?
```

It also knows what other languages call some things (`add` for `push`, `boolean` for `bool`). When nothing is close, or two names are equally close, it says nothing.

A program that stops with a panic says where, and which calls led there:

```
panic: division by zero

  4 |     return sum / numbers.length();
    |                ^

  #0  main.zi:4:16  average()
  #1  main.zi:8:27  main()
```

The line of code is there with `zi run`, `zi test` and `zi build --debug`. A program from `zi build` without `--debug` holds none of your code, so it shows the message and the calls. With `zi run` and `zi test` the paths start in the folder you are in, so the terminal of an editor can open them with a click; a program from `zi build` has the paths inside the project. In a terminal the important parts are red; set `NO_COLOR` to turn that off.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Success |
| 1 | The build, check or a test failed, or the program could not start |
| 2 | Wrong command or arguments |
| 101 | From `zi run`: the program stopped with a panic |
