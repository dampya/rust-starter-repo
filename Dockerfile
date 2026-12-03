FROM rust:1-alpine

# Toolchain + inspection tools, nothing fancy:
#  - rustc/cargo/rustup  : already in the base rust:alpine image
#  - build-base/musl-dev : linker (ld) + musl libc headers rustc needs to link binaries
#  - binutils            : inspect binaries (objdump, readelf, nm)
#  - gdb, strace         : step through code, watch real syscalls as they happen
#  - file, man-pages     : identify binaries, read syscall man pages (man 2 write, etc.)
#  - vim, nano           : edit files inside the container
RUN apk add --no-cache \
    build-base musl-dev binutils \
    gdb strace \
    vim nano \
    file man-pages man-pages-posix mandoc less \
    linux-headers

# The base image ships a minimal toolchain. Add the formatter and linter:
#  - cargo fmt    : auto-format code
#  - cargo clippy : lints that teach idiomatic Rust
RUN rustup component add rustfmt clippy

WORKDIR /main
CMD ["/bin/sh"]
