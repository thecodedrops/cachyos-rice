---
Tags:
Created: 2026-12-04
---
**Fooocus** provides Midjourney style prompt UI with built-in style presets, upscaling, and inpainting without wiring together node graphs.

Keep two hardware-specific details in mind for Fooocus on your ThinkPad:
1. **Fooocus defaults to SDXL models** (around 6.5 GB each), so setting your ThinkPad BIOS **UMA Frame Buffer Size** to **8G** (from Phase 1 earlier) is essential.
2. You should launch Fooocus with `--always-low-vram` and `--attention-split` so it streams model weights cleanly across your 780M's unified memory without spiking past 8 GB.
    
##### Step 1: Host Prerequisites

**BIOS:** Set **Config $\rightarrow$ Display $\rightarrow$ UMA Frame Buffer Size** to **`8G`**.

**Packages & Groups:**
```bash
sudo pacman -S docker docker-compose
sudo systemctl enable --now docker
sudo usermod -aG docker,render,video $USER
```
Log out of MangoWM and back in if you weren't already in these groups.

##### Step 2: Create the Isolated Fooocus Directory
Everything—Fooocus source code, Python packages, downloaded SDXL checkpoints (~6.5 GB), and generated images—stays inside `~/Containers/fooocus`:

```bash
mkdir -p ~/Containers/fooocus/{app,models,outputs}
cd ~/Containers/fooocus
```

##### Step 3: Create `docker-compose.yml`
Get GID for `render` and `video`.
```bash
getent group render video

# Returns something like:
# render:x:991:
# video:x:988:
# Use these values in docker-compose.yml (see comments).
```

Create `~/Containers/fooocus/docker-compose.yml` with the following configuration:
```yaml
services:
  fooocus:
    image: rocm/pytorch:latest
    container_name: fooocus-rocm
    devices:
      - /dev/kfd:/dev/kfd
      - /dev/dri:/dev/dri
    group_add:
      - "988"  # Your host's 'video' GID
      - "991"  # Your host's 'render' GID
    security_opt:
      - seccomp=unconfined
    ipc: host
    shm_size: 8gb
    ports:
      - "127.0.0.1:7865:7865"
    environment:
      - HSA_OVERRIDE_GFX_VERSION=11.0.0
      - PYTORCH_HIP_ALLOC_CONF=garbage_collection_threshold:0.6,max_split_size_mb:512
      - PIP_CACHE_DIR=/app/.pip_cache
      - HF_HOME=/app/.hf_cache
    volumes:
      - ./app:/app
      - ./models:/app/models
      - ./outputs:/app/outputs
    working_dir: /app
    command: >
      bash -c "
      apt-get update && apt-get install -y git libgl1 libglib2.0-0 &&
      if [ ! -d '/app/Fooocus/.git' ]; then
        echo 'Cloning Fooocus fresh...' &&
        rm -rf /app/Fooocus &&
        git clone https://github.com/lllyasviel/Fooocus.git /app/Fooocus
      fi &&
      rm -rf /app/Fooocus/models /app/Fooocus/outputs &&
      ln -s /app/models /app/Fooocus/models &&
      ln -s /app/outputs /app/Fooocus/outputs &&
      pip install --no-cache-dir -r /app/Fooocus/requirements_versions.txt &&
      pip install --no-cache-dir --upgrade \"gradio>=4.44.0\" jinja2 &&
      cd /app/Fooocus &&
      python3 entry_with_update.py --listen 0.0.0.0 --port 7865 --always-low-vram --attention-split
      "
```

- **Why `requirements_versions.txt` without reinstalling PyTorch:** The `rocm/pytorch:latest` base image already includes ROCm-enabled `torch` and `torchvision`. `pip` will detect the existing PyTorch installation and only install Fooocus's missing UI/image packages (`gradio`, `einops`, `onnxruntime`, `opencv-python-headless`, etc.). _(Note: If `opencv` complains about missing `libGL.so.1` on first boot, prepend `apt-get update && apt-get install -y libgl1 libglib2.0-0 &&` before `if [ ! -d '/app/Fooocus' ]` in the `command` block)._
    
- **Automatic Model Download:** Unlike ComfyUI, Fooocus automatically downloads its default SDXL model (`juggernautXL_v8Rundiffusion.safetensors`, ~6.6 GB) into your mounted `./models/checkpoints/` directory on first startup.

##### Step 4: Launch & Generate / Edit Images

**Start the container:** `docker compose up`
First boot takes a few minutes to pull the image, install dependencies, and download the ~6.6 GB Juggernaut XL checkpoint. Wait until you see `Running on local URL: [http://0.0.0.0:7865](http://0.0.0.0:7865)`).

**Open the UI:** Navigate to **`[http://127.0.0.1:7865](http://127.0.0.1:7865)`** in your browser.

**Generating Images:**
- Type a prompt in the main box and click **Generate**.
- Check **Advanced** to adjust aspect ratios, performance presets (**Speed** = 30 steps, ~35–50 sec on a 780M; **Lightning** = 4 steps if you load an SDXL Lightning model), and visual **Styles**.
 
**Editing Existing Images (Image Prompt, Upscale, & Inpainting):**
- Check **Input Image** below the prompt box to reveal the editing tabs:
	- **Upscale or Variation:** Drag an image in to upscale it 1.5x/2x or generate subtle/strong variations.
	- **Image Prompt:** Use existing images as style/composition references or face swaps.
	- **Inpaint or Outpaint:** Upload an image, brush over an area to replace/modify (or expand the canvas borders), type what you want in that region, and click **Generate**.

##### Step 5: Clean Tear-Down (Zero Dangling Files)
When you want to completely remove Fooocus, the downloaded models, and the container image from your system:
```bash
cd ~/Containers/fooocus
docker compose down --rmi all --volumes
cd ~
rm -rf ~/Containers/fooocus
```
