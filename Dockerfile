# Kasm base image tag. Images built on 1.20+ bases do not run on Kasm 1.19 and older.
#   1.19.0-rolling-daily -> Kasm 1.19 and older (default)
#   develop              -> Kasm 1.20 (until a 1.20 rolling base tag is published)
ARG BASE_TAG=1.19.0-rolling-daily

FROM kasmweb/ubuntu-noble-desktop:${BASE_TAG}
USER root

ENV HOME=/home/kasm-default-profile
ENV STARTUPDIR=/dockerstartup
ENV INST_SCRIPTS=$STARTUPDIR/install
WORKDIR $HOME

######### Customize Container Here ###########

# System packages, Node.js, FFmpeg, whisper.cpp and Kokoro
COPY ./src/hyperframes/install/install_tools.sh $INST_SCRIPTS/hyperframes/
RUN bash $INST_SCRIPTS/hyperframes/install_tools.sh && rm -rf $INST_SCRIPTS/hyperframes/

# HyperFrames CLI, its render browser, Claude Code and the HyperFrames plugin (skills)
COPY ./src/hyperframes/install/install_hyperframes.sh $INST_SCRIPTS/hyperframes/
RUN bash $INST_SCRIPTS/hyperframes/install_hyperframes.sh && rm -rf $INST_SCRIPTS/hyperframes/

COPY ./src/hyperframes/hyperframes.png /opt/hyperframes/hyperframes.png
COPY ./src/hyperframes/scripts/ /opt/hyperframes/bin/
RUN bash /opt/hyperframes/bin/desktop_shortcuts.sh && rm /opt/hyperframes/bin/desktop_shortcuts.sh && \
 chmod +x /opt/hyperframes/bin/*.sh && \
 mv /opt/hyperframes/bin/custom_startup.sh $STARTUPDIR/custom_startup.sh

ENV PATH=/opt/npm-global/bin:$PATH
# Render browser, speech-to-text and text-to-speech baked into the image
ENV HYPERFRAMES_BROWSER_PATH=/opt/hyperframes/chrome-headless-shell
ENV HYPERFRAMES_WHISPER_PATH=/usr/local/bin/whisper-cli
ENV HYPERFRAMES_PYTHON=/opt/hyperframes/python/bin/python3
# No HyperFrames usage data unless the user opts in by setting this to an empty value
ENV HYPERFRAMES_NO_TELEMETRY=1
# The HyperFrames plugin is loaded in place from here (see custom_startup.sh for enabling it)
ENV CLAUDE_CODE_PLUGIN_SEED_DIR=/opt/claude-seed
# The monthly image rebuild brings updates; "claude update" still works by hand
ENV DISABLE_AUTOUPDATER=1

######### End Customizations ###########

RUN chown 1000:0 $HOME
RUN $STARTUPDIR/set_user_permission.sh $HOME

ENV HOME=/home/kasm-user
WORKDIR $HOME
RUN mkdir -p $HOME && chown -R 1000:0 $HOME

USER 1000
