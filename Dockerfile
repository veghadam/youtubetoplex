# ChannelHoarder with a fresh yt-dlp baked in.
#
# The upstream image ships whatever yt-dlp was current when it was built, and it
# does not update it at runtime. YouTube breaks old yt-dlp releases within weeks
# (downloads start, then fail with "HTTP Error 403: Forbidden"), and anything
# pip-installed inside a running container is lost when it is recreated.
# Rebuild (`docker compose build --pull`) to pick up a newer yt-dlp.
ARG BASE_IMAGE=ghcr.io/sworcery/channelhoarder:latest
FROM ${BASE_IMAGE}
RUN pip install --no-cache-dir --upgrade "yt-dlp[default]" \
 && yt-dlp --version
