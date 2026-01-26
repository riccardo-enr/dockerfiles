# Generated from px4.dockerfile.jinja
# Date: 2026-01-26T10:58:12.797669
# DO NOT EDIT - This file is auto-generated from templates/px4.dockerfile.jinja

ARG BASE_IMAGE=ghcr.io/riccardo-enr/uav-devtools:ubuntu-24.04
FROM ${BASE_IMAGE}

LABEL maintainer="Riccardo Enrico"
LABEL org.opencontainers.image.source="https://github.com/riccardo-enr/dockerfiles"
LABEL org.opencontainers.image.description="PX4 Autopilot v1.16.1 with DDS middleware"

USER root

ENV DEBIAN_FRONTEND=noninteractive

# PX4 build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Build tools
    astyle \
    ninja-build \
    # Required for PX4
    libxml2-dev \
    libxslt1-dev \
    python3-pip \
    python3-dev \
    python3-setuptools \
    python3-wheel \
    # Serial/USB
    libusb-1.0-0-dev \
    # Simulation dependencies
    libgstreamer1.0-dev \
    libgstreamer-plugins-base1.0-dev \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    # Additional tools
    bc \
    && rm -rf /var/lib/apt/lists/*

# Create Python virtual environment with uv
RUN uv venv --python 3.12 --system-site-packages /opt/venv

# Python dependencies for PX4
RUN uv pip install --python /opt/venv/bin/python --no-cache \
    argcomplete \
    cerberus \
    coverage \
    empy==3.3.4 \
    jinja2 \
    jsonschema \
    kconfiglib \
    lxml \
    numpy \
    packaging \
    pandas \
    psutil \
    pygments \
    pymavlink \
    pyros-genmsg \
    pyserial \
    pyyaml \
    requests \
    setuptools \
    six \
    toml \
    wheel

# Clone PX4-Autopilot
ARG PX4_VERSION=v1.16.1
ARG PX4_COMMIT=v1.16.1
ENV PX4_HOME=/opt/px4

RUN git clone --recursive https://github.com/PX4/PX4-Autopilot.git ${PX4_HOME} \
    && cd ${PX4_HOME} \
    && git checkout ${PX4_COMMIT} \
    && git submodule sync --recursive \
    && git submodule update --init --recursive

# Install Micro-XRCE-DDS Agent for ROS 2 bridge
RUN git clone https://github.com/eProsima/Micro-XRCE-DDS-Agent.git /tmp/Micro-XRCE-DDS-Agent \
    && cd /tmp/Micro-XRCE-DDS-Agent \
    && mkdir build && cd build \
    && cmake .. \
    && make -j$(nproc) \
    && make install \
    && ldconfig \
    && rm -rf /tmp/Micro-XRCE-DDS-Agent

# Build PX4 SITL
ENV PATH="${PX4_HOME}/Tools:/opt/venv/bin:${PATH}"
WORKDIR ${PX4_HOME}
RUN DONT_RUN=1 make px4_sitl

# Set ownership for non-root user
RUN chown -R dev:$(id -gn dev) ${PX4_HOME}

# Switch back to non-root user
USER dev

# Environment setup
ENV PX4_HOME=${PX4_HOME}

WORKDIR ${PX4_HOME}

# Default command
CMD ["/bin/bash"]