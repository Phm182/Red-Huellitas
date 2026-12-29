import sys,threading,http.server,functools
from playwright.sync_api import sync_playwright
class Q(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a): pass
def server(d='/home/claude/g3d',p=8123):
    s=http.server.ThreadingHTTPServer(('127.0.0.1',p),functools.partial(Q,directory=d)); threading.Thread(target=s.serve_forever,daemon=True).start(); return s
def nav(pw): return pw.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'])
