# Project Context for AI Assistants

**Project**: Ollama with ROCm GPU acceleration on AMD Phoenix v1 APU
**Location**: `/home/fuzz/dev/ollama-rocm`
**Status**: ✅ Production-ready with confirmed GPU acceleration
**Last Updated**: 2026-01-31

## Quick Summary

Working Docker Compose setup running Ollama with ROCm GPU acceleration on **unsupported** AMD Phoenix v1 APU (gfx1103). Includes Open WebUI for chat interface and OpenCode for coding assistance. GPU acceleration confirmed: 13/25 layers offloaded, 2.1x performance improvement (69.92 vs 32.59 tok/s).

## Critical Information

### Hardware
- **APU**: AMD Phoenix v1 (Ryzen 7000 mobile)
- **GPU**: gfx1103 (RDNA3 / Radeon 780M)
- **VRAM**: 1.2 GiB available (shared system RAM)
- **ROCm**: NOT officially supported

### Workaround (CRITICAL)
- **`HSA_OVERRIDE_GFX_VERSION=11.0.0`** - DO NOT REMOVE
- Tricks ROCm into treating gfx1103 as gfx1100 (supported)
- Without this, GPU acceleration fails completely

### Services Running
```
ollama-rocm     :11434  (Ollama API)
open-webui      :3000   (Web interface)
OpenCode        Terminal (coding assistant)
```

## File Structure

```
/home/fuzz/dev/ollama-rocm/
├── README.md                    # Main entry point
├── CLAUDE.md                    # This file (AI context)
├── SETUP.md                     # First time setup instructions
├── docker-compose.yml           # Services configuration
├── Modelfile.llama              # Creates llama3.2:3b-code (64k context)
├── Modelfile.qwen               # Creates qwen2.5-coder:3b-code (64k context)
├── setup.sh                     # Automated setup script
├── test-models.sh               # Model comparison test
├── workspace/                   # OpenCode projects
│
└── docs/
    ├── GUIDE.md                 # Complete setup & troubleshooting
    ├── SERVICES.md              # Open WebUI & OpenCode usage
    └── MODELS.md                # Model comparison & recommendations
```

**Important**: The `-code` models (64k context) are created from Modelfiles, not pulled directly.
New users must run the create commands after pulling base models.

## Installed Models

| Model | Size | GPU | Speed | Purpose |
|-------|------|-----|-------|---------|
| qwen2.5:0.5b | 397 MB | ✅ 13/25 | 69.92 tok/s | Fast testing |
| llama3.2:1b | 1.3 GB | ❌ CPU | 32.59 tok/s | Light tasks |
| llama3.2:3b | 2.0 GB | ⚡ 0-5 | ~20-25 tok/s | General |
| llama3.2:3b-code | 2.0 GB | ⚡ 0-5 | ~20-23 tok/s | Explanations + 64k |
| qwen2.5-coder:3b | 1.9 GB | ⚡ 0-5 | ~25-30 tok/s | Coding |
| qwen2.5-coder:3b-code | 1.9 GB | ⚡ 0-5 | ~25-28 tok/s | **⭐ Recommended** + 64k |

## Docker Configuration (Critical Settings)

```yaml
environment:
  # NEVER REMOVE - enables gfx1103 support
  - HSA_OVERRIDE_GFX_VERSION=11.0.0

devices:
  - /dev/kfd  # Kernel driver
  - /dev/dri  # Direct rendering

group_add:
  - "992"  # render (use GID, NOT name)
  - "44"   # video (use GID, NOT name)
```

**Why GIDs not names**: Container doesn't have group name resolution.

## Quick Commands

### Service Management
```bash
docker compose up -d                    # Start
docker compose down                     # Stop
docker ps                               # Status
docker logs ollama-rocm -f              # Logs
```

### Model Management
```bash
docker exec ollama-rocm ollama list     # List models
docker exec ollama-rocm ollama pull X   # Download
docker exec ollama-rocm ollama rm X     # Remove
```

### GPU Verification
```bash
# Check GPU detection
docker logs ollama-rocm 2>&1 | grep "compute="

# Check layer offloading
docker logs ollama-rocm 2>&1 | grep "layers.offload"
```

### OpenCode
```bash
opencode --model qwen2.5-coder:3b-code "prompt"  # Use specific model
opencode config set model qwen2.5-coder:3b-code  # Set default
cat ~/.config/opencode/opencode.json             # Check config
```

## Common Issues & Solutions

### 1. GPU Not Detected
```bash
# Verify HSA override
docker inspect ollama-rocm | grep HSA_OVERRIDE
# Must show: "HSA_OVERRIDE_GFX_VERSION=11.0.0"

# Check devices
ls -la /dev/kfd /dev/dri
```

### 2. Container Won't Start
```bash
# Group ID mismatch - find your GIDs
getent group render video

# Update docker-compose.yml group_add with YOUR GIDs
```

### 3. Model Running on CPU Only
**Cause**: Model too large for 1.2 GiB VRAM
**Solution**: Use smaller models (<1.5 GB) or increase BIOS iGPU RAM

### 4. OpenCode Connection Issues
```bash
# Test Ollama API
curl http://localhost:11434/api/tags

# Verify OpenCode config
cat ~/.config/opencode/opencode.json
# Should point to: http://localhost:11434/v1
```

## Documentation Guide

| File | Use When |
|------|----------|
| **README.md** | Quick overview, getting started |
| **CLAUDE.md** (this file) | AI assistant needs project context |
| **docs/GUIDE.md** | Complete setup, troubleshooting, optimization |
| **docs/SERVICES.md** | Using Open WebUI or OpenCode |
| **docs/MODELS.md** | Choosing models, performance comparison |

## When Helping Users

### Always Remember
1. **Preserve HSA_OVERRIDE_GFX_VERSION** - critical for GPU support
2. **Use GIDs not group names** in docker-compose.yml
3. **Consider VRAM limits** (1.2 GiB) when suggesting models
4. **Recommend qwen2.5-coder:3b-code** for coding tasks
5. **Check GPU offloading** after changes

### Model Recommendations
- **Speed**: qwen2.5:0.5b (GPU-accelerated)
- **Coding**: qwen2.5-coder:3b-code (specialized, 64k context)
- **Learning**: llama3.2:3b-code (better explanations, 64k)
- **Avoid**: 7B+ models (too slow or OOM on 1.2 GiB VRAM)

### Performance Optimization
1. Increase BIOS iGPU VRAM (2-4 GB recommended)
2. Use quantized models (Q4_0, Q5_0)
3. Pre-load models: `docker exec ollama-rocm ollama run MODEL ""`
4. Use 64k context models for large codebases

## OpenCode Configuration

**Location**: `~/.config/opencode/opencode.json`

**Current Setup**: 4 models configured
- llama3.2:3b (base)
- llama3.2:3b-code (64k)
- qwen2.5-coder:3b (base)
- qwen2.5-coder:3b-code (64k) - **recommended default**

**API Endpoint**: http://localhost:11434/v1

## Known Limitations

- **VRAM**: Only 1.2 GiB (shared system RAM)
- **Unofficial**: Phoenix v1 not officially supported
- **Large Models**: 7B+ run CPU-only due to VRAM
- **Performance**: Slower than dedicated GPUs
- **ROCm Updates**: Workaround may break with ROCm updates

## Performance Benchmarks

**Confirmed GPU Acceleration**:
- qwen2.5:0.5b: 69.92 tok/s (13/25 layers on GPU)
- llama3.2:1b: 32.59 tok/s (CPU only)
- **Improvement**: 2.1x faster with GPU

**Expected Performance**:
- Models <1.5 GB: Partial to full GPU
- Models 2-3 GB: Partial GPU (0-5 layers)
- Models >3 GB: CPU only or very slow

## URLs & Endpoints

- Open WebUI: http://localhost:3000
- Ollama API: http://localhost:11434
- OpenAI-compatible: http://localhost:11434/v1

## Important Notes for Modifications

### DO NOT
- ❌ Remove `HSA_OVERRIDE_GFX_VERSION=11.0.0`
- ❌ Change group_add to group names (use GIDs)
- ❌ Suggest models >3B without VRAM warning
- ❌ Disable device passthrough (/dev/kfd, /dev/dri)

### DO
- ✅ Verify GPU detection after changes
- ✅ Test GPU offloading for new models
- ✅ Consider 1.2 GiB VRAM limit
- ✅ Recommend BIOS iGPU RAM increase
- ✅ Point to appropriate doc in docs/ directory

## Next Steps Suggestions

When user asks "what next":
1. Try web interface: http://localhost:3000
2. Install OpenCode: `npm install -g @opencode/cli`
3. Increase BIOS iGPU VRAM (2-4 GB)
4. Read docs/MODELS.md for model comparison
5. Test both llama and qwen models

## Status

**Production Ready**: ✅
**GPU Working**: ✅
**Services Healthy**: ✅
**Documentation**: Complete
**Community Support**: Active on GitHub

---

**For detailed information**, refer to:
- [docs/GUIDE.md](docs/GUIDE.md) - Complete setup & troubleshooting
- [docs/SERVICES.md](docs/SERVICES.md) - Service-specific usage
- [docs/MODELS.md](docs/MODELS.md) - Model comparison & recommendations
