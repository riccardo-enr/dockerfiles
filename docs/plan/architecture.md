# Image Architecture

## Two Parallel Branches from Base

```
Production/Runtime path:
  base → px4-middleware → ros2-humble
                       ↘ ros2-jazzy (if needed)

Development path:
  base → devtools (standalone, heavy dev tools)
```

## Image Responsibilities

### 1. base

- Ubuntu 22.04
- Common system packages (curl, wget, git, build-essential, cmake)
- Non-root user setup with sudo
- Minimal baseline for all other images

### 2. devtools (parallel branch from base)

- Development tools: gdb, clang-tidy, clang-format, clangd
- Python dev tools: pytest, black, ruff, mypy
- Used in DevPod/dev containers
- **NOT** part of the production image chain

### 3. px4-middleware (builds on base)

- PX4 autopilot at specific version (v1.14, v1.15)
- DDS middleware (Fast-DDS or Cyclone DDS)
- Micro-XRCE-DDS agent
- Runtime dependencies only

### 4. ros2-{distro} (builds on px4-middleware)

- ROS 2 installation (Humble, Jazzy)
- ROS-PX4 bridge setup
- Lightweight, ready for application code

## Tagging Strategy

### Immutable Tags (recommended for reproducibility)
```
ghcr.io/<user>/uav-base:ubuntu-22.04-a1b2c3d
ghcr.io/<user>/uav-px4:v1.14-a1b2c3d
```

### Convenience Tags
```
ghcr.io/<user>/uav-base:ubuntu-22.04-latest
ghcr.io/<user>/uav-base:ubuntu-22.04
```

### Version Tags
```
ghcr.io/<user>/uav-px4:v1.14
ghcr.io/<user>/uav-ros2:humble
```

## Build Dependencies

```
base (no dependencies)
  ├── devtools (depends on: base)
  └── px4 (depends on: base)
        └── ros2 (depends on: px4)
```

Build order: `base` → `devtools`, `px4` (parallel) → `ros2`
