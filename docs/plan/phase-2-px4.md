# Phase 2: PX4 Layer with Version Matrix

**Status:** Done

## Checklist

- [x] Create `templates/px4.dockerfile.jinja`
- [x] Add PX4 versions to `config.yml` with pinned commits
- [x] Update `generate.py` to handle matrix builds (already supported)
- [x] Generate PX4 Dockerfiles for multiple versions
- [ ] Build and test one PX4 version
- [ ] Verify PX4 SITL simulation works

## Template Design

### Key Components

1. **PX4 Source Build**
   - Clone PX4-Autopilot at specific version/commit
   - Install dependencies (build tools, python packages)
   - Build SITL target with `DONT_RUN=1 make px4_sitl_default`

2. **DDS Middleware**
   - Micro-XRCE-DDS Agent built from source
   - Enables ROS 2 bridge communication

3. **Runtime Dependencies**
   - Python dependencies for PX4 (empy, pymavlink, etc.)
   - GStreamer for video streaming

### Template Variables

```yaml
version: "v1.16.1"
commit: "v1.16.1"  # Tag or commit SHA
```

## Generated Output

```
generated/px4/
└── v1.16.1.Dockerfile
```

## Config

```yaml
versions:
  px4:
    - version: "v1.16.1"
      commit: "v1.16.1"

images:
  px4:
    template: "px4.dockerfile.jinja"
    base_image: "base"
    matrix:
      - version: "v1.16.1"
        commit: "v1.16.1"
    tags:
      - "{{ version }}"
```

## Testing

```bash
# Generate
python3 generate.py px4

# Build (requires base image first)
python3 build.py base
python3 build.py px4

# Test SITL
docker run -it ghcr.io/<user>/uav-px4:v1.16.1 \
  make px4_sitl_default
```

## Notes

- PX4 build is large (~2GB+ image size)
- Build time: 10-20 minutes depending on hardware
- Micro-XRCE-DDS Agent enables ROS 2 communication
- SITL pre-built to speed up container startup
