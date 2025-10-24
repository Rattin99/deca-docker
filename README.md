# DECA Docker Setup for NVIDIA RTX 3050

This Docker setup allows you to run DECA (Detailed Expression Capture and Animation) on your local machine with NVIDIA RTX 3050 GPU support.

## Prerequisites

1. **NVIDIA Driver**: Ensure you have NVIDIA drivers installed (compatible with RTX 3050)
   ```bash
   nvidia-smi  # Should display your GPU info
   ```

2. **Docker**: Install Docker Engine
   ```bash
   sudo apt-get update
   sudo apt-get install docker.io
   sudo systemctl start docker
   sudo systemctl enable docker
   ```

3. **NVIDIA Container Toolkit**: Required for GPU access in Docker
   ```bash
   distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
   curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
   curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
       sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
       sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
   sudo apt-get update
   sudo apt-get install -y nvidia-container-toolkit
   sudo systemctl restart docker
   ```

4. **Docker Compose**: Install Docker Compose
   ```bash
   sudo apt-get install docker-compose
   ```

## Setup Instructions

### 1. Create Required Directories

```bash
mkdir -p data TestSamples results input_images
```

### 2. Download DECA Pre-trained Models

You need to download the pre-trained models before running DECA:

1. Visit: https://github.com/yfeng95/DECA#prepare-data
2. Download the required models:
   - `deca_model.tar` (main DECA model)
   - `generic_model.pkl` (FLAME model)
3. Extract and place them in the `./data` directory:
   ```
   data/
   ├── deca_model.tar
   └── generic_model.pkl
   ```

### 3. Build the Docker Image

```bash
sudo docker-compose build
```

This will take 10-20 minutes as it downloads CUDA base image, PyTorch, PyTorch3D, and installs all dependencies.

### 4. Start the Container

```bash
sudo docker-compose up -d
```

### 5. Access the Container

```bash
sudo docker exec -it deca-container bash
```

## Usage

### Test GPU Access

Once inside the container:
```bash
python3 -c "import torch; print(f'CUDA available: {torch.cuda.is_available()}'); print(f'GPU: {torch.cuda.get_device_name(0)}')"
```

You should see:
```
CUDA available: True
GPU: NVIDIA GeForce RTX 3050
```

### Run Reconstruction Demo

1. Place your test images in `./TestSamples/examples/` (on host machine)

2. Inside the container, run:
```bash
python demos/demo_reconstruct.py -i TestSamples/examples --saveDepth True --saveObj True
```

Results will be saved to `./results/` directory (accessible on host machine).

### Run Expression Transfer

```bash
python demos/demo_transfer.py
```

### Run Teaser Demo

```bash
python demos/demo_teaser.py
```

## Directory Structure

```
deca-docker/
├── Dockerfile              # Docker image definition
├── docker-compose.yml      # Container orchestration
├── README.md              # This file
├── data/                  # Pre-trained models (you need to download)
├── TestSamples/           # Input test images
├── results/               # Output results
└── input_images/          # Your custom input images
```

## Troubleshooting

### GPU Not Detected

Check if NVIDIA runtime is working:
```bash
sudo docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi
```

### Permission Denied

Add your user to docker group:
```bash
sudo usermod -aG docker $USER
newgrp docker
```

### Out of Memory

Reduce batch size or image resolution in the config files.

### Container Won't Start

Check logs:
```bash
sudo docker-compose logs
```

## Useful Commands

```bash
# Stop container
sudo docker-compose down

# Restart container
sudo docker-compose restart

# View logs
sudo docker-compose logs -f

# Remove everything and rebuild
sudo docker-compose down
sudo docker-compose build --no-cache
sudo docker-compose up -d
```

## Model Downloads

Models need to be downloaded separately due to license requirements:

1. **DECA Model**: https://drive.google.com/file/d/1rp8kdyLPvErw2dTmqtjISRVvQLj6Vzq3/view
2. **FLAME Model**: Download from the FLAME website after agreeing to terms

Place downloaded models in `./data/` directory.

## Performance Notes

- RTX 3050 has 8GB VRAM, suitable for single image processing
- For batch processing, monitor GPU memory usage
- Processing time: ~1-2 seconds per image for reconstruction

## License

DECA is for non-commercial research purposes only. See original repository for license details.

## References

- Original DECA Repository: https://github.com/yfeng95/DECA
- Paper: "Learning an Animatable Detailed 3D Face Model from In-The-Wild Images" (SIGGRAPH 2021)
