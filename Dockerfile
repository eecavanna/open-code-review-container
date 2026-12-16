FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://open-codereview.ai/install.sh -o /tmp/install.sh \
    && sh /tmp/install.sh \
    && rm /tmp/install.sh

ARG CODE_DIR="/code"
WORKDIR ${CODE_DIR}

# Allow Git to operate normally in the repository at $CODE_DIR, regardless of which user owns it.
# Docs: https://git-scm.com/docs/git-config/2.36.0#Documentation/git-config.txt-safedirectory
RUN git config --system --add safe.directory "${CODE_DIR}"

ENTRYPOINT ["ocr"]
