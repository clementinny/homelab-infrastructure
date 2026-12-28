from http.server import BaseHTTPRequestHandler, HTTPServer


class Mock(BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers["Content-Length"]))
        print("DISCORD", body.decode(), flush=True)
        self.send_response(204)
        self.end_headers()


HTTPServer(("0.0.0.0", 8080), Mock).serve_forever()
