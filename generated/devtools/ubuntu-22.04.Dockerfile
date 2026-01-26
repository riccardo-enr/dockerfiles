# Generated from devtools.dockerfile.jinja
# Date: 2026-01-26T11:33:00.414597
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
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Create Python virtual environment with uv and install dev tools
RUN uv venv /opt/venv && \
    uv pip install --python /opt/venv/bin/python --no-cache \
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
    # Neovim build dependencies
    gettext \
    cmake \
    unzip \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install nodejs, nvm, and AI CLIs
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.3/install.sh | bash \
    && export NVM_DIR="$HOME/.nvm" \
    && [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" \
    && nvm install 18 \
    && npm install -g @google/gemini-cli \
    && npm install -g @anthropic-ai/claude-code \
    && npm install -g opencode-ai

# Install Neovim from source
RUN git clone https://github.com/neovim/neovim.git --depth 1 --branch stable /tmp/neovim \
    && cd /tmp/neovim \
    && make CMAKE_BUILD_TYPE=Release \
    && make install \
    && rm -rf /tmp/neovim

# Create ccache directory and set ownership
RUN mkdir -p /home/dev/.ccache && \
    chown -R dev:$(id -gn dev) /home/dev/.ccache

# Switch back to non-root user
USER dev

# Configure ccache
ENV PATH="/usr/lib/ccache:${PATH}"
ENV CCACHE_DIR="/home/dev/.ccache"

# Activate Python virtual environment
ENV PATH="/opt/venv/bin:${PATH}"

# Default command
CMD ["/bin/bash"]