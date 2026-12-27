#!/usr/bin/env bash
# Runs at image build time: menu entries, desktop icons and the default browser.
set -ex

shortcut() {
    cat > "/usr/share/applications/$1.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=$2
Comment=$3
Exec=$4
Icon=$5
Terminal=false
Categories=AudioVideo;Development;
DESKTOP
    cp "/usr/share/applications/$1.desktop" "$HOME/Desktop/"
    chmod +x "$HOME/Desktop/$1.desktop"
}

shortcut hyperframes-studio "HyperFrames Studio" "Open the video project in Chrome" \
    /opt/hyperframes/bin/studio.sh /opt/hyperframes/hyperframes.png
shortcut claude-code "Claude Code" "Ask Claude to make or change the video" \
    /opt/hyperframes/bin/claude_terminal.sh utilities-terminal

# Image viewer
cp /usr/share/applications/org.nomacs.ImageLounge.desktop "$HOME/Desktop/"
chmod +x "$HOME/Desktop/org.nomacs.ImageLounge.desktop"
# Skip its language prompt, which hides the first picture opened
mkdir -p "$HOME/.config/nomacs"
cat > "$HOME/.config/nomacs/Image Lounge.conf" <<'NOMACS'
[General]
firstTime=false

[AppSettings]
firstTime.nomacs.3=false
NOMACS

# Links opened by Claude Code (sign-in) and HyperFrames (previews) go to Chrome, images to nomacs
mkdir -p "$HOME/.config"
cat > "$HOME/.config/mimeapps.list" <<'MIME'
[Default Applications]
x-scheme-handler/http=google-chrome.desktop
x-scheme-handler/https=google-chrome.desktop
text/html=google-chrome.desktop
video/mp4=vlc.desktop
image/png=org.nomacs.ImageLounge.desktop
image/jpeg=org.nomacs.ImageLounge.desktop
image/webp=org.nomacs.ImageLounge.desktop
image/gif=org.nomacs.ImageLounge.desktop
image/bmp=org.nomacs.ImageLounge.desktop
image/tiff=org.nomacs.ImageLounge.desktop
MIME
