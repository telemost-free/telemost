#!/bin/sh
set -e
python3 - <<'PY'
import http.client
import socket


class DockerSocket(http.client.HTTPConnection):
    def connect(self):
        self.sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.sock.settimeout(self.timeout)
        self.sock.connect("/var/run/docker.sock")


conn = DockerSocket("localhost", timeout=10)
conn.request("POST", "/containers/telemost-nginx-nginx-1/kill?signal=SIGHUP")
resp = conn.getresponse()
if resp.status not in (200, 204):
    raise SystemExit(f"nginx reload failed: {resp.status} {resp.read().decode()}")
PY
