#!/bin/bash
# fly_x3.py launcher – send twist commands to the X3 drone via ign topic
# Usage: bash fly_x3.sh
# You can also use simple_teleop.py but the topic must match.

echo "=========================="
echo " X3 Drone Teleop"
echo "=========================="
echo " Commands via ign topic:"
echo " Arm:  ign topic -t /X3/enable -m ignition.msgs.Boolean -p 'data: true'"
echo " Up:   ign topic -t '/X3/gazebo/command/twist' -m ignition.msgs.Twist -p 'linear: {x:0 y:0 z:0.3} angular {z:0}'"
echo " Fwd:  ign topic -t '/X3/gazebo/command/twist' -m ignition.msgs.Twist -p 'linear: {x:0.3 y:0 z:0} angular {z:0}'"
echo " Stop: ign topic -t '/X3/gazebo/command/twist' -m ignition.msgs.Twist -p ''"
echo ""
echo "Starting interactive Python teleop..."

CONDA_PREFIX="/home/ankit/micromamba/envs/ros2humble"
source $CONDA_PREFIX/setup.bash

python3 /home/ankit/Downloads/open_vins_ros2_node/x3_teleop.py
