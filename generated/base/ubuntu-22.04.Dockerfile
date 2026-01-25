# Generated from base.dockerfile.jinja
# Date: 2026-01-25T17:10:04.004510
# DO NOT EDIT - This file is auto-generated from templates/base.dockerfile.jinja

FROM ubuntu:22.04

LABEL maintainer="Riccardo Enrico"
LABEL org.opencontainers.image.source="https://github.com/riccardo-enr/dockerfiles"
LABEL org.opencontainers.image.description="Base Ubuntu image with common packages and non-root user"

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

# Install common system packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Essential tools
    curl \
    wget \
    git \
    vim \
    nano \
    # Build essentials
    build-essential \
    cmake \
    pkg-config \
    # Networking
    ca-certificates \
    gnupg \
    lsb-release \
    # Utilities
    sudo \
    locales \
    tzdata \
    unzip \
    zip \
    && rm -rf /var/lib/apt/lists/*

# Generate locale
RUN locale-gen en_US.UTF-8

# Install uv for Python package management
RUN curl -LsSf https://astral.sh/uv/install.sh | sh && \
    mv /root/.local/bin/uv /usr/local/bin/uv

# Create non-root user
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd --gid $USER_GID $USERNAME 2>/dev/null || true \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME 2>/dev/null || \
       (getent group $USER_GID >/dev/null && useradd -g $USER_GID -m $USERNAME 2>/dev/null) || \
       useradd -m $USERNAME \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Set default user and workspace
USER $USERNAME
WORKDIR /home/$USERNAME/workspace

# Default command
CMD ["/bin/bash"]