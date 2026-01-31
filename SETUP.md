# First Time Setup

Quick guide for setting up this project from scratch.

## Prerequisites

- AMD Phoenix v1 APU (gfx1103 / Radeon 780M)
- Docker and Docker Compose installed
- Your user in `render` and `video` groups

## Quick Setup

### 1. Start Services

```bash
docker compose up -d
```

Wait ~10 seconds for services to start.

### 2. Pull Base Models

```bash
# Required base models for custom 64k versions
docker exec ollama-rocm ollama pull llama3.2:3b
docker exec ollama-rocm ollama pull qwen2.5-coder:3b

# Optional: fast testing model
docker exec ollama-rocm ollama pull qwen2.5:0.5b
```

This will take 5-10 minutes depending on your internet speed.

### 3. Create Custom 64k Context Models

The repository includes Modelfiles to create optimized models with 64k context:

```bash
# Create llama3.2:3b-code (64k context)
docker exec -i ollama-rocm sh -c 'cat > /tmp/Modelfile && ollama create llama3.2:3b-code -f /tmp/Modelfile' < Modelfile.llama

# Create qwen2.5-coder:3b-code (64k context)
docker exec -i ollama-rocm sh -c 'cat > /tmp/Modelfile && ollama create qwen2.5-coder:3b-code -f /tmp/Modelfile' < Modelfile.qwen
```

This takes ~10-20 seconds each.

### 4. Verify Setup

```bash
# List all models
docker exec ollama-rocm ollama list

# Should show:
# - llama3.2:3b
# - llama3.2:3b-code
# - qwen2.5-coder:3b
# - qwen2.5-coder:3b-code
# - qwen2.5:0.5b (if you pulled it)
```

### 5. Test GPU Acceleration

```bash
# Test fastest model (should show GPU offloading)
docker exec ollama-rocm ollama run qwen2.5:0.5b "Say hello"

# Check GPU offloading
docker logs ollama-rocm 2>&1 | grep "layers.offload" | tail -3
```

You should see `layers.offload=13` or similar for qwen2.5:0.5b.

### 6. Access Services

- **Open WebUI**: http://localhost:3000
  - Create admin account on first visit
  - Select a model and start chatting

- **OpenCode** (optional):
  ```bash
  npm install -g @opencode/cli
  ollama launch opencode
  ```

## What the Modelfiles Do

### Modelfile.llama
```dockerfile
FROM llama3.2:3b
PARAMETER num_ctx 65536      # 64k context window
PARAMETER temperature 0.7    # Slightly creative
```

Creates `llama3.2:3b-code` with 64k context for better code understanding.

### Modelfile.qwen
```dockerfile
FROM qwen2.5-coder:3b
PARAMETER num_ctx 65536      # 64k context window
PARAMETER temperature 0.7    # Slightly creative
```

Creates `qwen2.5-coder:3b-code` with 64k context - **recommended for coding**.

## Troubleshooting Setup

### Group Permissions

If containers fail to start:

```bash
# Check your groups
groups

# Add yourself to required groups if missing
sudo usermod -aG render,video $USER

# Logout and login for changes to take effect
```

### Group ID Mismatch

If you get group errors:

```bash
# Find your system's group IDs
getent group render video

# Update docker-compose.yml group_add with YOUR GIDs
```

### GPU Not Detected

```bash
# Check devices exist
ls -la /dev/kfd /dev/dri

# Verify HSA override in container
docker inspect ollama-rocm | grep HSA_OVERRIDE_GFX_VERSION
# Should show: "HSA_OVERRIDE_GFX_VERSION=11.0.0"
```

### Base Models Won't Pull

```bash
# Check container is running
docker ps | grep ollama-rocm

# Check logs for errors
docker logs ollama-rocm

# Restart if needed
docker compose restart ollama
```

### Custom Models Fail to Create

**Problem**: `Error: no Modelfile or safetensors files found`

**Solution**: Make sure base model is pulled first:
```bash
# Pull base model
docker exec ollama-rocm ollama pull llama3.2:3b

# Then create custom version
docker exec -i ollama-rocm sh -c 'cat > /tmp/Modelfile && ollama create llama3.2:3b-code -f /tmp/Modelfile' < Modelfile.llama
```

## Complete Setup Script

For automated setup, you can use:

```bash
#!/bin/bash
set -e

echo "Starting services..."
docker compose up -d
sleep 10

echo "Pulling base models..."
docker exec ollama-rocm ollama pull llama3.2:3b
docker exec ollama-rocm ollama pull qwen2.5-coder:3b
docker exec ollama-rocm ollama pull qwen2.5:0.5b

echo "Creating 64k context models..."
docker exec -i ollama-rocm sh -c 'cat > /tmp/Modelfile && ollama create llama3.2:3b-code -f /tmp/Modelfile' < Modelfile.llama
docker exec -i ollama-rocm sh -c 'cat > /tmp/Modelfile && ollama create qwen2.5-coder:3b-code -f /tmp/Modelfile' < Modelfile.qwen

echo "Verifying setup..."
docker exec ollama-rocm ollama list

echo "Testing GPU..."
docker logs ollama-rocm 2>&1 | grep "compute=" | tail -1

echo ""
echo "Setup complete! Access services at:"
echo "  - Open WebUI: http://localhost:3000"
echo "  - Ollama API: http://localhost:11434"
```

Save as `setup.sh`, then:
```bash
chmod +x setup.sh
./setup.sh
```

## Disk Space Requirements

- Base models: ~4 GB
- Custom models: ~4 GB (references base models, minimal extra space)
- Total: ~8-10 GB with overhead

## What's Created

After setup, you'll have:

| Model | Size | Context | Source |
|-------|------|---------|--------|
| llama3.2:3b | 2.0 GB | 2k | Pulled from Ollama |
| llama3.2:3b-code | 2.0 GB | **64k** | Created from Modelfile.llama |
| qwen2.5-coder:3b | 1.9 GB | 2k | Pulled from Ollama |
| qwen2.5-coder:3b-code | 1.9 GB | **64k** | Created from Modelfile.qwen |
| qwen2.5:0.5b | 397 MB | 2k | Pulled from Ollama |

The `-code` versions have 64k context window for better understanding of large codebases.

## Next Steps

1. ✅ Read [README.md](README.md) for overview
2. ✅ Try Open WebUI at http://localhost:3000
3. ✅ Read [docs/MODELS.md](docs/MODELS.md) for model comparison
4. ✅ Read [docs/SERVICES.md](docs/SERVICES.md) for OpenCode setup
5. ✅ Read [docs/GUIDE.md](docs/GUIDE.md) for optimization tips

## Summary

The Modelfiles in this repository let you create optimized versions of the base models with 64k context windows, which are much better for coding tasks with OpenCode. Without these, the base models only have 2k context and won't understand large codebases well.

---

**Estimated Setup Time**: 15-20 minutes (mostly downloading models)
