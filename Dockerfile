FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979
ARG TARGETARCH
ADD samebox-linux-${TARGETARCH}.tar.gz /opt/
RUN ln -s /opt/samebox/samebox /usr/local/bin/samebox && useradd -m box && mkdir /box /state && chown box /box /state && chmod 700 /state
USER box
ENV SAMEBOX_HOME=/state MALLOC_ARENA_MAX=1
VOLUME ["/box", "/state"]
EXPOSE 47320/tcp 47321/udp
CMD ["samebox", "serve"]
