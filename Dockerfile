FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://open-codereview.ai/install.sh -o /tmp/install.sh \
    && sh /tmp/install.sh \
    && rm /tmp/install.sh

ENTRYPOINT ["ocr"]
