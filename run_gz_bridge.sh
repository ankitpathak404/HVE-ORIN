#!/bin/bash
# run_gz_bridge.sh
# Bridges Ignition Gazebo Fortress topics to ROS2 for OpenVINS.
# Run this in a separate terminal AFTER Gazebo is running and simulation is playing (▶).

CONDA_PREFIX="/home/ankit/micromamba/envs/ros2humble"

export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:${LD_LIBRARY_PATH}
source $CONDA_PREFIX/setup.bash

echo "Starting ROS-GZ bridge for Tugbot sensors..."

ros2 run ros_gz_bridge parameter_bridge \
  /world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu@sensor_msgs/msg/Imu[ignition.msgs.IMU \
  /world/world_demo/model/tugbot/link/camera_front/sensor/color/image@sensor_msgs/msg/Image[ignition.msgs.Image \
  /world/world_demo/model/tugbot/link/camera_back/sensor/color/image@sensor_msgs/msg/Image[ignition.msgs.Image \
  /world/world_demo/model/tugbot/link/camera_front/sensor/color/camera_info@sensor_msgs/msg/CameraInfo[ignition.msgs.CameraInfo \
  /world/world_demo/model/tugbot/link/camera_back/sensor/color/camera_info@sensor_msgs/msg/CameraInfo[ignition.msgs.CameraInfo
