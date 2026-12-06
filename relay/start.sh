#!/bin/bash
set -euo pipefail
umask 077
mkdir -p /data/awl
cd /data/awl
if [[ ! -s config.yaml ]]; then
  /usr/local/bin/awl-bootstrap-node -generate-config
fi
python3 - <<'PY'
import yaml
p='config.yaml'
with open(p) as f: c=yaml.safe_load(f)
c['P2pNode']['ListenAddresses']=['/ip4/0.0.0.0/tcp/6150']
c['DisablePprof']=True
c['HttpListenAddress']='127.0.0.1:9010'
with open(p+'.new','w') as f: yaml.safe_dump(c,f)
import os
os.replace(p+'.new',p)
print('AWL peer ID:', c['P2pNode']['PeerID'], flush=True)
PY
# UDP is opt-in until dedicated Fly IPv4 and relay abuse controls are verified.
relay=""
if [[ "${ENABLE_NAT_UDP:-false}" == "true" ]]; then relay="fly-global-services:3478"; fi
/usr/local/bin/natproxy-signaling -signaling-addr :8080 -discovery-addr "" -relay "$relay" &
nat=$!
/usr/local/bin/awl-bootstrap-node &
awl=$!
trap 'kill "$nat" "$awl" 2>/dev/null || true; wait || true' TERM INT EXIT
wait -n "$nat" "$awl"
exit 1
