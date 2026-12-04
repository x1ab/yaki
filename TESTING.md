# Testing kati

`kati` has a fairly substantial automated regression suite.

The `testcase/` dir is **upstream's regression-test directory**.


## 1. The official test entry point

The root `Makefile` already defines:

```makefile
test: all ckati_tests
	go test
	go test --ninja
```

So the intended upstream procedure is simply:

```sh
make test
```

There are two distinct types of tests:

| Location | Purpose |
|---|---|
| `src/*_test.cc` | Native C++ unit tests |
| `testcase/` | Makefile-level behavioral regression tests |
| `src/*_bench.cc` | Benchmarks |

`Makefile.ckati` automatically discovers and builds the C++ test executables via wildcards. They are standalone executables with their own `main()` functions, using a lightweight internal `testutil.h`, rather than GoogleTest.

The higher-level orchestrator is written in **Go**. A historical leftover from Kati's original Go implementation.


## 2. Main runner, discovery

The main runner is `run_test.go`, specifically `TestKati()`.

Its discovery mechanism is:

```go
isMkTest := strings.HasSuffix(name, ".mk")
isShTest := strings.HasSuffix(name, ".sh")
if strings.HasPrefix(name, ".") || !(isMkTest || isShTest) {
    continue
}
```


## 3. The regression test model is quite nice

It's fundamentally **differential testing against GNU Make**, rather than maintaining a huge collection of manually specified expected results.

```text
                  testcase/foo.mk
                  /             \
             GNU make        ckati (+ Ninja)
            (reference)     (under test)
                |                 |
      out/foo.mk/make/    out/foo.mk/kati/
                  \             /
                  Compare results
         (normalized output + filenames)
```

Each testcase gets an isolated working directory, and the tests run in parallel.

There are some useful conventions:

| Convention | Meaning |
|---|---|
| `*.mk` | Automatically tested makefile |
| `*.sh` | Script-driven integration test |
| `ninja_*.sh` | Ninja-specific test |
| Targets named `test`, `test1`, `test2`, etc. | Individually invoked test goals |
| `# TODO` | Expected failure |
| `# TODO(ninja)` | Expected failure only in Ninja mode |
| `# TODO(ninja-genall)` | Expected failure only in Ninja's all-targets mode |

Expected failures are actively checked: an unexpected success can itself fail the test, reminding you to remove the TODO.

One weakness: the runner primarily compares output and generated filenames, **not exit codes or generated file contents**.

(Interestingly, it also normalizes the various quotation styles in diagnostics, so
the "apostrophe modernization movement" of #10 should be immune to regression-test objections. :) )


## 4. Running individual tests

From the repository root, after building `ckati`:

```sh
# All regression tests, make mode
go test -count=1

# Ninja mode
go test -count=1 --ninja

# Ninja, generating all targets
go test -count=1 --ninja --all

# Individual testcase
go test -count=1 -v -run 'TestKati/basic_rule.mk$'
```

The `-count=1` disables Go's test-result caching, which is desirable when testing an externally compiled executable.

The runner leaves raw and normalized logs under `out/`, making discrepancies relatively easy to investigate manually.


## 5. The more comprehensive CI suite

There's also `.github/workflows/cpp-ci.yml`, which additionally runs:

```sh
./ninja_test
./strutil_test
./find_test
testcase/dump/run.sh
```

Plus formatting checks and tests for the Rust implementation (`rkati`), which you may not care about.

Worth noting, for Yeti's #3:

- CI deliberately installs **GNU Make 4.2.1** as its reference implementation. That will eventually need revisiting for #3.


## 6. Windows support isn't there yet

The Go runner currently assumes:

- A binary named `ckati`, including an explicit existence check without `.exe`.
- `/bin/bash`.
- POSIX symlinks.
- Executable `ninja.sh` wrapper scripts.
