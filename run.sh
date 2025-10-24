#!/bin/bash

# DECA Docker Quick Start Script

echo "==================================="
echo "DECA Docker Setup"
echo "==================================="

# Check if docker is installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if nvidia-smi is available
if ! command -v nvidia-smi &> /dev/null; then
    echo "Error: NVIDIA drivers not found. Please install NVIDIA drivers."
    exit 1
fi

# Check if nvidia-container-toolkit is installed
if ! docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi &> /dev/null; then
    echo "Error: NVIDIA Container Toolkit not properly configured."
    echo "Please run: sudo apt-get install -y nvidia-container-toolkit"
    exit 1
fi

# Create required directories
echo "Creating required directories..."
mkdir -p data TestSamples/examples results input_images

# Check if models exist
if [ ! -f "data/deca_model.tar" ] || [ ! -f "data/generic_model.pkl" ]; then
    echo "Warning: Pre-trained models not found in ./data/"
    echo "Please download models from: https://github.com/yfeng95/DECA#prepare-data"
    echo ""
    read -p "Do you want to continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Build image if not exists
if [[ "$(docker images -q deca:latest 2> /dev/null)" == "" ]]; then
    echo "Building DECA Docker image (this may take 10-20 minutes)..."
    docker-compose build
else
    echo "DECA image already exists. Skipping build."
fi

# Start container
echo "Starting DECA container..."
docker-compose up -d

echo ""
echo "==================================="
echo "DECA Container is running!"
echo "==================================="
echo ""
echo "To access the container:"
echo "  docker exec -it deca-container bash"
echo ""
echo "To test GPU:"
echo "  docker exec -it deca-container python3 -c \"import torch; print('CUDA:', torch.cuda.is_available())\""
echo ""
echo "To stop:"
echo "  docker-compose down"
echo ""
