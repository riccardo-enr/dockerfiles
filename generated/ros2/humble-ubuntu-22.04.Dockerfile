# Generated from ros2.dockerfile.jinja
# Date: 2026-01-25T18:34:23.954190
# DO NOT EDIT - This file is auto-generated from templates/ros2.dockerfile.jinja

ARG BASE_IMAGE=ghcr.io/riccardo-enr/uav-px4:v1.16.1-ubuntu-22.04
FROM ${BASE_IMAGE}

LABEL maintainer="Riccardo Enrico"
LABEL org.opencontainers.image.source="https://github.com/riccardo-enr/dockerfiles"
LABEL org.opencontainers.image.description="ROS 2 humble with PX4 bridge"

USER root

ENV DEBIAN_FRONTEND=noninteractive

# Add ROS 2 apt repository
RUN apt-get update && apt-get install -y --no-install-recommends \
    software-properties-common \
    && add-apt-repository universe \
    && rm -rf /var/lib/apt/lists/*

RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg

RUN echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | tee /etc/apt/sources.list.d/ros2.list > /dev/null

# Install ROS 2
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-humble-ros-base \
    ros-humble-rmw-cyclonedds-cpp \
    ros-dev-tools \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool \
    && rm -rf /var/lib/apt/lists/*

# Initialize rosdep
RUN rosdep init || true

# Switch to non-root user for rosdep update
USER dev
RUN rosdep update

# Create ROS 2 workspace for PX4 packages
ENV ROS2_WS=/home/dev/ros2_ws
RUN mkdir -p ${ROS2_WS}/src

WORKDIR ${ROS2_WS}/src

# Clone px4_msgs (matches PX4 version)
RUN git clone https://github.com/PX4/px4_msgs.git

# Build px4_msgs
WORKDIR ${ROS2_WS}
RUN . /opt/ros/humble/setup.sh && \
    colcon build --packages-select px4_msgs

# Environment setup
ENV ROS_DISTRO=humble
ENV RMW_IMPLEMENTATION=rmw_cyclonedds_cpp

# Add ROS 2 setup to bashrc
RUN echo "source /opt/ros/humble/setup.bash" >> /home/dev/.bashrc && \
    echo "source ${ROS2_WS}/install/setup.bash" >> /home/dev/.bashrc && \
    echo "export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp" >> /home/dev/.bashrc

WORKDIR ${ROS2_WS}

# Default command
CMD ["/bin/bash"]
