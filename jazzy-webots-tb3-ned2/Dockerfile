ARG BASE_IMAGE=sylvarg/ros2-desktop-vnc:jazzy-webots-tb3
FROM ${BASE_IMAGE}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
USER root

ENV NED2_WS=/opt/ned2_ws

# Niryo provides the ROS 2 bridge, robot description and MoveIt 2 configuration.
# Build these once in the image; lab code and Webots worlds live in ~/ros2_ws.
ARG NED2_DRIVER_REF=27d8345d8858769975956186947c1194d0b084b2
RUN apt-get update -q && \
    apt-get install -y --no-install-recommends \
        ros-${ROS_DISTRO}-moveit ros-${ROS_DISTRO}-moveit-py \
        ros-${ROS_DISTRO}-joint-trajectory-controller && \
    install -d "${NED2_WS}/src/ned-ros2-driver" && \
    git -C "${NED2_WS}/src/ned-ros2-driver" init -q && \
    git -C "${NED2_WS}/src/ned-ros2-driver" fetch --depth 1 \
        https://github.com/NiryoRobotics/ned-ros2-driver.git "${NED2_DRIVER_REF}" && \
    git -C "${NED2_WS}/src/ned-ros2-driver" checkout -q --detach FETCH_HEAD && \
    python3 -m pip install --no-cache-dir --break-system-packages \
        -r "${NED2_WS}/src/ned-ros2-driver/requirements.txt" && \
    source "/opt/ros/${ROS_DISTRO}/setup.bash" && \
    cd "${NED2_WS}" && \
    COLCON_DEFAULTS_FILE=/dev/null colcon build --merge-install \
        --packages-up-to niryo_ned_ros2_driver niryo_ned2_moveit_config \
        --cmake-args -DBUILD_TESTING=OFF && \
    rm -rf build log src/ned-ros2-driver/.git /var/lib/apt/lists/* && \
    chmod -R a+rX "${NED2_WS}"

# MoveIt 2.12.4 unloads controller plugins before releasing their ROS objects.
# Build the narrowly scoped upstream fix against the exact installed version.
COPY ./config/moveit-shutdown/ /tmp/moveit-shutdown/
RUN set -ex; \
    test "$(dpkg-query -W -f='${Version}' "ros-${ROS_DISTRO}-moveit-ros-planning" | cut -d- -f1)" = 2.12.4; \
    cd /tmp/moveit-shutdown; \
    curl -fsSL https://raw.githubusercontent.com/moveit/moveit2/2.12.4/moveit_ros/planning/trajectory_execution_manager/src/trajectory_execution_manager.cpp -o trajectory_execution_manager.cpp; \
    echo '5f4509a42dd16fa7d26ee9620a76b4876c2144a5b5ed440aeec5885f59bac62d  trajectory_execution_manager.cpp' | sha256sum -c -; \
    patch --batch trajectory_execution_manager.cpp < trajectory_execution_manager.patch; \
    source "/opt/ros/${ROS_DISTRO}/setup.bash"; \
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release; \
    cmake --build build --parallel 2; \
    install -m 755 build/libmoveit_trajectory_execution_manager.so.2.12.4 \
        "/opt/ros/${ROS_DISTRO}/lib/libmoveit_trajectory_execution_manager.so.2.12.4"; \
    mv "/opt/ros/${ROS_DISTRO}/lib/moveit_ros_move_group/move_group" \
        "/opt/ros/${ROS_DISTRO}/lib/moveit_ros_move_group/move_group.bin"; \
    install -m 755 move_group "/opt/ros/${ROS_DISTRO}/lib/moveit_ros_move_group/move_group"; \
    rm -rf /tmp/moveit-shutdown

COPY --chmod=644 ./config/30-ned2.sh ${ROS_DESKTOP_VNC_DIR}/bashrc.d/30-ned2.sh

COPY --chmod=644 ./config/tb3_zenoh.json5 ${ROS_DESKTOP_VNC_DIR}/tb3_zenoh.json5

# Accept older TB3 parent tags and let the Ned2 shell overlay define zenoh.
RUN sed -i -e 's/ROBOT_IP/TB3_IP/g' -e '/^alias zenoh=/d' \
        "${ROS_DESKTOP_VNC_DIR}/bashrc.sh" /etc/skel/.bashrc /root/.bashrc && \
    for bashrc_path in /etc/skel/.bashrc /root/.bashrc; do \
        printf '\n# Adresse IP du Ned2 réel attribué à ce poste.\n# Modifier cette ligne puis recharger avec : sb\nexport NED2_IP=""\n' >> "$bashrc_path"; \
    done

COPY --chmod=644 ./background/wallpaper_tb3_ned2.png /usr/local/share/ros-desktop-vnc/background/wallpaper_tb3_ned2.png
COPY --chmod=644 ./config/91_ros2-desktop-vnc-ned2.gschema.override /usr/share/glib-2.0/schemas/91_ros2-desktop-vnc-ned2.gschema.override
RUN glib-compile-schemas /usr/share/glib-2.0/schemas
