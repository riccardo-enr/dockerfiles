# Phase 5: Advanced Features

**Status:** Done

## Checklist

- [x] Multi-arch builds (amd64, arm64)
- [x] Docker Buildx Bake configuration
- [x] Dependabot configuration
- [x] Docker Compose examples
- [x] Security scanning (Trivy)
- [x] Scheduled rebuild workflow

## Features Implemented

### Multi-Architecture Builds

Base and devtools images support both `linux/amd64` and `linux/arm64`.
PX4 and ROS 2 images are `linux/amd64` only due to PX4 constraints.

Added to `build-push.yml`:
```yaml
- name: Set up QEMU
  uses: docker/setup-qemu-action@v3

- name: Build and push
  uses: docker/build-push-action@v5
  with:
    platforms: linux/amd64,linux/arm64
```

### Docker Buildx Bake

`docker-bake.hcl` provides local build configuration:

```bash
# Build all images
docker buildx bake

# Build specific group
docker buildx bake base
docker buildx bake px4

# Build and push
docker buildx bake --push

# With custom registry
NAMESPACE=myuser docker buildx bake --push
```

### Dependabot

`.github/dependabot.yml` monitors:
- Python dependencies (weekly)
- GitHub Actions versions (weekly)
- Docker base images (weekly)

### Docker Compose Examples

Three compose files in `docker-compose/`:

1. **dev.yml** - Development environment with devtools
   ```bash
   docker compose -f docker-compose/dev.yml up -d
   docker compose -f docker-compose/dev.yml exec dev bash
   ```

2. **simulation.yml** - PX4 SITL + ROS 2 stack
   ```bash
   docker compose -f docker-compose/simulation.yml up
   ```

3. **ros2-dev.yml** - ROS 2 development environment
   ```bash
   docker compose -f docker-compose/ros2-dev.yml up -d
   docker compose -f docker-compose/ros2-dev.yml exec ros2 bash
   ```

### Security Scanning

Trivy vulnerability scanner added to all build jobs:

```yaml
- name: Run Trivy vulnerability scanner
  uses: aquasecurity/trivy-action@master
  with:
    image-ref: '...'
    format: 'sarif'
    output: 'trivy-results.sarif'

- name: Upload Trivy scan results
  uses: github/codeql-action/upload-sarif@v3
  with:
    sarif_file: 'trivy-results.sarif'
```

Results appear in GitHub Security tab.

### Scheduled Rebuilds

`.github/workflows/scheduled-rebuild.yml`:
- Runs weekly (Sundays at 00:00 UTC)
- Rebuilds base images with `no-cache` to get security updates
- Triggers full build pipeline

## Files Created

```
.github/
├── dependabot.yml
└── workflows/
    ├── build-push.yml      # Updated with multi-arch + Trivy
    ├── generate.yml
    └── scheduled-rebuild.yml

docker-compose/
├── dev.yml
├── ros2-dev.yml
└── simulation.yml

docker-bake.hcl
```

## Usage

### Local Development
```bash
# Start dev container
docker compose -f docker-compose/dev.yml up -d
docker compose -f docker-compose/dev.yml exec dev bash
```

### Local Build with Bake
```bash
# Build all
docker buildx bake

# Build specific target
docker buildx bake base-22
docker buildx bake ros2-humble
```

### Run Simulation
```bash
docker compose -f docker-compose/simulation.yml up
```

## Notes

- Multi-arch builds use QEMU emulation (slower than native)
- PX4/ROS2 are amd64-only due to upstream constraints
- Trivy results visible in GitHub Security tab
- Scheduled rebuilds ensure images stay up-to-date with security patches
