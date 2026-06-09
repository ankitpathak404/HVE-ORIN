# Project Context: OpenVINS ROS2 on Tugbot in Gazebo Fortress

## Goal
Run the OpenVINS (`ov_msckf`) Visual-Inertial Odometry node on sensor data from a Tugbot robot simulated in Ignition Gazebo Fortress, inside a ROS2 Humble micromamba environment on Debian.

---

## Environment

| Item | Detail |
|---|---|
| OS | Debian (x86_64) |
| Display Server | GNOME on Wayland (forced to X11 via `QT_QPA_PLATFORM=xcb`) |
| Conda Tool | micromamba |
| Conda Env Name | `ros2humble` |
| Conda Env Path | `/home/ankit/micromamba/envs/ros2humble` |
| ROS Version | ROS 2 Humble (via RoboStack) |
| Gazebo Version | Ignition Gazebo Fortress 6.16.0 (`libignition-gazebo6`) |
| Python | 3.12 (pinned) |

---

## Key Environment Variables (must be set after activating env)

```bash
micromamba activate ros2humble

export QML2_IMPORT_PATH=$CONDA_PREFIX/lib/ign-gazebo-6/plugins/gui
export QT_QPA_PLATFORM=xcb
export IGN_FUEL_CACHE_PATH=$HOME/.ignition/fuel
```

These are also saved in the conda activation script:
`/home/ankit/micromamba/envs/ros2humble/etc/conda/activate.d/ign_gazebo_env.sh`

---

## Gazebo World

- **World file:** `/home/ankit/Downloads/tugbot_depot/tugbot_depot.sdf`
- **World name:** `world_demo` (as seen in topic paths)
- **Models used:**
  - `Depot` (warehouse environment) — cached at `~/.ignition/fuel/fuel.gazebosim.org/openrobotics/models/depot/6/model.sdf`
  - `Tugbot` (robot) — cached at `~/.ignition/fuel/fuel.gazebosim.org/movai/models/tugbot/1/model.sdf`
- **Launch command:**
```bash
ign gazebo /home/ankit/Downloads/tugbot_depot/tugbot_depot.sdf
```

---

## Tugbot Sensors (Ignition Topics)

All topics confirmed live when Gazebo is running and simulation is playing (▶ pressed):

| Sensor | Ignition Topic |
|---|---|
| Front RGB Camera | `/world/world_demo/model/tugbot/link/camera_front/sensor/color/image` |
| Front Camera Info | `/world/world_demo/model/tugbot/link/camera_front/sensor/color/camera_info` |
| Back RGB Camera | `/world/world_demo/model/tugbot/link/camera_back/sensor/color/image` |
| Back Camera Info | `/world/world_demo/model/tugbot/link/camera_back/sensor/color/camera_info` |
| IMU | `/world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu` |
| Front Depth Camera | `/world/world_demo/model/tugbot/link/camera_front/sensor/depth/depth_image` |
| Back Depth Camera | `/world/world_demo/model/tugbot/link/camera_back/sensor/depth/depth_image` |
| Front Lidar | `/world/world_demo/model/tugbot/link/scan_front/sensor/scan_front/scan` |
| Back Lidar | `/world/world_demo/model/tugbot/link/scan_back/sensor/scan_back/scan` |

---

## ROS-GZ Bridge

Ignition topics must be bridged to ROS2 before OpenVINS can subscribe to them.
Bridge command (run in a separate terminal with env activated):

```bash
ros2 run ros_gz_bridge parameter_bridge \
  /world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu@sensor_msgs/msg/Imu[ignition.msgs.IMU \
  /world/world_demo/model/tugbot/link/camera_front/sensor/color/image@sensor_msgs/msg/Image[ignition.msgs.Image \
  /world/world_demo/model/tugbot/link/camera_back/sensor/color/image@sensor_msgs/msg/Image[ignition.msgs.Image \
  /world/world_demo/model/tugbot/link/camera_front/sensor/color/camera_info@sensor_msgs/msg/CameraInfo[ignition.msgs.CameraInfo \
  /world/world_demo/model/tugbot/link/camera_back/sensor/color/camera_info@sensor_msgs/msg/CameraInfo[ignition.msgs.CameraInfo
```

---

## OpenVINS Node

- **Source location:** `/home/ankit/Downloads/open_vins_ros2_node/`
- **Package name:** `ov_msckf`
- **Node binary:** `run_subscribe_msckf`
- **Config used:** `/home/ankit/Downloads/open_vins_ros2_node/open_vins/config/euroc_mav/estimator_config.yaml`
- **Built with:** `colcon build --symlink-install`
- **Source workspace:** `source /home/ankit/Downloads/open_vins_ros2_node/install/setup.bash`

### Topics OpenVINS subscribes to
| OpenVINS Topic | Mapped To (Tugbot ROS2 topic after bridge) |
|---|---|
| `/imu0` | `/world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu` |
| `/cam0/image_raw` | `/world/world_demo/model/tugbot/link/camera_front/sensor/color/image` |
| `/cam1/image_raw` | `/world/world_demo/model/tugbot/link/camera_back/sensor/color/image` |

### Run command with remaps
```bash
cd /home/ankit/Downloads/open_vins_ros2_node
source install/setup.bash

ros2 run ov_msckf run_subscribe_msckf \
  /home/ankit/Downloads/open_vins_ros2_node/open_vins/config/euroc_mav/estimator_config.yaml \
  --ros-args \
  -r /imu0:=/world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu \
  -r /cam0/image_raw:=/world/world_demo/model/tugbot/link/camera_front/sensor/color/image \
  -r /cam1/image_raw:=/world/world_demo/model/tugbot/link/camera_back/sensor/color/image
```

---

## Current Blocker

OpenVINS binary was pre-built and links against **OpenCV 4.1.3** (`libopencv_video.so.413` etc.) but the conda environment only has some of those `.so` files — `libopencv_video`, `libopencv_objdetect` are missing.

**OpenCV 4.1.3 is not available on conda-forge** (confirmed — solver returned "does not exist").

### Option A — Rebuild OpenVINS from source (recommended)
Clean the build and recompile against whatever OpenCV version IS in the env:
```bash
micromamba list | grep opencv   # check installed version first
cd /home/ankit/Downloads/open_vins_ros2_node
rm -rf build/ install/ log/
colcon build --symlink-install --cmake-args \
  -DCMAKE_PREFIX_PATH=$CONDA_PREFIX \
  -DOpenCV_DIR=$CONDA_PREFIX/lib/cmake/opencv4
```

### Option B — Install a compatible OpenCV and rebuild
```bash
micromamba install opencv -c conda-forge   # installs latest available (likely 4.9.x)
# then rebuild as above
```

### Option C — Create symlinks (hacky, not recommended)
If a newer version (e.g. 4.9) is installed, symlink `.so.490` → `.so.413`:
```bash
cd $CONDA_PREFIX/lib
for lib in libopencv_video libopencv_objdetect libopencv_features2d libopencv_imgproc; do
  ln -sf ${lib}.so.4.9.0 ${lib}.so.413
done
```
This is fragile — only use if rebuild fails.

---

## Next Steps After Fixing OpenCV

1. Tune `estimator_config.yaml` — the EuRoC MAV config has camera intrinsics and IMU noise params for a real sensor. These need to match the Tugbot's **simulated** sensor parameters from the SDF.
2. Check camera intrinsics from Tugbot SDF: `cat ~/.ignition/fuel/fuel.gazebosim.org/movai/models/tugbot/1/model.sdf | grep -A5 "camera\|horizontal_fov\|image"`
3. Verify IMU noise params match simulation (simulated IMU typically has lower noise than real hardware).
4. Consider using `rviz2` to visualize the odometry output.

---

## Useful Commands Reference

```bash
# Activate env
micromamba activate ros2humble

# Launch Gazebo
export QML2_IMPORT_PATH=$CONDA_PREFIX/lib/ign-gazebo-6/plugins/gui
export QT_QPA_PLATFORM=xcb
ign gazebo /home/ankit/Downloads/tugbot_depot/tugbot_depot.sdf

# List all Ignition topics
ign topic -l

# Echo IMU data
ign topic -e -t /world/world_demo/model/tugbot/link/imu_link/sensor/imu/imu

# Check ROS2 topic rate
ros2 topic hz /world/world_demo/model/tugbot/link/camera_front/sensor/color/image

# Check installed packages
micromamba list | grep opencv
micromamba list | grep ignition
```
