import json
import os
import socket
from http.server import BaseHTTPRequestHandler, HTTPServer


def get_config(key: str, default: str) -> str:
    config_path = f"/etc/config/{key}"
    try:
        with open(config_path, "r", encoding="utf-8") as f:
            val = f.read().strip()
            if val:
                return val
    except OSError:
        pass
    return os.environ.get(key, default)


class RequestHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/":
            payload = {
                "app": get_config("APP_NAME", "unknown"),
                "version": get_config("VERSION", "0.0.0"),
                "pod": socket.gethostname(),
            }
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(json.dumps(payload).encode("utf-8"))

        elif self.path == "/healthz":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(b"ok")

        else:
            self.send_response(404)
            self.end_headers()


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 8080))
    server = HTTPServer(("0.0.0.0", port), RequestHandler)
    print(f"Listening on port {port}...")
    server.serve_forever()
