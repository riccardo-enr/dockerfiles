#!/usr/bin/env python3
"""Build Docker images from generated Dockerfiles.

Usage:
    python build.py base                    # Build base image
    python build.py all                     # Build all images
    python build.py base --push             # Build and push
    python build.py base --tag my-tag       # Custom tag
    python build.py --list                  # List available images
"""

import subprocess
from pathlib import Path

import click
import yaml


def load_config(config_path: str = "config.yml") -> dict:
    """Load configuration from YAML file."""
    with open(config_path) as f:
        return yaml.safe_load(f)


def get_dockerfiles(image_name: str) -> list[Path]:
    """Get all Dockerfiles for an image."""
    image_dir = Path("generated") / image_name
    if not image_dir.exists():
        return []
    return list(image_dir.glob("*.Dockerfile"))


def build_image(
    dockerfile: Path,
    config: dict,
    image_name: str,
    tag: str | None = None,
    push: bool = False,
    no_cache: bool = False,
) -> bool:
    """Build a single Docker image."""
    registry = config["registry"]
    namespace = config["namespace"]

    # Determine tag from filename if not provided
    if tag is None:
        # Extract tag from filename (e.g., ubuntu-22.04.Dockerfile -> ubuntu-22.04)
        tag = dockerfile.stem

    full_tag = f"{registry}/{namespace}/uav-{image_name}:{tag}"

    click.echo(f"Building {full_tag}...")

    # Build command
    cmd = ["docker", "build", "-t", full_tag, "-f", str(dockerfile), "."]

    if no_cache:
        cmd.insert(2, "--no-cache")

    try:
        subprocess.run(cmd, check=True)
        click.echo(f"  Built: {full_tag}")

        if push:
            click.echo(f"  Pushing {full_tag}...")
            subprocess.run(["docker", "push", full_tag], check=True)
            click.echo(f"  Pushed: {full_tag}")

        return True
    except subprocess.CalledProcessError as e:
        click.echo(f"  Failed to build {full_tag}: {e}", err=True)
        return False


def get_build_order(config: dict) -> list[str]:
    """Get images in dependency order."""
    # Simple dependency resolution for now
    # base -> devtools (parallel)
    # base -> px4 -> ros2
    return ["base", "devtools", "px4", "ros2"]


@click.command()
@click.argument("target", required=False)
@click.option("--config", "-c", default="config.yml", help="Path to config file")
@click.option("--push", is_flag=True, help="Push images after building")
@click.option("--tag", "-t", default=None, help="Override image tag")
@click.option("--no-cache", is_flag=True, help="Build without cache")
@click.option("--list", "-l", "list_images", is_flag=True, help="List available images")
def main(target, config, push, tag, no_cache, list_images):
    """Build Docker images.

    TARGET can be an image name (base, devtools, px4, ros2) or 'all'.
    """
    cfg = load_config(config)

    if list_images:
        click.echo("Available images:")
        for name in cfg["images"]:
            dockerfiles = get_dockerfiles(name)
            status = (
                f"({len(dockerfiles)} Dockerfile(s))"
                if dockerfiles
                else "(not generated)"
            )
            click.echo(f"  {name} {status}")
        return

    if not target:
        click.echo("Error: Missing argument 'TARGET'.", err=True)
        click.echo("Use 'python build.py --help' for usage information.")
        return

    # Determine which images to build
    if target == "all":
        images_to_build = get_build_order(cfg)
    else:
        if target not in cfg["images"]:
            click.echo(f"Unknown image: {target}", err=True)
            click.echo(f"Available: {', '.join(cfg['images'].keys())}")
            return
        images_to_build = [target]

    # Build images
    success_count = 0
    fail_count = 0

    for image_name in images_to_build:
        dockerfiles = get_dockerfiles(image_name)

        if not dockerfiles:
            click.echo(
                f"No Dockerfiles found for {image_name}. Run 'python generate.py {image_name}' first."
            )
            continue

        for dockerfile in dockerfiles:
            if build_image(dockerfile, cfg, image_name, tag, push, no_cache):
                success_count += 1
            else:
                fail_count += 1

    click.echo(f"\nBuild complete: {success_count} succeeded, {fail_count} failed")


if __name__ == "__main__":
    main()
