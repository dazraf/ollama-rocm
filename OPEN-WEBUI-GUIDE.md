# Open WebUI Guide

Open WebUI is a user-friendly web interface for Ollama, similar to ChatGPT's interface.

## ✅ Already Running!

Open WebUI is already running as part of your Docker Compose setup.

**Access it at:** [http://localhost:3000](http://localhost:3000)

## First Time Setup

When you first access Open WebUI:

1. **Create an Admin Account**
   - Open http://localhost:3000
   - Click "Sign Up"
   - Enter your name, email, and password
   - The first user becomes the admin

2. **Verify Ollama Connection**
   - The interface should automatically connect to Ollama
   - You should see your models in the model selector

## Using Open WebUI

### Selecting a Model

Click the model dropdown at the top and select one of your models:
- `qwen2.5:0.5b` - Fastest, GPU-accelerated
- `llama3.2:1b` - Good balance
- Any other model you've pulled

### Starting a Chat

1. Select a model from the dropdown
2. Type your message in the chat box
3. Press Enter or click Send
4. The AI will respond using your local Ollama instance

### Features

- **Chat History**: All conversations are saved
- **Model Switching**: Switch models mid-conversation
- **System Prompts**: Customize AI behavior
- **File Uploads**: Upload documents to chat about (PDFs, text files, etc.)
- **Code Highlighting**: Automatic syntax highlighting for code blocks
- **Markdown Support**: Full markdown rendering
- **Dark/Light Mode**: Toggle in settings

## Advanced Features

### Creating Custom System Prompts

1. Click your profile icon → Settings
2. Go to "Prompts"
3. Create custom system prompts for different use cases:
   - Coding assistant
   - Writing helper
   - Technical documentation
   - Etc.

### Model Parameters

Adjust model behavior:
1. Click the model dropdown
2. Select "Advanced Parameters"
3. Adjust:
   - Temperature (creativity)
   - Top P (diversity)
   - Context length
   - etc.

### Document Q&A

1. Click the paperclip icon to upload files
2. Upload PDFs, text files, or code
3. Ask questions about the content
4. The AI will use the document as context

## Performance Tips for Phoenix v1

### For Best Speed
- Use `qwen2.5:0.5b` (GPU-accelerated)
- Keep conversations relatively short
- Limit uploaded document size

### For Best Quality
- Use `llama3.2:3b` or larger models (CPU-based)
- Expect slower responses but better output
- Works well for important tasks

## Managing Models in Web UI

### Pull New Models

Open WebUI can pull models directly:
1. Click Settings → Models
2. Enter model name (e.g., `llama3.2:3b`)
3. Click Pull

Or use the command line:
```bash
docker exec ollama-rocm ollama pull MODEL_NAME
```

### Remove Models

```bash
docker exec ollama-rocm ollama rm MODEL_NAME
```

## Customization

### Change WebUI Settings

Access via the gear icon:
- Theme (dark/light)
- Language
- Default model
- Chat behavior
- Privacy settings

### Authentication

By default, authentication is enabled. To disable it (not recommended if exposing to network):

Edit `docker-compose.yml`:
```yaml
environment:
  - WEBUI_AUTH=False
```

Then restart:
```bash
docker compose restart open-webui
```

## Troubleshooting

### Can't Access WebUI

1. **Check if running**:
   ```bash
   docker ps | grep open-webui
   ```

2. **Check logs**:
   ```bash
   docker logs open-webui
   ```

3. **Restart the service**:
   ```bash
   docker compose restart open-webui
   ```

### Models Not Showing Up

1. **Verify Ollama connection**:
   - Settings → Connections
   - Should show `http://ollama:11434`

2. **List models in Ollama**:
   ```bash
   docker exec ollama-rocm ollama list
   ```

3. **Restart both services**:
   ```bash
   docker compose restart
   ```

### Slow Performance

1. Use smaller models (0.5b, 1b)
2. Reduce context length in model parameters
3. Clear chat history if very long
4. Check that Ollama isn't overloaded:
   ```bash
   docker stats ollama-rocm
   ```

## Data Backup

Your chats and settings are stored in a Docker volume:

```bash
# Backup
docker run --rm -v ollama-rocm_open-webui-data:/data -v $(pwd):/backup ubuntu tar czf /backup/open-webui-backup.tar.gz /data

# Restore
docker run --rm -v ollama-rocm_open-webui-data:/data -v $(pwd):/backup ubuntu tar xzf /backup/open-webui-backup.tar.gz -C /
```

## API Access

Open WebUI also provides its own API:

```bash
# Check API documentation
curl http://localhost:3000/api/docs
```

## Mobile Access

Access Open WebUI from your phone:

1. Find your computer's local IP:
   ```bash
   hostname -I | awk '{print $1}'
   ```

2. Access from phone browser:
   ```
   http://YOUR_IP:3000
   ```

For external access, consider setting up a reverse proxy (nginx, Caddy) or Tailscale/Cloudflare Tunnel.

## Comparison: Open WebUI vs OpenCode

| Feature | Open WebUI | OpenCode |
|---------|-----------|----------|
| Interface | Browser | Terminal/IDE |
| Use Case | General chat, Q&A | Code generation/editing |
| Best For | Conversations, research | Software development |
| File Access | Upload only | Direct filesystem access |
| Code Editing | No | Yes, in-place editing |
| Multi-turn | Excellent | Excellent |

**Use both!** Open WebUI for general tasks and OpenCode for coding.

## Stopping/Starting

```bash
# Stop Open WebUI only
docker compose stop open-webui

# Start Open WebUI only
docker compose start open-webui

# Stop everything
docker compose down

# Start everything
docker compose up -d
```

## Next Steps

1. **Access the UI**: http://localhost:3000
2. **Create your account**
3. **Select `qwen2.5:0.5b`** for fast GPU-accelerated responses
4. **Start chatting!**

For coding tasks, also install **OpenCode** (see OPENCODE-SETUP.md)

---

Enjoy your private, local ChatGPT-like interface! 🎉
