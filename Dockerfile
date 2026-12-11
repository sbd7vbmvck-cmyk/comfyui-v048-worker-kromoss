FROM runpod/worker-comfyui:5.10.0-base

# Override at build time if you want a specific tag, e.g. --build-arg COMFYUI_TAG=v0.48.2
ARG COMFYUI_TAG=v0.48.2

WORKDIR /comfyui

# 1. Update ComfyUI to the requested release tag and install core requirements
RUN git fetch --all --tags \
    && git checkout "${COMFYUI_TAG}" \
    && pip install --no-cache-dir -r requirements.txt

# 2. Bake weights from separate Hugging Face repos into ComfyUI model folders
RUN mkdir -p models/diffusion_models models/loras models/text_encoders models/vae \
    && wget -q -O models/diffusion_models/kromoss_int8_convrot_OPD-priming.safetensors "https://huggingface.co/lodestones/Kromoss/resolve/main/diffusion_models/kromoss_int8_convrot_OPD-priming.safetensors" \
    && wget -q -O models/loras/opd-priming-8-steps-dmd-lora_cfg-static_46000.safetensors "https://huggingface.co/lodestones/Kromoss/resolve/main/experimental/opd-priming-8-steps-dmd-lora_cfg-static_46000.safetensors" \
    && wget -q -O models/text_encoders/qwen3.5_9b_int8_convrot.safetensors "https://huggingface.co/Comfy-Org/MOSS-Image/resolve/main/text_encoders/qwen3.5_9b_int8_convrot.safetensors" \
    && wget -q -O models/vae/flux2-vae_small.safetensors "https://huggingface.co/lodestones/Kromoss/resolve/main/vae/flux2-vae_small.safetensors" \
