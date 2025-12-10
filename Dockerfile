FROM osrf/ros:noetic-desktop-full

ENV DEBIAN_FRONTEND=noninteractive

RUN sed -i 's|http://archive.ubuntu.com|https://mirrors.ustc.edu.cn|g' /etc/apt/sources.list && \
    sed -i 's|http://security.ubuntu.com|https://mirrors.ustc.edu.cn|g' /etc/apt/sources.list && \
    rm -f /etc/apt/sources.list.d/ros1-snapshots.list && \
    apt-get update && \
    apt-get install -y curl gnupg2 && \
    curl -s https://raw.githubusercontent.com/ros/rosdistro/master/ros.asc | apt-key add - || \
    apt-key adv --keyserver 'hkp://keyserver.ubuntu.com:80' --recv-key C1CF6E31E6BADE8868B172B4F42ED6FBAB17C654 && \
    sh -c 'echo "deb [arch=amd64] https://mirrors.ustc.edu.cn/ros/ubuntu focal main" > /etc/apt/sources.list.d/ros-latest.list'

RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-noetic-joint-state-publisher-gui \
    ros-noetic-robot-state-publisher \
    ros-noetic-xacro \
    ros-noetic-pcl-ros \
    ros-noetic-image-transport \
    ros-noetic-camera-info-manager \
    ros-noetic-gazebo-ros \
    ros-noetic-gazebo-ros-control \
    ros-noetic-gazebo-ros-pkgs \
    ros-noetic-ros-control \
    ros-noetic-ros-controllers \
    ros-noetic-pybind11-catkin \
    ros-noetic-rqt-multiplot \
    ros-noetic-grid-map-msgs \
    libglpk-dev \
    python3-catkin-tools \
    python3-pip \
    doxygen \
    git \
    build-essential \
    ca-certificates \
    wget \
    ninja-build \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install cmake==3.24.1.1 -i https://pypi.tuna.tsinghua.edu.cn/simple

WORKDIR /tmp
RUN wget https://gitlab.com/libeigen/eigen/-/archive/3.4.0/eigen-3.4.0.tar.gz && \
    tar xzf eigen-3.4.0.tar.gz && \
    cd eigen-3.4.0 && \
    mkdir build && cd build && \
    cmake .. && make install && \
    cd /tmp && rm -rf eigen-3.4.0 eigen-3.4.0.tar.gz

WORKDIR /tmp

RUN git clone https://github.com/strasdat/Sophus.git && \
    git clone https://github.com/fmtlib/fmt.git && \
    cd fmt && git checkout 8.1.1 && cd .. && \
    git clone https://github.com/gabime/spdlog.git && \
    cd spdlog && git checkout v1.10.0



RUN cd /tmp/Sophus && \
    mkdir build && cd build && \
    cmake .. -G Ninja -DBUILD_SOPHUS_TESTS=OFF && \
    ninja install



RUN cd /tmp/fmt && \
    mkdir build && cd build && \
    cmake -G Ninja -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DFMT_TEST=OFF.. && \
    ninja -j4 && ninja install


RUN cd /tmp/spdlog && \
    mkdir build && cd build && \
    cmake -G Ninja -DCMAKE_POSITION_INDEPENDENT_CODE=ON .. && \
    ninja -j4 && ninja install


RUN rm -rf /tmp/Sophus /tmp/fmt /tmp/spdlog


WORKDIR /catkin_ws
COPY . /catkin_ws/src/sentry_planning


RUN /bin/bash -c "source /opt/ros/noetic/setup.bash && \
    catkin_make -j2 -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCATKIN_WHITELIST_PACKAGES='sentry_msgs;ocs2_msgs' && \
    catkin_make -j2 -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCATKIN_WHITELIST_PACKAGES='trajectory_generation' && \
    catkin_make -j2 -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCATKIN_WHITELIST_PACKAGES=''"

# 设置环境
RUN echo "source /opt/ros/noetic/setup.bash" >> ~/.bashrc && \
    echo "source /catkin_ws/devel/setup.bash" >> ~/.bashrc

ENV CMAKE_PREFIX_PATH=/opt/ros/noetic
ENV ROS_PACKAGE_PATH=/opt/ros/noetic/share
ENV PYTHONPATH=/opt/ros/noetic/lib/python3/dist-packages



CMD ["/bin/bash"]