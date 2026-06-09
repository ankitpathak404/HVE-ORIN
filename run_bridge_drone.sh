#!/bin/bash
# run_bridge_drone.sh
# ROS-GZ bridge for the Drone simulation.

CONDA_PREFIX="/home/ankit/micromamba/envs/ros2humble"
source $CONDA_PREFIX/setup.bash

export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:${LD_LIBRARY_PATH}

ros2 run ros_gz_bridge parameter_bridge \
  /world/world_demo/model/drone/link/body/sensor/imu/imu@sensor_msgs/msg/Imu[ignition.msgs.IMU \
  /world/world_demo/model/drone/link/body/sensor/camera_left/image@sensor_msgs/msg/Image[ignition.msgs.Image \
  /world/world_demo/model/drone/link/body/sensor/camera_right/image@sensor_msgs/msg/Image[ignition.msgs.Image \
  /cmd_vel@geometry_msgs/msg/Twist]ignition.msgs.Twist
