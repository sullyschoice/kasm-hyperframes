#!/usr/bin/env bash
# Command line tools HyperFrames and Claude Code rely on.
set -ex

# Keep these in sync with what HyperFrames tests against:
#   FFmpeg      -> Dockerfile.test in heygen-com/hyperframes
#   whisper.cpp -> packages/cli/src/whisper/manager.ts in heygen-com/hyperframes
FFMPEG_URL=https://github.com/BtbN/FFmpeg-Builds/releases/download/autobuild-2026-08-31-13-27/ffmpeg-n8.1.2-50-g1a748fe2cd-linux64-gpl-8.1.tar.xz
FFMPEG_SHA256=c733b4b2951e5957e15505f788b2c65a7a41b6da4b289e295852cc38079b4d2b
WHISPER_TAG=v1.9.5
WHISPER_COMMIT=d1be6fde11ac6e0407606b4e42fe72d34add8037

curl -fsSL https://deb.nodesource.com/setup_24.x -o /tmp/nodesource_setup.sh
bash /tmp/nodesource_setup.sh
rm /tmp/nodesource_setup.sh

apt-get install -y --no-install-recommends \
        nodejs \
        ca-certificates \
        curl \
        fontconfig \
        fonts-dejavu-core \
        fonts-liberation \
        fonts-noto-cjk \
        fonts-noto-color-emoji \
        fonts-noto-core \
        gh \
        git \
        imagemagick \
        jq \
        nomacs \
        python3-venv \
        ripgrep \
        unzip \
        wmctrl \
        xdg-utils \
        xz-utils \
        zip

# FFmpeg: the build HyperFrames tests with, ahead of Ubuntu's older one on PATH
curl -fsSL -o /tmp/ffmpeg.tar.xz "$FFMPEG_URL"
echo "$FFMPEG_SHA256  /tmp/ffmpeg.tar.xz" | sha256sum -c -
tar -xJf /tmp/ffmpeg.tar.xz -C /usr/local/bin --strip-components=2 --wildcards '*/bin/ffmpeg' '*/bin/ffprobe'
rm /tmp/ffmpeg.tar.xz

# whisper.cpp for "hyperframes transcribe". GGML_NATIVE=OFF so the binary isn't tied to
# the CPU of the build machine.
BUILD_DEPS="cmake g++ make"
apt-get install -y --no-install-recommends $BUILD_DEPS
git clone -q --depth 1 --branch "$WHISPER_TAG" https://github.com/ggml-org/whisper.cpp.git /tmp/whisper.cpp
[ "$(git -C /tmp/whisper.cpp rev-parse HEAD)" = "$WHISPER_COMMIT" ]
cmake -S /tmp/whisper.cpp -B /tmp/whisper.cpp/build -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_SHARED_LIBS=OFF -DGGML_NATIVE=OFF -DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_SERVER=OFF
cmake --build /tmp/whisper.cpp/build --target whisper-cli -j "$(nproc)"
install -m 755 /tmp/whisper.cpp/build/bin/whisper-cli /usr/local/bin/whisper-cli
rm -rf /tmp/whisper.cpp
apt-get purge -y --auto-remove $BUILD_DEPS

# Kokoro for local voiceovers ("hyperframes tts"); models download on first use
mkdir -p /opt/hyperframes
python3 -m venv /opt/hyperframes/python
/opt/hyperframes/python/bin/pip install --no-cache-dir kokoro-onnx soundfile

apt-get clean
rm -rf /var/lib/apt/lists/*
