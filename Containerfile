FROM python:3.11-bookworm AS base

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    # X11 tooling for smoke checks
    x11-utils \
    # OpenGL tooling for smoke checks
    mesa-utils \
    # Qt (PySide6) runtime deps for xcb platform plugin
    libxcb-cursor0 \
    libxkbcommon-x11-0 \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-randr0 \
    libxcb-render0 \
    libxcb-render-util0 \
    libxcb-shape0 \
    libxcb-shm0 \
    libxcb-sync1 \
    libxcb-xfixes0 \
    libxcb-xinerama0 \
    libxcb-xkb1 \
    libxrender1 \
    libxi6 \
    libxext6 \
    libxfixes3 \
    libxrandr2 \
    libxss1 \
    libxtst6 \
    libglib2.0-0 \
    libdbus-1-3 \
    libfontconfig1 \
    libfreetype6 \
    libsm6 \
    libice6 \
    libgl1 \
    libegl1 \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app

CMD ["python", "main.py"]


FROM base AS novnc

RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb \
    fluxbox \
    x11vnc \
    novnc \
    websockify \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 6080

# Runs a lightweight desktop + VNC + noVNC bridge, then starts the app with DISPLAY=:1.
CMD ["bash", "-lc", "set -euo pipefail; export DISPLAY=:1; Xvfb :1 -screen 0 1280x800x24 -nolisten tcp & sleep 0.2; fluxbox >/tmp/fluxbox.log 2>&1 & x11vnc -display :1 -nopw -forever -shared -rfbport 5900 >/tmp/x11vnc.log 2>&1 & websockify --web=/usr/share/novnc/ 6080 localhost:5900 >/tmp/websockify.log 2>&1 & exec python main.py"]
