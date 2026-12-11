## Project overview

`utile` is a D utility library managed by Dub. The root package provides shared utilities; optional Dub subpackages wrap native libraries and platform interfaces.

Keep this document current whenever the project structure, packages, module boundaries, or dependency relationships change.

## Source conventions

These rules incorporate `.github/copilot-instructions.md` and apply to all source changes.

- In structs and classes, declare public constructors and methods first. Place private members after a `private:` label, with private methods before fields.
- Prefer `=>` bodies for single-expression functions and properties where applicable.
- Declare POD types (`bool`, integer and floating-point types, etc.) and `string` explicitly; use `auto` for other types.
- When the context accepts an implicit boolean conversion, do not add an explicit comparison to `null` or zero.
- Omit parentheses when calling zero-argument functions.
- Do not rebuild the project when changes are limited to shader resources in `source/perfontain/shader/resource/*.c`; shaders compile at runtime.

1. Prefix private struct/class fields with `_`.
2. Prefer compact error checks such as `foo() || throwError!`foo failed`();` and `auto code = foo(); code && throwError!`foo failed, error is %d`(code);`. Include relevant context when useful; otherwise keep messages short.
3. Use `logger` methods rather than `writeln`; choose `info`, `info2`, `info3`, `dbg`, `warn`, `error`, or `fatal` appropriately.
4. Never use `logger.dbg`; use `logger.info` instead.
5. Prefer backtick string literals. Use double quotes only when escape sequences are needed.
6. Omit parentheses when calling zero-argument functions.
7. Use English only in source files.
8. Logging and exception messages start lowercase, preserve all-caps abbreviations such as `IP`, `MTU`, `HTTP`, and `TLS`, do not end in a period, and use ` ...` for long-running work.
9. Do not add parentheses around `&&` or `||` expressions only for precedence: `&&` already binds more tightly.

## ImportC constants

If ImportC does not expose an object-like C macro, do not copy its numeric value. Use `EXPORT_BEGIN(name)` from `source/utile_common.h` before the header defining the macro and `EXPORT_END(name)` after it. This exposes the original name to D and derives its type and value from the header:

```c
#include "../../source/utile_common.h"

EXPORT_BEGIN(LIB_FLAG_A)
EXPORT_BEGIN(LIB_FLAG_B)

#include <library.h>

EXPORT_END(LIB_FLAG_A)
EXPORT_END(LIB_FLAG_B)
```

## Repository layout

- `source/utile/`: root `utile` package. Its package module re-exports common functionality: binary serialization, logging, exceptions, time, miscellaneous helpers, database abstractions, memory, strings, I/O, networking, and containers.
- `source/utile/binary/`: serializer, stream implementations, and serialization attributes. It builds on root helpers and exception handling.
- `source/utile/log/` and `source/utile/console/`: logging interfaces, console logger implementation, sub-loggers, and terminal color handling. Other modules use the global `logger` or a `SubLogger`.
- `source/utile/net/`: IP conversion, MTU validation, HTTP header utilities, response codes, and select-set support. The `web`, `curl`, and `tun` packages use these networking primitives.
- `source/utile/db/`: database interface, transaction helper, and shared query mixins. Database implementations such as SQLite extend this layer; the `Blob` type is defined in `utile.mem` and re-exported by `utile.db`.
- `source/utile/time/`, `encoding/`, and the root utility modules: reusable time, encoding, encryption, I/O, memory, string, container, exception, and miscellaneous functionality.
- `utile-curl/`: `utile.curl` bindings and request/job abstractions over curl-impersonate. `utile.updater` is built on `utile.curl` and provides update checking, downloading, and verification.
- `utile-sqlite/`: `utile.db.sqlite`, the SQLite implementation of the root database abstraction, including typed PRAGMA configuration and incremental BLOB access through `SQLiteBlob`.
- `utile-zip/`: `utile.miniz`, a ZIP archive wrapper over miniz.
- `utile-zstd/`: `utile.zstd`, a Zstandard compression and decompression wrapper.
- `utile-web/`: `utile.web`, a MicroHTTPD-based server with connection and handler abstractions. It uses root networking, headers, logging, and time utilities.
- `utile-tun/`: `utile.tun`, a TUN device abstraction with Linux and system-level implementations. It uses root networking for IP and MTU helpers.
- `utile-test/`: Dub test subpackage covering root and optional package functionality.
- `deps/`: scripts, headers, sources, and prebuilt libraries for native dependencies. `3rd-party/` contains vendored dependency repositories.
- `deps/sources/`: local dependency source trees; `deps/include/` and `deps/lib/` contain shared headers and platform-specific libraries. The SQLite script downloads its source archive when needed.
- `deps/import_c/`: ImportC modules for the curl, SQLite, miniz, Zstandard, MicroHTTPD, and TUN subpackages.
- `deps/build-deps` defines dependency build settings, enters `deps/sources`, and loads the helpers from `deps/build-common`.
- `deps/build.sh` clears local source directories and runs the dependency build scripts.
- `deps/build_miniz.sh` downloads the miniz release amalgamation and builds it with `deps/build-common`; the `utile:zip` package uses the resulting shared header and libraries.
- `deps/build_zstd.sh` builds Zstandard for native platforms and WebAssembly; the `wasm32` linker flags add `deps/lib/wasm` to the library search path.
- `deps/build_microhttpd.sh` builds MicroHTTPD for Windows x86-64 and Linux x86-64/ARM64 using `configure` and `make`.

## Package relationships

The root `utile` package is the shared foundation. Every optional library subpackage declared in `dub.json` depends on it. `utile:curl` provides the transport layer used by `utile.updater`; `utile:sqlite` implements `utile.db`; `utile:web` and `utile:tun` use `utile.net`; and `utile:zip` and `utile:zstd` use shared exception handling. The `utile:test` subpackage imports the root package and all optional subpackages to exercise their public APIs.
