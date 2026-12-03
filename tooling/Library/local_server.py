"""Serves app_under_test/ on a free local port, for ENV:local runs and CI."""
from __future__ import annotations

import functools
import http.server
import socketserver
import threading
from pathlib import Path

from robot.api.deco import keyword, library

APP_DIR = Path(__file__).resolve().parent.parent.parent / "app_under_test"


class _QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args) -> None:
        pass


@library(scope="GLOBAL")
class local_server:  # noqa: N801  (module name = library name, as Robot expects)
    def __init__(self) -> None:
        self._httpd: socketserver.TCPServer | None = None

    @keyword("Start Local Todo App")
    def start(self) -> str:
        """Start serving the bundled app once per run and return its URL."""
        if self._httpd is None:
            handler = functools.partial(_QuietHandler, directory=str(APP_DIR))
            self._httpd = socketserver.ThreadingTCPServer(("127.0.0.1", 0), handler)
            self._httpd.daemon_threads = True
            threading.Thread(target=self._httpd.serve_forever, daemon=True).start()
        return f"http://127.0.0.1:{self._httpd.server_address[1]}/"

    @keyword("Stop Local Todo App")
    def stop(self) -> None:
        if self._httpd:
            self._httpd.shutdown()
            self._httpd = None
