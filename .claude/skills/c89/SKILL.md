---
name: c89
description: "Design, implement and review strictly ISO C89 code, native portability layers and deterministic resource ownership."
---

# ISO C89

Apply when the project requires ANSI C / ISO C89. Read AGENTS.md first; do not convert an existing implementation to C unless the task specifically requests it.

- Use declarations before statements within a block, /* comments */, explicit prototypes and standard headers. No C99/C11 syntax, variable-length arrays, designated initializers, stdint.h, inline, or compiler extensions in portable code.
- Separate OS APIs, threading, clocks, processes, sockets and filesystem operations behind small platform adapters. Platform types and features belong there, not in the portable core.
- Check every allocation, size calculation, conversion, I/O result and range boundary. Separate buffer length from capacity; define string termination and ownership. No unchecked truncation, signed overflow, unbounded string operations or secret logging.
- Define error contracts and deterministic cleanup for all resources, including partial initialization. Maintain a single clear owner for each allocation, handle and background operation.
- Prefer readable interfaces and small cohesive translation units. Do not invent dependencies or introduce C++/Rust/Python/Node runtimes.
- Compile using the project's configured strict C89 target. Where GCC or Clang is supported, use -std=c89 -pedantic-errors -Wall -Wextra -Werror for portable translation units. Test platform adapters on their native targets; do not claim portability from one compiler.
- Report actual compiler, target, executed test commands and results. Distinguish warnings, skipped tests and unsupported targets.
