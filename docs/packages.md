# Packages

A package is a Git repository with a `zi.toml` and a tag for each release. There is no registry: a package's address is its repository.

## Using a package

```
zi add github.com/someone/http-kit
```

A name without an address is one of Ziro's own packages: `zi add mysql` adds `github.com/ziro-language/mysql`.

This writes a line in `zi.toml`, puts the package and everything it needs in `vendor/`, and records their hashes in `zi.sum`:

```toml
[dependencies]
http-kit = { git = "github.com/someone/http-kit", version = "1.4.2" }
```

Import its types under its name, with a capital for each part of it: `import HttpKit.Core.Kit;`. A file can import only from the packages its own `zi.toml` lists.

| Command | What it does |
|---|---|
| `zi add <address>[@version]` | Adds a package, or changes the version of one. Without a version, the newest. |
| `zi install` | Fetches what `zi.toml` lists into `vendor/`. |
| `zi update [name]` | Moves to the newest versions with the same first number. |
| `zi remove <name>` | Removes a package and what only it needed. |
| `zi why <name>` | Says why the project has a package: `zi.toml` lists it, or another package needs it. Also what it may do and what for, and which files import it. |

Commit `zi.toml` and `zi.sum`. Do not commit `vendor/`: `zi install` makes it again, and it holds a `.gitignore` that leaves it out.

`zi build`, `zi run` and `zi test` never use the network. They stop when a package is missing, or when its files are not the ones `zi.sum` names. To work on a package and a program together, list the package by its folder: `http-kit = { path = "../http-kit" }`. The path counts from `zi.toml`, or is a whole one.

Packages are fetched with `git`, so it has to be installed. Private repositories work when git has a saved login for them.

## What a package may do

A package can compute, start tasks, read the clock and print. For anything more it needs your leave, and it has to say why:

```
$ zi add github.com/someone/mailer
mailer 1.0.0 asks for:
  network: sends mail through your server
Allow this? [y/N] y
```

The answer is kept in `zi.toml`, and `--allow network,files` gives it on the command line:

```toml
mailer = { git = "github.com/someone/mailer", version = "1.0.0", allow = ["network"] }
```

| Permission | What it covers |
|---|---|
| `network` | Connecting, listening, looking up names. |
| `files` | Opening, changing, listing and removing files and folders. |
| `processes` | Running other programs. |
| `environment` | Environment variables, the program's arguments and its path. |
| `native` | Working on memory, threads and system handles directly, through `Std.Runtime`. |

`zi build` checks the package's code, down through the library and the packages it uses itself, and stops when it reaches something it was not allowed. It checks all of the package, also what your program does not call. A package may use what your program hands it, such as an open connection or a function: giving it is the permission. A new version that asks for more asks you again. Packages listed by `path` are your own code and are not limited.

The check is about what code can reach. It does not say whether an allowed package uses its network or its files well.

## Which version is used

Each `zi.toml` names the oldest version it works with. When several ask for the same package, the newest of those versions is used, and nothing newer. They must all have the same first number: 1.4.2 and 2.0.0 do not mix.

## Publishing a package

1. Put the code in `src/`, with a `zi.toml` that has a `name` and a `version`. The name takes letters, digits, `-` and `_`. The package is one module.
2. Mark what others may use `public`. Everything else stays inside the package.
3. Say what the package needs, and why, under `[permissions]` in its `zi.toml`: `network = "sends mail through your server"`. `zi test` reports what is missing.
4. Commit, and tag the release with the version in `zi.toml`: `git tag v1.0.0 && git push origin v1.0.0`.

A released tag must not move: programs that have it in `zi.sum` refuse the changed code. A package may also have a `main` (its `entry`) and tests in `test/`; programs that use it are built without them.
