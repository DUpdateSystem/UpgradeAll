# UpgradeAll Web UI container.
#
# Build context:
#   amd64/, arm64/, riscv64/   output of tools/build-webui-container-binaries.sh
#   web/                       output of node tools/package_web_ui.mjs
#
#   docker buildx build --platform linux/amd64 -f deploy/webui/Dockerfile -t upgradeall-webui <context> --load
#   docker run -d -p 127.0.0.1:6262:6262 -v upgradeall-data:/data --name upgradeall-webui upgradeall-webui
#   docker logs upgradeall-webui    # contains the login URL with the access token

FROM debian:trixie-slim

ARG TARGETARCH

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates tini \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --gid 10001 upgradeall \
 && useradd --uid 10001 --gid upgradeall --create-home --home-dir /home/upgradeall --shell /usr/sbin/nologin upgradeall \
 && install -d -o 10001 -g 10001 -m 0750 /data

COPY --chmod=0755 ${TARGETARCH}/upgradeall-webui ${TARGETARCH}/getter-cli /opt/upgradeall/
COPY web/ /opt/upgradeall/web/
COPY --chmod=0755 upgradeall-webui-entrypoint /usr/local/bin/upgradeall-webui-entrypoint

LABEL org.opencontainers.image.title="UpgradeAll Web UI" \
      org.opencontainers.image.description="UpgradeAll cross-platform app and package updater Web UI" \
      org.opencontainers.image.source="https://github.com/DUpdateSystem/UpgradeAll" \
      org.opencontainers.image.url="https://up-a.org" \
      org.opencontainers.image.licenses="GPL-3.0"

ENV HOME=/home/upgradeall \
    UPA_WEBUI_BIND=0.0.0.0 \
    UPA_WEBUI_DATA_DIR=/data

USER 10001:10001
WORKDIR /home/upgradeall
VOLUME ["/data"]
EXPOSE 6262
STOPSIGNAL SIGTERM
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/upgradeall-webui-entrypoint"]
