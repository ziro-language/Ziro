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

A number goes by itself into a type that holds every value of its own: an `int8` into an `int`, a whole number into a `decimal`. Any other conversion is written down: `count as float`, `x as int`.

Names of one type can share a declaration, variables as well as fields. Each has a value of its own:

```zi
class Box {
    public int width, height;
    public constructor(this.width, this.height);
}

fn main(): void {
    var int left = 0, top = 10;
    left += 5;
    box := new Box(3, 4);
    Console::printLine("${left} ${top} ${box.width * box.height}");
}
```
```text
5 10 12
```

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

A function that is one expression can have it behind `=>`, with no `return`:

```zi
class Page {
    int number;
    int size;
    var int seen = 0;
    public constructor(this.number, this.size);

    public fn offset(): int => (this.number - 1) * this.size;
    public fn see(): void => this.seen++;
    public fn views(): int => this.seen;
}

fn twice(int n): int => n * 2;

fn main(): void {
    page := new Page(3, 20);
    page.see();
    Console::printLine("${page.offset()} ${page.views()} ${twice(21)}");
}
```
```text
40 1 42
```

The type it gives back is still written. When that is `void`, a call or an assignment stands behind the `=>`.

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

There is no `===`. Types are static, so `==` and `!=` are enough.

`condition ? a : b` gives one of two values. Only the one it chooses is worked out, and a check for `null` or a type in the condition counts for both sides:

```zi
class User {
    public string name;
    public constructor(this.name);
}

fn greeting(User? user): string => user != null ? "Hello ${user.name}" : "Hello";
fn size(int n): string => n > 100 ? "large" : n > 10 ? "medium" : "small";

fn main(): void {
    Console::printLine(greeting(new User("Ada")));
    Console::printLine(greeting(null));
    foreach ([5, 50, 500] as n) Console::printLine(size(n));
}
```
```text
Hello Ada
Hello
small
medium
large
```

Both sides have the same type, or one converts to the other, as in `on ? 1 : 2.5`. With `null` on one side the result has a `?`. Inside `${ }` of a text or a page they may be of any two types, since each becomes text: `"${ok ? 5 : "five"}"`, `"${age ?? "unknown"}"`. For a value in place of `null`, `??` is shorter, and for more than a few choices `match` is easier to read.

### match

`match` chooses by a value. It takes the first arm that has the value, and gives the arm's result when there is one:

```zi
fn describe(int score): string {
    return match (score) {
        0 => "nothing",
        1..50 => "low",         // 1 to 49
        50..=100 => "good",     // 50 to 100
        -1, -2 => "absent",     // one or the other
        _ => "not a score",     // everything else
    };
}

fn main(): void {
    foreach ([0, 49, 50, -2, 101] as n) Console::printLine(describe(n));

    string method = "HEAD";
    match (method) {
        "GET", "HEAD" => Console::printLine("read"),
        "POST" => { Console::printLine("create"); }
        _ => Console::printLine("refuse"),
    }
}
```
```text
nothing
low
good
absent
not a score
read
```

It works on numbers, texts, characters, bools and enums, and on `Result` and values that may be `null` (see "Errors" and "Missing values"). An arm ends by itself, so there is no `break` to forget. In front of `=>` stand fixed values, written as they are. Nothing is converted: `"5"` is not `5`.

A match has an arm for every value. For numbers and texts that takes `_`, for a bool `true` and `false`, for an enum all its members. An arm that can never be reached is an error, and so is a value that an arm above has taken.

Without a value, each arm has a condition. The first that holds counts, and `_` is for when none does:

```zi
fn size(float weight, bool fragile): string {
    return match {
        fragile => "by hand",
        weight > 100.0 => "large",
        weight > 10.0 => "medium",
        _ => "small",
    };
}

fn main(): void {
    Console::printLine(size(50.0, false) + ", " + size(50.0, true));
}
```
```text
medium, by hand
```

Order the arms as they read best: with many numbers or texts, `match` does not try them one after the other.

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

A range or another list can be part of a new one, and a map part of a new map:

```zi
fn main(): void {
    prices := [10, 20, 30];
    more := [...prices, 40, 50..=52];
    foreach (more as p) Console::print("${p} ");
    Console::printLine("");

    defaults := ["port": 3123, "workers": 4];
    settings := [...defaults, "port": 80];      // the later one counts
    foreach (settings as name => value) Console::printLine("${name}: ${value}");
}
```
```text
10 20 30 40 50 51 52 
port: 80
workers: 4
```

A `foreach` goes through a list by position, so its body must not add to the list or remove from it, unless `break` or `return` follows: elements would be skipped. The compiler refuses it. `filter` keeps what should stay, and `foreach ([...prices] as p)` goes through a copy. Removing from a map while going through it is fine.

`sort` puts a list in order, and `sortBy` does it by what a function gives for each element:

```zi
class Book {
    public string title;
    public int year;
    public constructor(this.title, this.year);
}

fn main(): void {
    prices := [30, 10, 20];
    prices.sort();
    Console::printLine("${prices.get(0)} ${prices.get(2)}");

    books := [new Book("Emma", 1815), new Book("Dracula", 1897), new Book("Frankenstein", 1818)];
    books.sortBy(fn(b) => b.year, descending: true);
    foreach (books as b) Console::printLine("${b.year} ${b.title}");
}
```
```text
10 30
1897 Dracula
1818 Frankenstein
1815 Emma
```

`sorted` and `sortedBy` give a sorted copy. Your own class has an order when it has `public fn compare(Book other): int`, which answers below 0 when this one comes first, above 0 when the other does, and 0 when they tie. `sort` also takes such a function: `books.sort(fn(a, b) => a.title.compare(b.title))`.

`List` has `push`, `pop`, `remove` (a value), `removeAt` (a position), `get`, `set`, `length`, `slice`, `map`, `filter`, `reduce` and more. `Map.get` returns a nullable value, because the key may be missing. See the [standard library](stdlib.md).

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

An `if` can look a value up and give it a name in one go. Its body runs when the value is not `null`, and the name has it there, as a plain `string` here:

```zi
fn header(string name): string? => match (name) { "Origin" => "example.com", "Empty" => "", _ => null };
fn next(List<int> from): int? => match { from.isEmpty() => null, _ => from.pop() };

fn main(): void {
    foreach (["Origin", "Empty", "Other"] as name) {
        if (string value = header(name) && value != "") {
            Console::printLine(name + " is " + value);
        } else {
            Console::printLine("no " + name);
        }
    }

    List<int> waiting = [3, 2, 1];
    while (int n = next(waiting)) Console::printLine("${n}");
}
```
```text
Origin is example.com
no Empty
no Other
1
2
3
```

Behind `&&` stand further conditions, which can use the name already, or give another one. The name is for the body only, not for the `else`, and `value := header(name)` works as well. For a value that cannot be `null` it is an error, since there is nothing to ask.

Lists, maps and results can have values that may be `null`, too. A `null` in a list is an element like the others:

```zi
fn main(): void {
    List<int?> scores = [90, null, 75];                        // the second one was not there
    foreach (scores as score) Console::printLine("${score ?? 0}");
    Console::printLine("${scores.length()} ${scores.withoutNulls().length()}");

    Map<string, int?> ages = ["Ada": 36, "Ben": null];
    Console::printLine("${ages.has("Ben")} ${ages.has("Cleo")}");
    if (int age = ages["Ada"]) Console::printLine("Ada is ${age}");
}
```

```text
90
0
75
3 2
true false
Ada is 36
```

`ages["Ben"]` and `ages["Cleo"]` are both `null`; `has` tells them apart. `withoutNulls()` turns a `List<int?>` into a `List<int>`, which can be sorted: `sort` does not take a list with `null` in it, since `null` has no place in an order. `Result<int?>` is for a function that can fail, and can also find nothing: `Ok(null)`. In the same way there are `List<int|string>` and `Result<int|string>`. A `null` cannot be the key of a map, and nothing that may be `null` goes through a `Channel`, whose `receive()` says with `null` that it is closed.

## Errors

A function that can fail returns `Result<T, E>`; `Result<T>` alone is `Result<T, Error>`, which takes any error. `Ok(value)` is success and `Err(error)` is failure. `try` unwraps a success, and passes a failure up to the caller. A `Result` with a certain error goes where one with any error is wanted: a `Result<int, ParseError>` can be returned as a `Result<int>`.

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

Whether a function gives an `Err` or panics depends on who can cause the problem:

- **`Err`**: whatever comes from outside the program can cause it, such as input, a file, the network or a database. A password with a character that bcrypt cannot take, a JSON number too large for its field and a header value with a line break are all errors.
- **Panic**: only a mistake in the code can cause it, such as a position outside a list or a key of the wrong size.

The standard library follows this rule, and so should yours.

A panic is a mistake in the program, such as a position outside a list, a division by zero or a number that no longer fits. It ends the program with exit code 101 and says what was wrong and where: the line of code, then the calls that led there, each with its `file:line:column` and its function.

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

  4 |     return sum / numbers.length();
    |                ^

  #0  main.zi:4:16  average()
  #1  main.zi:8:27  main()
```

Number 0 is where it broke, and each line below it called the one above. Generic code has its types with it, such as `first<string>()` or `Box<int>.get()`. Calls inside packages are listed too, such as `vendor/web/src/Router.zi:88:12`, those inside the library are not. The first 35 are shown, and how many more there are.

`zi run` and `zi test` give each file's path from the folder you started them in, so the terminal of an editor can open it with a click. The dots lead to the project's folder, the one with `zi.toml`, and what follows is the same wherever you are: `src/main.zi:4:16` there, `../../src/main.zi:4:16` from `src/Shop/`. A program made by `zi build` may run anywhere: it has the paths inside the project.

The line of code is shown by `zi run`, `zi test` and a program built with `--debug`, since those programs hold the lines. An optimised program from `zi build` holds none of your code, and its panics show the message and the calls. A panic in a task ends that task alone. Whoever waits for it gets an `Err` with a `Panicked`, whose `detail` is the message, whose `places` are the places as `file:line:column`, and whose `trace()` is the text above. A panic that ends a request or a task nothing waits for is logged with its calls.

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

A function can take and give a value that may be missing: `fn(int): User?`. Whoever calls it has to check, as for any `T?`.

`shared fn(int): int` is the type of a function that several tasks can run at the same time. See [What tasks share](#what-tasks-share).

## What tasks share

Tasks run at the same time, also on several threads, and so do the requests of a server. When two of them have the same list and one adds to it while the other reads, a change can get lost or the reading goes wrong. Ziro does not compile that. What goes to a task has to stay as it is: numbers, strings, enums, structs of such values, objects without `var` fields, and what takes care of itself, such as a `Channel`, a `Task` or a `Db`. The same goes for what a `Channel` passes on and for what a route's handler uses.

A list or map that does not change is a `FixedList` or `FixedMap`. It comes from a literal, or from a list with `.fixed()`, which makes a copy. You read it like a `List` or `Map`. For `Bytes` there is `FixedBytes`.

What does change belongs in a `Shared`. One task has it at a time, and the others wait until it is done:

```zi
import Std.Tasks.Shared;

class Visits {
    FixedList<string> known = ["/", "/about"];
    Shared<Map<string, int>> counts = new Shared<Map<string, int>>([:]);
    Shared<int> all = new Shared<int>(0);

    public fn add(string path): void {
        if (!this.known.contains(path)) return;
        this.counts.update(fn(Map<string, int> m): void { m.set(path, (m.get(path) ?? 0) + 1); });
        int now = this.all.update(fn(int n) => n + 1);
    }

    public fn total(): int { return this.all.get(); }
    public fn of(string path): int { return this.counts.use(fn(Map<string, int> m) => m.get(path) ?? 0); }
}

fn browse(Visits visits): void {
    foreach (0..1000 as i) visits.add(i % 4 == 0 ? "/about" : "/");
}

fn main(): Result<void> {
    Visits visits = new Visits();
    List<Job> visitors = [];
    foreach (0..5 as i) visitors.push(spawn browse(visits));
    foreach (visitors as v) try v.wait();
    Console::printLine("${visits.of("/")} ${visits.of("/about")} ${visits.total()}");
    return Ok();
}
```
```text
3750 1250 5000
```

- `use` gives the value to your function and gives back what the function returns.
- `update` changes it. For a value that cannot change by itself, such as a number or a string, the function returns the new one: `count.update(fn(int n) => n + 1)`. Such a value also has `get()` and `set(value)`.

Three rules keep the inside of a `Shared` from everyone else:

- It begins with something made on the spot, a literal or `new`. A list you already have could be changed from outside.
- Only what cannot change comes out: a number, a string, or `list.fixed()` for all of it.
- A task that has the value cannot wait. A query, a `sleep`, another task or another `Shared` in there is a panic, every time, since all the others would wait too. Do the slow part first and then put the result in.

What `use` gives you is how it was at that moment. When the next step depends on it, do both in one `update`: looking for a key and adding it when it is missing, for example.

`shared interface Store` says of an interface that each class for it is safe to share, and the compiler checks those classes. A value of any other interface cannot go to a task, since nobody knows what stands behind it.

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
