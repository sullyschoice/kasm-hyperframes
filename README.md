# Kasm HyperFrames
HyperFrames (https://github.com/heygen-com/hyperframes) makes videos from HTML: describe the video to an AI agent, watch it in the Studio preview, and render an MP4. Packaged for Kasm Workspaces (https://kasmweb.com) together with Claude Code.

Load this image into Kasm Workspaces by adding the Sully's Choice Kasm Workspace Registry: https://sullyschoice.github.io/kasm-registry/

## What happens at launch
- Chrome opens HyperFrames Studio with a starter project, `~/HyperFrames/my-video`
- A terminal next to it runs Claude Code in the same folder, with the HyperFrames plugin already enabled

Sign in to Claude Code with your own account, then ask for a video:

```text
Using /hyperframes:hyperframes, make a 10-second product intro for https://example.com
```

Both can be reopened from the desktop icons. Without persistent profiles your sign-in and projects are gone when the session is destroyed, so download your videos first.

## What's included
- HyperFrames CLI and the matching Claude Code plugin with all of its bundled skills
- Claude Code and Node.js 24
- chrome-headless-shell and FFmpeg for rendering, whisper.cpp for transcription, Kokoro for local voiceovers (speech models download on first use)
- git, gh, jq, ripgrep, ImageMagick
- nomacs image viewer, the default for image files
- Everything in Kasm's Ubuntu Noble desktop image: Chrome, Firefox, GIMP, VLC, VS Code, OnlyOffice and more

A GPU is not required. HyperFrames needs shared memory for Chrome: use at least 512 MB (the Kasm default).

## Settings
| Environment variable | Default | Purpose |
| --- | --- | --- |
| `HYPERFRAMES_PROJECT_DIR` | `~/HyperFrames/my-video` | Project opened at launch |
| `HYPERFRAMES_NO_TELEMETRY` | `1` | HyperFrames usage data is off; set it to an empty value to follow HyperFrames' own default |
| `DISABLE_AUTOUPDATER` | `1` | Claude Code is updated by the monthly image rebuild; `claude update` works by hand |
| `DISABLE_CUSTOM_STARTUP` | unset | Set to `1` to start with an empty desktop |

## Tags
- `latest`, `1.19.0-rolling` - Kasm Workspaces 1.19 and older
- `1.20.0-rolling` - Kasm Workspaces 1.20 and newer

## Manual Run

```bash
sudo docker run --rm -it --shm-size=512m -p 6901:6901 -e VNC_PW=password sccr.sullyschoice.net/sullyschoice/kasm-hyperframes:latest
```

Access via your browser: `https://<your ip>:6901` username: `kasm_user` , password: `password`

## Build
```bash
sudo docker build -t hyperframes:latest -f Dockerfile .
# Kasm 1.20 variant
sudo docker build --build-arg BASE_TAG=develop -t hyperframes:1.20.0-rolling -f Dockerfile .
```
