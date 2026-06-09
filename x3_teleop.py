#!/usr/bin/env python3
"""
x3_teleop.py -- Keyboard teleop for the X3 UAV in Ignition Gazebo.
Uses `ign topic` under the hood (no ROS needed, just Ignition).

Controls:
  i / k  = pitch forward / back
  j / l  = yaw left / right
  u / o  = strafe left / right (roll)
  w / s  = go up / down
  SPACE  = hover (stop)
  ENTER  = arm / enable
  q      = quit
"""

import subprocess
import sys
import tty
import termios

TWIST_TOPIC = "/X3/gazebo/command/twist"
ENABLE_TOPIC = "/X3/enable"

def send_twist(lx=0.0, ly=0.0, lz=0.0, az=0.0):
    cmd = (
        f"ign topic -t '{TWIST_TOPIC}' -m ignition.msgs.Twist "
        f"-p 'linear: {{x:{lx} y:{ly} z:{lz}}} angular {{z:{az}}}'"
    )
    subprocess.run(cmd, shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def arm():
    cmd = f"ign topic -t '{ENABLE_TOPIC}' -m ignition.msgs.Boolean -p 'data: true'"
    subprocess.run(cmd, shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print("[X3] Armed!")

SPEED = 0.5
Z_SPEED = 0.3
YAW_SPEED = 0.5

def getch():
    fd = sys.stdin.fileno()
    old_settings = termios.tcgetattr(fd)
    try:
        tty.setraw(sys.stdin.fileno())
        ch = sys.stdin.read(1)
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old_settings)
    return ch

def main():
    print("\n=== X3 UAV Keyboard Teleop ===")
    print("Press ENTER to arm, then:")
    print("  i/k  = forward/back")
    print("  j/l  = yaw left/right")
    print("  u/o  = strafe left/right")
    print("  w/s  = up/down")
    print("  SPACE = hover (zero velocity)")
    print("  q    = quit\n")

    while True:
        ch = getch()
        if ch == 'q':
            print("\n[X3] Stopping and quitting.")
            send_twist()
            break
        elif ch == '\r' or ch == '\n':
            arm()
        elif ch == 'i':
            send_twist(lx=SPEED)
            print(f"[X3] Forward {SPEED}")
        elif ch == 'k':
            send_twist(lx=-SPEED)
            print(f"[X3] Backward {SPEED}")
        elif ch == 'u':
            send_twist(ly=SPEED)
            print(f"[X3] Strafe left {SPEED}")
        elif ch == 'o':
            send_twist(ly=-SPEED)
            print(f"[X3] Strafe right {SPEED}")
        elif ch == 'j':
            send_twist(az=YAW_SPEED)
            print(f"[X3] Yaw left {YAW_SPEED}")
        elif ch == 'l':
            send_twist(az=-YAW_SPEED)
            print(f"[X3] Yaw right {YAW_SPEED}")
        elif ch == 'w':
            send_twist(lz=Z_SPEED)
            print(f"[X3] Up {Z_SPEED}")
        elif ch == 's':
            send_twist(lz=-Z_SPEED)
            print(f"[X3] Down {Z_SPEED}")
        elif ch == ' ':
            send_twist()
            print("[X3] Hover (zero velocity)")

if __name__ == '__main__':
    main()
