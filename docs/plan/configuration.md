# Configuration Reference

## config.yml Structure

```yaml
# Image metadata
registry: "ghcr.io"
namespace: "<your-username>"
maintainer: "<your-email>"
repo_url: "https://github.com/<your-username>/dockerfiles"

# Version definitions
versions:
  ubuntu: "22.04"
  px4:
    - version: "v1.14"
      commit: "abc123def456"
    - version: "v1.15"
      commit: "def789abc012"
  ros2:
    - distro: "humble"
      ubuntu: "22.04"
    - distro: "jazzy"
      ubuntu: "24.04"

# Default user configuration
user:
  name: "dev"
  uid: 1000
  gid: 1000

# Build targets
images:
  <image-name>:
    template: "<template-file>.jinja"
    description: "Image description"
    base_image: "<parent-image>"  # optional
    args:                          # optional static args
      key: value
    matrix:                        # optional for multiple variants
      - variant1: value1
      - variant2: value2
    tags:
      - "{{ variable }}"
```

## Template Variables

All templates receive these variables:

| Variable | Source | Example |
|----------|--------|---------|
| `generation_date` | Auto-generated | `2026-01-24T12:00:00` |
| `registry` | config.yml | `ghcr.io` |
| `namespace` | config.yml | `your-username` |
| `maintainer` | config.yml | `you@example.com` |
| `repo_url` | config.yml | `https://github.com/...` |
| `ubuntu_version` | config.yml | `22.04` |
| `username` | config.yml | `dev` |
| `user_uid` | config.yml | `1000` |
| `user_gid` | config.yml | `1000` |

Matrix builds add variant-specific variables (e.g., `version`, `distro`, `commit`).

## Adding a New Image

1. Create template in `templates/<name>.dockerfile.jinja`
2. Add to `config.yml`:

```yaml
images:
  my-image:
    template: "my-image.dockerfile.jinja"
    description: "My custom image"
    base_image: "base"  # if it depends on another image
    tags:
      - "latest"
```

3. Generate: `python3 generate.py my-image`
4. Build: `python3 build.py my-image`

## Adding Version Variants

For matrix builds with multiple versions:

```yaml
images:
  px4:
    template: "px4.dockerfile.jinja"
    base_image: "base"
    matrix:
      - version: "v1.14"
        commit: "abc123"
      - version: "v1.15"
        commit: "def456"
    tags:
      - "{{ version }}"
```

This generates:
- `generated/px4/v1.14.Dockerfile`
- `generated/px4/v1.15.Dockerfile`

## Environment Variables in Templates

Use Jinja2 syntax for dynamic values:

```dockerfile
ARG USERNAME={{ username }}
ENV MY_VERSION={{ version | default('1.0') }}
```

## Conditional Blocks

```dockerfile
{% if include_debug_tools %}
RUN apt-get install -y gdb valgrind
{% endif %}
```
