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
fn hero_html(current : DocPage) -> String {
  if current.slug != "index" {
    return ""
  }
  (
    #|<section class="hero">
    #|  <div class="hero-copy">
    #|    <p class="eyebrow">Unofficial MoonBit port</p>
    #|    <h1>pkl-mbt</h1>
    #|    <p class="hero-lede">A calm, modern documentation system for learning Pkl, reading the API, and tracking the language specification without confusing this fork with Apple's official implementation.</p>
    #|    <div class="hero-actions">
    #|      <a class="primary-action" href="learn/index.html">Start Learning</a>
    #|      <a class="secondary-action" href="reference/api.html">API Reference</a>
    #|    </div>
    #|  </div>
    #|  <div class="key-visual" aria-hidden="true">
    #|    <img class="kv-logo" src="assets/pkl-icon.svg" alt="">
    #|    <div class="kv-orbit kv-one"></div>
    #|    <div class="kv-orbit kv-two"></div>
    #|    <div class="kv-panel">
    #|      <span class="kv-kicker">Pkl module</span>
    #|      <pre>name = "moon"
    #|schema = new {
    #|  parser = "cst"
    #|  cache = "ripple"
    #|}</pre>
    #|    </div>
    #|    <div class="kv-rail">
    #|      <span>CST</span><span>types</span><span>eval</span>
    #|    </div>
    #|  </div>
    #|  <div class="hero-cards" aria-label="Documentation paths">
    #|    <a class="hero-card" href="learn/index.html"><span>01</span><strong>Learn by doing</strong><small>Hands-on tutorials and examples that build the working mental model.</small></a>
    #|    <a class="hero-card" href="reference/api.html"><span>02</span><strong>Browse the API</strong><small>Parser, evaluator, typechecker, and analysis-session entry points.</small></a>
    #|    <a class="hero-card" href="reference/language.html"><span>03</span><strong>Read the spec</strong><small>Language rules separated from implementation status and roadmap notes.</small></a>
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
  let hero = hero_html(current)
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
    $|      \{hero}
    $|      <article class="doc">
    $|        <header class="doc-header">
    $|          <p class="section-label">\{html_escape(current.section)}</p>
    $|          <h1>\{html_escape(current.title)}</h1>
    $|          <p>\{escaped_description}</p>
    $|        </header>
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
    #|  --bg: #f8faf7;
    #|  --surface: #ffffff;
    #|  --ink: #15191b;
    #|  --muted: #66716d;
    #|  --line: #dbe3de;
    #|  --jade: #0b6f63;
    #|  --moss: #8aa05d;
    #|  --amber: #c8872f;
    #|  --rose: #b95459;
    #|  --code: #18211f;
    #|  --code-text: #dce9e2;
    #|  --shadow: 0 24px 80px rgba(20, 30, 26, 0.14);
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
    #|    linear-gradient(180deg, rgba(248, 250, 247, 0.94), rgba(248, 250, 247, 1)),
    #|    repeating-linear-gradient(90deg, rgba(11, 111, 99, 0.06) 0 1px, transparent 1px 88px);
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
    #|  border-bottom: 1px solid rgba(219, 227, 222, 0.86);
    #|  background: rgba(248, 250, 247, 0.84);
    #|  backdrop-filter: blur(18px);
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
    #|  border: 1px solid rgba(185, 84, 89, 0.3);
    #|  border-radius: 999px;
    #|  background: rgba(185, 84, 89, 0.08);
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
    #|  background: rgba(11, 111, 99, 0.08);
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
    #|  background: rgba(255, 255, 255, 0.72);
    #|  padding: 0 13px;
    #|  color: var(--ink);
    #|  font: inherit;
    #|  font-size: 13px;
    #|}
    #|
    #|.search-box input:focus {
    #|  border-color: rgba(11, 111, 99, 0.48);
    #|  outline: 3px solid rgba(11, 111, 99, 0.12);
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
    #|  gap: 44px;
    #|  width: min(1440px, 100%);
    #|  margin: 0 auto;
    #|  padding: 28px clamp(20px, 4vw, 56px) 72px;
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
    #|  background: rgba(255, 255, 255, 0.72);
    #|}
    #|
    #|.content {
    #|  min-width: 0;
    #|}
    #|
    #|.hero {
    #|  display: grid;
    #|  grid-template-columns: minmax(0, 0.98fr) minmax(360px, 0.82fr);
    #|  gap: clamp(22px, 4vw, 56px);
    #|  align-items: center;
    #|  min-height: clamp(560px, 72vh, 760px);
    #|  padding: 34px 0 28px;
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
    #|.hero h1 {
    #|  margin: 0;
    #|  font-size: clamp(58px, 10vw, 136px);
    #|  line-height: 0.9;
    #|  letter-spacing: 0;
    #|}
    #|
    #|.hero-lede {
    #|  width: min(660px, 100%);
    #|  margin: 24px 0 0;
    #|  color: #39443f;
    #|  font-size: clamp(18px, 2vw, 24px);
    #|  line-height: 1.5;
    #|}
    #|
    #|.hero-actions {
    #|  display: flex;
    #|  flex-wrap: wrap;
    #|  gap: 12px;
    #|  margin-top: 34px;
    #|}
    #|
    #|.primary-action,
    #|.secondary-action {
    #|  display: inline-flex;
    #|  align-items: center;
    #|  min-height: 42px;
    #|  border-radius: 8px;
    #|  padding: 0 16px;
    #|  font-weight: 760;
    #|}
    #|
    #|.primary-action {
    #|  background: var(--ink);
    #|  color: white;
    #|}
    #|
    #|.secondary-action {
    #|  border: 1px solid var(--line);
    #|  background: rgba(255, 255, 255, 0.72);
    #|}
    #|
    #|.key-visual {
    #|  position: relative;
    #|  min-height: 500px;
    #|  border-radius: 8px;
    #|  overflow: hidden;
    #|  background:
    #|    linear-gradient(145deg, rgba(21, 25, 27, 0.96), rgba(16, 34, 31, 0.98)),
    #|    linear-gradient(90deg, rgba(255, 255, 255, 0.05) 1px, transparent 1px);
    #|  box-shadow: var(--shadow);
    #|}
    #|
    #|.kv-logo {
    #|  position: absolute;
    #|  top: 96px;
    #|  left: 50%;
    #|  width: 118px;
    #|  height: 118px;
    #|  opacity: 0.9;
    #|  transform: translateX(-50%);
    #|  filter: drop-shadow(0 24px 42px rgba(200, 135, 47, 0.26));
    #|}
    #|
    #|.kv-orbit {
    #|  position: absolute;
    #|  border: 1px solid rgba(220, 233, 226, 0.24);
    #|  transform: rotate(-18deg);
    #|}
    #|
    #|.kv-one {
    #|  inset: 70px 36px 86px;
    #|  border-radius: 50%;
    #|}
    #|
    #|.kv-two {
    #|  inset: 118px 74px 132px;
    #|  border-color: rgba(200, 135, 47, 0.4);
    #|  border-radius: 50%;
    #|}
    #|
    #|.kv-panel {
    #|  position: absolute;
    #|  left: 34px;
    #|  right: 34px;
    #|  bottom: 34px;
    #|  border: 1px solid rgba(220, 233, 226, 0.18);
    #|  border-radius: 8px;
    #|  background: rgba(10, 18, 17, 0.82);
    #|  padding: 18px;
    #|}
    #|
    #|.kv-kicker {
    #|  display: block;
    #|  margin-bottom: 10px;
    #|  color: #a9c7be;
    #|  font-size: 12px;
    #|  font-weight: 760;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.kv-panel pre {
    #|  margin: 0;
    #|  color: var(--code-text);
    #|  font: 14px/1.6 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    #|  white-space: pre-wrap;
    #|}
    #|
    #|.kv-rail {
    #|  position: absolute;
    #|  top: 34px;
    #|  left: 34px;
    #|  display: flex;
    #|  gap: 8px;
    #|}
    #|
    #|.kv-rail span {
    #|  border: 1px solid rgba(220, 233, 226, 0.2);
    #|  border-radius: 999px;
    #|  padding: 7px 10px;
    #|  color: #dce9e2;
    #|  font-size: 12px;
    #|  font-weight: 740;
    #|}
    #|
    #|.hero-cards {
    #|  grid-column: 1 / -1;
    #|  display: grid;
    #|  grid-template-columns: repeat(3, minmax(0, 1fr));
    #|  gap: 14px;
    #|  margin-top: -6px;
    #|}
    #|
    #|.hero-card {
    #|  display: grid;
    #|  gap: 8px;
    #|  min-height: 144px;
    #|  border: 1px solid rgba(219, 227, 222, 0.88);
    #|  border-radius: 8px;
    #|  background: rgba(255, 255, 255, 0.7);
    #|  padding: 18px;
    #|  box-shadow: 0 14px 48px rgba(20, 30, 26, 0.08);
    #|}
    #|
    #|.hero-card:hover {
    #|  border-color: rgba(11, 111, 99, 0.34);
    #|  background: rgba(255, 255, 255, 0.92);
    #|}
    #|
    #|.hero-card span {
    #|  color: var(--amber);
    #|  font-size: 12px;
    #|  font-weight: 800;
    #|}
    #|
    #|.hero-card strong {
    #|  font-size: 18px;
    #|}
    #|
    #|.hero-card small {
    #|  color: var(--muted);
    #|  font-size: 14px;
    #|  line-height: 1.48;
    #|}
    #|
    #|.doc {
    #|  width: min(860px, 100%);
    #|  padding-bottom: 80px;
    #|}
    #|
    #|.doc-header {
    #|  padding: 36px 0 24px;
    #|  border-bottom: 1px solid var(--line);
    #|}
    #|
    #|.doc-header h1 {
    #|  margin: 0;
    #|  font-size: clamp(38px, 5vw, 72px);
    #|  line-height: 1;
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
    #|  color: #2e3834;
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
    #|  background: rgba(11, 111, 99, 0.09);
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
    #|  .hero {
    #|    grid-template-columns: 1fr;
    #|    min-height: 0;
    #|    padding-top: 28px;
    #|  }
    #|
    #|  .key-visual {
    #|    min-height: 360px;
    #|  }
    #|
    #|  .kv-logo {
    #|    top: 54px;
    #|    width: 86px;
    #|    height: 86px;
    #|  }
    #|
    #|  .hero-cards {
    #|    grid-template-columns: 1fr;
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
    #|  .hero h1 {
    #|    font-size: 58px;
    #|  }
    #|
    #|  .hero-actions {
    #|    align-items: stretch;
    #|    flex-direction: column;
    #|  }
    #|
    #|  .primary-action,
    #|  .secondary-action {
    #|    justify-content: center;
    #|  }
    #|
    #|  .kv-panel {
    #|    left: 16px;
    #|    right: 16px;
    #|    bottom: 16px;
    #|  }
    #|}
  )
}
