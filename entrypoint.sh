#!/bin/sh
# SOCKS5 on :1080 with username/password auth. Env: MODE (direct|warp), PROXY_USER, PROXY_PASS (letters/digits only);
# warp also WG_PRIVATE_KEY, WG_ADDRESS (from a wgcf profile), optional WG_PEER_PUBLIC_KEY, WG_ENDPOINT.
set -eu
: "${PROXY_USER:?PROXY_USER missing}" "${PROXY_PASS:?PROXY_PASS missing}"
case "${MODE:-direct}" in
  direct)
    exec gost -L "socks5://${PROXY_USER}:${PROXY_PASS}@:1080" ;;
  warp)
    : "${WG_PRIVATE_KEY:?WG_PRIVATE_KEY missing}" "${WG_ADDRESS:?WG_ADDRESS missing}"
    umask 077
    cat > /tmp/wireproxy.conf <<CONF
[Interface]
PrivateKey = ${WG_PRIVATE_KEY}
Address = ${WG_ADDRESS}
DNS = 1.1.1.1, 1.0.0.1
MTU = 1280

[Peer]
PublicKey = ${WG_PEER_PUBLIC_KEY:-bmXOC+F1FxEMF9dyiK2H5/1SUtzH0JuVo51h2wPfgyo=}
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = ${WG_ENDPOINT:-engage.cloudflareclient.com:2408}

[Socks5]
BindAddress = 0.0.0.0:1080
Username = ${PROXY_USER}
Password = ${PROXY_PASS}
CONF
    exec wireproxy -c /tmp/wireproxy.conf ;;
  *) echo "unknown MODE ${MODE}" >&2; exit 2 ;;
esac
