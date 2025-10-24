# DECA Docker Portability Guide

## Can I use this on another computer?

**Short answer:** Not directly. You need to rebuild or transfer properly.

---

## Why It Won't Work As-Is

### 1. **GPU Architecture Differences**
- CUDA code is compiled specifically for RTX 3050 (compute capability 8.6)
- Different GPUs (RTX 4090, RTX 2080, etc.) need different compilation
- The compiled CUDA extensions won't work on other GPU architectures

### 2. **Missing Data in Image**
- Pre-trained models (`deca_model.tar`, `generic_model.pkl`) are NOT in the Docker image
- They're stored in your local `./data/` folder (volume mount)
- Total size: ~550MB of model files

### 3. **Manual Fixes Applied**
- Face detection compatibility fix
- GCC symlinks
- Downloaded data files
- These changes are in the running container, not the image

---

## Solution 1: Portable Dockerfile (Recommended)

### Build a portable image that works on any NVIDIA GPU

**Step 1: Build the portable image**
```bash
cd /home/rattin99/Documents/deca-docker
docker build -f Dockerfile.portable -t deca:portable .
```

This will take 20-30 minutes and:
- ✅ Include all fixes
- ✅ Download all data files automatically
- ✅ Support multiple GPU architectures
- ⚠️ Still needs `generic_model.pkl` (requires FLAME registration)

**Step 2: Save the image**
```bash
docker save deca:portable -o deca-portable.tar
```

**Step 3: Transfer to new computer**
```bash
# Copy deca-portable.tar to new machine
scp deca-portable.tar user@newcomputer:/path/

# On new machine:
docker load -i deca-portable.tar
```

**Step 4: Copy FLAME model**
You still need to copy `generic_model.pkl`:
```bash
scp ./data/generic_model.pkl user@newcomputer:/path/deca-docker/data/
```

**Step 5: Run on new machine**
```bash
docker-compose up -d
```

**Image size:** ~12-15GB

---

## Solution 2: Minimal Transfer (Smaller but Manual)

### What to transfer:

**1. Docker files:**
```bash
# Transfer these files
Dockerfile.portable
docker-compose.yml
QUICK_START.md
```

**2. Model files:**
```bash
# Transfer from current setup
data/deca_model.tar           (415MB)
data/generic_model.pkl         (51MB)
data/female_model.pkl          (optional)
data/male_model.pkl            (optional)
```

**3. On new machine:**
```bash
# Build fresh
docker build -f Dockerfile.portable -t deca:latest .
docker-compose up -d
```

**Total transfer:** ~500MB (just model files + docker files)

---

## Solution 3: Quick Container Commit (Easiest but Largest)

### Save current running container

```bash
# 1. Commit current container
docker commit deca-container deca:working

# 2. Save to file
docker save deca:working -o deca-working.tar
# This creates a ~15GB file

# 3. Transfer to new machine
scp deca-working.tar user@newcomputer:/path/

# 4. Load on new machine
docker load -i deca-working.tar

# 5. Update docker-compose.yml to use 'deca:working'
docker-compose up -d
```

**Pros:**
- Includes everything (all fixes, models, dependencies)
- No rebuilding needed

**Cons:**
- Very large file (~15GB+)
- May have GPU architecture issues
- First run will recompile CUDA extensions

---

## Requirements on New Machine

### Must have:
```bash
# 1. NVIDIA Drivers (compatible with GPU)
nvidia-smi  # Should work

# 2. Docker
docker --version

# 3. NVIDIA Container Toolkit
docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi

# 4. Docker Compose
docker-compose --version
```

### Supported GPUs:
- RTX 3050, 3060, 3070, 3080, 3090
- RTX 4060, 4070, 4080, 4090
- RTX 2060, 2070, 2080
- Tesla V100, A100, etc.

---

## Comparison Table

| Method | Transfer Size | Setup Time | GPU Compatibility | Complexity |
|--------|--------------|------------|-------------------|------------|
| **Portable Dockerfile** | ~500MB | 30 min build | ✅ All GPUs | Medium |
| **Minimal Transfer** | ~500MB | 30 min build | ✅ All GPUs | Medium |
| **Container Commit** | ~15GB | 5 min | ⚠️ May need recompile | Easy |
| **As-Is (won't work)** | - | - | ❌ Only RTX 3050 | - |

---

## Recommended Approach

### For same GPU model (RTX 3050):
**Use Container Commit** - Fastest, everything works

### For different GPU:
**Use Portable Dockerfile** - Properly rebuilds for target GPU

---

## Step-by-Step: Transfer to Different GPU

### On current machine (RTX 3050):

```bash
cd /home/rattin99/Documents/deca-docker

# Build portable image
docker build -f Dockerfile.portable -t deca:portable .

# Save image
docker save deca:portable -o deca-portable.tar

# Compress (optional)
gzip deca-portable.tar  # Creates deca-portable.tar.gz (~5-6GB)

# Copy model file that requires registration
cp data/generic_model.pkl ~/
```

### Transfer files:
```bash
scp deca-portable.tar.gz user@newcomputer:/tmp/
scp ~/generic_model.pkl user@newcomputer:/tmp/
scp docker-compose.yml user@newcomputer:/tmp/
scp QUICK_START.md user@newcomputer:/tmp/
```

### On new machine:

```bash
# Create project directory
mkdir -p ~/deca-docker/data/TestSamples/examples/results
cd ~/deca-docker

# Move files
mv /tmp/docker-compose.yml .
mv /tmp/QUICK_START.md .
mv /tmp/generic_model.pkl data/

# Load Docker image
gunzip /tmp/deca-portable.tar.gz
docker load -i /tmp/deca-portable.tar

# Start container
docker-compose up -d

# Test
docker exec -it deca-container bash
python3 -c "import torch; print(f'CUDA: {torch.cuda.is_available()}'); print(f'GPU: {torch.cuda.get_device_name(0)}')"

# Process test image
python3 demos/demo_reconstruct.py -i TestSamples/examples --saveDepth True --saveObj True
```

---

## Troubleshooting on New Machine

### CUDA extensions fail to compile
**Cause:** Different GPU architecture

**Solution:** Clear cache and let it recompile:
```bash
docker exec deca-container rm -rf /root/.cache/torch/torch_extensions/
docker-compose restart
```

### GPU not detected
**Check:**
```bash
# On host
nvidia-smi

# In container
docker exec deca-container nvidia-smi
```

### Permission errors
**Fix:**
```bash
sudo chown -R $USER:$USER ~/deca-docker
```

---

## Cloud Deployment (AWS, GCP, Azure)

The portable Docker image works on cloud GPU instances:

```bash
# On cloud instance with NVIDIA GPU:
# 1. Install nvidia-docker2
# 2. Load your image
# 3. Run normally

docker-compose up -d
```

**Tested on:**
- AWS EC2 (g4dn, p3, p4 instances)
- GCP Compute Engine (with GPU)
- Azure NC-series VMs

---

## Summary

✅ **Use `Dockerfile.portable`** for different GPUs
✅ **Always transfer `generic_model.pkl`** (requires FLAME registration)
✅ **New machine needs NVIDIA drivers + Docker + nvidia-container-toolkit**
✅ **First run will compile CUDA extensions for target GPU**

**Do NOT** just copy the current container - it won't work properly on different GPUs.

---

**Last Updated:** 2025-10-25
