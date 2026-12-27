# The language

A short tour. Every example on this page is compiled and run by `tools/check-docs.py`.

## Variables

`:=` declares a variable and infers its type. Name the type to state it. Locals are immutable unless declared with `var`.

```zi
fn main(): void {
    x := 7;
    int y = 5;
    var int total = 0;
    total += x + y;
    Console::printLine("total = " + total.toString());
}
```
```text
total = 12
```

`+=`, `-=`, `*=`, `/=` and `%=` change a variable by a value, and `total++;` and `total--;` by one. They are statements, so they cannot stand inside an expression.

The number types are `int` (64-bit), `int8`, `int16`, `int32`, `uint`, `uint8`, `uint16`, `uint32`, `float` and `float32`. The others are `bool`, `char` and `string`. Arithmetic that overflows stops the program with a message, and so does a conversion that loses data.

## Strings

Strings are UTF-8. `${...}` puts a value inside a string, and `+` joins strings. `length()` counts characters and `byteLength()` counts bytes.

```zi
fn main(): void {
    name := "café";
    Console::printLine("Hello, ${name}! ${name.length()} characters, ${name.byteLength()} bytes");
}
```
```text
Hello, café! 4 characters, 5 bytes
```

## Functions

```zi
fn add(int a, int b): int {
    return a + b;
}

fn greet(string name, bool loud): string {
    if (loud) {
        return "HELLO, " + name;
    }
    return "Hello, " + name;
}

fn main(): void {
    Console::printLine(add(2, 3).toString());
    Console::printLine(greet(loud: true, name: "Ziro"));
}
```
```text
5
HELLO, Ziro
```

Arguments can be named, in any order. A function that never returns has the type `never`.

## Control flow

```zi
fn main(): void {
    var int i = 0;
    while (i < 3) {
        if (i == 1) {
            i++;
            continue;
        }
        Console::printLine("i = " + i.toString());
        i++;
    }
    foreach ([10, 20, 30] as n) {
        Console::printLine(n.toString());
    }
}
```
```text
i = 0
i = 2
10
20
30
```

A body that is one simple statement can go without braces:

```zi
fn sign(int n): string {
    if (n == 0) return "zero";
    if (n < 0) return "negative"; else return "positive";
}

fn main(): void {
    foreach ([0, -4] as n) Console::printLine(sign(n));
}
```
```text
zero
negative
```

That goes for `if`, `else`, `while`, `foreach` and `using`, with a `return`, `break`, `continue`, call or assignment as the body. A body that is itself an `if` or a loop, or a declaration, needs braces.

There is no ternary operator and no `===`. Types are static, so `==` and `!=` are enough.

Code may nest 100 deep, and one expression or `else if` chain may be about 250 parts long. Past that is the error ZI3014: split it up.

## Lists, maps and sets

```zi
fn main(): void {
    xs := [3, 1, 2];
    xs.push(4);
    Console::printLine(xs.length().toString());

    doubled := xs.map(fn(x) => x * 2);
    Console::printLine(doubled.get(3).toString());

    ages := new Map<string, int>();
    ages.set("ada", 36);
    Console::printLine((ages.get("ada") ?? 0).toString());
    Console::printLine(ages.has("bob").toString());
}
```
```text
4
8
36
false
```

`List` has `push`, `pop`, `get`, `set`, `length`, `slice`, `map`, `filter`, `reduce` and more. `Map.get` returns a nullable value, because the key may be missing. See the [standard library](stdlib.md).

## Classes

Members are private unless marked `public`.

```zi
class Counter {
    var int count = 0;

    public constructor(int start) {
        this.count = start;
    }

    public fn next(): int {
        this.count++;
        return this.count;
    }

    public static fn describe(): string {
        return "a counter";
    }
}

fn main(): void {
    c := new Counter(10);
    c.next();
    Console::printLine(c.next().toString());
    Console::printLine(Counter::describe());
}
```
```text
12
a counter
```

Static members are called with `::`. A class can `extends` one class and `implements` several interfaces; methods that subclasses replace are marked `virtual` and `override`.

Most constructors only copy their parameters into fields. `this.name` in the parameter list does that: the parameter takes its type from the field.

```zi
class User {
    public string name;
    public int age;
    string shown;

    public constructor(this.name, this.age = 18, string title = "") {
        this.shown = title + this.name;
    }

    public fn greeting(): string { return "Hello, " + this.shown; }
}

fn main(): void {
    User u = new User("Ada", title: "Dr ");
    Console::printLine("${u.greeting()} (${u.age})");
}
```
```text
Hello, Dr Ada (18)
```

The fields are filled before the body runs. A constructor with nothing else to do needs no body: `public constructor(this.name, this.age);`.

## Interfaces

```zi
interface Shape {
    fn area(): int;
}

class Rect implements Shape {
    int w;
    int h;

    public constructor(this.w, this.h);

    public fn area(): int {
        return this.w * this.h;
    }
}

fn show(Shape s): void {
    Console::printLine("area " + s.area().toString());
}

fn main(): void {
    show(new Rect(3, 4));
}
```
```text
area 12
```

## Enums

```zi
enum Color: int {
    RED,
    GREEN,
    BLUE
}

fn main(): void {
    c := Color::GREEN;
    Console::printLine(c.name());
    Console::printLine((c as int).toString());
}
```
```text
GREEN
1
```

## Missing values

A type with `?` can hold `null`. The compiler makes you check before you use it. `??` gives a default.

```zi
fn find(string[] names, string wanted): string? {
    foreach (names as n) {
        if (n == wanted) {
            return n;
        }
    }
    return null;
}

fn main(): void {
    names := ["ada", "grace"];
    Console::printLine(find(names, "grace") ?? "none");
    Console::printLine(find(names, "linus") ?? "none");
    r := find(names, "ada");
    if (r != null) {
        Console::printLine(r.length().toString());
    }
}
```
```text
grace
none
3
```

After `??` there can also be a `return`, `break` or `continue`, for when there is no use in going on:

```zi
fn main(): void {
    ages := ["ada": 36, "grace": 45];
    foreach (["ada", "linus", "grace"] as name) {
        int age = ages[name] ?? continue;
        Console::printLine("${name} is ${age}");
    }
}
```
```text
ada is 36
grace is 45
```

## Errors

A function that can fail returns `Result<T, E>`; `Result<T>` alone is `Result<T, Error>`, which takes any error. `Ok(value)` is success and `Err(error)` is failure. `try` unwraps a success, and passes a failure up to the caller.

```zi
fn sum(string a, string b): Result<int> {
    x := try Int::parse(a);
    y := try Int::parse(b);
    return Ok(x + y);
}

fn main(): void {
    match (sum("12", "30")) {
        Ok(v) => Console::printLine("ok " + v.toString()),
        Err(e) => Console::printLine("failed: " + e.message()),
    }
    match (sum("12", "x")) {
        Ok(v) => Console::printLine("ok " + v.toString()),
        Err(e) => Console::printLine("failed: " + e.message()),
    };
}
```
```text
ok 42
failed: cannot read 'x' as a number: it has a character that is not a digit
```

The same goes for the arms of a `match`, also where the match gives a value. An arm can be an assignment too:

```zi
fn double(string text): string {
    int n = match (Int::parse(text)) {
        Ok(v) => v,
        Err(e) => return "no number",
    };
    return "${n * 2}";
}

fn main(): void {
    var int good = 0;
    var int bad = 0;
    foreach (["1", "x", "3"] as text) {
        match (Int::parse(text)) {
            Ok(v) => good += v,
            Err(e) => bad++,
        }
    }
    Console::printLine("${good} ${bad} ${double("21")} ${double("x")}");
}
```
```text
4 1 42 no number
```

If `main` itself returns a `Result` and ends with `Err`, the error goes to standard error as `error: ...` and the exit code is 1.

## Panics

A panic is a mistake in the program, such as a position outside a list, a division by zero or a number that no longer fits. It ends the program with exit code 101 and says where it happened: the line first, then the calls that led there.

```zi
fn average(int[] numbers): int {
    var int sum = 0;
    foreach (numbers as n) sum += n;
    return sum / numbers.length();
}

fn main(): void {
    Console::printLine("${average([])}");
}
```

```
panic: division by zero
  at main.zi:4
  at main.zi:8
```

Only the program's own lines are listed, not those of the library or of packages, and at most ten. A panic in a task ends that task alone. Whoever waits for it gets an `Err` with a `Panicked`, whose `detail` is the message and whose `places` are the lines.

## Lambdas

```zi
fn apply(fn(int): int f, int x): int {
    return f(x);
}

fn main(): void {
    k := 10;
    Console::printLine(apply(fn(x) => x * k, 4).toString());
}
```
```text
40
```

A lambda sees the variables around it.

The name of a function works as a value too, and so do `Type::method` and `object.method`:

```zi
class Prices {
    int rate;
    public constructor(this.rate);
    public fn withTax(int price): int { return price + price * this.rate / 100; }
}

fn double(int x): int { return x * 2; }

fn main(): void {
    Prices prices = new Prices(5);
    foreach ([100, 200].map(double).map(prices.withTax) as p) Console::printLine(p.toString());
}
```
```text
210
420
```

## Generics

```zi
class Box<T> {
    T value;

    public constructor(this.value);

    public fn get(): T {
        return this.value;
    }
}

fn main(): void {
    b := new Box<string>("hi");
    Console::printLine(b.get());
}
```
```text
hi
```

## Closing resources

`using` closes a file, or anything that is `Disposable`, however the block ends.

```zi
import Std.Io.{File, IoError};

fn main(): Result<void, IoError> {
    using (File f = try File::create("using-demo.txt")) {
        try f.writeLine("one");
        try f.writeLine("two");
    }
    text := try File::readText("using-demo.txt");
    Console::print(text);
    try File::delete("using-demo.txt");
    return Ok();
}
```
```text
one
two
```

## Pages

A `.zhtml` file is HTML with Ziro in it. It becomes a function named after the file, which returns `Html`:

```html
@import Posts.Post;
@import Views.Layouts.site;
@page (Post post, bool isOwner)
@layout site(post.title)

<h1>${post.title}</h1>
<p>${post.writtenAt.format("j F Y")}</p>

@foreach (post.comments as comment)
    <p>${comment.text}</p>
@end

@if (isOwner)
    <a href="/posts/${post.id}/edit">Edit</a>
@else
    <a href="/login">Log in</a>
@end
```

```zi
import Views.Posts.show;

return Ok(Response::html(show(post, isOwner: true)));
```

| Word | What it does |
|---|---|
| `${value}` | Writes a value, escaped for where it stands: in text, an attribute, an address or a script. Any expression works. An `Html` value goes in as it is. |
| `@if (...)`, `@else if (...)`, `@else`, `@end` | HTML that depends on a condition, also inside a tag: `<a @if (active) class="on" @end>`. |
| `@foreach (items as item)`, `@end` | HTML for each item. The same forms as in code, such as `i => item` and `1..=5`. |
| `@page (...)` | What the page receives. Leave it out when it receives nothing. |
| `@layout site(post.title)` | Calls another page around this one. The layout gets this page as its last argument, an `Html`. |
| `@import Folder.Name;` | An import. `Html` needs none. |

`@import`, `@page` and `@layout` stand at the top. A page can call other pages, `${menu(items)}`, so parts that repeat are pages too.

- In a script, write `let name = ${name};` without quotes: the value becomes a JavaScript string with its own.
- `\${` writes `${`, for scripts that use it themselves, and `@@end` writes `@end`.
- Pages are compiled into the program. A mistake in one is reported by `zi check` and `zi build` with its line, and the finished program needs no `.zhtml` files.
- A page can be in any folder; its folder is its namespace. `Views/` beside `src/` is one way.
