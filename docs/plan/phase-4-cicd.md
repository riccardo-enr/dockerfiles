# Phase 4: CI/CD Automation

**Status:** Done

## Checklist

- [x] Create `.github/workflows/generate.yml` for auto-generation
- [x] Create `.github/workflows/build-push.yml` for building/pushing
- [x] Configure GHCR authentication (via GITHUB_TOKEN)
- [x] Add status badges to README
- [ ] Test full pipeline with PR (manual verification needed)

## Workflows Created

### Generate Workflow (`.github/workflows/generate.yml`)

Triggers on:
- Push to `main` when `templates/**`, `config.yml`, or `generate.py` change
- Pull requests with same path changes

Actions:
1. Checkout repository
2. Setup Python 3.11
3. Install dependencies
4. Run `python generate.py`
5. Commit and push generated files (on push to main only)

### Build and Push Workflow (`.github/workflows/build-push.yml`)

Triggers on:
- Push to `main` when `generated/**` changes
- Manual dispatch with optional image selector

Build order (respecting dependencies):
1. **build-base**: `base` images (Ubuntu 22.04 & 24.04)
2. **build-devtools**: `devtools` images (needs base)
3. **build-px4**: `px4` images (needs base)
4. **build-ros2**: `ros2` images (needs px4)

Features:
- GitHub Actions cache for faster builds
- Automatic tagging with version and SHA
- GHCR authentication via `GITHUB_TOKEN`

## Image Tags

Each image gets two tags:
- Version tag: `uav-base:ubuntu-22.04`
- SHA tag: `uav-base:ubuntu-22.04-abc123def`

## GHCR Authentication

GitHub Actions uses `GITHUB_TOKEN` automatically with permissions:
```yaml
permissions:
  contents: read
  packages: write
```

For local pushing:
```bash
echo $GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin
```

## Testing the Pipeline

1. Modify a template file
2. Push to main (or create PR)
3. Verify `generate.yml` runs and commits updated Dockerfiles
4. Verify `build-push.yml` runs and builds images
5. Check GHCR for pushed images

## Manual Trigger

Build workflow supports manual dispatch:
```bash
gh workflow run build-push.yml
```

## Files Created

```
.github/workflows/
├── generate.yml      # Auto-generate Dockerfiles
└── build-push.yml    # Build and push images
```

## Notes

- `[skip ci]` added to auto-generated commits to prevent infinite loops
- Build jobs use GitHub Actions cache (`type=gha`) for layer caching
- Devtools and PX4 build in parallel (both depend on base)
- ROS 2 builds last (depends on PX4)
