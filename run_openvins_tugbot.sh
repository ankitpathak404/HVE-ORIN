#!/bin/bash
# run_openvins_tugbot.sh
# Full pipeline: source workspace + run OpenVINS with Tugbot topic remaps.
# Run this after Gazebo and the ROS-GZ bridge are already running.

set -e

CONDA_PREFIX="/home/ankit/micromamba/envs/ros2humble"
WS="/home/ankit/Downloads/open_vins_ros2_node"
CONFIG="$WS/open_vins/config/tugbot/estimator_config.yaml"

# Ensure LD_LIBRARY_PATH includes the conda lib dir
export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:${LD_LIBRARY_PATH}

# Source ROS2 + workspace
source $CONDA_PREFIX/setup.bash
source $WS/install/setup.bash

echo "=============================="
echo " Running OpenVINS on Tugbot"
echo "=============================="
echo " Config: $CONFIG"
echo " IMU:  /world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu"
echo " Cam0: /world/world_demo/model/tugbot/link/camera_front/sensor/color/image"
echo " Cam1: /world/world_demo/model/tugbot/link/camera_back/sensor/color/image"
echo ""

ros2 run ov_msckf run_subscribe_msckf \
  "$CONFIG" \
  --ros-args \
  -r /imu0:=/world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu \
  -r /cam0/image_raw:=/world/world_demo/model/tugbot/link/camera_front/sensor/color/image \
  -r /cam1/image_raw:=/world/world_demo/model/tugbot/link/camera_back/sensor/color/image
