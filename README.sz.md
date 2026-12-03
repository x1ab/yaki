# Yet Another `kati` Incarnation...

Ported `ckati` to Win32, built with [w64devkit](https://github.com/skeeto/w64devkit) (on Win 10).

*Note: that `KATI_GIT_DIR=.git` kludge (for wherever your git metadata lives) is
still needed below, as the path returned by `git.exe` is used for defining a target
(in Makefile.ckati), but since it contains a colon (for `C:`), it would fail.*

	```
	make   # Build a ckati.exe with GNU Make first
        ckati KATI_GIT_DIR=.git ckati_clean   # Should fail to delete itself, but ignore that.
	ckati KATI_GIT_DIR=.git --ninja   # Just to let ninja link ckati.exe
	ninja  # Rebuild ckati.exe with itself, to test the bootstrapping.
	```


## Local changes:

- MVP-level POSIX shims (#ifdef _WIN32 blocks) in:

	eval.cc
	exec.cc
	file.cc
	fileutil-win.cc
	fileutil.cc
	find.cc
	flags.cc
	func.cc
	main.cc
	regen.cc

- Makefile[.kati] (+ .gitignore) adjustments to support the .exe difference
  (required for a clean final "nothing to do" ninja self-build).

- Hack to replace SHELL's default /bin/sh with sh.exe (in main.cc)...

- Inside some of the Win32 adjustments (I forgot which one exactly) it converts
  \ path seps. to / (but does (can't do) nothing about the drive part (`C:`).


## TODO:

- REFACT: The hack replacing SHELL's default /bin/sh with sh.exe (in main.cc)
  may need to be less hamfisted, if SHELL will actually by read from the env.

- CHECK: Inside some of the Win32 adjustments (I forgot which one exactly) it converts
  \ path seps. to / (but does (can't do) nothing about the drive part (`C:`).
  Needs rechecking how much merit the \ -> / change alone actually has then
  (if even kati's own Makefile already fails, with its git check, apparently).

- The stripped .exe is ~5x the size of the plain C GNU make exe!
  (This has nothing to do with this fork though, but with the C++ port.)

- The Windows port was tested with the w64devkit flawor of MinGW only.
- NOT YET retested a POSIX (e.g. Linux) build!


## Notes

### Original Gemini chat

...with some unresolved edge-case TODOs buried inside, etc.: [here...](https://www.google.com/search?sca_esv=07fdf34ac10a732f&hl=en&sxsrf=AKL5yDh1LCbKX7k05S5VwnWLtCRpEg1qBQ%3A1796327034277&ei=esYRa8bpDsWqxc8P2KmR2A0&iflsig=AHSINFcAAAAAaxHUiiF_UYyToJmOHAq9WygYgt8sk8Vd&ved=0CAcQ2_wOahcKEwj4-b79_7eYAxUAAAAAHQAAAAAQOw&uact=5&gs_lp=EhBnd3Mtd2l6LW1vZGVsZXNzIqoCSSd2ZSBmb3JrZWQgaW5mb3JtYWxseS9sb2NhbGx5IGdvb2dsZS9rYXRpIGZvciBteSBvd24gdXNlLCBidXQgbm8gR0ggcmVwbyBmb3IgaXQgeWV0LAooYXMgSSBoYXZlbid0IGZvcmtlZCB0aGVyZSkuIEFuZCBJJ2QgYWxzbyBwcmVmZXIgbm90IHRvLCBhcyBHSCB3b3VsZCB0aGVuIGFsc28gbmFnIG1lIGZvcmV2ZXIgYWJvdXQgdGhlIGhpc3RvcnkgZGlmZi4gOikgCgpBcyBsb25nIGFzIEkga2VlcCB0aGVpciBsaWNlbnNlL2F0dHJpYnV0aW9uLCB0aGVyZSdzIG5vIG1hbmRhdGUgdG8gZm9yayBpdCB2aWEgR0gsIHJpZ2h0P0is3wRQvxFYr8QEcBt4AJABAJgBxQagAdAwqgEIODMuMi42LTG4AQPIAQD4AQH4AQKYAhagAqcPqAIFwgIQECMY8AUYngYYogcY6gIYJ8ICEBAjGKIHGJ4GGPAFGOoCGCfCAg0QIxjwBRieBhiiBxgnwgINECMYogcYngYY8AUYJ8ICCxAAGIAEGJ4GGPAFwgIOEAAYgAQYtAcYngYY8AXCAg8QABiABBgKGAsYngYY8AWYA-4GkgcIMjAuMS42LTGgB7bjAbIHCDEzLjEuNi0xuAeLD8IHCzAuMTEuMTAuMC4xyAdYgAgB&sclient=gws-wiz-modeless&cs=0&udm=50&mstk=AUtExfDh8V0csYovOorOdE8itKycedPXUpXkCcbWOa9l1VMsyk_FH2nGxe8N-lI0MIRAg9Z3opuiP8KsPc0aMmDo1ej2nFZsylKs_ktNkOe5B_xytc6yLU7Nqb0qrFaESOU2fFkdJuwyUo66JqcI2nq0FhSXPIl-FyveJ-EyEPUotxk9amRscke2GpLxQpAJ864W4PQ5zztLoL_yE1pK7k27owExQ09R9gDwbyZCxpUpHHsSemmVmH1lDgty3HfcSuwEWGzbSqRbMwu0_SMkTKmPnM_WkHoAZPUDhpovsEQeAWKfO7fE_SrmQHob7CgCSejh3Xn_vdvDdlD6ndyf2eNMut0iM4B7qFE05OcZpb1hEY37-J68UvO_ywQ&mtid=GpkRa4OEH8yA9u8PuL-p2QM&csuir=1&aep=26&q=Android+forked+GNU+Make+for+%60kati%60.+What+have+they+changed%3F)


#### Specifically about src/fileutil_win.cc:

...writing a clean src/fileutil_win.cc (or splitting src/fileutil.cc with a single #if defined(_WIN32)
around the OS-specific implementations) is much cleaner than littering fileutil.cc with inline #ifdefs.
In ckati, src/fileutil.h exposes a very small, self-contained OS abstraction boundary—only about 5–6
functions actually touch POSIX syscalls:

What fileutil Actually Needs on Windows

If you inspect src/fileutil.h, the entire OS-dependent surface area boils down to:

1. Exists(StringPiece filename) — GetFileAttributesA(filename.as_string().c_str()) != INVALID_FILE_ATTRIBUTES
   (or _access(path, 0) == 0).

2. GetTimestampFromStat / GetTimestamp(StringPiece filename) — GetFileAttributesExA (converting FILETIME
   to double Unix epoch seconds) or _stat64.

3. RunCommand(...) — Spawning shell + shellflag + cmd and capturing stdout (and optionally stderr), returning the exit code.
	• Tip for w64devkit: Using CreateProcessA with an anonymous pipe (CreatePipe)—or _popen invoking sh.exe -c "..."—avoids cmd.exe quoting nightmares and lets your Makefiles run the exact same shell snippets on Windows and Linux.

4. GetExecutablePath(std::string* path) — GetModuleFileNameA(NULL, buf, MAX_PATH) (replaces /proc/self/exe
   and _NSGetExecutablePath).

5. GetNumCPUs() (if present in your commit) — GetSystemInfo(&sysinfo) -> sysinfo.dwNumberOfProcessors.

Cleanest Way to Structure It in the Makefile

In ckati's root Makefile, you can keep the portable helpers (if any) in src/fileutil.cc and conditionally swap
the platform implementation in the Makefile itself:

ifeq ($(OS),Windows_NT)
  KATI_CXX_SRCS += src/fileutil_win.cc
else
  KATI_CXX_SRCS += src/fileutil_posix.cc
endif

That keeps both files readable, avoids macro spaghetti, and makes maintaining your fork alongside upstream
google/kati much easier.
