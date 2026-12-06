FROM golang:1.26-bookworm AS build
RUN git clone https://github.com/mahsanet/natproxy.git /nat && cd /nat && git checkout b201e50aa42842c97a816b2ccc92dc8701bbd88a && cd signaling-server && CGO_ENABLED=0 go build -trimpath -o /natproxy-signaling .
RUN git clone https://github.com/anywherelan/awl-bootstrap-node.git /awl && cd /awl && git checkout f7b37b8c5d3ec5d8085f2549cf7b97f4d8624c37 && CGO_ENABLED=0 go build -trimpath -o /awl-bootstrap-node .
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates python3 python3-yaml tini && rm -rf /var/lib/apt/lists/*
COPY --from=build /natproxy-signaling /usr/local/bin/
COPY --from=build /awl-bootstrap-node /usr/local/bin/
COPY start.sh /usr/local/bin/start-relay
RUN chmod 755 /usr/local/bin/start-relay
ENTRYPOINT ["/usr/bin/tini","--","/usr/local/bin/start-relay"]
