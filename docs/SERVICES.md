# Services Guide

This guide covers Open WebUI (web interface) and OpenCode (coding assistant) setup and usage.

## Open WebUI

**Access**: http://localhost:3000
**Status**: Running (healthy)
**Purpose**: ChatGPT-like web interface for Ollama

### First Time Setup

1. **Create Admin Account**
   - Open http://localhost:3000
   - Click "Sign Up"
   - Enter name, email, and password
   - First user becomes admin automatically

2. **Verify Connection**
   - Should automatically connect to Ollama
   - Models should appear in dropdown

### Using Open WebUI

#### Selecting Models

Click the model dropdown and choose:
- `qwen2.5-coder:3b-code` - Best for coding (64k context)
- `qwen2.5:0.5b` - Fastest (GPU-accelerated)
- `llama3.2:3b-code` - Good explanations (64k context)

#### Basic Features

**Chat**:
1. Select model from dropdown
2. Type message
3. Press Enter or click Send

**Upload Files**:
- Click paperclip icon
- Upload PDFs, text files, code
- Ask questions about content

**Markdown Support**:
- Full markdown rendering
- Code syntax highlighting
- Math equations (LaTeX)

**Chat History**:
- All conversations automatically saved
- Search previous chats
- Export conversations

### Advanced Features

#### System Prompts

Create custom AI personalities:

1. Profile Icon → Settings → Prompts
2. Create new prompt:
   ```
   You are a Python expert. Always provide well-documented code
   with type hints and unit tests.
   ```
3. Use in conversations

#### Model Parameters

Adjust behavior:
1. Model dropdown → Advanced Parameters
2. Modify:
   - **Temperature** (0-2): Higher = more creative
   - **Top P** (0-1): Controls diversity
   - **Context Length**: How much conversation to remember

#### Document Q&A

1. Upload document (PDF, TXT, code)
2. Ask questions about it
3. Model uses document as context

### Performance Tips

**For Best Speed**:
- Use `qwen2.5:0.5b` (GPU-accelerated)
- Keep conversations reasonably short
- Limit document sizes

**For Best Quality**:
- Use `llama3.2:3b-code` or larger
- Expect slower responses
- Better for important tasks

### Managing Models in Web UI

**Pull New Models**:
1. Settings → Models
2. Enter model name: `llama3.2:3b`
3. Click Pull

Or via command line:
```bash
docker exec ollama-rocm ollama pull MODEL_NAME
```

**Remove Models**:
```bash
docker exec ollama-rocm ollama rm MODEL_NAME
```

### Customization

**Theme**:
- Settings → Appearance
- Choose Dark/Light mode
- Adjust font size

**Authentication**:
- Enabled by default (recommended)
- To disable (not recommended): Edit `docker-compose.yml`
  ```yaml
  environment:
    - WEBUI_AUTH=False
  ```

### Troubleshooting Open WebUI

**Can't access http://localhost:3000**:
```bash
docker ps | grep open-webui  # Check if running
docker logs open-webui       # Check errors
docker compose restart open-webui
```

**Models not showing**:
```bash
# Verify connection to Ollama
docker exec open-webui curl http://ollama:11434/api/tags

# List models in Ollama
docker exec ollama-rocm ollama list

# Restart services
docker compose restart
```

**Slow performance**:
- Use smaller models (0.5b, 1b, 3b)
- Reduce context length in model parameters
- Clear chat history if very long

### Data Backup

**Backup chats and settings**:
```bash
docker run --rm -v ollama-rocm_open-webui-data:/data -v $(pwd):/backup \
  ubuntu tar czf /backup/open-webui-backup.tar.gz /data
```

**Restore**:
```bash
docker run --rm -v ollama-rocm_open-webui-data:/data -v $(pwd):/backup \
  ubuntu tar xzf /backup/open-webui-backup.tar.gz -C /
```

### Mobile Access

Access from phone on same network:

1. Find computer's IP:
   ```bash
   hostname -I | awk '{print $1}'
   ```

2. Open on phone: `http://YOUR_IP:3000`

---

## OpenCode

**Type**: Terminal/IDE AI coding assistant
**Installation**: Host system (not Docker)
**Models**: 4 configured (optimized for coding)

### Installation

#### Method 1: Using npm (Recommended)

```bash
npm install -g @opencode/cli
```

#### Method 2: Using installer

```bash
curl -fsSL https://opencode.ai/install.sh | bash
```

#### Method 3: Using Homebrew (macOS/Linux)

```bash
brew install opencode
```

### Configuration

#### Automatic (Easiest)

```bash
# Auto-configure with Ollama
ollama launch opencode
```

This sets up OpenCode with your local models automatically.

#### Manual Configuration

Create `~/.config/opencode/opencode.json`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (local)",
      "options": {
        "baseURL": "http://localhost:11434/v1"
      },
      "models": {
        "llama3.2:3b-code": {
          "name": "Llama 3.2 3B (64k context)"
        },
        "qwen2.5-coder:3b-code": {
          "name": "Qwen2.5 Coder 3B (64k context)"
        }
      }
    }
  }
}
```

**Your system already has this configured** with 4 models.

### Using OpenCode

#### Basic Usage

```bash
# Use with specific model
opencode --model qwen2.5-coder:3b-code "Create a Python REST API with FastAPI"

# Interactive mode
opencode

# With existing files
opencode "Add error handling to server.js"

# Generate tests
opencode "Write unit tests for calculator.py"
```

#### Interactive Mode

```bash
opencode

# In the session:
# - Type your request
# - Press Ctrl+M to switch models
# - OpenCode will read/write files in current directory
```

#### Set Default Model

```bash
# Set qwen2.5-coder as default (recommended)
opencode config set model qwen2.5-coder:3b-code

# Now just use opencode without --model flag
opencode "Write a function to merge sorted arrays"
```

### Recommended Models for OpenCode

**Already Configured** in your system:

| Model | Context | Best For |
|-------|---------|----------|
| `qwen2.5-coder:3b-code` | 64k | **⭐ Recommended** - Code generation |
| `llama3.2:3b-code` | 64k | Explanations + code |
| `qwen2.5-coder:3b` | 2k | Quick code snippets |
| `llama3.2:3b` | 2k | General purpose |

**Which to use**:
- **qwen2.5-coder:3b-code**: Best for coding (specialized training)
- **llama3.2:3b-code**: Better for learning/explanations

See [MODELS.md](MODELS.md) for detailed comparison.

### VS Code Integration

OpenCode has a VS Code extension:

1. Open VS Code Extensions
2. Search for "OpenCode"
3. Install extension
4. Configure in settings:

```json
{
  "opencode.apiBaseUrl": "http://localhost:11434/v1",
  "opencode.apiKey": "ollama",
  "opencode.model": "qwen2.5-coder:3b-code"
}
```

### Performance Tips

1. **Use 64k Context Models**
   - Better understanding of codebase
   - Can see more files at once
   - Better for multi-file edits

2. **Pre-load Models**
   ```bash
   # Keep model in memory for faster response
   docker exec ollama-rocm ollama run qwen2.5-coder:3b-code ""
   ```

3. **Increase Context Window**
   Models with larger context are already created:
   - `qwen2.5-coder:3b-code` - 65536 tokens
   - `llama3.2:3b-code` - 65536 tokens

4. **Use Specific Prompts**
   - ❌ Bad: "Make a website"
   - ✅ Good: "Create a React component that displays a paginated list of users"

### Troubleshooting OpenCode

**Can't connect to Ollama**:
```bash
# Verify Ollama is running
curl http://localhost:11434/api/tags

# Check OpenCode config
cat ~/.config/opencode/opencode.json

# Should point to: http://localhost:11434/v1
```

**Model not found**:
```bash
# List available models
docker exec ollama-rocm ollama list

# Pull model if missing
docker exec ollama-rocm ollama pull qwen2.5-coder:3b-code
```

**Slow responses**:
```bash
# Check if model is on GPU
docker logs ollama-rocm | grep "qwen2.5-coder:3b" -A 5

# Use smaller model if too slow
opencode --model qwen2.5-coder:3b "your prompt"
```

### Example Workflows

#### Generate New Feature

```bash
cd ~/projects/my-app
opencode --model qwen2.5-coder:3b-code "Create a user authentication system with JWT tokens"
```

#### Debug Existing Code

```bash
opencode --model qwen2.5-coder:3b-code "Fix the bug in server.js where users can't login"
```

#### Refactor Code

```bash
opencode --model qwen2.5-coder:3b-code "Refactor the database.py file to use async/await"
```

#### Generate Tests

```bash
opencode --model qwen2.5-coder:3b-code "Write Jest tests for all functions in api.js"
```

#### Documentation

```bash
# Use Llama for better explanations
opencode --model llama3.2:3b-code "Write comprehensive documentation for the API endpoints"
```

---

## Comparison: Open WebUI vs OpenCode

| Feature | Open WebUI | OpenCode |
|---------|-----------|----------|
| **Interface** | Browser | Terminal/IDE |
| **Use Case** | General chat, Q&A | Code generation |
| **File Access** | Upload only | Direct filesystem |
| **Code Editing** | No | Yes, in-place |
| **Best For** | Conversations, research | Development work |
| **Model Switching** | Easy (dropdown) | Command flag or config |

**Use Both**:
- Open WebUI for general questions and research
- OpenCode for actual coding tasks

## Privacy & Security

**Both services**:
- ✅ Run entirely locally
- ✅ No data sent to external servers
- ✅ Full control over your data
- ✅ Open source

**Open WebUI**:
- Authentication enabled by default
- First user is admin
- Accessible only on localhost (by default)

**OpenCode**:
- Only accesses files you explicitly work with
- All inference happens locally
- No telemetry or external calls

---

**Next Steps**:
1. Try Open WebUI at http://localhost:3000
2. Install OpenCode: `npm install -g @opencode/cli`
3. Compare models using [MODELS.md](MODELS.md)
4. Read main [GUIDE.md](GUIDE.md) for system management
