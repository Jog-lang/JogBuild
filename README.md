# JogBuild

A build tool for Jog. It reads a module's `jog.mod`, resolves its dependencies (local folders and `.jogz` archives), unpacks archives into a per-user cache, writes `jog.lock`, packs libraries, and runs the compiler with one `--module <name>=<dir>` flag per dependency. It is written in Jog. The format it follows is `design/Packages.md` in JogDocs.

The notes for this repo live in [JogDocs](https://github.com/Jog-lang/JogDocs), not here. `notes/README.md` only points there.

The compiler command is `jog`. Set `JOG` to that binary, or put `jog` on `PATH`. From the repo root:

```
jog build -o out/jog-build
out/jog-build help
jog test
```

On Windows the compiler writes `out/jog-build.exe`. The tool itself builds for Windows, Linux, and macOS. `src/host` holds the `expect`/`actual` split: the compiler file name, the PATH separator, creating and deleting directories, and the default cache directory. `JOG_CACHE` wins when it is set. Otherwise the cache is `%LOCALAPPDATA%\jog\cache` on Windows, and `$XDG_CACHE_HOME/jog` or `$HOME/.cache/jog` on Linux and macOS.

The commands are `init`, `build`, `run`, `test`, `pack`, `publish`, `get`, `deps`, and `help`. The eleven milestones in JogDocs `projects/JogBuild/Checks.md` are done. The two Throughout boxes there are still open.

**`publish` / package index:** `jog-build publish [--index dir] [--file archive.jogz]` packs a library (unless `--file`) and writes `<index>/mod/<module>/<version>/{entry,<name>-<version>.jogz}` plus a sorted `versions` list. Index root is `--index` or `JOG_INDEX`. Same version with a different content hash is rejected; the same hash is idempotent. Layout and `entry` fields are in JogDocs `design/Packages.md` ("Package index").

**`get` / cache fetch:** `jog-build get [--index dir] <module> [<version>]` (or `get --file archive.jogz`) copies into `<cache>/dl/`, unpacks into `mod/`, records an origin for the lock `remote` kind (`lock 2` with content + archive hashes), and appends a `require` line. With `JOG_INDEX` set, other commands prefetch missing version requires before resolve.

**`libdir` / `jog.local.mod`:** `jog.mod` may list portable `libdir` / `libdir.<windows|linux|macos>` search paths. Machine-local paths go in a gitignored `jog.local.mod` next to the root (same `libdir` syntax only). Repeatable `--libdir <dir>` and `JOG_LIBDIRS` (':' on POSIX, ';' on Windows) add more. `jog-build` merges them and passes each as `--libdir` to `jog` on `build` / `run` / `test`.

**`config` / `--config`:** `config debug release` declares build configurations. `link.<config>` and `libdir.<config>` use the same selector shape as `link.windows`. `jog-build build|run|test|deps --config debug` keeps matching `libdir.debug` lines when merging `--libdir`. Without `--config`, config-suffixed libdirs are omitted. Fixture: `testdata/config/app/`.

**`require.test`:** test-only dependencies. `jog-build test` resolves them and maps `--module`; `build` / `run` / `pack` / default `deps` do not. `deps --flags --test` includes them for a `*.test.jog` buffer. `jog.lock` records them as `dep.test` whenever the root lists any. `test --all` is accepted and ignored (the absolute root already loads every root `*.test.jog`). Fixture: `testdata/require-test/app/`.

**`obj/<target>/` (JOG-237 / JOG-246):** pack includes any `obj/<target>/` tree and writes `target` lines. Against a v2 `jog`, `pack` / `publish` also run `jog emit-object` into `obj/<os>-x64>/<module>.a` when the library has `@export` free functions (soft-skip otherwise). `build` / `run` forward matching objects as `--object` to v2 only.

String copies and slices go through `std.fs` and `std.text`. The current directory is `fs.cwd`. Looking up the compiler uses `fs.exists`. PATH is split in `src/compiler`, on `;` and `jog.exe` for Windows, and on `:` and `jog` for Linux and macOS.

`find`, `version`, `module_root`, `resolve`, `pack`, `install`, and `write_if_changed` return `error?`. A missing compiler or module root is `ErrNotFound`. A bad read or a failed process start is that error. When the tool has already printed the explanation, the result is `ErrReported` from `src.fail`, and the caller does not print it again. `manifest.parse` still returns a `ParseError` with a line and column, because `error?` has no position.

- `AGENTS.md`: how this repo is worked on.
- JogDocs `projects/JogBuild/Plan.md`: the milestones and how each one was tested.
- JogDocs `projects/JogBuild/Checks.md`: the checklists.
- JogDocs `design/Packages.md` (the spec) and `bootstrap/study/Packaging.md` (the background).
- `testdata/`: the inputs the plan refers to.

Plan.md and Checks.md are Ivan's working checklists. He edits them in JogDocs `projects/JogBuild/`.
