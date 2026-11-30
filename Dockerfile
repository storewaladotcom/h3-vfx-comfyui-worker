FROM runpod/worker-comfyui:5.11.0-base

# Install required custom node packs for Mickmumpitz H3-VFX workflows
RUN comfy-node-install \
    comfyui-kjnodes \
    comfyui-mickmumpitz-nodes \
    rgthree-comfy \
    comfyui_cotracker_node \
    Comfyui-MMH3-UltimateUpscale

# Map Runpod Network Volume model subdirectories (/runpod-volume/models/...)
COPY extra_model_paths.yaml /comfyui/extra_model_paths.yaml
