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
fn home_overview_html(current : DocPage) -> String {
  if current.slug != "index" {
    return ""
  }
  (
    #|<section class="home-overview" aria-labelledby="home-title">
    #|  <div class="home-intro">
    #|    <p class="eyebrow">Unofficial MoonBit port</p>
    #|    <h1 id="home-title">pkl-mbt documentation</h1>
    #|    <p>A reader map for the MoonBit port of Pkl: the working language slice, the public package API, and compatibility notes kept separate from Apple's official documentation.</p>
    #|  </div>
    #|  <aside class="notice-panel" aria-label="Unofficial documentation notice">
    #|    <div class="notice-panel-header">
    #|      <img src="assets/pkl-icon.svg" alt="">
    #|      <span>pkl-mbt</span>
    #|      <strong>Unofficial</strong>
    #|    </div>
    #|    <p>This site documents the MoonBit port only. Compatibility notes and missing language slices stay visible instead of being smoothed over.</p>
    #|  </aside>
    #|</section>
    #|<section class="home-workbench" aria-label="Documentation entry points">
    #|  <nav class="doc-map" aria-label="Documentation paths">
    #|    <a href="learn/index.html"><span class="map-index">01</span><div><strong>Learn</strong><small>Start from the smallest useful subset: values, objects, modules, imports, and rendering.</small></div><em>First module to output</em></a>
    #|    <a href="reference/api.html"><span class="map-index">02</span><div><strong>API Reference</strong><small>Find parser, evaluator, typechecker, analysis session, and renderer entry points.</small></div><em>MoonBit package surface</em></a>
    #|    <a href="reference/language.html"><span class="map-index">03</span><div><strong>Language Spec</strong><small>Read syntax and semantics separately from implementation status and pkspec contracts.</small></div><em>Rules before roadmap</em></a>
    #|  </nav>
    #|  <div class="implementation-panel" aria-label="Implementation snapshot">
    #|    <div class="panel-topline">
    #|      <span>pkl-mbt</span>
    #|      <strong>Unofficial</strong>
    #|    </div>
    #|    <pre><code>module demo
    #|
    #|name = "service"
    #|port: Int(isBetween(1, 65535)) = 8080
    #|
    #|runtime = new {
    #|  parser = "mizchi/cst"
    #|  cache = "mizchi/ripple"
    #|}</code></pre>
    #|    <div class="status-rail">
    #|      <div><span>Parser</span><strong>mizchi/cst</strong><small>CST-backed parse tree</small></div>
    #|      <div><span>Analysis</span><strong>ripple-ready</strong><small>cache boundary planned</small></div>
    #|      <div><span>Renderer</span><strong>PCF now</strong><small>objects and listings</small></div>
    #|    </div>
    #|  </div>
    #|</section>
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
  let home_overview = home_overview_html(current)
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
    $|      \{home_overview}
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
    #|  --paper: #e6e2d6;
    #|  --bg: var(--paper);
    #|  --surface: rgba(248, 246, 237, 0.6);
    #|  --surface-2: #dcd7c9;
    #|  --ink: #121212;
    #|  --muted: #686258;
    #|  --line: rgba(18, 18, 18, 0.16);
    #|  --line-strong: rgba(18, 18, 18, 0.28);
    #|  --jade: #0c6c62;
    #|  --moss: #6f7f46;
    #|  --amber: #9a5e18;
    #|  --rose: #a33a45;
    #|  --code: #11110f;
    #|  --code-text: #f5f0e3;
    #|  --shadow: 0 24px 70px rgba(42, 37, 26, 0.14);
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
    #|  background:
    #|    repeating-linear-gradient(0deg, rgba(18, 18, 18, 0.018) 0 1px, transparent 1px 5px),
    #|    repeating-linear-gradient(90deg, rgba(18, 18, 18, 0.024) 0 1px, transparent 1px 88px),
    #|    var(--paper);
    #|  color: var(--ink);
    #|  font-family: Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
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
    #|  min-height: 64px;
    #|  padding: 0 28px;
    #|  border-bottom: 1px solid var(--line);
    #|  background: rgba(230, 226, 214, 0.82);
    #|  backdrop-filter: blur(14px);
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
    #|  font-weight: 720;
    #|  font-size: 15px;
    #|}
    #|
    #|.brand-logo {
    #|  width: 26px;
    #|  height: 26px;
    #|}
    #|
    #|.brand strong {
    #|  border: 1px solid rgba(163, 58, 69, 0.38);
    #|  border-radius: 999px;
    #|  background: rgba(163, 58, 69, 0.08);
    #|  color: var(--rose);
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
    #|  border-radius: 8px;
    #|  color: var(--muted);
    #|  font-size: 13px;
    #|  font-weight: 650;
    #|}
    #|
    #|.topnav a:hover {
    #|  color: var(--ink);
    #|  background: rgba(18, 18, 18, 0.055);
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
    #|  background: rgba(248, 246, 237, 0.5);
    #|  padding: 0 13px;
    #|  color: var(--ink);
    #|  font: inherit;
    #|  font-size: 13px;
    #|}
    #|
    #|.search-box input:focus {
    #|  border-color: rgba(12, 108, 98, 0.42);
    #|  outline: 3px solid rgba(12, 108, 98, 0.11);
    #|}
    #|
    #|.menu-button {
    #|  display: none;
    #|  width: 38px;
    #|  height: 38px;
    #|  border: 1px solid var(--line);
    #|  border-radius: 8px;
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
    #|  grid-template-columns: minmax(220px, 280px) minmax(0, 1fr);
    #|  gap: 48px;
    #|  width: min(1440px, 100%);
    #|  margin: 0 auto;
    #|  padding: 30px clamp(20px, 4vw, 56px) 72px;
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
    #|  color: var(--jade);
    #|  font-size: 11px;
    #|  font-weight: 760;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.nav-link {
    #|  display: grid;
    #|  gap: 3px;
    #|  padding: 10px 12px;
    #|  border-left: 2px solid transparent;
    #|  border-radius: 0 8px 8px 0;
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
    #|  border-left-color: var(--amber);
    #|  background: rgba(18, 18, 18, 0.045);
    #|}
    #|
    #|.content {
    #|  min-width: 0;
    #|}
    #|
    #|.home-overview {
    #|  display: grid;
    #|  grid-template-columns: minmax(0, 1fr) minmax(280px, 360px);
    #|  gap: clamp(22px, 3vw, 36px);
    #|  align-items: start;
    #|  padding: 28px 0 24px;
    #|  border-bottom: 1px solid var(--line);
    #|}
    #|
    #|.eyebrow,
    #|.section-label {
    #|  margin: 0 0 12px;
    #|  color: var(--rose);
    #|  font-size: 12px;
    #|  font-weight: 780;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.home-intro h1 {
    #|  margin: 0;
    #|  max-width: 760px;
    #|  font-size: clamp(28px, 2.6vw, 36px);
    #|  line-height: 1.12;
    #|  letter-spacing: 0;
    #|}
    #|
    #|.home-intro p {
    #|  width: min(700px, 100%);
    #|  margin: 16px 0 0;
    #|  color: #3c3932;
    #|  font-size: 16px;
    #|  line-height: 1.62;
    #|}
    #|
    #|.notice-panel {
    #|  border: 1px solid var(--line);
    #|  border-radius: 8px;
    #|  background: var(--surface);
    #|  padding: 16px;
    #|}
    #|
    #|.notice-panel-header {
    #|  display: flex;
    #|  align-items: center;
    #|  gap: 10px;
    #|  color: var(--ink);
    #|  font-size: 14px;
    #|  font-weight: 760;
    #|}
    #|
    #|.notice-panel-header img {
    #|  width: 26px;
    #|  height: 26px;
    #|}
    #|
    #|.notice-panel-header strong {
    #|  margin-left: auto;
    #|  color: var(--rose);
    #|  font-size: 12px;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.notice-panel p {
    #|  margin: 14px 0 0;
    #|  color: var(--muted);
    #|  font-size: 13px;
    #|  line-height: 1.55;
    #|}
    #|
    #|.home-workbench {
    #|  display: grid;
    #|  grid-template-columns: minmax(0, 1fr) minmax(320px, 420px);
    #|  gap: clamp(22px, 3vw, 36px);
    #|  align-items: start;
    #|  padding: 28px 0 22px;
    #|}
    #|
    #|.doc-map {
    #|  border-top: 1px solid var(--line);
    #|}
    #|
    #|.doc-map a {
    #|  display: grid;
    #|  grid-template-columns: 42px minmax(0, 1fr) minmax(120px, 0.44fr);
    #|  gap: 18px;
    #|  align-items: start;
    #|  border-bottom: 1px solid var(--line);
    #|  padding: 18px 0;
    #|}
    #|
    #|.doc-map a:hover {
    #|  background: linear-gradient(90deg, rgba(18, 18, 18, 0.045), transparent 78%);
    #|}
    #|
    #|.map-index {
    #|  color: var(--amber);
    #|  font-size: 12px;
    #|  font-weight: 800;
    #|}
    #|
    #|.doc-map strong {
    #|  display: block;
    #|  font-size: 18px;
    #|  line-height: 1.25;
    #|}
    #|
    #|.doc-map small {
    #|  display: block;
    #|  margin-top: 5px;
    #|  color: var(--muted);
    #|  font-size: 13px;
    #|  line-height: 1.45;
    #|}
    #|
    #|.doc-map em {
    #|  justify-self: end;
    #|  color: var(--muted);
    #|  font-size: 13px;
    #|  font-style: normal;
    #|  line-height: 1.35;
    #|  text-align: right;
    #|}
    #|
    #|.implementation-panel {
    #|  border: 1px solid var(--line-strong);
    #|  border-radius: 8px;
    #|  background: var(--code);
    #|  color: var(--code-text);
    #|  box-shadow: var(--shadow);
    #|  overflow: hidden;
    #|}
    #|
    #|.panel-topline {
    #|  display: flex;
    #|  align-items: center;
    #|  justify-content: space-between;
    #|  border-bottom: 1px solid rgba(245, 240, 227, 0.16);
    #|  padding: 14px 16px;
    #|  color: rgba(245, 240, 227, 0.68);
    #|  font-size: 12px;
    #|  font-weight: 740;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.panel-topline strong {
    #|  color: #ff9aa4;
    #|}
    #|
    #|.implementation-panel pre {
    #|  margin: 0;
    #|  border-bottom: 1px solid rgba(245, 240, 227, 0.16);
    #|  background: var(--code);
    #|  padding: 18px;
    #|  overflow: auto;
    #|  color: var(--code-text);
    #|  font: 13px/1.65 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    #|}
    #|
    #|.status-rail {
    #|  display: grid;
    #|}
    #|
    #|.status-rail div {
    #|  display: grid;
    #|  grid-template-columns: 90px minmax(0, 1fr);
    #|  gap: 8px 12px;
    #|  padding: 13px 16px;
    #|}
    #|
    #|.status-rail div + div {
    #|  border-top: 1px solid rgba(245, 240, 227, 0.16);
    #|}
    #|
    #|.status-rail span {
    #|  color: rgba(245, 240, 227, 0.62);
    #|  font-size: 11px;
    #|  font-weight: 780;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.status-rail strong {
    #|  font-size: 13px;
    #|  line-height: 1.25;
    #|}
    #|
    #|.status-rail small {
    #|  grid-column: 2;
    #|  color: rgba(245, 240, 227, 0.62);
    #|  font-size: 12px;
    #|  line-height: 1.35;
    #|}
    #|
    #|.doc {
    #|  width: min(860px, 100%);
    #|  padding-bottom: 80px;
    #|}
    #|
    #|.home-doc {
    #|  width: min(940px, 100%);
    #|  border-top: 1px solid var(--line);
    #|  margin-top: 6px;
    #|}
    #|
    #|.doc-header {
    #|  padding: 36px 0 24px;
    #|  border-bottom: 1px solid var(--line);
    #|}
    #|
    #|.doc-header h1 {
    #|  margin: 0;
    #|  font-size: clamp(32px, 4vw, 54px);
    #|  line-height: 1.05;
    #|}
    #|
    #|.doc-header p:last-child {
    #|  width: min(720px, 100%);
    #|  margin: 16px 0 0;
    #|  color: var(--muted);
    #|  font-size: 18px;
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
    #|  font-size: 28px;
    #|  line-height: 1.16;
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
    #|  color: #34312b;
    #|}
    #|
    #|.markdown-body a {
    #|  color: var(--jade);
    #|  font-weight: 700;
    #|  text-decoration: underline;
    #|  text-decoration-thickness: 1px;
    #|  text-underline-offset: 3px;
    #|}
    #|
    #|.markdown-body code {
    #|  border-radius: 6px;
    #|  background: rgba(18, 18, 18, 0.075);
    #|  padding: 0.16em 0.36em;
    #|  font: 0.92em ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    #|}
    #|
    #|.markdown-body pre {
    #|  overflow: auto;
    #|  border-radius: 8px;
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
    #|  border-left: 3px solid var(--amber);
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
    #|  .home-overview,
    #|  .home-workbench {
    #|    grid-template-columns: 1fr;
    #|  }
    #|
    #|  .doc-map a {
    #|    grid-template-columns: 40px minmax(0, 1fr);
    #|  }
    #|
    #|  .doc-map em {
    #|    grid-column: 2;
    #|    justify-self: start;
    #|    text-align: left;
    #|  }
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
    #|  .home-intro h1 {
    #|    font-size: 30px;
    #|  }
    #|
    #|  .status-rail div {
    #|    grid-template-columns: 1fr;
    #|  }
    #|
    #|  .status-rail small {
    #|    grid-column: 1;
    #|  }
    #|}
  )
}
