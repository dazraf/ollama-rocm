# Complete Ollama ROCm Setup - Phoenix v1 APU

## 🎉 Status: FULLY OPERATIONAL

Your AMD Phoenix v1 APU is running a complete local AI stack with GPU acceleration!

## What's Running

### ✅ Ollama (GPU-Accelerated LLM Engine)
- **Status**: Running with ROCm GPU support
- **GPU**: AMD Phoenix v1 (gfx1103) - 13/25 layers on GPU
- **API**: http://localhost:11434
- **Models**: qwen2.5:0.5b (397MB), llama3.2:1b (1.3GB)

### ✅ Open WebUI (ChatGPT-like Interface)
- **Status**: Running and healthy
- **Access**: http://localhost:3000
- **Guide**: [OPEN-WEBUI-GUIDE.md](OPEN-WEBUI-GUIDE.md)

### 📋 OpenCode (AI Coding Assistant)
- **Status**: Ready to install on host
- **Guide**: [OPENCODE-SETUP.md](OPENCODE-SETUP.md)

## Quick Access

| Service | URL | Purpose |
|---------|-----|---------|
| **Open WebUI** | http://localhost:3000 | ChatGPT-like web interface |
| **Ollama API** | http://localhost:11434 | REST API endpoint |
| **OpenCode** | Terminal | AI coding assistant (install separately) |

## Getting Started

### 1. Access Open WebUI (Web Interface)

**Open your browser:**
```bash
firefox http://localhost:3000
# or
google-chrome http://localhost:3000
```

**First time setup:**
1. Click "Sign Up"
2. Create your admin account
3. Select a model (try `qwen2.5:0.5b` for speed)
4. Start chatting!

### 2. Use Ollama CLI (Terminal)

```bash
# Chat with a model
docker exec -it ollama-rocm ollama run qwen2.5:0.5b

# Pull new models
docker exec ollama-rocm ollama pull llama3.2:3b

# List installed models
docker exec ollama-rocm ollama list

# Remove a model
docker exec ollama-rocm ollama rm MODEL_NAME
```

### 3. Install OpenCode (Coding Assistant)

```bash
# Install via npm
npm install -g @opencode/cli

# Configure for Ollama
ollama launch opencode

# Or manually configure (see OPENCODE-SETUP.md)
```

### 4. Use the API (Advanced)

```bash
# Generate text
curl http://localhost:11434/api/generate -d '{
  "model": "qwen2.5:0.5b",
  "prompt": "Explain quantum computing in simple terms"
}'

# Chat format
curl http://localhost:11434/api/chat -d '{
  "model": "qwen2.5:0.5b",
  "messages": [
    {"role": "user", "content": "Hello!"}
  ]
}'
```

## Performance Comparison

| Model | GPU Layers | Speed | Use Case |
|-------|-----------|-------|----------|
| qwen2.5:0.5b | 13/25 | 69.92 tok/s | ⚡ Fast tasks, testing |
| llama3.2:1b | 0/17 | 32.59 tok/s | Balanced quality |
| llama3.2:3b | 0/26 | ~20 tok/s | 📝 Quality writing |

## Recommended Workflow

### For Speed (GPU-Accelerated)
```bash
# Pull fast models
docker exec ollama-rocm ollama pull qwen2.5:0.5b
docker exec ollama-rocm ollama pull qwen2.5-coder:0.5b

# Use in Open WebUI or CLI
# ~70 tokens/sec with GPU acceleration
```

### For Quality (CPU-Based)
```bash
# Pull quality models
docker exec ollama-rocm ollama pull llama3.2:3b
docker exec ollama-rocm ollama pull qwen2.5:3b

# Slower (~20-30 tok/s) but better output
```

### For Coding (OpenCode)
```bash
# Install code-specific models
docker exec ollama-rocm ollama pull qwen2.5-coder:1.5b
docker exec ollama-rocm ollama pull codellama:7b

# Use with OpenCode
opencode "Create a REST API with Express.js"
```

## Managing the Stack

### Start/Stop Everything

```bash
# Start all services
docker compose up -d

# Stop all services
docker compose down

# View logs
docker logs ollama-rocm -f
docker logs open-webui -f

# Restart a service
docker compose restart ollama
docker compose restart open-webui
```

### Check Status

```bash
# See running containers
docker ps

# Check GPU offloading
docker logs ollama-rocm | grep "layers.offload"

# Monitor resource usage
docker stats
```

### Update Services

```bash
# Pull latest images
docker compose pull

# Restart with new images
docker compose down
docker compose up -d
```

## Storage Locations

```bash
# Docker volumes
ollama-rocm_ollama-data      # Models and Ollama data
ollama-rocm_open-webui-data  # Chat history and settings

# Backup volumes
docker run --rm -v ollama-rocm_ollama-data:/data -v $(pwd):/backup ubuntu tar czf /backup/ollama-backup.tar.gz /data

# Restore volumes
docker run --rm -v ollama-rocm_ollama-data:/data -v $(pwd):/backup ubuntu tar xzf /backup/ollama-backup.tar.gz -C /
```

## GPU Performance Optimization

### 1. Increase BIOS iGPU Memory
- Reboot into BIOS/UEFI
- Look for "UMA Frame Buffer Size" or "iGPU Memory"
- Increase from default (512MB) to 2-4GB
- This will allow more GPU layers to offload

### 2. Use Optimized Models
```bash
# Pull quantized models (smaller, faster)
docker exec ollama-rocm ollama pull llama3.2:3b-q4_0
docker exec ollama-rocm ollama pull mistral:7b-instruct-q5_0
```

### 3. Force GPU Layers
```bash
# Manually specify GPU layer count
docker exec ollama-rocm ollama run llama3.2:1b --gpu-layers 8 "Hello"
```

## Troubleshooting

### Service Won't Start
```bash
# Check logs
docker compose logs

# Restart services
docker compose restart

# Full reset
docker compose down
docker compose up -d
```

### Open WebUI Can't Connect to Ollama
```bash
# Verify Ollama is running
curl http://localhost:11434/api/tags

# Check Open WebUI logs
docker logs open-webui

# Restart Open WebUI
docker compose restart open-webui
```

### Slow Performance
1. Use smaller models (0.5b, 1b)
2. Increase BIOS iGPU memory allocation
3. Use quantized models (q4_0, q5_0)
4. Check which layers are on GPU: `docker logs ollama-rocm | grep offload`

### Out of Memory
```bash
# Remove unused models
docker exec ollama-rocm ollama rm MODEL_NAME

# Check available space
docker exec ollama-rocm df -h

# Prune Docker system
docker system prune -a
```

## Documentation

| File | Description |
|------|-------------|
| [README.md](README.md) | Main documentation and troubleshooting |
| [OPEN-WEBUI-GUIDE.md](OPEN-WEBUI-GUIDE.md) | Complete Open WebUI guide |
| [OPENCODE-SETUP.md](OPENCODE-SETUP.md) | Install and configure OpenCode |
| [SUCCESS.md](SUCCESS.md) | Performance benchmarks and results |
| [SETUP-COMPLETE.md](SETUP-COMPLETE.md) | Quick reference guide |
| docker-compose.yml | Service configuration |
| setup.sh | Automated setup script |

## Next Steps

### Immediate
1. ✅ Access Open WebUI: http://localhost:3000
2. ✅ Try the GPU-accelerated model: `qwen2.5:0.5b`
3. ✅ Create your first chat!

### Soon
1. 📦 Install OpenCode for coding assistance
2. 🎨 Try different models to find your favorites
3. ⚙️ Increase BIOS iGPU memory for better GPU performance
4. 📱 Access from mobile using your local IP

### Advanced
1. 🔧 Create custom Modelfiles with specific parameters
2. 🌐 Set up reverse proxy for external access
3. 🤖 Build custom applications using the Ollama API
4. 🔌 Try other integrations (VS Code, Emacs, etc.)

## Community & Support

- **Ollama**: https://ollama.com/
- **Open WebUI**: https://github.com/open-webui/open-webui
- **OpenCode**: https://opencode.ai/
- **ROCm for gfx1103**: https://github.com/ROCm/rocBLAS/issues/1536

## Privacy & Security

- ✅ All inference runs locally on your Phoenix v1 APU
- ✅ No data sent to external servers
- ✅ Full control over your data and conversations
- ✅ Open source stack throughout
- ⚠️ Open WebUI has authentication enabled (first user is admin)
- ⚠️ API is accessible on localhost only (secure by default)

## System Resources

**Typical Usage:**
- Ollama: 2-4GB RAM (model dependent)
- Open WebUI: ~200MB RAM
- GPU VRAM: 1.2GB available (shared system RAM)

**Disk Space:**
- Per model: 400MB - 7GB
- Open WebUI data: ~100MB+
- Docker images: ~3GB

---

## 🎉 You're All Set!

You now have a complete local AI stack with:
- 🚀 GPU-accelerated LLM inference (Phoenix v1 gfx1103)
- 💬 Beautiful ChatGPT-like web interface (Open WebUI)
- 🛠️ AI coding assistant ready to install (OpenCode)
- 🔒 Complete privacy and local control
- 📊 Multiple models for different use cases

**Enjoy your local AI setup!** 🎊

---

**Quick Commands Cheat Sheet:**

```bash
# Access Web UI
firefox http://localhost:3000

# Chat in terminal
docker exec -it ollama-rocm ollama run qwen2.5:0.5b

# Pull a new model
docker exec ollama-rocm ollama pull llama3.2:3b

# Check what's running
docker ps

# View logs
docker logs ollama-rocm -f

# Stop everything
docker compose down

# Start everything
docker compose up -d
```
