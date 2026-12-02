FROM debian:bookworm-slim

ARG GODOT_VERSION=4.7.2

# Godot headless is the whole relay; GDScript needs no other runtime.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl unzip \
      libfontconfig1 libfreetype6 libpulse0 libdbus-1-3 libxkbcommon0 \
      libwayland-client0 libwayland-cursor0 libwayland-egl1 libxext6 libxrender1 \
      libx11-6 libxcursor1 libxi6 libxinerama1 libxrandr2 libgl1 libasound2 libudev1 \
 && curl -fsSL "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip" -o /tmp/godot.zip \
 && unzip -q /tmp/godot.zip -d /usr/local/bin \
 && mv "/usr/local/bin/Godot_v${GODOT_VERSION}-stable_linux.x86_64" /usr/local/bin/godot \
 && chmod +x /usr/local/bin/godot \
 && rm /tmp/godot.zip \
 && apt-get purge -y curl unzip \
 && apt-get autoremove -y \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY . /app

ENV PORT=10000
EXPOSE 10000

# Render terminates TLS at the edge: clients use wss://, relay speaks plain ws:// inside.
# --no-auth allows players without accounts; proxy IP limits raised (Render shares one source IP).
CMD /bin/sh -c 'exec godot --headless --path /app --script net/server/signal_server.gd -- --port=${PORT:-10000} --bind=0.0.0.0 --behind-proxy --no-auth --max-conn-per-ip=512 --max-rooms-per-ip=64'
