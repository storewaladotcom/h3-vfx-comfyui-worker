FROM runpod/worker-comfyui:5.10.0-base

# Ensure ffmpeg is available for LoadVideo / SaveVideo nodes
RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg && \
    rm -rf /var/lib/apt/lists/*

# Upgrade ComfyUI to >= 0.44 (required for MiniMax H3, SDPose, Depth Anything 3, and SAM 3 core nodes)
RUN cd /comfyui && \
    git fetch origin master --depth 1 && \
    git reset --hard FETCH_HEAD && \
    python -m pip install --no-cache-dir -r requirements.txt

# Install required custom node packs for Mickmumpitz H3-VFX workflows
RUN comfy-node-install \
    comfyui-kjnodes \
    comfyui-mickmumpitz-nodes \
    rgthree-comfy

# Optional H3-IMAGE upscale node pack
RUN git clone --depth 1 https://github.com/bbaudio-2025/Comfyui-MMH3-UltimateUpscale.git /comfyui/custom_nodes/Comfyui-MMH3-UltimateUpscale && \
    if [ -f /comfyui/custom_nodes/Comfyui-MMH3-UltimateUpscale/requirements.txt ]; then \
        python -m pip install --no-cache-dir -r /comfyui/custom_nodes/Comfyui-MMH3-UltimateUpscale/requirements.txt; \
    fi

# Map Runpod Network Volume model subdirectories (/runpod-volume/models/...)
COPY extra_model_paths.yaml /comfyui/extra_model_paths.yaml
