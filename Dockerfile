# DECA Docker Image for NVIDIA RTX 3050
# Based on CUDA 11.8 with cuDNN for PyTorch compatibility

FROM nvidia/cuda:11.8.0-cudnn8-runtime-ubuntu22.04

# Prevent interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    python3.10 \
    python3-pip \
    python3-dev \
    git \
    wget \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# Upgrade pip
RUN pip3 install --upgrade pip setuptools wheel

# Install PyTorch with CUDA 11.8 support
RUN pip3 install torch==2.0.1 torchvision==0.15.2 --index-url https://download.pytorch.org/whl/cu118

# Install PyTorch3D (required for DECA)
RUN pip3 install fvcore iopath
RUN pip3 install --no-index --no-cache-dir pytorch3d -f https://dl.fbaipublicfiles.com/pytorch3d/packaging/wheels/py310_cu118_pyt201/download.html

# Clone DECA repository
RUN git clone https://github.com/yfeng95/DECA.git /app/DECA

# Set DECA as working directory
WORKDIR /app/DECA

# Install DECA dependencies
RUN pip3 install numpy==1.23.5 \
    scikit-image \
    scipy \
    opencv-python \
    chumpy \
    face-alignment \
    pyyaml \
    ninja \
    kornia==0.6.8 \
    yacs \
    tensorboard

# Create directories for models and results
RUN mkdir -p /app/DECA/data \
    && mkdir -p /app/DECA/TestSamples \
    && mkdir -p /app/DECA/results

# Set environment variables
ENV PYTHONPATH=/app/DECA:$PYTHONPATH
ENV CUDA_HOME=/usr/local/cuda

# Expose port for tensorboard (optional)
EXPOSE 6006

# Default command
CMD ["/bin/bash"]
