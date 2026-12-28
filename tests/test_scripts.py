"""Runs the three scripts against small test pages on this computer: python3 -m unittest discover tests"""
import csv
import io
import json
import subprocess
import sys
import threading
import unittest
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "skills"
P = 8765
B = f"http://127.0.0.1:{P}"
ALT = f'<link rel="alternate" hreflang="en" href="{B}/en/"><link rel="alternate" hreflang="de" href="{B}/de/">'
PAGES = {
    "/good/": (200, {}, f'<!doctype html><html lang="en"><head><title>A useful title for this page</title><meta name="description" content="{"x" * 100}"><meta name="viewport" content="width=device-width"><link rel="canonical" href="{B}/good/"><meta property="og:title" content="a"><meta property="og:image" content="b"><script type="application/ld+json">{{"@type":"Article"}}</script></head><body><h1>One <em>heading</em></h1><svg><title>icon</title></svg><img src="a.png" alt=""></body></html>'),
    "/bad/": (200, {"X-Robots-Tag": "noindex"}, '<html><head><script type="application/ld+json">{broken</script></head><body><h1>a</h1><h1>b</h1><img src="a.png"></body></html>'),
    "/old/": (301, {"Location": "/older/"}, ""),
    "/older/": (302, {"Location": "/good/"}, ""),
    "/private/x": (200, {}, "<title>x</title>"),
    "/robots.txt": (200, {"Content-Type": "text/plain"}, f"User-agent: *\nDisallow: /private/\nSitemap: {B}/sitemap.xml\n"),
    "/l1": (200, {}, '<p><a href="https://www.example.com/a" rel="noopener">My <b>anchor</b></a></p>'),
    "/l2": (200, {}, '<a rel="ugc nofollow" href="https://example.com/b">b</a>'),
    "/l3": (200, {}, '<meta name="robots" content="noindex, nofollow"><a href="https://shop.example.com/">c</a>'),
    "/l4": (200, {}, '<a href="https://notexample.com/">d</a>'),
    "/en/": (200, {}, ALT),
    "/de/": (200, {}, ALT),
    "/uk/": (200, {}, f'<link rel="alternate" hreflang="en-UK" href="{B}/uk/"><link rel="alternate" hreflang="de" href="{B}/de/"><link rel="alternate" hreflang="fr" href="{B}/missing/">'),
}


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        status, headers, body = PAGES.get(self.path, (404, {}, "missing"))
        self.send_response(status)
        for k, v in {"Content-Type": "text/html; charset=utf-8", **headers}.items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(body.encode())

    def log_message(self, *args):
        pass


def run(script, *args):
    env = {"PATH": "/usr/bin:/bin", "no_proxy": "*", "NO_PROXY": "*"}
    r = subprocess.run([sys.executable, str(ROOT / script), *args], capture_output=True, text=True, env=env, timeout=60)
    return r.stdout, r.stderr


class Scripts(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = HTTPServer(("127.0.0.1", P), Handler)
        threading.Thread(target=cls.server.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def page(self, path):
        out, err = run("seo-page-check/scripts/page_check.py", B + path, "--json")
        return {c["check"]: c for c in json.loads(out)["checks"]}

    def test_good_page(self):
        c = self.page("/good/")
        self.assertEqual({k for k, v in c.items() if v["result"] != "pass"}, {"HTTPS"})
        self.assertEqual(c["H1"]["detail"], "One heading")

    def test_bad_page(self):
        c = self.page("/bad/")
        for name in ("Indexing allowed", "Title", "Meta description", "Mobile viewport", "Structured data"):
            self.assertEqual(c[name]["result"], "fail", name)
        self.assertEqual(c["H1"]["result"], "warn")

    def test_redirects_and_robots(self):
        self.assertEqual(self.page("/old/")["Redirects"]["result"], "warn")
        self.assertEqual(self.page("/private/x")["robots.txt"]["result"], "fail")

    def test_links(self):
        path = Path(__file__).with_name("links.tmp.csv")
        path.write_text("name,url\n" + "".join(f"n,{B}/l{i}\n" for i in range(1, 6)))
        try:
            out, _ = run("backlink-check/scripts/link_check.py", "example.com", str(path), "--delay", "0")
        finally:
            path.unlink()
        rows = list(csv.DictReader(io.StringIO(out)))
        self.assertEqual([r["result"] for r in rows],
                         ["live, followed", "live, not followed", "live, not followed", "link not found", "page gone"])
        self.assertEqual(rows[0]["anchor"], "My anchor")
        self.assertEqual(rows[2]["indexable"], "no")

    def test_hreflang(self):
        out, _ = run("hreflang-check/scripts/hreflang_check.py", f"{B}/en/", "--delay", "0")
        self.assertIn("No problems found", out)
        out, _ = run("hreflang-check/scripts/hreflang_check.py", f"{B}/uk/", "--delay", "0")
        for text in ("use GB", "has no link back", "answers with 404"):
            self.assertIn(text, out)


if __name__ == "__main__":
    unittest.main()
