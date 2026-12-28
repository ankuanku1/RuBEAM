# RuBEAM

[![CI](https://github.com/sampokuokkanen/RuBEAM/actions/workflows/ci.yml/badge.svg)](https://github.com/sampokuokkanen/RuBEAM/actions/workflows/ci.yml)

RuBEAM runs Ruby on the BEAM, the virtual machine Erlang and Elixir run on. The goal is to run Rails
master as fast as possible, without editing its source. Compared with CRuby (the standard Ruby), a Rails
app on RuBEAM uses under a third of the memory, and keeps serving pages while other requests are busy
computing. A single request takes about 2.5 times as long.

RuBEAM is tested on a real app, [Campfire](https://github.com/basecamp/once-campfire), 37signals'
open-source chat app. It compiles all 640 of Campfire's files and serves pages from it; a cached page
takes 5.4 ms, against 0.9 ms on CRuby. The parts of Active Job, Active Storage, Action Text and Action
Cable that Campfire needs are being added one by one.

Experimental: started in December 2026, not ready for production.

## How it works

```
your .rb files  ->  RuBEAM's parser  ->  Elixir code  ->  BEAM modules (cached for the next run)
```

RuBEAM is written in Elixir. It parses Ruby itself and doesn't need Ruby to run a program.

The BEAM runs code in processes. These aren't operating-system processes: they are cheap enough to start
one for every request, and each has its own memory. To fit that model, RuBEAM makes one change to Ruby:
two variables never share an object. Assigning one variable to another behaves like a copy:

```ruby
a = [1]
b = a
b << 2
p a   # => [1]   (CRuby: [1, 2])
```

Most code doesn't notice. A change made through a variable stays in that variable, so `h[k] = v`,
`s.upcase!`, methods that set `@ivars` and methods that change their arguments work as they do in
CRuby. [What changes in your code](#what-changes-in-your-code) has the exceptions.

Because nothing is shared unless a class asks to be, requests can't interfere with each other, and your
own code can run work in parallel the same way. `pmap` and `spawn` run blocks in separate processes:

```ruby
def slow_square(n)
  sleep 0.2
  n * n
end

(1..20).to_a.pmap { |n| slow_square(n) }   # about 0.2 s in total, where one after another takes 4 s
```

The same rule also lets the compiler produce faster code: [How the compiler works](docs/compiler.md).

## Quick start

RuBEAM needs Elixir master (built from source; Homebrew's Elixir release can't build it) on Erlang/OTP 29,
and a C compiler for SQLite. Running Rails also needs a Rails checkout and the gems Rails depends on,
installed with Ruby 3.3 or newer. [Setup](docs/setup.md) has the details.

<details>
<summary>Every step, from a fresh clone (macOS)</summary>

```sh
brew install erlang                     # Erlang/OTP 29
cd RuBEAM
ELIXIR_COMMIT=$(grep -o 'ELIXIR_COMMIT: [0-9a-f]*' .github/workflows/ci.yml | cut -d' ' -f2)
RAILS_COMMIT=$(grep -o 'RAILS_COMMIT: [0-9a-f]*' .github/workflows/ci.yml | cut -d' ' -f2)

# Elixir master, at the commit CI uses
git init -q ~/rubeam-vendor/elixir
git -C ~/rubeam-vendor/elixir fetch -q --depth 1 https://github.com/elixir-lang/elixir $ELIXIR_COMMIT
git -C ~/rubeam-vendor/elixir checkout -q FETCH_HEAD
make -C ~/rubeam-vendor/elixir compile

# Rails master, at the commit RuBEAM is tested against
git init -q ~/rubeam-vendor/rails-master
git -C ~/rubeam-vendor/rails-master fetch -q --depth 1 https://github.com/rails/rails $RAILS_COMMIT
git -C ~/rubeam-vendor/rails-master checkout -q FETCH_HEAD

# The gems Rails needs (Ruby 3.3 or newer)
GEM_HOME=$HOME/rubeam-vendor/gems BUNDLE_GEMFILE=test/Gemfile bundle install

# RuBEAM itself
export PATH=$HOME/rubeam-vendor/elixir/bin:$PATH
mix local.hex --force && mix deps.get && mix escript.build
```

</details>

Then, with Elixir master on your `PATH`:

```sh
./rubeam examples/concurrency.rb
```

```
2870
[3, 6, 9]
[3, 6, 9]
caught from another process: bad input
```

`./rubeam --show-elixir bench/fib_typed.rb` prints the Elixir that RuBEAM generates for a Ruby file.

The small Rails app the benchmarks use, on http://localhost:9292/posts:

```sh
export GEM_PATH=$HOME/rubeam-vendor/gems
R=$HOME/rubeam-vendor/rails-master
APP_DB=/tmp/posts.db ./rubeam -I $R/activesupport/lib -I $R/activemodel/lib -I $R/activerecord/lib \
  -I $R/actionview/lib -I $R/actionpack/lib serve bench/rails/config.ru
```

The first run of a Rails app compiles for a few minutes. Later runs start from the cache
(`~/.cache/rubeam`) in seconds.

### Your own app

In a directory with a `Gemfile.lock`, RuBEAM finds gems as Bundler would, so install them with CRuby's
`bundle install` and serve the app:

```sh
cd my_app
~/RuBEAM/rubeam serve config.ru   # wherever you built rubeam
```

RuBEAM is tested against Rails master, so an app on a released Rails may hit more gaps. Expect to hit
what's in [Not yet](docs/limits.md) too. [Rails on RuBEAM](docs/rails.md) explains how an
application boots.

## Command line

| | |
|---|---|
| `rubeam FILE.rb` | compile and run a program |
| `rubeam -e CODE` | run code given on the command line |
| `rubeam serve [config.ru] [-p 9292] [-o 0.0.0.0]` | serve a Rack or Rails app |
| `-I DIR` | add a directory to the load path |
| `--show-elixir` | print the generated Elixir, then run |
| `--interp`, `--compile` | only the interpreter, or only the compiler |

A program the compiler can't handle yet runs on the interpreter instead (an app given to `serve` doesn't:
it reports what didn't compile); `RUBEAM_VERBOSE=1` says why.
`RUBEAM_TIME=1` prints the time of each compile phase, and `RUBEAM_NO_CACHE=1` compiles from scratch.
[AGENTS.md](AGENTS.md) lists the rest.

## Speed

The benchmark app (routes, a controller, ERB, Active Record on SQLite) on an Apple M1 Pro,
26 December 2026. Puma and Falcon, the usual Ruby web servers, run CRuby 4.0 with YJIT (CRuby's JIT
compiler) in 8 processes.

| | RuBEAM | Puma | Falcon |
|---|---:|---:|---:|
| memory after serving the benchmark | 253 MB | 838 MB | 1,014 MB |
| requests/s for a list of 10 posts, while 8 other requests each compute for 200 ms | 7,284 | 4,019 | 3,710 |
| requests/s for a list of 10 posts, 32 connections | 12,577 | 15,508 | 15,899 |
| requests/s for one post, 32 connections | 13,835 | 17,874 | 18,516 |

One request on its own takes 2.3-2.6 times as long as on YJIT: 0.44 ms for the list, against 0.19. In
small benchmarks, integer loops take 0.6 times YJIT's time, and objects, collections and strings 1.2-1.4
times. [Performance](docs/performance.md) has every benchmark, its latencies, and what each optimization
gained.

## Rails

RuBEAM uses Rails master at a pinned commit, and never edits its source. Where Rails or a gem relies on
something RuBEAM does differently, RuBEAM swaps in a changed copy of that file when the program loads:
there are 278 of these in `shims/patches/`, each with a comment saying why. 86 scripts in `test/rails/`
are checked against the output CRuby gives for them.

| Part | Works | Not yet |
|---|---|---|
| Active Record | SQLite: queries, associations, preloading, transactions, callbacks, query cache | other databases |
| Action Pack | routes (compiled to pattern matching), controllers, sessions, cookies, flash | `ActionController::Live` |
| Action View | ERB compiled with the program: layouts, partials, helpers | |
| Active Job | the async (default), inline and test adapters, callbacks, `discard_on`, `rescue_from` | |
| Active Storage | disk service, attachments | variants, previews |
| Action Text | fragments | the rich text model is untested |
| Action Cable | WebSockets, one BEAM process per connection | |
| Railties | `initialize!`, the middleware stack, the logger | |

Gems with C extensions can't run as they are, so RuBEAM has replacements for them (Nokogiri, sqlite3,
bcrypt, ruby-vips and others): [Rack, gems and native shims](docs/gems.md).

## What changes in your code

These can't work when nothing is shared. Each raises an error that says what to do instead:

- `$globals` (apart from a few read-only ones), `eval` and `Proc#binding`
- a lambda that reassigns a variable from outside it
- changing a value that no variable holds: `[1].push(2).push(3)`
- redefining basic core methods such as `Integer#+`

A few differences don't raise yet, and are worth knowing before you port code:

- Chained calls to a method that changes its object and returns `self`, such as
  `builder.add(1).add(2)`, leave `builder` with only the first change. Write them as separate statements.
- Changing a record's attribute in place, `comment.body << "!"`, isn't seen by the record or saved.
  Assign it: `comment.body += "!"`.

Objects that have to be shared, such as a database connection, opt in with `include RuBEAM::Holder`.
An object kept in a constant, whose class creates a `Mutex` or `Monitor` in `initialize`, is also
shared by every thread and request: the lock is how Ruby code says an object is meant to be shared.

[What Ruby means here](docs/semantics.md) has every rule, plus strings and regexps. [Not yet](docs/limits.md)
lists every case that still differs from CRuby without raising.

## FAQ

**Is it ready for production?**
No. The built-in server has no TLS, so it needs a proxy in front. Gems that change other libraries'
classes while the program runs, such as Sentry's SDK, don't work. [Not yet](docs/limits.md) lists the
rest.

**Do I need Ruby installed?**
Not to run a program. A Rails app does need its gems on disk, and those are installed with Bundler,
which needs Ruby. The tests also use Ruby, to compare RuBEAM's output with CRuby's.

**Will my gems work?**
Pure-Ruby gems usually load unmodified: Rack, Loofah, `mail`, `text` and `diff-lcs` are tested. Gems with
C extensions need a replacement written for RuBEAM, and the ones that exist are listed in
[Rack, gems and native shims](docs/gems.md).

**How is this different from JRuby or TruffleRuby?**
JRuby and TruffleRuby aim to run Ruby exactly as CRuby does, on the JVM and on GraalVM, with objects that
threads share. RuBEAM changes that one rule so Ruby fits the BEAM, where processes share nothing. Some
Ruby code has to change as a result. In exchange, requests can't interfere with each other, and a server
uses less memory than on CRuby. RuBEAM hasn't been measured against JRuby or TruffleRuby.

**Why the BEAM?**
Each request runs in its own process, with its own heap that is collected on its own. The VM switches
between processes, so a request that computes for a long time doesn't hold up the rest. In the "while 8
other requests compute" row above, RuBEAM's slowest 1% of pages took 14 ms, Falcon's 26 ms and Puma's
819 ms. Like Falcon, it can keep many requests waiting on I/O at once.

## What's next

The rest of what Campfire needs from Active Job, Active Storage, Action Text and Action Cable. From
[Not yet](docs/limits.md): `case/in` pattern matching, streaming Rack bodies, and compiled `.beam` files
written ahead of time, to cut the first start.

## Contributing

[AGENTS.md](AGENTS.md) is the developer guide, for people and coding agents alike: how to build, test,
debug and measure.

The most useful bug report is a short Ruby script whose output on RuBEAM differs from CRuby's. Include
the script and both outputs. As a test, it goes in `test/fixtures/<name>.rb`, with CRuby's output in
`<name>.out`.

## Credits

RuBEAM's rules for strings and for core methods that can't be redefined follow
[ZRuby](https://github.com/tenderlove/zruby). Its parser produces the same tree as
[Prism](https://github.com/ruby/prism), Ruby's own parser, and is tested against it. The HTTP server is
[Bandit](https://github.com/mtrudel/bandit), and SQLite runs through
[exqlite](https://github.com/elixir-sqlite/exqlite).

## More

- [Setting up and testing](docs/setup.md)
- [What Ruby means here](docs/semantics.md): the rules, mutation, strings, regexps
- [How the compiler works](docs/compiler.md): types, modules, the cache, where things are
- [Rails on RuBEAM](docs/rails.md)
- [Rack, gems and native shims](docs/gems.md)
- [Performance](docs/performance.md)
- [Not yet](docs/limits.md): what's missing or differs from CRuby

## License

MIT (`LICENSE`). Some shims are adapted from Rails and other gems, under their own licenses:
[THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
