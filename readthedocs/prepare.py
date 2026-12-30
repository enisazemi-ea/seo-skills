"""Copies the pages from docs/*.mdx to readthedocs/pages/*.md for MkDocs."""
import pathlib
import re

here = pathlib.Path(__file__).parent
out = here / "pages"
out.mkdir(exist_ok=True)
names = [p.stem for p in (here.parent / "docs").glob("*.mdx")]
for path in (here.parent / "docs").glob("*.mdx"):
    text = path.read_text(encoding="utf-8")
    title = re.search(r"^title:\s*(.+)$", text, re.M)
    text = re.sub(r"\A---\n.*?\n---\n", "", text, flags=re.S)
    for name in names:
        text = text.replace(f"](/{name})", f"]({name}.md)")
    text = text.replace("](/)", "](index.md)")
    if title and not text.lstrip().startswith("# "):
        text = f"# {title.group(1).strip(chr(34))}\n\n{text.lstrip()}"
    (out / f"{path.stem}.md").write_text(text, encoding="utf-8")
    print("written", path.stem)
