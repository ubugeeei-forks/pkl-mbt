///|
pub(all) struct DocPage {
  slug : String
  href : String
  path : String
  source_path : String
  title : String
  section : String
  description : String
  order : Int
  html : String
}

///|
pub(all) struct RenderedPage {
  path : String
  html : String
}

///|
pub(all) struct SiteAsset {
  path : String
  content : String
}

///|
fn html_escape(value : String) -> String {
  value
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
}

///|
fn metadata_value(fm : @markdown.Frontmatter?, key : String) -> String? {
  match fm {
    Some(frontmatter) => {
      for entry in frontmatter.entries {
        let (entry_key, value) = entry
        if entry_key == key {
          return Some(value)
        }
      }
      None
    }
    None => None
  }
}

///|
fn metadata_string(
  fm : @markdown.Frontmatter?,
  key : String,
  default : String,
) -> String {
  match metadata_value(fm, key) {
    Some(value) => value
    None => default
  }
}

///|
fn metadata_int(
  fm : @markdown.Frontmatter?,
  key : String,
  default : Int,
) -> Int {
  match metadata_value(fm, key) {
    Some(value) => @string.parse_int(value) catch { _ => default }
    None => default
  }
}

///|
fn trim_prefix(value : String, prefix : String) -> String {
  if value.has_prefix(prefix) {
    String::unsafe_substring(value, start=prefix.length(), end=value.length())
  } else {
    value
  }
}

///|
fn trim_suffix(value : String, suffix : String) -> String {
  if value.has_suffix(suffix) {
    String::unsafe_substring(
      value,
      start=0,
      end=value.length() - suffix.length(),
    )
  } else {
    value
  }
}

///|
fn slug_from_path(path : String) -> String {
  trim_suffix(trim_prefix(path, "docs/content/"), ".md")
}

///|
fn href_from_slug(slug : String) -> String {
  if slug == "index" {
    "index.html"
  } else if slug.has_suffix("/index") {
    trim_suffix(slug, "index")
  } else {
    slug + ".html"
  }
}

///|
fn path_from_slug(slug : String) -> String {
  if slug == "index" {
    "index.html"
  } else {
    slug + ".html"
  }
}

///|
fn fallback_title(source : String) -> String {
  for line in source.split("\n") {
    let text = line.trim().to_owned()
    if text.has_prefix("# ") {
      return String::unsafe_substring(text, start=2, end=text.length())
    }
  }
  "Untitled"
}

///|
pub fn page_from_markdown(path : String, source : String) -> DocPage {
  let parsed = @markdown.parse(source)
  let frontmatter = parsed.document.frontmatter
  let slug = slug_from_path(path)
  let title = metadata_string(frontmatter, "title", fallback_title(source))
  DocPage::{
    slug,
    href: href_from_slug(slug),
    path: path_from_slug(slug),
    source_path: path,
    title,
    section: metadata_string(frontmatter, "section", "Guides"),
    description: metadata_string(frontmatter, "description", ""),
    order: metadata_int(frontmatter, "order", 1000),
    html: @markdown.render_html(parsed.document),
  }
}

///|
fn copy_pages(pages : Array[DocPage]) -> Array[DocPage] {
  let copied : Array[DocPage] = []
  for page in pages {
    copied.push(page)
  }
  copied
}

///|
fn sorted_pages(pages : Array[DocPage]) -> Array[DocPage] {
  let copied = copy_pages(pages)
  copied.sort_by(fn(left, right) {
    if left.order < right.order {
      -1
    } else if left.order > right.order {
      1
    } else if left.title < right.title {
      -1
    } else if left.title > right.title {
      1
    } else {
      0
    }
  })
  copied
}

///|
fn depth_prefix(path : String) -> String {
  let mut prefix = ""
  for char in path {
    if char == '/' {
      prefix = prefix + "../"
    }
  }
  prefix
}

///|
fn nav_href(current : DocPage, target : DocPage) -> String {
  depth_prefix(current.path) + target.href
}

///|
fn nav_html(current : DocPage, pages : Array[DocPage]) -> String {
  let items : Array[String] = []
  let sorted = sorted_pages(pages)
  let mut last_section = ""
  for page in sorted {
    if page.section != last_section {
      if last_section != "" {
        items.push("</div>")
      }
      items.push(
        "<div class=\"nav-section\"><p class=\"nav-section-title\">" +
        html_escape(page.section) +
        "</p>",
      )
      last_section = page.section
    }
    let active = if page.slug == current.slug { " is-active" } else { "" }
    items.push(
      "<a class=\"nav-link" +
      active +
      "\" href=\"" +
      html_escape(nav_href(current, page)) +
      "\"><span>" +
      html_escape(page.title) +
      "</span><small>" +
      html_escape(page.description) +
      "</small></a>",
    )
  }
  if last_section != "" {
    items.push("</div>")
  }
  items.join("")
}

///|
fn top_links(current : DocPage, pages : Array[DocPage]) -> String {
  let links : Array[String] = []
  for page in sorted_pages(pages) {
    if page.slug == "learn/index" ||
      page.slug == "reference/api" ||
      page.slug == "reference/language" {
      links.push(
        "<a href=\"" +
        html_escape(nav_href(current, page)) +
        "\">" +
        html_escape(page.title) +
        "</a>",
      )
    }
  }
  links.join("")
}

///|
fn home_cover_html(current : DocPage) -> String {
  if current.slug != "index" {
    return ""
  }
  (
    #|<section class="cover-sheet" aria-labelledby="cover-title">
    #|  <div class="cover-copy">
    #|    <p class="eyebrow">Unofficial MoonBit port</p>
    #|    <h1 id="cover-title">pkl-mbt</h1>
    #|    <p>A documentation sourcebook for the MoonBit implementation of Pkl. Learn the working subset, read the package API, and keep compatibility notes separate from Apple's official docs.</p>
    #|  </div>
    #|  <div class="cover-mark" aria-hidden="true">
    #|    <img src="assets/pkl-icon.svg" alt="">
    #|    <span>MoonBit port</span>
    #|  </div>
    #|</section>
    #|<nav class="path-index" aria-label="Documentation paths">
    #|  <a href="learn/index.html"><span>Learn</span><strong>Start from the implemented language slice.</strong><small>Values, objects, modules, imports, constraints, and rendering.</small></a>
    #|  <a href="reference/api.html"><span>API</span><strong>Find the public MoonBit entry points.</strong><small>Parser, evaluator, typechecker, analysis session, and renderer surface.</small></a>
    #|  <a href="reference/language.html"><span>Spec</span><strong>Read language rules apart from roadmap status.</strong><small>Syntax, semantics, compatibility notes, and pkspec contract sources.</small></a>
    #|</nav>
    #|<div class="spec-line" aria-label="Implementation stack">
    #|  <span>Parser: mizchi/cst</span>
    #|  <span>Analysis cache: mizchi/ripple</span>
    #|  <span>Docs: Markdown</span>
    #|</div>
  )
}

///|
fn page_title(current : DocPage) -> String {
  if current.slug == "index" {
    "pkl-mbt"
  } else {
    current.title + " - pkl-mbt"
  }
}

///|
fn render_page(current : DocPage, pages : Array[DocPage]) -> String {
  let escaped_title = html_escape(page_title(current))
  let escaped_description = html_escape(current.description)
  let nav = nav_html(current, pages)
  let top = top_links(current, pages)
  let home_cover = home_cover_html(current)
  let article_class = if current.slug == "index" {
    "doc home-doc"
  } else {
    "doc"
  }
  let doc_header = if current.slug == "index" {
    ""
  } else {
    (
      $|<header class="doc-header">
      $|  <p class="section-label">\{html_escape(current.section)}</p>
      $|  <h1>\{html_escape(current.title)}</h1>
      $|  <p>\{escaped_description}</p>
      $|</header>
    )
  }
  (
    $|<!doctype html>
    $|<html lang="en">
    $|<head>
    $|  <meta charset="utf-8">
    $|  <meta name="viewport" content="width=device-width, initial-scale=1">
    $|  <title>\{escaped_title}</title>
    $|  <meta name="description" content="\{escaped_description}">
    $|  <link rel="icon" type="image/svg+xml" href="\{depth_prefix(current.path)}assets/pkl-icon.svg">
    $|  <link rel="stylesheet" href="\{depth_prefix(current.path)}assets/site.css">
    $|</head>
    $|<body data-section="\{html_escape(current.section)}">
    $|  <header class="topbar">
    $|    <a class="brand" href="\{depth_prefix(current.path)}index.html" aria-label="pkl-mbt home"><img class="brand-logo" src="\{depth_prefix(current.path)}assets/pkl-icon.svg" alt=""><span>pkl-mbt</span><strong>Unofficial</strong></a>
    $|    <nav class="topnav" aria-label="Primary">\{top}</nav>
    $|    <label class="search-box"><span>Search docs</span><input type="search" placeholder="Search docs" aria-label="Search docs"></label>
    $|    <button class="menu-button" type="button" aria-controls="site-shell" aria-expanded="false"><span></span><span></span></button>
    $|  </header>
    $|  <div id="site-shell" class="site-shell">
    $|    <aside class="sidebar" aria-label="Documentation navigation">\{nav}</aside>
    $|    <main class="content">
    $|\{home_cover}
    $|      <article class="\{article_class}">
    $|\{doc_header}
    $|        <div class="markdown-body">\{current.html}</div>
    $|      </article>
    $|    </main>
    $|  </div>
    $|  <script src="\{depth_prefix(current.path)}assets/site.js"></script>
    $|</body>
    $|</html>
  )
}

///|
pub fn render_site(pages : Array[DocPage]) -> Array[RenderedPage] {
  let rendered : Array[RenderedPage] = []
  for page in sorted_pages(pages) {
    rendered.push(RenderedPage::{
      path: page.path,
      html: render_page(page, pages),
    })
  }
  rendered
}

///|
pub fn site_assets() -> Array[SiteAsset] {
  [
    SiteAsset::{ path: "assets/site.css", content: site_css() },
    SiteAsset::{ path: "assets/site.js", content: site_js() },
  ]
}

///|
fn site_js() -> String {
  (
    #|const button = document.querySelector(".menu-button");
    #|const shell = document.querySelector("#site-shell");
    #|const search = document.querySelector(".search-box input");
    #|const links = Array.from(document.querySelectorAll(".nav-link"));
    #|
    #|if (button && shell) {
    #|  button.addEventListener("click", () => {
    #|    const expanded = button.getAttribute("aria-expanded") === "true";
    #|    button.setAttribute("aria-expanded", expanded ? "false" : "true");
    #|    shell.classList.toggle("is-open", !expanded);
    #|  });
    #|}
    #|
    #|if (search) {
    #|  search.addEventListener("input", () => {
    #|    const query = search.value.trim().toLowerCase();
    #|    for (const link of links) {
    #|      link.hidden = query.length > 0 && !link.textContent.toLowerCase().includes(query);
    #|    }
    #|  });
    #|}
  )
}

///|
fn site_css() -> String {
  (
    #|:root {
    #|  color-scheme: light;
    #|  --paper: #fbfaf6;
    #|  --bg: var(--paper);
    #|  --surface: #f2eee6;
    #|  --ink: #171615;
    #|  --muted: #6d675d;
    #|  --line: #ded8cc;
    #|  --line-strong: #c8bfae;
    #|  --accent: #842634;
    #|  --code: #171615;
    #|  --code-text: #f8f3ea;
    #|}
    #|
    #|* {
    #|  box-sizing: border-box;
    #|}
    #|
    #|html {
    #|  scroll-behavior: smooth;
    #|}
    #|
    #|body {
    #|  margin: 0;
    #|  background: var(--paper);
    #|  color: var(--ink);
    #|  font-family: ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
    #|  letter-spacing: 0;
    #|}
    #|
    #|a {
    #|  color: inherit;
    #|  text-decoration: none;
    #|}
    #|
    #|.topbar {
    #|  position: sticky;
    #|  top: 0;
    #|  z-index: 20;
    #|  display: flex;
    #|  align-items: center;
    #|  justify-content: space-between;
    #|  min-height: 58px;
    #|  padding: 0 clamp(18px, 4vw, 34px);
    #|  border-bottom: 1px solid var(--line);
    #|  background: rgba(251, 250, 246, 0.9);
    #|  backdrop-filter: blur(10px);
    #|}
    #|
    #|.brand,
    #|.topnav {
    #|  display: flex;
    #|  align-items: center;
    #|}
    #|
    #|.brand {
    #|  gap: 10px;
    #|  font-weight: 700;
    #|  font-size: 15px;
    #|}
    #|
    #|.brand-logo {
    #|  width: 26px;
    #|  height: 26px;
    #|}
    #|
    #|.brand strong {
    #|  border: 1px solid rgba(132, 38, 52, 0.32);
    #|  border-radius: 999px;
    #|  background: rgba(132, 38, 52, 0.06);
    #|  color: var(--accent);
    #|  padding: 3px 8px;
    #|  font-size: 11px;
    #|  line-height: 1;
    #|}
    #|
    #|.topnav {
    #|  gap: 4px;
    #|}
    #|
    #|.topnav a {
    #|  padding: 9px 12px;
    #|  color: var(--muted);
    #|  font-size: 13px;
    #|  font-weight: 640;
    #|}
    #|
    #|.topnav a:hover {
    #|  color: var(--ink);
    #|  text-decoration: underline;
    #|  text-underline-offset: 4px;
    #|}
    #|
    #|.search-box {
    #|  position: relative;
    #|  display: flex;
    #|  align-items: center;
    #|  width: min(240px, 24vw);
    #|}
    #|
    #|.search-box span {
    #|  position: absolute;
    #|  width: 1px;
    #|  height: 1px;
    #|  overflow: hidden;
    #|  clip: rect(0, 0, 0, 0);
    #|}
    #|
    #|.search-box input {
    #|  width: 100%;
    #|  height: 34px;
    #|  border: 1px solid var(--line);
    #|  border-radius: 999px;
    #|  background: transparent;
    #|  padding: 0 13px;
    #|  color: var(--ink);
    #|  font: inherit;
    #|  font-size: 13px;
    #|}
    #|
    #|.search-box input:focus {
    #|  border-color: var(--line-strong);
    #|  outline: 2px solid rgba(23, 22, 21, 0.1);
    #|}
    #|
    #|.menu-button {
    #|  display: none;
    #|  width: 38px;
    #|  height: 38px;
    #|  border: 1px solid var(--line);
    #|  border-radius: 6px;
    #|  background: var(--surface);
    #|  padding: 9px;
    #|}
    #|
    #|.menu-button span {
    #|  display: block;
    #|  height: 2px;
    #|  margin: 5px 0;
    #|  background: var(--ink);
    #|}
    #|
    #|.site-shell {
    #|  display: grid;
    #|  grid-template-columns: 250px minmax(0, 920px);
    #|  gap: clamp(36px, 6vw, 76px);
    #|  width: min(1280px, 100%);
    #|  margin: 0 auto;
    #|  padding: 34px clamp(20px, 4vw, 42px) 80px;
    #|}
    #|
    #|.sidebar {
    #|  position: sticky;
    #|  top: 92px;
    #|  align-self: start;
    #|  max-height: calc(100vh - 112px);
    #|  overflow: auto;
    #|  padding: 8px 0 24px;
    #|}
    #|
    #|.nav-section + .nav-section {
    #|  margin-top: 18px;
    #|}
    #|
    #|.nav-section-title {
    #|  margin: 0 0 8px;
    #|  color: var(--muted);
    #|  font-size: 11px;
    #|  font-weight: 760;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.nav-link {
    #|  display: grid;
    #|  gap: 3px;
    #|  padding: 8px 0 8px 12px;
    #|  border-left: 2px solid transparent;
    #|}
    #|
    #|.nav-link span {
    #|  font-size: 14px;
    #|  font-weight: 700;
    #|}
    #|
    #|.nav-link small {
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  line-height: 1.35;
    #|}
    #|
    #|.nav-link:hover,
    #|.nav-link.is-active {
    #|  border-left-color: var(--ink);
    #|}
    #|
    #|.content {
    #|  min-width: 0;
    #|}
    #|
    #|.cover-sheet {
    #|  display: grid;
    #|  grid-template-columns: minmax(0, 1fr) 220px;
    #|  gap: clamp(28px, 4vw, 54px);
    #|  align-items: end;
    #|  width: min(920px, 100%);
    #|  min-height: 320px;
    #|  border-bottom: 1px solid var(--line);
    #|  padding: 34px 0 30px;
    #|}
    #|
    #|.cover-copy h1 {
    #|  margin: 0;
    #|  font-size: clamp(48px, 7vw, 76px);
    #|  line-height: 0.96;
    #|  letter-spacing: 0;
    #|}
    #|
    #|.cover-copy p:last-child {
    #|  width: min(640px, 100%);
    #|  margin: 22px 0 0;
    #|  color: #302e2a;
    #|  font-size: clamp(17px, 1.8vw, 22px);
    #|  line-height: 1.5;
    #|}
    #|
    #|.cover-mark {
    #|  display: grid;
    #|  gap: 18px;
    #|  align-self: stretch;
    #|  place-items: center;
    #|  border-left: 1px solid var(--line);
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 760;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.cover-mark img {
    #|  width: 126px;
    #|  height: 126px;
    #|}
    #|
    #|.path-index {
    #|  display: grid;
    #|  grid-template-columns: repeat(3, minmax(0, 1fr));
    #|  width: min(920px, 100%);
    #|  border-bottom: 1px solid var(--line);
    #|}
    #|
    #|.path-index a {
    #|  display: grid;
    #|  align-content: start;
    #|  gap: 8px;
    #|  min-height: 170px;
    #|  padding: 22px 22px 24px 0;
    #|}
    #|
    #|.path-index a + a {
    #|  border-left: 1px solid var(--line);
    #|  padding-left: 22px;
    #|}
    #|
    #|.path-index span {
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 780;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.path-index strong {
    #|  font-size: 18px;
    #|  line-height: 1.25;
    #|}
    #|
    #|.path-index small {
    #|  color: var(--muted);
    #|  font-size: 14px;
    #|  line-height: 1.48;
    #|}
    #|
    #|.path-index a:hover strong {
    #|  text-decoration: underline;
    #|  text-underline-offset: 4px;
    #|}
    #|
    #|.spec-line {
    #|  display: flex;
    #|  flex-wrap: wrap;
    #|  gap: 10px 22px;
    #|  width: min(920px, 100%);
    #|  border-bottom: 1px solid var(--line);
    #|  padding: 13px 0;
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 680;
    #|}
    #|
    #|.eyebrow,
    #|.section-label {
    #|  margin: 0 0 12px;
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 780;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.doc {
    #|  width: min(760px, 100%);
    #|  padding-bottom: 80px;
    #|}
    #|
    #|.home-doc {
    #|  margin-top: 38px;
    #|}
    #|
    #|.doc-header {
    #|  padding: 12px 0 24px;
    #|  border-bottom: 1px solid var(--line);
    #|}
    #|
    #|.doc-header h1 {
    #|  margin: 0;
    #|  font-size: clamp(30px, 4vw, 44px);
    #|  line-height: 1.1;
    #|}
    #|
    #|.doc-header p:last-child {
    #|  width: min(720px, 100%);
    #|  margin: 16px 0 0;
    #|  color: var(--muted);
    #|  font-size: 17px;
    #|  line-height: 1.55;
    #|}
    #|
    #|.markdown-body {
    #|  padding-top: 28px;
    #|  font-size: 16px;
    #|  line-height: 1.78;
    #|}
    #|
    #|.markdown-body h1 {
    #|  display: none;
    #|}
    #|
    #|.markdown-body h2 {
    #|  margin: 44px 0 12px;
    #|  font-size: 24px;
    #|  line-height: 1.2;
    #|}
    #|
    #|.markdown-body h3 {
    #|  margin: 30px 0 8px;
    #|  font-size: 20px;
    #|}
    #|
    #|.markdown-body p,
    #|.markdown-body ul,
    #|.markdown-body ol {
    #|  color: #302e2a;
    #|}
    #|
    #|.markdown-body a {
    #|  color: var(--ink);
    #|  font-weight: 650;
    #|  text-decoration: underline;
    #|  text-decoration-thickness: 1px;
    #|  text-underline-offset: 3px;
    #|}
    #|
    #|.markdown-body code {
    #|  border-radius: 4px;
    #|  background: var(--surface);
    #|  padding: 0.16em 0.36em;
    #|  font: 0.92em ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    #|}
    #|
    #|.markdown-body pre {
    #|  overflow: auto;
    #|  border-radius: 6px;
    #|  background: var(--code);
    #|  padding: 18px;
    #|  color: var(--code-text);
    #|}
    #|
    #|.markdown-body pre code {
    #|  background: transparent;
    #|  padding: 0;
    #|  color: inherit;
    #|}
    #|
    #|.markdown-body table {
    #|  width: 100%;
    #|  border-collapse: collapse;
    #|  margin: 24px 0;
    #|  font-size: 14px;
    #|}
    #|
    #|.markdown-body th,
    #|.markdown-body td {
    #|  border-bottom: 1px solid var(--line);
    #|  padding: 10px 12px;
    #|  text-align: left;
    #|}
    #|
    #|.markdown-body blockquote {
    #|  margin: 24px 0;
    #|  border-left: 3px solid var(--accent);
    #|  padding-left: 16px;
    #|  color: var(--muted);
    #|}
    #|
    #|@media (max-width: 920px) {
    #|  .topnav {
    #|    display: none;
    #|  }
    #|
    #|  .search-box {
    #|    width: min(220px, 38vw);
    #|  }
    #|
    #|  .menu-button {
    #|    display: block;
    #|  }
    #|
    #|  .site-shell {
    #|    grid-template-columns: 1fr;
    #|    gap: 0;
    #|    padding: 18px 20px 64px;
    #|  }
    #|
    #|  .sidebar {
    #|    display: none;
    #|    position: static;
    #|    max-height: none;
    #|    border-bottom: 1px solid var(--line);
    #|    margin-bottom: 20px;
    #|  }
    #|
    #|  .site-shell.is-open .sidebar {
    #|    display: block;
    #|  }
    #|
    #|  .cover-sheet {
    #|    grid-template-columns: 1fr;
    #|    min-height: 0;
    #|    padding-top: 28px;
    #|  }
    #|
    #|  .cover-mark {
    #|    display: none;
    #|  }
    #|
    #|  .path-index {
    #|    grid-template-columns: 1fr;
    #|  }
    #|
    #|  .path-index a {
    #|    min-height: 0;
    #|    border-left: 0;
    #|    padding: 18px 0;
    #|  }
    #|
    #|  .path-index a + a {
    #|    border-left: 0;
    #|    border-top: 1px solid var(--line);
    #|    padding-left: 0;
    #|  }
    #|
    #|}
    #|
    #|@media (max-width: 560px) {
    #|  .topbar {
    #|    padding: 0 16px;
    #|  }
    #|
    #|  .brand strong,
    #|  .search-box {
    #|    display: none;
    #|  }
    #|
    #|  .cover-copy h1 {
    #|    font-size: 50px;
    #|  }
    #|
    #|}
  )
}
