# C Project Template

A modern, ready-to-use template for **C (GNU17)** application development, featuring incremental builds, unit testing, static analysis, automatic code formatting, and memory leak detection.

## Key Features

- **Incremental Builds**: Automatic header dependency tracking via `.d` files (`-MMD -MP`).
- **Unit Testing**: Integrated test suite powered by **CUnit**.
- **Code Quality**: Automatic formatting with `clang-format` and static analysis with `clang-tidy`.
- **Memory Analysis**: Automated memory leak and error checking using **Valgrind**.
- **IDE / LSP Support**: Instant generation of `compile_commands.json` via **Bear** (ideal for `clangd` in VS Code, Neovim, CLion, etc.).

---

## Project Structure

```text
.
├── .clang-format       # Code formatting rules
├── .clang-tidy         # Static analysis and linter rules
├── .gitignore          # Git ignore rules (build artifacts, binaries, compile_commands.json)
├── Makefile            # Build, test, QA, and memory analysis automation
├── README.md           # Project documentation
├── include/            # Public header files (.h)
│   └── helpers.h
├── src/                # Application source files (.c)
│   ├── helpers.c
│   └── main.c
├── tests/              # CUnit test suites (.c)
│   └── test.c
├── build/              # Object files (.o) and dependency files (.d) [generated]
└── bin/                # Compiled executables [generated]
```

---

## Requirements & Installation

### Linux (Debian / Ubuntu)

You can automatically install all required dependencies by running:

```bash
make setup
```

Alternatively, install them manually via `apt`:

```bash
sudo apt update
sudo apt install -y \
  build-essential \
  clang \
  clang-format \
  clang-tidy \
  valgrind \
  bear \
  libcunit1-dev
```

*(Note: If you have multiple LLVM versions installed, you can target a specific version using `make LLVM_VER=18`.)*

### Windows

Because this template relies on Unix-native tooling (`Valgrind`, `Bear`, POSIX `Makefile`), there are two recommended approaches:

#### Option 1: WSL 2 (Recommended)
1. Install **WSL 2** with Ubuntu from PowerShell (Administrator):
   ```powershell
   wsl --install -d Ubuntu
   ```
2. Open your Ubuntu terminal, clone the repository, and follow the **Linux** setup instructions (`make setup`).

#### Option 2: Native Windows via MSYS2 (without Valgrind/Bear)
If you want to build native `.exe` binaries without WSL:
1. Install [MSYS2](https://msys2.org) and open the **MSYS2 CLANG64** terminal.
2. Install the Clang toolchain and CUnit:
   ```bash
   pacman -S --needed \
     mingw-w64-clang-x86_64-clang \
     mingw-w64-clang-x86_64-clang-tools-extra \
     mingw-w64-clang-x86_64-cunit \
     make
   ```
3. *(Note)*: `valgrind` and `bear` are not supported on native Windows. For memory debugging, compile with AddressSanitizer by adding `-fsanitize=address` to your compiler/linker flags.

---

## Available `Makefile` Targets

| Target | Description |
| :--- | :--- |
| `make` (or `make all`) | Compiles the application in release mode (`-Oz`) into `bin/program`. |
| `make debug=1` | Compiles with debug symbols (`-g -O0`) and no optimizations. |
| `make test` | Compiles and runs the CUnit test suite (`bin/program_test`). |
| `make qa` | Runs both `clang-format` and `clang-tidy` across all source and header files. |
| `make format` | Formats all `.c` and `.h` files in-place according to `.clang-format`. |
| `make lint` | Runs static analysis with `clang-tidy` using `.clang-tidy`. |
| `make memcheck` | Rebuilds in debug mode and runs **Valgrind** on both the app and tests. |
| `make bear` | Regenerates `compile_commands.json` for IDE/LSP autocompletion. |
| `make clean` | Removes the `build/` and `bin/` directories. |
| `make setup` | Installs all required development packages on Debian/Ubuntu systems. |

---

## Quick Start

1. **Clone the template** and rename your executable by editing the `NAME` variable in the `Makefile`.
2. **Generate the compilation database** for your editor:
   ```bash
   make bear
   ```
3. **Develop and verify** before committing changes:
   ```bash
   make qa && make test && make memcheck
   ```
