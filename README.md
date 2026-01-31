# Ollama with ROCm on Phoenix v1 APU

This setup enables Ollama to run with ROCm acceleration on AMD Phoenix v1 APUs (gfx1103 architecture, like Radeon 780M), which are not officially supported by ROCm.

## Hardware

- **APU**: AMD Phoenix v1 (gfx1103)
- **iGPU**: Radeon 780M or similar RDNA3-based integrated graphics
- **ROCm Support**: Not officially supported, uses community workaround

## Quick Start

1. **Start Ollama**:
   ```bash
   docker compose up -d
   ```

2. **Pull a model**:
   ```bash
   docker exec -it ollama-rocm ollama pull llama3.2
   ```

3. **Run a model**:
   ```bash
   docker exec -it ollama-rocm ollama run llama3.2
   ```

4. **Check logs**:
   ```bash
   docker compose logs -f
   ```

## 🎉 Included Services

This setup includes multiple ways to interact with your local AI:

### 1. Open WebUI (ChatGPT-like Interface)
- **Access**: http://localhost:3000
- **Description**: Beautiful web interface for chatting with your models
- **Best for**: General conversations, research, document Q&A
- **Guide**: See [OPEN-WEBUI-GUIDE.md](OPEN-WEBUI-GUIDE.md)

### 2. OpenCode (AI Coding Assistant)
- **Access**: Terminal-based (install on host)
- **Description**: AI coding agent for generating and editing code
- **Best for**: Software development, code generation, debugging
- **Guide**: See [OPENCODE-SETUP.md](OPENCODE-SETUP.md)

### 3. Ollama API
- **Access**: http://localhost:11434
- **Description**: REST API for programmatic access
- **Best for**: Custom integrations, scripts, applications

**Quick Start:**
```bash
# Access Open WebUI in your browser
firefox http://localhost:3000

# Install OpenCode (see OPENCODE-SETUP.md for full guide)
npm install -g @opencode/cli
ollama launch opencode

# Or use the API directly
curl http://localhost:11434/api/generate -d '{
  "model": "qwen2.5:0.5b",
  "prompt": "Why is the sky blue?"
}'
```

## How It Works

Phoenix v1 APUs use the **gfx1103** architecture, which isn't officially supported by ROCm. The workaround uses:

- `HSA_OVERRIDE_GFX_VERSION=11.0.0` - Tricks ROCm into treating the GPU as a gfx1100 (supported) architecture
- `/dev/kfd` and `/dev/dri` device passthrough - Exposes AMD GPU devices to the container
- `video` and `render` groups - Ensures proper permissions

## Troubleshooting

### GPU Not Detected

If Ollama falls back to CPU:

1. **Check if devices are accessible**:
   ```bash
   ls -la /dev/kfd /dev/dri
   ```

2. **Verify your user is in the correct groups**:
   ```bash
   groups $USER
   ```

   Add your user to render and video groups if needed:
   ```bash
   sudo usermod -aG render,video $USER
   ```

   Then log out and back in.

3. **Try privileged mode**: Uncomment the `privileged: true` line in docker-compose.yml

### Group ID Mismatch

If you get an error like "Unable to find group render", your system's group IDs may differ. Update the `group_add` section in docker-compose.yml:

```bash
# Find your system's group IDs
getent group render video
```

Then update docker-compose.yml with your GIDs:
```yaml
group_add:
  - "YOUR_RENDER_GID"
  - "YOUR_VIDEO_GID"
```

### Permission Denied on /dev/kfd

If you get permission errors:

```bash
sudo chmod 666 /dev/kfd
```

Or add a udev rule for persistent permissions:
```bash
echo 'KERNEL=="kfd", MODE="0666"' | sudo tee /etc/udev/rules.d/70-kfd.rules
sudo udevadm control --reload-rules && sudo udevadm trigger
```

### SELinux Blocking Access

If you're on a system with SELinux (Fedora, RHEL, etc.):

```bash
sudo setsebool container_use_devices=1
```

### Verify ROCm is Working

Check if Ollama detects the GPU:

```bash
docker exec -it ollama-rocm rocm-smi
```

Or check Ollama's initialization:
```bash
docker logs ollama-rocm 2>&1 | grep -i gpu
```

### GPU Resets or Crashes

Phoenix APUs may need kernel parameters for stability. Add to `/etc/default/grub`:

```
GRUB_CMDLINE_LINUX_DEFAULT="amdgpu.dpm=0"
```

Then update GRUB:
```bash
sudo update-grub  # Debian/Ubuntu
sudo grub2-mkconfig -o /boot/grub2/grub.cfg  # Fedora/RHEL
```

## Performance Notes

- Phoenix v1 APUs have limited VRAM (shared system RAM)
- Smaller models (7B parameters or less) work best
- Consider using quantized models (Q4, Q5) for better performance
- The iGPU shares memory bandwidth with CPU, so performance won't match dedicated GPUs

## Recommended Models

For Phoenix v1 APUs with typical 16GB system RAM:

- `llama3.2:3b` - Fast, good for testing
- `llama3.2:1b` - Very fast, basic tasks
- `qwen2.5:7b` - Good balance of capability and speed
- `phi4:latest` - Efficient 14B model, might be slow but usable

Avoid large models (70B+) as they'll likely be too slow or run out of memory.

## API Access

Ollama API is available at: `http://localhost:11434`

Example API call:
```bash
curl http://localhost:11434/api/generate -d '{
  "model": "llama3.2",
  "prompt": "Why is the sky blue?"
}'
```

## Web UI (Optional)

To add Open WebUI for a browser interface, add this service to docker-compose.yml:

```yaml
  open-webui:
    image: ghcr.io/open-webui/open-webui:main
    container_name: open-webui
    restart: unless-stopped
    ports:
      - "3000:8080"
    environment:
      - OLLAMA_BASE_URL=http://ollama:11434
    volumes:
      - open-webui-data:/app/backend/data
    depends_on:
      - ollama

volumes:
  open-webui-data:
```

Then access the UI at `http://localhost:3000`

## References

- [Ollama Docker Documentation](https://docs.ollama.com/docker)
- [ROCm Support for gfx1103](https://github.com/ROCm/rocBLAS/issues/1536)
- [Community ROCm Libraries for gfx1103](https://github.com/likelovewant/ROCmLibs-for-gfx1103-AMD780M-APU)
- [Ollama ROCm Issues](https://github.com/ollama/ollama/issues/738)
- [HSA Override Documentation](https://llm-tracker.info/howto/AMD-GPUs)
