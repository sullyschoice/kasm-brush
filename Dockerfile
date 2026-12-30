# Kasm base image tag. Images built on 1.20+ bases do not run on Kasm 1.19 and older.
#   1.19.0-rolling-daily -> Kasm 1.19 and older (default)
#   develop              -> Kasm 1.20 (until a 1.20 rolling base tag is published)
ARG BASE_TAG=1.19.0-rolling-daily
# COLMAP and LichtFeld Studio take hours to compile, so they come from their own workspace images.
# Both are built on Ubuntu Noble, and the programs don't depend on the Kasm version.
ARG COLMAP_IMAGE=sccr.sullyschoice.net/sullyschoice/kasm-colmap:1.19.0-rolling
ARG LICHTFELD_IMAGE=sccr.sullyschoice.net/sullyschoice/kasm-lichtfeld-studio:1.19.0-rolling

FROM ${COLMAP_IMAGE} AS colmap
USER root
COPY ./src/parts/collect_colmap.sh /tmp/
RUN bash /tmp/collect_colmap.sh

FROM ${LICHTFELD_IMAGE} AS lichtfeld
USER root
COPY ./src/parts/collect_lichtfeld.sh ./src/parts/lichtfeld_exclude.txt /tmp/
RUN bash /tmp/collect_lichtfeld.sh

FROM node:24-bookworm-slim AS supersplat
ARG SUPERSPLAT_VERSION=v3.10.2
ADD https://github.com/playcanvas/supersplat.git#${SUPERSPLAT_VERSION} /src
WORKDIR /src
RUN npm ci --no-audit --no-fund && npm run build && cp LICENSE dist/ && find dist -name '*.map' -delete

# Starts Docker by itself, and already has Google Chrome
FROM kasmweb/ubuntu-noble-dind:${BASE_TAG}
USER root

ENV HOME=/home/kasm-default-profile
ENV STARTUPDIR=/dockerstartup
ENV INST_SCRIPTS=$STARTUPDIR/install
WORKDIR $HOME

######### Customize Container Here ###########

ENV DISABLE_AUTOUPDATER=1 \
    PATH=/opt/npm-global/bin:$PATH

COPY ./src/splat/install/install_tools.sh /tmp/install/
RUN bash /tmp/install/install_tools.sh

COPY ./src/splat/infinisplat/ ./src/splat/install/install_infinisplat.sh /tmp/install/
RUN bash /tmp/install/install_infinisplat.sh

COPY --from=colmap /out/ /
COPY --from=lichtfeld /out/ /
COPY --from=supersplat /src/dist/ /opt/supersplat/

# Brush release to install: "latest" or a tag such as v0.3.0
ARG BRUSH_VERSION=latest
COPY ./src/brush/install/ /tmp/install/brush/
RUN BRUSH_VERSION=${BRUSH_VERSION} bash /tmp/install/brush/install_brush.sh

# Lets the apps draw and compute on an NVIDIA GPU
ENV NVIDIA_DRIVER_CAPABILITIES=all

# The base image's custom_startup.sh stays: it starts Docker. Nothing else opens by itself.
COPY ./src/splat/icons/ /opt/splat/icons/
COPY ./src/splat/project/ /opt/splat/project/
COPY ./src/splat/scripts/ /opt/splat/scripts/
COPY ./src/splat/install/finish.sh /tmp/install/
RUN bash /tmp/install/finish.sh && rm -rf /tmp/install

######### End Customizations ###########

RUN chown 1000:0 $HOME
RUN $STARTUPDIR/set_user_permission.sh $HOME

ENV HOME=/home/kasm-user
WORKDIR $HOME
RUN mkdir -p $HOME && chown -R 1000:0 $HOME

USER 1000
