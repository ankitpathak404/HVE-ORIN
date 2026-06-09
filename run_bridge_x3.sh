#!/bin/bash
# run_bridge_x3.sh -- ROS-GZ bridge for the X3 UAV with VIO sensors.
# Clean, robust formatting with full quoting.

CONDA_PREFIX="/home/ankit/micromamba/envs/ros2humble"
source "${CONDA_PREFIX}/setup.bash"
export LD_LIBRARY_PATH="${CONDA_PREFIX}/lib:${LD_LIBRARY_PATH}"

echo "Starting ROS-GZ bridge for X3 VIO UAV..."

# Literal Ignition topics
IMU_GZ="/world/world_demo/model/x3/link/X3/base_link/sensor/imu_sensor/imu"
CAML_GZ="/camera_left"
CAMR_GZ="/camera_right"
TWIST_GZ="/X3/gazebo/command/twist"
ENABLE_GZ="/X3/enable"

# Bridging and remapping in one go
# Every argument is quoted to prevent shell parsing errors with '[' or ']'
ros2 run ros_gz_bridge parameter_bridge \
  "${IMU_GZ}@sensor_msgs/msg/Imu[ignition.msgs.IMU" \
  "${CAML_GZ}@sensor_msgs/msg/Image[ignition.msgs.Image" \
  "${CAMR_GZ}@sensor_msgs/msg/Image[ignition.msgs.Image" \
  "${TWIST_GZ}@geometry_msgs/msg/Twist]ignition.msgs.Twist" \
  "${ENABLE_GZ}@std_msgs/msg/Bool]ignition.msgs.Boolean" \
  --ros-args \
  -r "${IMU_GZ}:=/imu_raw" \
  -r "${CAML_GZ}:=/left/image_raw" \
  -r "${CAMR_GZ}:=/right/image_raw"
