---
Tags:
Created: 2026-12-04
---
##### Phase 1: BIOS
Without a dedicated GPU, computer will share system RAM between CPU and Integrated GPU, which is usually capped at BIOS level causing OOM (Out-Of-Memory).

1. Reboot device and open BIOS settings.
2. Navigate to `Config` → `Display` or equivalent.
3. Select **UMA Frame Buffer Size** or **Graphics Memory**.
4. Set to **8GB** (or whichever highest value is available).

##### Phase 2: Minimal Sandbox Setup - Installing Docker
```bash
sudo pacman -S docker docker-compose
sudo systemctl enable --now docker
sudo usermod -aG docker,render,video $USER

# Log out and back in (or reboot)

# Verify GPU device nodes exist
ls -l /dev/kfd /dev/dri
```

##### Phase 3: Minimal Sandbox Setup - Create Docker
Everything (code, dependencies, caches, models and outputs) will live inside a single folder.
```bash
# Create that single folder
mkdir -p ~/Containers/comfyui/{app,models/checkpoints,models/vae,models/loras,input,output,custom_nodes}
cd ~/Containers/comfyui
```

Create the docker compose file.
```yml
services:
	comfyui:
		image: rocm/pytorch:latest
		container_name: comfyui-rocm
		devices:
		  - /dev/kfd: /dev/kfd
		  - /dev/dri: /dev/dri
		group_add:
		  - video
		  - render
		security_opt:
		  - seccomp = unconfined
		ipc: host
		shm_size: 8gb
		ports:
		  - "127.0.0.1:8188:8188"
		environment:
		  - HSA_OVERRIDE_GFX_VERSION=11.0.0
		  - PYTORCH_HIP_ALLOC_CONF=garbage_collection_threshold:0.6,max_split_size_mb:512
		  - PIP_CACHE_DIR=/app/.pip_cache
		  - HF_HOME=/app/.hf_cache
		volumes:
		  - ./app:/app
		  - ./models:/app/ComfyUI/models
		  - ./input:/app/ComfyUI/input
		  - ./output:/app/ComfyUI/output
		  - ./custom_nodes:/app/ComfyUI/custom_nodes
		working_dir: /app
		command: >
		  bash -c "
		  if [ ! -d '/app/ComfyUI' ]; then
		    git clone https://github.com/comfyanonymous/ComfyUI.git /app/ComfyUI &&
		    pip install --no-cache-dir -r /app/ComfyUI/requirements.txt --extra-index-url https://download.pytorch.org/whl/rocm7.2
		  fi &&
		  cd /app/ComfyUI &&
		  python3 main.py --listen 0.0.0.0 --port 8188 --use-split-cross-attention
		  "
```


##### Phase 4: Download a free model checkpoint
`ComfyUI` needs at least one model file (`.safetensors`) before it can generate anything.
```bash
curl -L "https://huggingface.co/Lykon/DreamShaper/resolve/main/DreamShaper_8_pruned.safetensors" \
-o ~/Containers/comfyui/models/checkpoints/DreamShaper_8_pruned.safetensors
```

> Consider SDXL checkpoints like Juggernaut XL for high resolution generation.

##### Phase 5: Boot container and verify GPU acceleration
```bash
cd ~/Containers/comfyui
docker compose up
```

Wait until the following message appears: `To see the GUI go to: http://0.0.0.0:8188`.

Terminal startup logs should show the following as well: `Device: cuda:0 AMD Radeon 780M: native`.

##### Clearing the board
```bash
cd ~/Containers/comfyui
docker compose down --rmi all --volumes
cd ~
rm -rf ~/Containers/comfyui
```