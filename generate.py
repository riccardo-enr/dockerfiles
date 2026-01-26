#!/usr/bin/env python3
"""Generate Dockerfiles from Jinja2 templates.

Usage:
    python generate.py              # Generate all Dockerfiles
    python generate.py base         # Generate only base image
    python generate.py --list       # List available images
"""

from datetime import datetime
from pathlib import Path

import click
import yaml
from jinja2 import Environment, FileSystemLoader


def load_config(config_path: str = "config.yml") -> dict:
    """Load configuration from YAML file."""
    with open(config_path) as f:
        return yaml.safe_load(f)


def get_template_context(
    config: dict, image_name: str, variant: dict | None = None
) -> dict:
    """Build template context from config and optional variant."""
    # Default ubuntu version (first in list if it's a list)
    ubuntu_versions = config["versions"]["ubuntu"]
    default_ubuntu = (
        ubuntu_versions[0] if isinstance(ubuntu_versions, list) else ubuntu_versions
    )

    context = {
        "generation_date": datetime.now().isoformat(),
        "registry": config["registry"],
        "namespace": config["namespace"],
        "maintainer": config.get("maintainer", ""),
        "repo_url": config.get("repo_url", ""),
        "ubuntu_version": default_ubuntu,
        "username": config["user"]["name"],
        "user_uid": config["user"]["uid"],
        "user_gid": config["user"]["gid"],
    }

    # Merge variant-specific values
    if variant:
        context.update(variant)

    return context


def generate_dockerfile(
    env: Environment,
    config: dict,
    image_name: str,
    image_config: dict,
    output_dir: Path,
    variant: dict | None = None,
) -> Path:
    """Generate a single Dockerfile from template."""
    template = env.get_template(image_config["template"])
    context = get_template_context(config, image_name, variant)

    # Render template
    output = template.render(**context)

    # Determine output filename based on variant
    if variant:
        parts = []
        if "version" in variant:
            parts.append(variant["version"])
        if "distro" in variant:
            parts.append(variant["distro"])
        if "ubuntu_version" in variant:
            parts.append(f"ubuntu-{variant['ubuntu_version']}")

        if parts:
            filename = f"{'-'.join(parts)}.Dockerfile"
        else:
            filename = f"{image_name}.Dockerfile"
    else:
        ubuntu_versions = config["versions"]["ubuntu"]
        default_ubuntu = (
            ubuntu_versions[0] if isinstance(ubuntu_versions, list) else ubuntu_versions
        )
        filename = f"ubuntu-{default_ubuntu}.Dockerfile"

    # Write output
    image_output_dir = output_dir / image_name
    image_output_dir.mkdir(parents=True, exist_ok=True)
    output_path = image_output_dir / filename
    output_path.write_text(output)

    return output_path


def generate_all(config: dict, images: list | None = None):
    """Generate Dockerfiles for all or specified images."""
    env = Environment(loader=FileSystemLoader("templates"))
    output_dir = Path("generated")

    # Filter images if specified
    images_to_generate = config["images"]
    if images:
        images_to_generate = {
            k: v for k, v in images_to_generate.items() if k in images
        }

    generated_files = []

    for image_name, image_config in images_to_generate.items():
        # Check if template exists
        template_path = Path("templates") / image_config["template"]
        if not template_path.exists():
            click.echo(
                f"  Skipping {image_name}: template not found ({image_config['template']})"
            )
            continue

        if "matrix" in image_config:
            # Generate for each matrix variant
            for variant in image_config["matrix"]:
                output_path = generate_dockerfile(
                    env, config, image_name, image_config, output_dir, variant
                )
                generated_files.append(output_path)
                click.echo(f"  Generated: {output_path}")
        else:
            # Single variant
            output_path = generate_dockerfile(
                env, config, image_name, image_config, output_dir
            )
            generated_files.append(output_path)
            click.echo(f"  Generated: {output_path}")

    return generated_files


@click.command()
@click.argument("images", nargs=-1)
@click.option("--config", "-c", default="config.yml", help="Path to config file")
@click.option("--list", "-l", "list_images", is_flag=True, help="List available images")
def main(images, config, list_images):
    """Generate Dockerfiles from Jinja2 templates.

    Optionally specify IMAGE names to generate only specific images.
    """
    cfg = load_config(config)

    if list_images:
        click.echo("Available images:")
        for name, img_config in cfg["images"].items():
            desc = img_config.get("description", "No description")
            click.echo(f"  {name}: {desc}")
        return

    click.echo("Generating Dockerfiles...")
    images_list = list(images) if images else None
    generated = generate_all(cfg, images_list)
    click.echo(f"\nGenerated {len(generated)} Dockerfile(s)")


if __name__ == "__main__":
    main()
