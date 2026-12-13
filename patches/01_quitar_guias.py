import re, sys

path = sys.argv[1]
s = open(path, encoding="utf-8").read()
orig_len = len(s)


def once(text, needle, start=0):
    i = text.find(needle, start)
    if i < 0:
        sys.exit("ERROR: no se encontro: " + needle[:60])
    return i


s, n = re.subn(r'\n\s*<button class="nav-tab-btn icon-only" data-tab="guides".*?</button>', "", s, count=1, flags=re.S)
if n != 1:
    sys.exit("ERROR: boton guides")

a = once(s, "<!-- TAB 4:")
a = s.rfind("\n", 0, a)
b = once(s, "</section>", once(s, 'id="pane-guides"')) + len("</section>")
s = s[:a] + s[b:]

k = once(s, 'id="guide-article-modal"')
a = s.rfind("<!-- ===", 0, k)
b = once(s, "<!-- ===", k)
s = s[:a] + s[b:]

a = once(s, "// ============================================================================\n// 10. SECTION")
b = once(s, "// ============================================================================\n// 11. 100%")
s = s[:a] + s[b:]

s, n = re.subn(
    r"\s+else if \(document\.getElementById\('guide-article-modal'\)\.classList\.contains\('open'\)\) \{\s*closeGuideArticleModal\(\);\s*\}",
    "", s)
if n != 2:
    sys.exit("ERROR: ramas guide-article-modal: %d" % n)
s, n = re.subn(r"\n[ \t]*renderGuidesSection\('FNV', ''\);", "", s)
if n != 1:
    sys.exit("ERROR: renderGuidesSection init")

for name in ["ALL_GUIDES", "CHANGELOG_ITEMS", "renderGuidesSection", "openGuideArticleModal",
             "closeGuideArticleModal", "switchGuidesSubtab", "searchGuides", "pane-guides", "guides-content-wrapper"]:
    if name in s:
        sys.exit("ERROR: queda referencia a " + name)

open(path, "w", encoding="utf-8").write(s)
print("OK guias quitadas: %d -> %d bytes" % (orig_len, len(s)))
