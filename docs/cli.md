# Commands

```
zi <command> [options]
```

| Command | What it does |
|---|---|
| `zi run [file\|folder] [-- args]` | Builds, runs and removes the program. |
| `zi build [file\|folder]` | Writes an executable to the current folder. |
| `zi check [dir\|file]` | Reports the problems of a project or a file without building it. |
| `zi test [folder\|file]` | Runs the tests in the project's `test/` folder. |
| `zi add <address>[@version]` | Adds a package. |
| `zi install` | Fetches the packages `zi.toml` lists. |
| `zi update [name]` | Moves packages to their newest version. |
| `zi remove <name>` | Removes a package. |
| `zi lsp` | Runs the language server for editors. |
| `zi version` | Prints the version. `zi -v` and `zi --version` do the same. |
| `zi help [command]` | Lists the commands, or explains one. `zi <command> --help` does the same. |

## build

`zi build` takes one file or a folder. A folder means every `.zi` file under it. A folder with a `zi.toml` is built as that project, with its modules and `[runtime]` settings. Without a path, `zi build` and `zi run` take the project in the current folder.

| Option | Meaning |
|---|---|
| `-o`, `--output <file>` | The name of the executable. Without it, the name of the first file or of the folder. |
| `--target linux\|windows` | The system to build for: by default the one `zi` runs on. Both are x86-64. |
| `--debug` | Builds without optimisation. |
| `--workers N` | At most `N` worker threads beside the main one. By default there is one for each other core. |
| `--single-thread` | Runs every task on the main thread. |

## run

`zi run` builds into a file named `.zi-run` (`.zi-run.exe` on Windows) in the current folder, starts it with the arguments after `--`, and deletes it. The exit code of `zi run` is the program's. If the program cannot start, `zi run` prints a message and exits with 1.

It takes `--debug`, `--workers` and `--single-thread` as `zi build` does.

## check

```
$ zi check hello
ok: hello 0.1.0 (1 module(s))
```

It reads `zi.toml`, the code and the tests. It exits with 0 when the project is valid, and with 1 when it has problems or when `[compiler] requires` names a newer `zi` than the one you run.

## test

`zi test` builds the project with its `test/` folder, runs every test and prints one line for each, then a summary. A test is a function marked `@Test` in a file under `test/`. It fails when it panics, as the checks of `Std.Test` do, or when it returns an `Err`.

`--filter text` runs only the tests whose name contains the text. Given a file, `zi test` runs the tests in it. The exit code is 0 when every test passed, else 1. `zi build` and `zi run` leave `test/` out.

## Packages

`zi add` takes the address of a git repository, such as `github.com/someone/paystack`. A name alone, such as `mysql`, is one of Ziro's own packages. Without a version it takes the newest one. For a package you have already, it changes the version.

| File | What it holds | Commit it? |
|---|---|---|
| `zi.toml` | the packages you asked for | yes |
| `zi.sum` | the hash of each package; one whose files do not match is refused | yes |
| `vendor/` | the packages themselves; `zi install` fetches them again | no |

A package that uses the network, files, other programs or the environment says so, and is added only on your yes. `--allow network,files` answers beforehand.

`zi update` stays within the same first number: from 1.4.2 to 1.9.0, never to 2.0.0. For a new major version, use `zi add` with that version. `zi remove` also takes out the packages that only the removed one needed.

## Error messages

```
hello.zi(2,39): error ZI3001: Expected ';' at the end of this line.
```

That is the file, the line, the column, the code of the error, and what is wrong. A program that stops with a panic says where, and which calls led there:

```
panic: division by zero
  at main.zi:4
  at main.zi:8
```

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Success |
| 1 | The build, check or a test failed, or the program could not start |
| 2 | Wrong command or arguments |
| 101 | From `zi run`: the program stopped with a panic |
