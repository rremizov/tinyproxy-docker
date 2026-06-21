FROM debian:bookworm-slim AS build-stage

ENV DEBIAN_FRONTEND noninteractive
RUN apt-get update && \
    apt-get --yes upgrade && \
    apt-get --yes install git build-essential automake && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN adduser --shell /bin/false builder
USER builder

WORKDIR /home/builder
ARG GIT_REPO=https://github.com/tinyproxy/tinyproxy.git
ARG GIT_TAG=1.11.3
RUN git clone --depth 1 $GIT_REPO --branch $GIT_TAG tinyproxy

WORKDIR /home/builder/tinyproxy
RUN ./autogen.sh && \
    LDFLAGS=-static ./configure \
      --prefix= \
      --disable-xtinyproxy \
      --disable-filter \
      --disable-upstream \
      --disable-reverse \
      --disable-transparent \
      --disable-manpage_support
RUN make

FROM alpine:3 AS run-stage

ARG USER_ID=1000

COPY --from=build-stage --chown=0 /home/builder/tinyproxy/src/tinyproxy /
COPY --chown=${USER_ID} tinyproxy.conf /etc/tinyproxy/tinyproxy.conf

USER ${USER_ID}
CMD ["/tinyproxy", "-d", "-c", "/etc/tinyproxy/tinyproxy.conf"]

