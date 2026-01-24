// Docker Buildx Bake configuration
// Usage:
//   docker buildx bake              # Build all targets
//   docker buildx bake base         # Build specific target
//   docker buildx bake --push       # Build and push

variable "REGISTRY" {
  default = "ghcr.io"
}

variable "NAMESPACE" {
  default = "riccardo-enr"
}

variable "TAG_SUFFIX" {
  default = ""
}

// Groups
group "default" {
  targets = ["base-22", "base-24", "devtools-22", "devtools-24", "px4-22", "px4-24", "ros2-humble", "ros2-jazzy"]
}

group "base" {
  targets = ["base-22", "base-24"]
}

group "devtools" {
  targets = ["devtools-22", "devtools-24"]
}

group "px4" {
  targets = ["px4-22", "px4-24"]
}

group "ros2" {
  targets = ["ros2-humble", "ros2-jazzy"]
}

// Base images
target "base-22" {
  dockerfile = "generated/base/ubuntu-22.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-base:ubuntu-22.04${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64", "linux/arm64"]
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}

target "base-24" {
  dockerfile = "generated/base/ubuntu-24.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-base:ubuntu-24.04${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64", "linux/arm64"]
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}

// Devtools images
target "devtools-22" {
  dockerfile = "generated/devtools/ubuntu-22.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-devtools:ubuntu-22.04${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64", "linux/arm64"]
  args = {
    BASE_IMAGE = "${REGISTRY}/${NAMESPACE}/uav-base:ubuntu-22.04"
  }
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}

target "devtools-24" {
  dockerfile = "generated/devtools/ubuntu-24.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-devtools:ubuntu-24.04${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64", "linux/arm64"]
  args = {
    BASE_IMAGE = "${REGISTRY}/${NAMESPACE}/uav-base:ubuntu-24.04"
  }
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}

// PX4 images (amd64 only)
target "px4-22" {
  dockerfile = "generated/px4/v1.16.1-ubuntu-22.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-px4:v1.16.1-ubuntu-22.04${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64"]
  args = {
    BASE_IMAGE = "${REGISTRY}/${NAMESPACE}/uav-base:ubuntu-22.04"
  }
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}

target "px4-24" {
  dockerfile = "generated/px4/v1.16.1-ubuntu-24.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-px4:v1.16.1-ubuntu-24.04${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64"]
  args = {
    BASE_IMAGE = "${REGISTRY}/${NAMESPACE}/uav-base:ubuntu-24.04"
  }
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}

// ROS 2 images (amd64 only)
target "ros2-humble" {
  dockerfile = "generated/ros2/humble-ubuntu-22.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-ros2:humble${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64"]
  args = {
    BASE_IMAGE = "${REGISTRY}/${NAMESPACE}/uav-px4:v1.16.1-ubuntu-22.04"
  }
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}

target "ros2-jazzy" {
  dockerfile = "generated/ros2/jazzy-ubuntu-24.04.Dockerfile"
  tags = [
    "${REGISTRY}/${NAMESPACE}/uav-ros2:jazzy${TAG_SUFFIX}",
  ]
  platforms = ["linux/amd64"]
  args = {
    BASE_IMAGE = "${REGISTRY}/${NAMESPACE}/uav-px4:v1.16.1-ubuntu-24.04"
  }
  cache-from = ["type=gha"]
  cache-to   = ["type=gha,mode=max"]
}
