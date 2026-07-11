ARG ALPINE_VERSION=3.24
ARG PORTR_VERSION=0.0.28-beta
ARG PORTR_SHA256=f0c59a0f56979e4e2b4f5e9971228ab9e5df3a8ebc44aa4b6a60ebcae2011796

FROM alpine:${ALPINE_VERSION} AS downloader
ARG PORTR_VERSION
ARG PORTR_SHA256

RUN apk add --no-cache curl unzip

RUN set -eux; \
    curl -fsSL "https://github.com/amalshaji/portr/releases/download/${PORTR_VERSION}/portr_${PORTR_VERSION}_Linux_x86_64.zip" -o /tmp/portr.zip; \
    echo "${PORTR_SHA256}  /tmp/portr.zip" | sha256sum -c -; \
    unzip -p /tmp/portr.zip portr > /usr/local/bin/portr; \
    chmod 0755 /usr/local/bin/portr

FROM alpine:${ALPINE_VERSION}

RUN addgroup -S portr \
    && adduser -S -D -h /home/portr -s /sbin/nologin -G portr portr

COPY --from=downloader /usr/local/bin/portr /usr/local/bin/portr
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod 0755 /usr/local/bin/entrypoint.sh \
    && chown -R portr:portr /home/portr

USER portr:portr
WORKDIR /home/portr
ENV HOME=/home/portr

ENTRYPOINT ["entrypoint.sh"]
