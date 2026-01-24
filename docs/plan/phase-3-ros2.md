# Phase 3: ROS 2 Layer

**Status:** Done

## Checklist

- [x] Create `templates/ros2.dockerfile.jinja`
- [x] Add ROS 2 distros to `config.yml`
- [x] Generate ROS 2 Dockerfiles (building on PX4 layer)
- [ ] Build and test Humble variant
- [ ] Verify PX4-ROS 2 bridge communication
- [ ] Test with px4_msgs and px4_ros_com

## Template Design

### Key Components

1. **ROS 2 Installation**
   - Add ROS 2 apt repository with GPG key
   - Install ros-{distro}-ros-base
   - Install rmw-cyclonedds-cpp for DDS middleware
   - Install ros-dev-tools, colcon, rosdep, vcstool

2. **PX4-ROS 2 Bridge**
   - px4_msgs package cloned and built
   - Cyclone DDS as RMW implementation
   - Environment variables configured

3. **Development Tools**
   - colcon build tools
   - rosdep initialized and updated
   - vcstool for workspace management

### Template Variables

```yaml
distro: "humble"          # or "jazzy"
ubuntu_version: "22.04"   # or "24.04"
px4_version: "v1.16.1"
```

## Version Matrix

| ROS 2 Distro | Ubuntu Version | PX4 Version |
|--------------|----------------|-------------|
| Humble       | 22.04          | v1.16.1     |
| Jazzy        | 24.04          | v1.16.1     |

## Generated Output

```
generated/ros2/
├── humble-ubuntu-22.04.Dockerfile
└── jazzy-ubuntu-24.04.Dockerfile
```

## Config

```yaml
images:
  ros2:
    template: "ros2.dockerfile.jinja"
    base_image: "px4"
    matrix:
      - distro: "humble"
        ubuntu_version: "22.04"
        px4_version: "v1.16.1"
      - distro: "jazzy"
        ubuntu_version: "24.04"
        px4_version: "v1.16.1"
    tags:
      - "{{ distro }}"
```

## Testing

```bash
# Generate
python3 generate.py ros2

# Build (requires base and px4 first)
python3 build.py base
python3 build.py px4
python3 build.py ros2

# Test ROS 2
docker run -it ghcr.io/<user>/uav-ros2:humble \
  ros2 topic list

# Test px4_msgs
docker run -it ghcr.io/<user>/uav-ros2:humble \
  ros2 interface list | grep px4_msgs
```

## Image Contents

- ROS 2 (Humble or Jazzy) ros-base installation
- Cyclone DDS middleware
- px4_msgs package pre-built
- rosdep initialized
- Environment auto-sourced in bashrc

## Notes

- Jazzy requires Ubuntu 24.04 base
- Uses Cyclone DDS for better PX4 compatibility
- px4_msgs built from source to match PX4 version
- Workspace at `/home/dev/ros2_ws`
