# DECA Docker - Quick Start Guide

## 🚀 How to Use DECA

This guide shows you how to use DECA to convert face images into 3D models for Blender.

---

## Starting the Docker Container

### 1. Navigate to the project directory
```bash
cd /home/rattin99/Documents/deca-docker
```

### 2. Start the container
```bash
docker-compose up -d
```

### 3. Verify it's running
```bash
docker-compose ps
```

You should see:
```
Name                   Command               State                    Ports
--------------------------------------------------------------------------------------------------
deca-container   /opt/nvidia/nvidia_entrypo ...   Up      0.0.0.0:6006->6006/tcp,:::6006->6006/tcp
```

---

## Adding Your Images

### Important: File Format Requirements
- **Supported formats**: `.jpg`, `.png`, `.bmp` (lowercase extensions only!)
- **NOT supported**: `.JPG`, `.JPEG`, `.jpeg` (uppercase or wrong extension)
- **Image content**: Must contain a visible human face (frontal or near-frontal works best)

### Add images to the input folder

**On your host machine:**
```bash
# Copy images to the input folder
cp /path/to/your/image.jpg /home/rattin99/Documents/deca-docker/TestSamples/examples/

# If your images have wrong extensions, rename them:
cd /home/rattin99/Documents/deca-docker/TestSamples/examples/
mv myimage.JPG myimage.jpg
mv myimage.jpeg myimage.jpg
```

**Example:**
```bash
cp ~/Pictures/selfie.jpg /home/rattin99/Documents/deca-docker/TestSamples/examples/
```

---

## Running DECA

### 1. Enter the container
```bash
docker exec -it deca-container bash
```

You'll see the prompt change to:
```
root@[container-id]:/app/DECA#
```

### 2. Run DECA reconstruction
```bash
python3 demos/demo_reconstruct.py -i TestSamples/examples --saveDepth True --saveObj True
```

**What this does:**
- Detects faces in all images in `TestSamples/examples/`
- Reconstructs 3D face models
- Generates depth maps
- Exports `.obj` files for Blender

**Processing time:**
- ~1-2 seconds per image on RTX 3050
- You'll see progress: `1it [00:01, 1.23s/it]`

### 3. Check results

Results are saved to:
```
TestSamples/examples/results/
```

**On your host machine:**
```bash
cd /home/rattin99/Documents/deca-docker/TestSamples/examples/results/
ls -l
```

---

## Output Files Explained

For each input image (e.g., `myface.jpg`), DECA generates:

| File | Description | Use in Blender |
|------|-------------|----------------|
| `myface_shape.jpg` | 3D shape visualization | Preview |
| `myface_detail.jpg` | Detailed geometry | Preview |
| `myface_depth.png` | Depth map | Displacement map |
| `myface.obj` | **3D mesh file** | **Import this** |
| `myface.mtl` | Material file | Textures |
| `myface_albedo.png` | Texture map | UV texture |

---

## Importing to Blender

### 1. Open Blender

### 2. Import OBJ file
- Go to: **File > Import > Wavefront (.obj)**
- Navigate to: `/home/rattin99/Documents/deca-docker/TestSamples/examples/results/`
- Select your `.obj` file (e.g., `myface.obj`)
- Click **Import**

### 3. Apply texture (optional)
- Select the imported model
- Go to **Shading** workspace
- Add the `_albedo.png` texture to the material

---

## Common Commands

### Start container
```bash
cd /home/rattin99/Documents/deca-docker
docker-compose up -d
```

### Stop container
```bash
docker-compose down
```

### Restart container
```bash
docker-compose restart
```

### Enter container
```bash
docker exec -it deca-container bash
```

### Exit container
```bash
exit
```

### Check container status
```bash
docker-compose ps
```

### View container logs
```bash
docker-compose logs -f
```

---

## Complete Workflow Example

```bash
# 1. Start the container
cd /home/rattin99/Documents/deca-docker
docker-compose up -d

# 2. Add your image (on host machine)
cp ~/Pictures/myface.jpg TestSamples/examples/

# 3. Enter container
docker exec -it deca-container bash

# 4. Run DECA (inside container)
python3 demos/demo_reconstruct.py -i TestSamples/examples --saveDepth True --saveObj True

# 5. Exit container
exit

# 6. View results (on host machine)
cd TestSamples/examples/results/
ls -l
# You'll see: myface.obj, myface_albedo.png, etc.

# 7. Import myface.obj into Blender
```

---

## Processing Multiple Images

Just put all your images in the examples folder:

```bash
# Add multiple images
cp ~/Pictures/*.jpg /home/rattin99/Documents/deca-docker/TestSamples/examples/

# Process all at once
docker exec -it deca-container bash
python3 demos/demo_reconstruct.py -i TestSamples/examples --saveDepth True --saveObj True
```

DECA will process them all sequentially and save results for each.

---

## Troubleshooting

### "0it" - No images processed

**Cause:** Wrong file extension or no detectable face

**Solution:**
```bash
# Rename files to lowercase .jpg
cd TestSamples/examples/
mv IMG_1234.JPG img_1234.jpg
mv photo.JPEG photo.jpg
```

### "No face detected"

**Cause:** Face detector can't find a face in the image

**Solutions:**
- Make sure the image contains a visible human face
- Use frontal or near-frontal face photos
- Ensure face is not too small or occluded
- Check image is not corrupted

### Container not running

```bash
docker-compose ps
# If not running:
docker-compose up -d
```

### GPU not working

```bash
# Test GPU access
docker exec deca-container nvidia-smi
# Should show your RTX 3050
```

### Results folder is empty

Check you renamed files to lowercase `.jpg`:
```bash
docker exec deca-container ls -l /app/DECA/TestSamples/examples/
# All files should be .jpg, .png, or .bmp (lowercase)
```

---

## Tips for Best Results

1. **Use high-quality images**: Clear, well-lit, frontal face photos work best
2. **Proper file naming**: Always use lowercase extensions (`.jpg` not `.JPG`)
3. **One face per image**: DECA works best with single-person portraits
4. **Resolution**: Any resolution works, but 512x512 to 2048x2048 is optimal
5. **Batch processing**: Process multiple images at once for efficiency

---

## Cleanup

### Remove old results
```bash
rm -rf /home/rattin99/Documents/deca-docker/TestSamples/examples/results/*
```

### Remove old input images
```bash
rm /home/rattin99/Documents/deca-docker/TestSamples/examples/*.jpg
```

---

## Quick Reference Card

```
┌─────────────────────────────────────────────────────────┐
│ DECA Quick Commands                                     │
├─────────────────────────────────────────────────────────┤
│ Start:    docker-compose up -d                          │
│ Stop:     docker-compose down                           │
│ Enter:    docker exec -it deca-container bash           │
│ Run DECA: python3 demos/demo_reconstruct.py \          │
│           -i TestSamples/examples \                     │
│           --saveDepth True --saveObj True               │
│ Results:  TestSamples/examples/results/                 │
└─────────────────────────────────────────────────────────┘
```

---

## Support

- **Full Setup Guide**: See `SETUP_GUIDE.md`
- **README**: See `README.md`
- **DECA Documentation**: https://github.com/yfeng95/DECA

---

**Created:** 2025-10-25
**For:** NVIDIA RTX 3050
**Docker Image:** deca:latest
