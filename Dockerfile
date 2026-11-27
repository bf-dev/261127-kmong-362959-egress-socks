# Authenticated SOCKS5 egress image (gost direct or wireproxy WARP).
# MODE=direct: gost, egress = the host's own IP. MODE=warp: wireproxy, egress = Cloudflare WARP from the host's colo.
# Credentials and WireGuard keys come only from runtime env (Coolify), never from this repo.
FROM alpine:3.20
RUN apk add --no-cache ca-certificates curl \
 && case "$(uname -m)" in aarch64) A=arm64 ;; x86_64) A=amd64 ;; *) echo "unsupported arch $(uname -m)"; exit 1 ;; esac \
 && curl -fsSL "https://github.com/go-gost/gost/releases/download/v3.3.3/gost_3.3.3_linux_${A}.tar.gz" | tar xz -C /usr/local/bin gost \
 && curl -fsSL "https://github.com/windtf/wireproxy/releases/download/v1.1.3/wireproxy_linux_${A}.tar.gz" | tar xz -C /usr/local/bin wireproxy \
 && gost -V && wireproxy --version
COPY entrypoint.sh /entrypoint.sh
EXPOSE 1080
ENTRYPOINT ["/bin/sh", "/entrypoint.sh"]
