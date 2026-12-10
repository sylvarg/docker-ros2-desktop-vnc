# Jazzy Webots

This directory contains the `jazzy-webots` variant of the repository. Unlike the other [`humble/`](../humble/README.md) version of this repository (where Gazebo is used), the ROS 2 Jazzy image has been substantially reworked to support Webots (no Gazebo here), with two Webots "modes":

- `bundled`: Linux Webots is installed in the image and runs inside the container
- `external`: the container ships ROS 2 and `webots_ros2`, while Webots runs natively on the host

The main goal of this rewrite is to keep a usable image for Linux `amd64`, while also enabling performant host-run Webots workflows on macOS and Windows when keeping the simulator outside the container is preferable.

The two Webots modes use these image tags.

- `sylvarg/ros2-desktop-vnc:jazzy-webots-embedded`: AMD64 **only** version with Webots installed inside the image
- `sylvarg/ros2-desktop-vnc:jazzy-webots-external`: AMD64 **and** ARM64 version without Webots installed inside the image ; it has been tested on macOS 26 for now and it allows a native host Webots installation to be controlled and to communicate with the container. The same container-side workflow is now documented for Windows with a dedicated PowerShell helper, although it still needs validation on a real Windows setup. AFAIK this remains the only practical way to work with Webots on macOS (note that thanks to emulation, the `jazzy-webots-embedded` version actually works on macOS, but is very very (very) slow).

## Build images

From the repository root, with Docker running, build the host-Webots variant
on macOS or Linux:

```sh
bash jazzy-webots/build.sh
# Equivalent explicit choice:
bash jazzy-webots/build.sh external
```

This produces `sylvarg/ros2-desktop-vnc:jazzy-webots-external` for Docker's default target
architecture. For Webots inside the Linux container:

```sh
bash jazzy-webots/build.sh embedded
```

This produces `sylvarg/ros2-desktop-vnc:jazzy-webots-embedded`, always targeting
`linux/amd64`. The script maps the public name `embedded` to the Dockerfile's
`WEBOTS_BACKEND=bundled` build argument.

Windows PowerShell (Linux containers):

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\jazzy-webots\build.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\jazzy-webots\build.ps1 -WebotsVariant embedded
```

Append Docker build options after the variant, for example:

```sh
bash jazzy-webots/build.sh external --no-cache --build-arg INSTALL_PACKAGE=desktop
```

The PowerShell script accepts the same Docker arguments after
`-WebotsVariant external`. Backend selection and the embedded platform are
controlled by the script. Build context paths are resolved relative to the
script, so these commands also work from another current directory. From
inside `jazzy-webots/`, use `bash build.sh` or shorten the script path in the
PowerShell command to `.\build.ps1`.

After building, start the chosen image using the Compose instructions below.
For an already-built image, use `up -d` instead of `up --build`.

## Time synchronisation

Compose starts `time-sync` alongside the desktop for the Jazzy Webots images
and their TB3, TB3 + Ned2 and ROSCon France variants. The desktop starts as
soon as the service is launched, while the NTP requests run in the background.
Set `NTP_SERVERS` in the `.env` profile passed to Compose with `--env-file`.
On the lab network, enter the NTP server address provided by the instructor.
Separate multiple server names with spaces, in priority order. When the
variable is empty, the service tries `time.cloudflare.com` then `ntp.ubuntu.com`.
Each attempt uses UDP port 123 and lasts up to six seconds.
The system keeps its current time until a server responds. The service then
adjusts the shared clock once, which can happen after the desktop opens.
On Linux this is the host clock, and on Docker Desktop it is the Linux VM
clock. Only `time-sync` receives `SYS_TIME`. Set `NTP_SERVERS=off` to skip
synchronisation.
Use `logs time-sync` with the same Compose and environment files to see the
selected server.

## Quick Start

Simulations launched through ROS 2 open with the 3D view and simulation
controls. Use **Tools** in Webots to open the Scene Tree, Text Editor or a
console. The launcher applies this layout to its temporary project copy.

### Embedded (`amd64` only) variant

If you want to build this image, from this directory:

```sh
docker compose -f docker-compose-embedded.yaml up --build
```

Then open `http://127.0.0.1:6080`.

This variant builds and runs:

- the image `sylvarg/ros2-desktop-vnc:jazzy-webots-embedded`
- a `linux/amd64` container
- with Webots installed inside the image

Save this example beside `docker-compose-embedded.yaml` to mount a workspace.

```yaml
name: ros2-jazzy
services:
  ros-desktop-vnc-jazzy:
    image: sylvarg/ros2-desktop-vnc:jazzy-webots-embedded
    depends_on:
      time-sync:
        condition: service_started
    container_name: ros2_desktop_vnc_jazzy
    platform: linux/amd64
    shm_size: "512m"
    ports:
      - "6080:6080"
    environment:
      TZ: "Europe/Paris"
      VNC_NO_PASSWORD: "true"
      WEBOTS_BACKEND: "bundled"
    hostname: remotepc
    extra_hosts:
      - "remotepc:127.0.0.1"
    restart: unless-stopped          
    volumes:
      - /path/to/your/ws/src:/home/turtle/ros2_ws/src
  time-sync:
    extends:
      file: docker-compose-embedded.yaml
      service: time-sync
```

### External (`amd64` and `arm64`) variant

The `external` variant keeps ROS 2 and `webots_ros2` inside the Linux container while Webots itself runs natively on the host OS. The container-side setup is the same on macOS and Windows; only the host helper used to start `local_simulation_server.py` changes.

Host prerequisites:

- Docker Desktop configured for Linux containers
- a native Webots installation on the host OS
- Python 3 on the host for macOS / Linux; on Windows the helper can offer to install the official Python Install Manager interactively when Python is missing

Docker will normally build the container for the host architecture automatically, which is the recommended path for this `external` mode.

1. From the `jazzy-webots` directory, build and start the container. On Windows,
   set the host shared directory in the PowerShell session running Compose:

```powershell
$env:WEBOTS_SHARED_HOST_DIR = Join-Path $env:TEMP "ros2-desktop-vnc-webots-shared"
```

```sh
docker compose -f docker-compose-external.yaml up --build
```

Save this example beside `docker-compose-external.yaml` to customise the launch.

```yaml
name: ros2-jazzy
services:
  ros-desktop-vnc-jazzy:
    image: sylvarg/ros2-desktop-vnc:jazzy-webots-external
    depends_on:
      time-sync:
        condition: service_started
    container_name: ros2_desktop_vnc_jazzy_external
    shm_size: "512m"
    ports:
      - "6080:6080"
    environment:
      TZ: "Europe/Paris"
      VNC_NO_PASSWORD: "true"
      WEBOTS_BACKEND: "external"
      WEBOTS_SHARED_FOLDER: "${WEBOTS_SHARED_HOST_DIR:-/tmp/ros2-desktop-vnc-webots-shared}:${CONTAINER_WEBOTS_SHARED_DIR:-/home/turtle/.webots_shared}"
    hostname: remotepc
    extra_hosts:
      - "remotepc:127.0.0.1"
    restart: unless-stopped          
    volumes:
      - /path/to/your/ws/src:/home/turtle/ros2_ws/src
      - type: bind
        source: ${WEBOTS_SHARED_HOST_DIR:-/tmp/ros2-desktop-vnc-webots-shared}
        target: ${CONTAINER_WEBOTS_SHARED_DIR:-/home/turtle/.webots_shared}
  time-sync:
    extends:
      file: docker-compose-external.yaml
      service: time-sync
```

2. From the `jazzy-webots` directory, start the shared Webots server on the host:

macOS / Linux:

```sh
sh ../local_webots_server/run_webots_host.sh
```

Windows (PowerShell):

```powershell
$env:WEBOTS_SHARED_HOST_DIR = Join-Path $env:TEMP "ros2-desktop-vnc-webots-shared"
..\local_webots_server\run_webots_host.cmd
```

If Python is not already available on Windows, the launcher will ask whether it
should install the official Python Install Manager first. When `winget` is
available, the installation is launched directly from the terminal; otherwise
the official download page is opened in the browser and the script waits for
confirmation before continuing.

3. Inside the container, run your usual `ros2 launch ...` command using `webots_ros2` for launching Webots (nothing different from a standard Webots launch file here)

4. Webots should launch by itself the world specified in your launch file on the host OS

### Make the container communicate with an external host

The image also includes [`zenoh-bridge-ros2dds`](https://github.com/eclipse-zenoh/zenoh-plugin-ros2dds). It allows the container to communicate with an external host (e.g. a robot), which is not always possible even in host mode (in particular with a Windows or macos host). Note that [`zenoh-bridge-ros2dds`](https://github.com/eclipse-zenoh/zenoh-plugin-ros2dds) must also be installed on the robot.

Consider the robot has an IP address `192.168.0.10`. On the robot, launch `zenoh-bridge-ros2dds`. Then you can connect the docker container to the robot trough the zenoh bridge by typing in a terminal inside the container: `zenoh-bridge-ros2dds -e tcp/192.168.0.10:7447`. Then, both hosts (the robot and the container) will communicate together through the bridge. In Jazzy, the default shell configuration sets `ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST` so DDS discovery stays local to each host and inter-host communication goes through `zenoh-bridge-ros2dds`. This can be changed in the `.bashrc` file if needed inside the container.

## External variant: detailed Workflow

The external version of the image relies on two components: the Linux container, running ROS 2, `webots_ros2`, launch files, controllers, etc. and 
the host OS running Webots natively via `local_simulation_server.py`. Communication between the two happens through TCP between `webots_ros2_driver` and the native Webots host server, helped by a shared host/container directory described by `WEBOTS_SHARED_FOLDER`

By default, `WEBOTS_SHARED_FOLDER` is set to:

- host path: `/tmp/ros2-desktop-vnc-webots-shared`
- container path: `/home/turtle/.webots_shared`

Note that the variable `WEBOTS_SHARED_FOLDER` in the compose file:

```text
WEBOTS_SHARED_FOLDER=${WEBOTS_SHARED_HOST_DIR:-/tmp/ros2-desktop-vnc-webots-shared}:${CONTAINER_WEBOTS_SHARED_DIR:-/home/turtle/.webots_shared}
```

does not create the Docker mount by itself. The actual bind mount is defined later in [`docker-compose-external.yaml`](./docker-compose-external.yaml).

The [shared host launchers](../local_webots_server/README.md) find the native
Webots installation, prepare the host directory and start the Python server.
For Jazzy external, the launchers can be called without arguments. If you set
`WEBOTS_SHARED_HOST_DIR`, use the same value in Compose and the host launcher.
You can also pass the same optional root `env.*` profile to both commands
with `--env-file`.

## Windows

The Windows workflow mirrors the macOS one:

- native Windows Webots runs on the host
- the Linux Docker container runs ROS 2 and `webots_ros2`
- the repository-local `local_simulation_server.py` bridges the two
- the shared folder is still described with `WEBOTS_SHARED_FOLDER`, but the image now patches `webots_ros2_driver` so Windows drive-letter paths such as `C:\...` remain parseable
- if Python is missing, the shared [Windows launcher](../local_webots_server/run_webots_host.cmd) can offer to install the official Python Install Manager

Recommended prerequisites on Windows:

- Docker Desktop with Linux containers enabled
- Webots installed in its default location (`C:\Program Files\Webots`) or `WEBOTS_HOME` set explicitly
- no preinstalled Python is strictly required if you accept the helper's installation prompt, but outbound internet access is needed for that path
- no special PowerShell execution-policy setup is needed when starting through `run_webots_host.cmd`
- a host directory shared with Docker Desktop for the Webots exchange folder

## Linux

Placeholder section for future documentation.

For now, the Linux workflow documented here is mainly the `bundled` `amd64` mode. More explicit documentation for a possible Linux `external` mode can be added later if needed.

## Known Limitations

- the `embedded` image only exists on `amd64`
- `external` mode is currently validated mainly on macOS; the Windows helper and compose flow still need end-to-end validation on a real Windows machine
- Linux `external` documentation still needs to be completed
- the `webots_launcher` patch follows repository-specific logic and will need review if the upstream package changes significantly
