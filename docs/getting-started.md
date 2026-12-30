# Getting started

## Install

On Windows, in PowerShell:

```
irm https://raw.githubusercontent.com/ziro-language/Ziro/main/scripts/install.ps1 | iex
```

On Linux (x86-64):

```
curl -fsSL https://raw.githubusercontent.com/ziro-language/Ziro/main/scripts/install.sh | sh
```

The script downloads the latest release, checks it against `SHA256SUMS`, and installs `zi` for your user. It stops without installing if the check fails. On Windows it also adds the install folder to your `PATH`, so open a new terminal afterwards.

Set `ZI_VERSION` (for example `v0.1.0`) to install a specific release, and `ZI_INSTALL_DIR` to choose the folder.

Later, `zi upgrade` brings the newest version.

Check that it works:

```
zi --version
```

To install by hand, download `zi-windows-x64.exe` or `zi-linux-x64` from the releases page, rename it to `zi` (`zi.exe` on Windows) and put it in a folder on your `PATH`.

## Hello

Save this as `hello.zi`:

```zi
fn main(): void {
    Console::printLine("Hello, Ziro!");
}
```
```text
Hello, Ziro!
```

Run it:

```
zi run hello.zi
```

`zi run` builds the program, starts it and removes it afterwards. To keep the executable, use `zi build hello.zi`. That writes `hello` (`hello.exe` on Windows) in the current folder.

## Arguments and input

Arguments after `--` go to your program. `Process::args()` returns them, and `Console::readLine()` reads a line of standard input, or `null` at the end of the input.

```zi
import Std.Process.Process;

fn main(): void {
    args := Process::args();
    Console::printLine("arguments: " + args.length().toString());
    Console::print("Your name? ");
    name := Console::readLine() ?? "friend";
    Console::printLine("Hello, " + name + "!");
}
```

```
zi run greet.zi -- one two
```

## A project

`zi new hello` asks what you want to make and starts it in a folder of that name:

```
zi new hello --program
cd hello
zi run
```

With `--web` it is a web app with pages, with `--api` one that answers with JSON, with `--desktop` a program with a window, and with `--package` code for other projects.

A folder with a `zi.toml` is a project. The code is in `src/` and the tests, which `zi test` runs, in `test/`:

```
hello/
  zi.toml
  src/
    main.zi
    greet.zi
  test/
    greetTest.zi
```

```toml
[package]
name = "hello"
version = "0.1.0"
```

In the folder, `zi check` reports problems and `zi build` makes the program. See [zi.toml](zi-toml.md) for every field.

## Next

- [The language](language.md)
- [Commands](cli.md)
- [The standard library](stdlib.md)