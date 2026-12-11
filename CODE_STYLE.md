# Source conventions

- During the final diff review, check the changes against these source conventions.
- Fix root causes rather than adding defensive workarounds, unless explicitly requested. Manage object lifetimes through ownership and reverse destruction order, not validity checks around late destruction.
- Do not add resource cleanup solely for an exception path that terminates the application.
- Use `utile.mem` GC helpers when passing GC-managed objects or pointers to external code: `gcMark` adds or removes a GC root, `gcNoMove` sets or clears the `NO_MOVE` attribute, and `gcRetain` does both. Choose the appropriate helper and release it when external use ends. Call them as functions, for example `gcNoMove(ptr, true)` and `gcNoMove(ptr, false)`, not via UFCS. Use `ptr.toVoid` to convert a class reference or pointer to `void*`.
- `utile.binary`'s `deserializeMem` copies deserialized data; its result does not depend on the input buffer remaining alive.
- Never access `RC`'s `_rcElem` directly; use its implicit conversion through `alias this`.
- Prefer a simple solution over a more general one when it is sufficient for the task.
- Prefer standard-library range operations such as `filter`, `each`, `fold`, and `map` when they make code shorter and simpler.
- Prefer `chunkBy` for consecutive groups and `group` for consecutive equal values with counts over custom grouping loops when they simplify the code.
- If the iteration argument must be `ref`, use `foreach`, not `each`.
- Name lambda arguments `a`, `b`, `c`, and so on, choosing names that do not conflict with the enclosing scope.
- Use `struct` for values that do not need inheritance, reference identity, or managed shared ownership. Use `class` when these are needed.
- Declare a `struct` or `class` nested in another `struct` or `class` as `static` when it does not need an outer instance.
- Do not add unit tests unless the user requests them.
- Never use D's `shared` qualifier; it is unnecessary for atomic operations.
- Always use braces for control-flow bodies, including single-statement bodies.
- Place opening braces on a separate line.
- Use `assert(false)` rather than `assert(0)` in D.
- Omit `this.` unless it is needed to resolve ambiguity.
- Do not use `cast` when the intended implicit conversion is valid and preserves the required value.
- Always use tabs for indentation.
- Preprocessor directives have no indentation at the outermost level; indent nested directives according to their preprocessor nesting.
- Always add a blank line after the `module` declaration.
- Separate logical blocks of code with blank lines; do not crowd unrelated operations together.
- Put hardcoded engine settings in `pe.core.conf` and RO/client-specific settings in `ro.conf` rather than embedding them in code; put general RO IDs and ID ranges in `ro.conf.ids` and domain-specific IDs in their database modules.
- When a function call is too long for one line, put every argument on its own line between the opening and closing parentheses.
- Put each operation in a chain of more than one method or UFCS call on its own line, starting with the dot.
- In structs and classes, declare public constructors and methods first. Place private members after a `private:` label, with private methods before fields.
- For a read-only property that returns a private field without conversion, use ``mixin publicProperty!(Type, `name`)``. Use an explicit property when different return semantics or additional logic are needed.
- Use `=>` for a single-expression function or property when the entire declaration fits on one line; otherwise use a body with braces.
- Declare POD types (`bool`, integer and floating-point types, etc.) and `string` explicitly; use `auto` for other types.
- Name manifest constants declared with `enum` in `UPPER_SNAKE_CASE`.
- Use `enum` for manifest constants, not arrays or associative arrays; declare immutable arrays and lookup tables as `static immutable`.
- Beware that D initializes floating-point values to NaN by default; explicitly initialize them when zero is required.
- Avoid `size_t` unless necessary; use `uint` or `int` when values do not exceed their range.
- D strings are value types; check whether a string is empty with `.empty`, not a null or implicit boolean check.
- For arrays, use `arr.empty` to check whether the array is empty. To check that it is not empty, use `arr.length` where implicit boolean conversion is accepted; otherwise use `!arr.empty`.
- D dynamic array literals in executable code can allocate. Avoid temporary array literals: declare constant arrays `static immutable`, or use `only(...)` for allocation-free iteration. Fixed-size stack arrays do not require a heap allocation; allocate dynamic arrays explicitly when ownership or mutation requires it.
- Check null pointers, class references, and delegates with `is null`, not `!value`. When checking for a non-null value or a nonzero number, prefer implicit boolean conversion where accepted.
- Omit parentheses when calling zero-argument functions.
- Initialize empty `char` buffers for ImGui text input with `buffer[0] = 0` before their first use; D initializes `char` elements to `0xff`, not a null terminator. Do not clear the buffer on every frame.
- When importing more than four modules from one root package, use a broad import instead: write `import std;` rather than five or more `import std.xxx;` declarations. Do not use scoped imports without a concrete reason; use selective imports only to resolve name ambiguity.
- Do not group imports from different top-level packages in one import statement; each top-level package must have its own declaration.
- Never use fully qualified module names; import the required module or symbol instead.
- A package module must publicly re-export only its public component modules through `public import`. Internal implementation modules must use ordinary `import` and remain unavailable through the package. For example, `pe.core.lua` publicly imports its public `stack` and `value` modules; importing a package should expose its complete public API, not its implementation details. The top-level `pe` package should therefore expose all public engine components through `import pe;`.
- If refactoring leaves a module with only imports and no declarations, remove it and update its imports. Package modules that aggregate public components are intentional exceptions; if a package only wraps one component, merge the component into the package module. Do not treat files containing commented-out code as empty.
- Declare access with section labels such as `private:` and `package:`, not modifiers on individual declarations. Use `package:` for the nearest package and `package(...):` only when wider enclosing-package access is required. `public import` remains an exception.
- When consecutive declarations share attributes, prefer grouping them using an attribute section or block when it simplifies the code. This applies to any applicable attributes, including `extern (C)`, `static`, `final`, `@property`, `@nogc`, and `const`; for example, use `extern (C):` or `extern (C) { ... }`.
- Choose the `@nogc` form that requires the fewest tokens without including unrelated declarations. Reorder methods only when it simplifies the result.
- D supports cyclic imports; they are safe and may be used when package re-exports require them.
- Never remove `version` blocks containing code: they are retained for debugging, even when currently disabled. Empty `version` blocks may be removed.

- Prefix private struct/class fields with `_`.
- Prefer compact error checks such as:

  ```d
  foo() || throwError!`foo failed`;
  auto code = foo();
  code && throwError!`foo failed, error is %d`(code);
  ```

  Include relevant context when useful; otherwise keep messages short.
- Use `logger` methods rather than `writeln`; choose `info`, `info2`, `info3`, `warn`, `error`, or `fatal` appropriately. Never use `logger.dbg`; use `logger.info` instead.
- Prefer backtick string literals. Use double quotes only when escape sequences are needed. D string literals are null-terminated and implicitly convert to `const(char)*`; do not call `toStringz` on them.
- Use English only in source files.
- Logging and exception messages start lowercase, preserve all-caps abbreviations such as `IP`, `MTU`, `HTTP`, and `TLS`, do not end in a period, and use ` ...` for long-running work.
- Do not add parentheses around `&&` or `||` expressions only for precedence: `&&` already binds more tightly.
- Use `null` for empty D strings. When a non-null `const(char)*` is required, use an empty string literal: it points to a null terminator.
