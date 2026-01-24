# Phase 1: Base + Devtools Templates

**Status:** Done

## Checklist

- [x] Create `templates/base.dockerfile.jinja`
- [x] Create `templates/devtools.dockerfile.jinja`
- [x] Create minimal `config.yml`
- [x] Write `generate.py` (~100 lines)
- [x] Generate Dockerfiles: `python generate.py`
- [x] Write `build.py` CLI tool
- [x] Test generation

## Files Created

```
templates/
├── base.dockerfile.jinja
└── devtools.dockerfile.jinja

generated/
├── base/ubuntu-22.04.Dockerfile
└── devtools/ubuntu-22.04.Dockerfile

generate.py
build.py
```

## Usage

```bash
# Generate Dockerfiles
python3 generate.py              # Generate all
python3 generate.py base         # Generate specific
python3 generate.py --list       # List available

# Build images
python3 build.py base            # Build base
python3 build.py all             # Build all
python3 build.py --list          # List status
```

## Base Image Contents

- Ubuntu 22.04
- curl, wget, git, vim, nano
- build-essential, cmake, pkg-config
- ca-certificates, gnupg, lsb-release
- sudo, locales, tzdata
- Non-root user `dev` (UID 1000)

## Devtools Image Contents

Builds on base, adds:

- gdb, gdbserver, valgrind
- clang, clang-format, clang-tidy, clangd
- ccache, ninja-build
- doxygen, graphviz
- Python: pytest, black, ruff, mypy, ipython, pre-commit
- tmux, htop, tree, jq, ripgrep, fd-find

## Next Steps

Proceed to Phase 2 for PX4 layer implementation.
