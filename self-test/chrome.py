# -*- coding: utf-8 -*-
"""Write the shared drpranayjha.com header and footer into the simulator and self-test pages.

    python -X utf8 chrome.py

Each index.html holds the markers <!--chrome:head-->...<!--/chrome:head--> and <!--chrome:foot-->...<!--/chrome:foot-->;
everything between them is replaced. Menu links were copied from the live site on 2026-12-11.
chrome.css is copied next to each page.
"""
import shutil
from pathlib import Path

HERE = Path(__file__).parent
SITE = "https://drpranayjha.com"
BOOK = "/mastering-ai-infrastructure/"
SIM = "/tools/mastering-ai-infrastructure-labs/"
TEST = "/tools/mastering-ai-infrastructure-self-test/"
REPO = "https://github.com/impranayk/mastering_ai_infrastructure"
LOGO = SITE + "/wp-content/uploads/2026/05/cropped-cropped-Logo-180x180.png"
COVER = SITE + "/wp-content/uploads/2026/11/mastering-ai-infrastructure-cover.jpg"

AI_STACK = [("AWS Gen AI Series", "/aws-generative-ai-complete-guide/"), ("Azure Gen AI Series", "/azure-generative-ai-complete-guide/"),
            ("Google Cloud Gen AI Series", "/google-cloud-generative-ai-complete-guide/"),
            ("IBM watsonx Gen AI Series", "/ibm-watsonx-generative-ai-complete-guide/"),
            ("AI Engineering Series", "/ai-engineering-complete-guide/"), ("Data Science Series", "/data-science-complete-guide/"),
            ("Data Analyst Series", "/data-analyst-complete-guide/"), ("NVIDIA AI Series", "/nvidia-ai-complete-guide/"),
            ("Hugging Face Series", "/hugging-face-complete-guide/"), ("Private AI Series", "/vmware-private-ai-complete-guide/"),
            ("GenAI Series", "/generative-ai-complete-guide/")]
TOOLS = [("Ask DrJhaGPT", "/ask-drjhagpt/"), ("DrJhaGPT Pro", "/tools/drjhagpt-pro.html"),
         ("AI Infra Calculator", "/tools/ai-sizing-tool/"), ("LLM and RAG Cost Calculator", "/tools/llm-rag-cost-calculator/"),
         ("Book lab simulator", SIM), ("Book self-test", TEST)]


def dd(title, items):
    links = "".join(f'<a href="{SITE}{u}">{t}</a>' if u.startswith("/") else f'<a href="{u}">{t}</a>' for t, u in items)
    return f'<div class="dd" tabindex="0"><span>{title}</span><div class="dd-menu">{links}</div></div>'


def head(active, extra=""):
    tabs = [("About the book", BOOK, "book"), ("Lab simulator", SIM, "sim"), ("Self-test", TEST, "test"),
            ("Lab files", REPO, "repo")]
    tab_html = "".join(
        f'<a href="{u}"{" class=on aria-current=page" if k == active else ""}'
        f'{" target=_blank rel=noopener" if u.startswith("http") else ""}>{t}</a>' for t, u, k in tabs)
    return f'''<div class="dpj-strip"><div class="dpj-in"><a href="{SITE}/">&larr; drpranayjha.com</a>
  <a class="dpj-sub" href="{SITE}/newsletter/">Subscribe</a></div></div>
<header class="dpj-mast"><div class="dpj-in">
  <a class="dpj-logo" href="{SITE}/"><img src="{LOGO}" alt="" width="46" height="46">
    <span><span class="k1">JOURNAL OF</span><span class="k2">Intelligent Infrastructure</span>
    <span class="k3">Insights for the Modern Datacenter Era <b>· by Dr Pranay Jha</b></span></span></a>
  <a class="dpj-btn" href="{SITE}/all-series/">Explore the guides</a>
</div></header>
<nav class="dpj-nav" aria-label="Site"><div class="dpj-in">
  <a href="{SITE}/">Home</a><a href="{SITE}/category/vmware-cloud/">VMware &amp; Cloud</a>{dd("AI Stack", AI_STACK)}
  <a href="{SITE}/category/thought-leadership/">Insights</a>{dd("Tools", TOOLS)}
  <a href="{SITE}/about/">About</a><a href="{SITE}/contact/">Contact Me</a>
</div></nav>
<div class="book-bar"><div class="dpj-in">
  <a class="bb-title" href="{BOOK}"><span class="bb-k">Mastering <em>AI</em> Infrastructure</span>
    <span class="bb-s">by <b>Dr. Pranay Jha</b>{extra}</span></a>
  <nav class="bb-tabs" aria-label="Book">{tab_html}</nav>
</div></div>'''


def foot(note):
    return f'''<footer class="dpj-foot">
  <div class="ft-book">
    <a href="{BOOK}"><img src="{COVER}" alt="Front cover of Mastering AI Infrastructure by Dr. Pranay Jha" width="96" height="137"></a>
    <div>
      <div class="ft-k">Mastering <em>AI</em> Infrastructure</div>
      <div class="ft-sub">Design, Build and Run GPU Platforms for AI Workloads, with Hands-On Labs</div>
      <div class="ft-by">By <b>Dr. Pranay Jha</b> · Neevalay Publications. {note}</div>
      <div class="ft-links"><a href="{BOOK}">About the book</a><a href="{SIM}">Lab simulator</a><a href="{TEST}">Self-test</a>
        <a href="{REPO}" target="_blank" rel="noopener">Lab files on GitHub</a><a href="/book-feedback/">Report a mistake</a></div>
    </div>
  </div>
  <div class="ft-site">
    <nav class="ft-nav" aria-label="Site footer"><a href="{SITE}/">Home</a><a href="{SITE}/category/vmware-cloud/">VMware &amp; Cloud</a>
      <a href="{SITE}/all-series/">AI Stack</a><a href="{SITE}/category/thought-leadership/">Insights</a>
      <a href="{SITE}/about/">About</a><a href="{SITE}/contact/">Contact Me</a></nav>
    <div class="ft-copy">Copyright © 2026 Dr. Pranay Jha. All rights reserved.</div>
  </div>
</footer>'''


PAGES = [
    (HERE.parent / "lab-simulator" / "index.html", "sim",
     '<span class="bb-badge"> · Lab simulator: no GPU needed</span>',
     "Outputs in the simulator are recorded from the author's runs on real GPUs; your own numbers will differ a little."),
    (HERE / "index.html", "test", ' · Self-test',
     "The questions follow the book section by section; some numbers are changed so you work them out again."),
]


def put(text, tag, html):
    a, b = f"<!--chrome:{tag}-->", f"<!--/chrome:{tag}-->"
    i, j = text.index(a) + len(a), text.index(b)
    return text[:i] + "\n" + html + "\n" + text[j:]


def main():
    for page, active, extra, note in PAGES:
        t = page.read_text(encoding="utf-8")
        t = put(put(t, "head", head(active, extra)), "foot", foot(note))
        page.write_text(t, encoding="utf-8")
        if page.parent != HERE:
            shutil.copy(HERE / "chrome.css", page.parent / "chrome.css")
        print("ok", page)


if __name__ == "__main__":
    main()
