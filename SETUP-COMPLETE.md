# Setup Complete! ✅

Your Ollama ROCm setup is working on your Phoenix v1 APU (gfx1103).

## What's Working

- ✅ **GPU Detected**: AMD Radeon gfx1103 (Phoenix v1)
- ✅ **ROCm Override**: `HSA_OVERRIDE_GFX_VERSION=11.0.0` is active
- ✅ **Docker Container**: Running successfully
- ✅ **Model Downloaded**: llama3.2:1b (1.3 GB)
- ✅ **Inference Working**: Successfully generated text

## Current Status

**VRAM Limitation**: Your Phoenix v1 iGPU has ~1.2 GiB available VRAM (shared system RAM), which is limiting GPU acceleration for most models. The llama3.2:1b model needs 1.7 GiB, so it's running on CPU.

**Performance**: ~32 tokens/sec on CPU (which is still decent!)

## Getting GPU Acceleration

To use the GPU, you need smaller models or to force partial offloading:

### Option 1: Use Tiny Models

These models fit entirely in your VRAM:

```bash
# 0.5B parameter models that will fit in GPU
docker exec ollama-rocm ollama pull qwen2.5:0.5b
docker exec ollama-rocm ollama run qwen2.5:0.5b "Hello!"
```

### Option 2: Force Partial GPU Layers

Force some layers to GPU even if they don't all fit:

```bash
# Run with specific number of GPU layers
docker exec ollama-rocm ollama run llama3.2:1b --gpu-layers 8 "Write a haiku"
```

Start with 4-8 layers and increase until you run out of VRAM.

### Option 3: Increase Available VRAM (BIOS)

If your laptop BIOS allows it, allocate more system RAM to the iGPU:
- Boot into BIOS/UEFI
- Look for "UMA Frame Buffer Size" or "iGPU Memory"
- Increase from default (often 512MB) to 2GB or 4GB
- This will give your GPU more VRAM for models

## Recommended Workflow

For best results with Phoenix v1:

1. **For speed**: Use tiny models (0.5B-1B parameters)
2. **For quality**: Use CPU mode with 3B-7B models (slower but works)
3. **For balance**: Use quantized models with partial GPU offloading

```bash
# Example: Efficient 3B model
docker exec ollama-rocm ollama pull llama3.2:3b-q4_0
docker exec ollama-rocm ollama run llama3.2:3b-q4_0 --gpu-layers 4 "Your prompt here"
```

## Quick Commands

```bash
# Start Ollama
docker compose up -d

# Stop Ollama
docker compose down

# View logs
docker logs ollama-rocm -f

# List models
docker exec ollama-rocm ollama list

# Remove a model
docker exec ollama-rocm ollama rm llama3.2:1b

# API endpoint
curl http://localhost:11434/api/generate -d '{
  "model": "llama3.2:1b",
  "prompt": "Why is the sky blue?",
  "stream": false
}'
```

## What to Try Next

1. **Install a tiny model that fits in GPU**:
   ```bash
   docker exec ollama-rocm ollama pull qwen2.5:0.5b
   docker logs ollama-rocm | grep "layers.offload"  # Should show >0 layers
   ```

2. **Add Open WebUI** (see README.md for config)

3. **Check BIOS** for iGPU memory allocation settings

## Notes

- The `HSA_OVERRIDE_GFX_VERSION=11.0.0` workaround is working perfectly
- Your Phoenix v1 APU is not officially supported by ROCm, but the community workaround works
- Performance is limited by shared memory bandwidth, not the GPU itself
- For production use with larger models, consider using CPU mode (no --gpu-layers flag)

Enjoy your local LLM setup! 🚀
