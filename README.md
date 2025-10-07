# nvtop Web Interface with GoTTY

A lightweight Docker container that provides web-based access to `nvtop` (NVIDIA GPU monitoring tool) through GoTTY.

## Features

- 🖥️ Real-time NVIDIA GPU monitoring in your browser
- 🐳 Docker containerized for easy deployment
- 🔒 Web-accessible terminal interface
- 📊 Monitor GPU utilization, memory, temperature, and processes

## Prerequisites

- Docker installed
- NVIDIA GPU(s)
- NVIDIA Container Toolkit installed ([installation guide](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html))

## Quick Start

### Build the Image

```bash
docker build -t nvtop-web .
```

### Run the Container

```bash
docker run --rm -it \
  --gpus all \
  -p 8080:8080 \
  nvtop-web
```

### Access the Interface

Open your browser and navigate to:
```
http://localhost:8080
```

## Configuration

### Change Port

To use a different port (e.g., 3000):

```bash
docker run --rm -it \
  --gpus all \
  -p 3000:8080 \
  nvtop-web
```

### Restrict GPU Access

To expose only specific GPUs:

```bash
# GPU 0 only
docker run --rm -it \
  --gpus '"device=0"' \
  -p 8080:8080 \
  nvtop-web

# GPUs 0 and 1
docker run --rm -it \
  --gpus '"device=0,1"' \
  -p 8080:8080 \
  nvtop-web
```

### Read-Only Mode

To disable write access in the terminal:

```bash
docker run --rm -it \
  --gpus all \
  -p 8080:8080 \
  nvtop-web \
  gotty -w -r nvtop
```

### Enable Authentication

Create a `.gotty` config file:

```bash
cat > .gotty <<EOF
permit_write = true
credential = user:password
EOF
```

Run with the config:

```bash
docker run --rm -it \
  --gpus all \
  -p 8080:8080 \
  -v $(pwd)/.gotty:/.gotty:ro \
  nvtop-web
```

## Docker Compose

Create a `docker-compose.yml`:

```yaml
version: '3.8'

services:
  nvtop-web:
    build: .
    ports:
      - "8080:8080"
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
    restart: unless-stopped
```

Run with:

```bash
docker-compose up -d
```

## Customization

### GoTTY Options

Modify the `CMD` in the Dockerfile or override at runtime:

```bash
docker run --rm -it \
  --gpus all \
  -p 8080:8080 \
  nvtop-web \
  gotty -w --title-format "GPU Monitor" --reconnect nvtop
```

Common options:
- `-w` - Enable write access (keyboard input)
- `-r` - Read-only mode
- `--reconnect` - Enable automatic reconnection
- `--title-format` - Set page title
- `--port` - Change port (requires EXPOSE update)

### nvtop Options

Override nvtop behavior:

```bash
docker run --rm -it \
  --gpus all \
  -p 8080:8080 \
  nvtop-web \
  gotty -w nvtop --color=0
```

## Troubleshooting

### No GPU detected

Ensure NVIDIA Container Toolkit is installed:
```bash
docker run --rm --gpus all nvidia/cuda:13.0.1-base-ubuntu24.04 nvidia-smi
```

### Connection refused

Check if the container is running:
```bash
docker ps
```

Check logs:
```bash
docker logs <container_id>
```

### Permission denied

Ensure your user is in the `docker` group:
```bash
sudo usermod -aG docker $USER
```

## Security Considerations

⚠️ **Important**: This setup exposes a terminal interface over HTTP by default.

For production use:
- Enable authentication (see Configuration section)
- Use a reverse proxy with SSL (nginx, Caddy)
- Restrict network access with firewall rules
- Consider using `--permit-write=false` for read-only access

## License

This project uses:
- [GoTTY](https://github.com/yudai/gotty) - MIT License
- [nvtop](https://github.com/Syllo/nvtop) - GPLv3 License
- [NVIDIA CUDA](https://developer.nvidia.com/cuda-zone) - NVIDIA License

## Contributing

Feel free to open issues or submit pull requests with improvements!

---

**Note**: Replace `localhost` with your server's IP address when accessing from remote machines.
