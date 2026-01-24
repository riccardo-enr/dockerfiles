# Generated from devtools.dockerfile.jinja
# Date: 2026-01-24T22:04:18.982528
# DO NOT EDIT - This file is auto-generated from templates/devtools.dockerfile.jinja

ARG BASE_IMAGE=ghcr.io/riccardo-enr/uav-base:ubuntu-22.04
FROM ${BASE_IMAGE}

LABEL maintainer="Riccardo Enrico"
LABEL org.opencontainers.image.source="https://github.com/riccardo-enr/dockerfiles"
LABEL org.opencontainers.image.description="Development tools image - NOT for production"

USER root

ENV DEBIAN_FRONTEND=noninteractive

# C/C++ Development Tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Debugging
    gdb \
    gdbserver \
    valgrind \
    # Static analysis & formatting
    clang \
    clang-format \
    clang-tidy \
    clangd \
    # Build tools
    ccache \
    ninja-build \
    # Documentation
    doxygen \
    graphviz \
    && rm -rf /var/lib/apt/lists/*

# Python Development Tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Python dev tools
RUN pip3 install --no-cache-dir \
    pytest \
    pytest-cov \
    black \
    ruff \
    mypy \
    ipython \
    pre-commit

# Additional development utilities
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Terminal tools
    tmux \
    htop \
    tree \
    jq \
    # Network debugging
    net-tools \
    iputils-ping \
    dnsutils \
    # File tools
    ripgrep \
    fd-find \
    && rm -rf /var/lib/apt/lists/*

# Switch back to non-root user
USER dev

# Configure ccache
ENV PATH="/usr/lib/ccache:${PATH}"
ENV CCACHE_DIR="/home/dev/.ccache"

# Default command
CMD ["/bin/bash"]