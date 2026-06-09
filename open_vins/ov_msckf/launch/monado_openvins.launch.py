#!/usr/bin/env python3
"""
monado_openvins.launch.py
Launch OpenVINS ROS2 estimator configured for the Monado+RPi stereo rig.
Topics are matched exactly to what monado_ros2_bridge.py publishes:
  - /camera/left/image_raw   (left  cam, 1280x960 mono8, ~20 Hz)
  - /camera/right/image_raw  (right cam, 1280x960 mono8, ~20 Hz)
  - /t265/imu                (MPU6050 at 200 Hz)

Pose is published back on:
  - /ov_msckf/odomimu        (read by monado_ros2_bridge.py → /dev/shm/head_pose_quat)
"""

from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, LogInfo
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node
from ament_index_python.packages import get_package_share_directory
import os

# Path to the rpi_monado config shipped inside the ov_msckf package share
# (colcon installs config/ → share/ov_msckf/config/)
_CONFIG_PATH = os.path.join(
    get_package_share_directory("ov_msckf"),
    "config", "rpi_monado", "estimator_config.yaml"
)

launch_args = [
    DeclareLaunchArgument(
        name="config_path",
        default_value=_CONFIG_PATH,
        description="Absolute path to estimator_config.yaml"
    ),
    DeclareLaunchArgument(
        name="verbosity",
        default_value="INFO",
        description="ALL, DEBUG, INFO, WARNING, ERROR, SILENT"
    ),
]


def generate_launch_description():
    ov_node = Node(
        package="ov_msckf",
        executable="run_subscribe_msckf",
        name="run_subscribe_msckf",
        namespace="ov_msckf",
        output="screen",
        parameters=[
            {"config_path":         LaunchConfiguration("config_path")},
            {"verbosity":           LaunchConfiguration("verbosity")},
            # --- topic remapping so OpenVINS finds the bridge topics ---
            {"topic_imu":           "/t265/imu"},
            {"topic_camera0":       "/camera/left/image_raw"},
            {"topic_camera1":       "/camera/right/image_raw"},
            # --- stereo mode ---
            {"use_stereo":          True},
            {"max_cameras":         2},
            # --- power / resource limits ---
            {"save_total_state":    False},
            # Publish both global→IMU and calibration TFs (useful for Monado debug)
            {"publish_global_to_imu_tf":  True},
            {"publish_calibration_tf":    True},
        ],
    )

    return LaunchDescription(launch_args + [ov_node])
