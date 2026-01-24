# UAV Containers

[![Generate Dockerfiles](https://github.com/riccardo-enr/dockerfiles/actions/workflows/generate.yml/badge.svg)](https://github.com/riccardo-enr/dockerfiles/actions/workflows/generate.yml)
[![Build and Push Images](https://github.com/riccardo-enr/dockerfiles/actions/workflows/build-push.yml/badge.svg)](https://github.com/riccardo-enr/dockerfiles/actions/workflows/build-push.yml)

Docker images for UAV development with PX4 and ROS 2, using a template-based approach inspired by [athackst/dockerfiles](https://github.com/athackst/dockerfiles).

## Architecture

```
Production/Runtime path:
  base → px4 → ros2-{distro}

Development path:
  base → devtools (standalone)
```

### Images

| Image | Ubuntu 22.04 | Ubuntu 24.04 | Description |
|-------|--------------|--------------|-------------|
| **base** | `uav-base:ubuntu-22.04` | `uav-base:ubuntu-24.04` | Ubuntu with common packages and non-root user |
| **devtools** | `uav-devtools:ubuntu-22.04` | `uav-devtools:ubuntu-24.04` | Development tools (gdb, clang-tidy, python dev tools) |
| **px4** | `uav-px4:v1.16.1-ubuntu-22.04` | `uav-px4:v1.16.1-ubuntu-24.04` | PX4 autopilot with DDS middleware |
| **ros2** | `uav-ros2:humble` | `uav-ros2:jazzy` | ROS 2 with PX4 bridge |

## Quick Start

### Pull Pre-built Images

```bash
# Pull from GitHub Container Registry
docker pull ghcr.io/riccardo-enr/uav-ros2:humble
docker pull ghcr.io/riccardo-enr/uav-ros2:jazzy
```

### Build Locally

#### Prerequisites

- Python 3.8+
- Docker
- pip packages: `pip install -r requirements.txt`

#### Generate Dockerfiles

```bash
# Generate all Dockerfiles
python generate.py

# Generate specific image
python generate.py base

# List available images
python generate.py --list
```

#### Build Images

```bash
# Build a specific image
python build.py base

# Build all images (in dependency order)
python build.py all

# Build and push
python build.py base --push

# Build without cache
python build.py base --no-cache

# List available images and their status
python build.py --list
```

## Project Structure

```
.
├── templates/                  # Jinja2 templates
│   ├── base.dockerfile.jinja
│   ├── devtools.dockerfile.jinja
│   ├── px4.dockerfile.jinja
│   └── ros2.dockerfile.jinja
├── generated/                  # Generated Dockerfiles
│   ├── base/
│   ├── devtools/
│   ├── px4/
│   └── ros2/
├── config.yml                  # Version matrix and configuration
├── generate.py                 # Generate Dockerfiles from templates
├── build.py                    # Build CLI tool
├── requirements.txt            # Python dependencies
├── docs/plan/                  # Implementation plan
└── .github/workflows/          # CI/CD workflows
    ├── generate.yml            # Auto-generate on template changes
    └── build-push.yml          # Build and push to GHCR
```

## Configuration

Edit `config.yml` to customize:

- **registry**: Container registry (default: ghcr.io)
- **namespace**: Your GitHub username
- **versions**: Ubuntu, PX4, and ROS 2 versions
- **user**: Non-root user configuration

## CI/CD

### Automatic Generation

When templates or `config.yml` are modified, the `generate.yml` workflow automatically regenerates Dockerfiles and commits them.

### Automatic Building

When generated Dockerfiles change, the `build-push.yml` workflow builds and pushes images to GHCR in dependency order:

1. `base` (Ubuntu 22.04 & 24.04)
2. `devtools` and `px4` (parallel, depend on base)
3. `ros2` (depends on px4)

## Development

### Adding a New Image

1. Create a template in `templates/your-image.dockerfile.jinja`
2. Add image configuration to `config.yml`
3. Run `python generate.py your-image`
4. Build with `python build.py your-image`

### Template Variables

Templates have access to these variables:

- `generation_date`: ISO timestamp
- `registry`, `namespace`: From config
- `ubuntu_version`: Ubuntu version
- `username`, `user_uid`, `user_gid`: User configuration
- Any variant-specific variables from matrix builds

## License

MIT
