FROM ubuntu:20.04

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    libboost-all-dev \
    libxml2-dev \
    libssl-dev \
    liblua5.2-dev \
    libgmp3-dev \
    libmysqlclient-dev \
    libboost-system-dev \
    libboost-iostreams-dev \
    libboost-filesystem-dev \
    libboost-thread-dev \
    libboost-regex-dev \
    libboost-date-time-dev \
    libpugixml-dev \
    libcrypto++-dev \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Create tibia user
RUN useradd -m -s /bin/bash tibia

# Set working directory
WORKDIR /home/tibia

# Copy pre-compiled TFS binary (will be added later)
# Or compile from source in the image

# Clone and compile TFS 1.2
RUN git clone https://github.com/otland/forgottenserver.git tfs-source && \
    cd tfs-source && \
    git checkout 1.2 && \
    mkdir build && \
    cd build && \
    cmake .. && \
    make -j$(nproc) && \
    cp tfs /home/tibia/server/ || true

# Create necessary directories
RUN mkdir -p /home/tibia/server/data

# Switch to tibia user
USER tibia

EXPOSE 7171 7172

CMD ["/home/tibia/server/tfs"]