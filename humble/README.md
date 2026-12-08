# sylvarg/ros2-desktop-vnc:humble
Dockerfile to provide a ROS2 Humble container with gazebo Fortress and VNC, based on [Tiryoh/docker-ros2-desktop-vnc](https://github.com/Tiryoh/docker-ros2-desktop-vnc)

## Quick Start

Run the docker container and access with port `6080`.  
Change the `shm-size` value depending on the situation.

__NOTE__: `--security-opt seccomp=unconfined` flag is required to launch humble image. See https://github.com/Tiryoh/docker-ros2-desktop-vnc/pull/56.

From the repository root, set `ROS2_WS_SRC_HOST_DIR` in your `env.*` file and
run Compose. It builds the Humble image from this checkout.

```sh
docker compose --env-file env.linux -f humble/docker-compose.yaml up -d
```

Browse http://127.0.0.1:6080/.

![Image from Gyazo](desktop.png)

## Make the container communicate with an external host

The image also includes [`zenoh-bridge-ros2dds`](https://github.com/eclipse-zenoh/zenoh-plugin-ros2dds). It allows the container to communicate with an external host (e.g. a robot), which is not always possible even in host mode (in particular with a Windows or macos host). Note that [`zenoh-bridge-ros2dds`](https://github.com/eclipse-zenoh/zenoh-plugin-ros2dds) must also be installed on the robot.

Consider the robot has an IP address `192.168.0.10`. On the robot, launch `zenoh-bridge-ros2dds`. Then you can connect the docker container to the robot trough the zenoh bridge by typing in a terminal inside the container: `zenoh-bridge-ros2dds -e tcp/192.168.0.10:7447`. Then, both hosts (the robot and the container) will communicate together through the bridge. Note that for that purpose, as indicated in `zenoh-bridge-ros2dds` [documentation](https://github.com/eclipse-zenoh/zenoh-plugin-ros2dds?tab=readme-ov-file#usage), `ROS_LOCALHOST_ONLY` environment variable has been set to 1 to make sure that NO direct DDS communication can occur between 2 hosts that are bridged by `zenoh-bridge-ros2dds`. This can be changed in the `.bashrc` file if needed.

## SSH login with SSH key

Install your public key in `~/.ssh/authorized_keys` for the robot account.
Set `TB3_SSH_KEY_PATH` in your `env.*` file to the absolute path of the
matching private key. Compose mounts the key read-only and the container
copies it to `~/.ssh/id_rsa_turtlebot3` at startup. A new SSH config selects
that identity for `192.168.*` hosts. Leave the variable empty if you only
need the simulator.

If your robots still authorize the old key that was shipped with Humble,
replace it with a new key pair and remove the old public key from their
`authorized_keys` files.

## Build

From the repository root on macOS or Linux:

```sh
bash humble/build.sh
```

On Windows PowerShell with Docker configured for Linux containers:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\humble\build.ps1
```

Both scripts use the `sylvarg/ros2-desktop-vnc:humble` tag from Compose and
resolve the build context relative to the script. Docker chooses the target
architecture by default. Append Docker build options such as `--no-cache`
when needed.

## Related projects

* https://github.com/atinfinity/nvidia-egl-desktop-ros2
  * Dockerfile to use ROS 2 on Xfce Desktop container with NVIDIA GPU support via VNC/[Selkies](https://github.com/selkies-project/selkies-gstreamer)(Full desktop streaming with WebRTC)
* https://github.com/fcwu/docker-ubuntu-vnc-desktop
  * Dockerfile to access Ubuntu Xfce/LXDE/LxQT desktop environment via web VNC interface
* https://github.com/AtsushiSaito/docker-ubuntu-sweb
  * Dockerfile to access Ubuntu MATE desktop environment via web VNC interface

## License

This repository is released under the Apache License 2.0, see [LICENSE](./LICENSE).  
Unless attributed otherwise, everything in this repository is under the Apache License 2.0.

### Acknowledgements

* This Dockerfile is based on [Tiryoh/docker-ros2-desktop-vnc](https://github.com/Tiryoh/docker-ros2-desktop-vnc),  licensed under the [Apache License 2.0](https://github.com/Tiryoh/docker-ros2-desktop-vnc/blob/master/LICENSE)
* This Dockerfile is based on [AtsushiSaito/docker-ubuntu-sweb](https://github.com/AtsushiSaito/docker-ubuntu-sweb), licensed under the [Apache License 2.0](https://github.com/AtsushiSaito/docker-ubuntu-sweb/blob/5e7ba8571d2f4d1e4fca0c1527d090c20f7f5e90/LICENSE).
* This Dockerfile is based on [fcwu/ubuntu-desktop-lxde-vnc](https://github.com/fcwu/docker-ubuntu-vnc-desktop), licensed under the [Apache License 2.0](https://github.com/fcwu/docker-ubuntu-vnc-desktop/blob/60f9ae18e71e9fabbfb23f67b212e64ab72c206e/LICENSE).
