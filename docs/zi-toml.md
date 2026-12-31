# zi.toml

A `zi.toml` file describes a project. `zi check` validates it.

```toml
[package]
name = "hello"
version = "0.1.0"
entry = "src/main.zi"
targets = ["linux-x86_64", "windows-x86_64"]

[compiler]
mode = "debug"
requires = "0.1.0"
```

## [package]

| Key | Meaning |
|---|---|
| `name` | The project name. |
| `version` | The project version. |
| `entry` | The file that holds `main`. Optional: without it, a project whose code has a `main` is a program, and any other is a package. |
| `targets` | Any of `linux-x86_64` and `windows-x86_64`. |
| `pack` | Files and folders that `zi build` puts into the program, such as `["public", "migrations"]`. `Std.Io.Packed` reads them, and `app.files` and `Migrations::run` find them there. Names that begin with a dot, such as `.env`, stay out. Under `zi run` the files are read where they are. |
| `console` | `false` builds a Windows program that opens no console window. What it prints goes nowhere then, so give it a log file. A package can ask for this, as `desktop` does; `true` in the project overrules it. `zi run` and `--debug` keep the console. |

## [compiler]

| Key | Meaning |
|---|---|
| `mode` | `debug`, `release` or `check`. The default is `debug`. |
| `requires` | The oldest `zi` that builds the project, as `major.minor.patch`. `zi check` fails if the compiler is older. |

## [modules.NAME]

Optional. Without it the project is one module: the files in `src/`, or in the project folder when there is no `src/`. Write module tables only to split a project's own code into parts with boundaries between them.

One table per module:

| Key | Meaning |
|---|---|
| `path` | The folder that holds the module's files. Required. |
| `depends` | Names of other modules this one uses. Cycles are an error. |
| `runtime` | `true` marks a runtime module. |
| `freestanding` | `true` for a module that needs no runtime. It must also set `runtime = true`. |

## [log]

What `Std.Log` writes and where. The environment variable, when it is set (or written in `.env`), wins over the key.

| Key | Variable | Meaning |
|---|---|---|
| `level` | `LOG_LEVEL` | The least important lines written: `debug`, `info` (the default), `warn`, `error` or `none`. |
| `file` | `LOG_FILE` | Also writes to a file. `logs/app.log` becomes `logs/app-2026-12-25.log`, with a new one each day. |
| `keep` | `LOG_KEEP` | How many of those files stay, 14 by default. |
| `json` | `LOG_JSON` | `true` writes a JSON object on each line. |

## [http]

| Key | Variable | Meaning |
|---|---|---|
| `timeout` | `HTTP_TIMEOUT` | How many seconds a request may take, 30 by default; 0 is no limit. A route can have its own. |
| `stop` | `HTTP_STOP` | How many seconds requests get to finish when the server is asked to end, 10 by default. |
| `upload` | `HTTP_UPLOAD` | How large a form with files may be, such as `"2 GB"`; 50 MB by default. |
| `memory` | `HTTP_MEMORY` | How much memory a request may hold, such as `"64 MB"` or `"2 GB"`; no limit by default. A plain number is in megabytes. A route can have its own. |

## [permissions]

For a package: what it asks to be allowed, each with a reason in one line. The names are `network`, `files`, `processes`, `environment` and `native`; see [Packages](packages.md).

## Dependencies

Each dependency is a Git repository with a release version, or a local folder:

```toml
[dependencies]
json   = { git = "https://example.com/json.git", version = "1.4.2" }
shared = { path = "../shared" }
```

A version is `MAJOR.MINOR.PATCH` and names a release tag of the repository (`v1.4.2` or `1.4.2`). Commit pins are not accepted: a package has to tag its releases. A `path` package is used as the folder is and takes no version; its path counts from this `zi.toml`, or is a whole one. The name on the left is the one in the package's own `zi.toml`. `allow = ["network"]` lets the package use what it asks for. The longer form `[dependencies.json]` with one key per line means the same.

See [Packages](packages.md) for adding and using them.

Unknown keys in any table are errors, so a misspelled key is caught.
