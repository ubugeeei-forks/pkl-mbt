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
fn home_tracks_html() -> String {
  (
    #|<section class="track-grid" aria-label="Documentation paths">
    #|  <a class="track" href="learn/index.html"><span>Learn</span><strong>Build the first mental model.</strong><small>Values, objects, modules, imports, constraints, and rendering.</small></a>
    #|  <a class="track" href="reference/api.html"><span>API</span><strong>Find the MoonBit entry points.</strong><small>Parser, evaluator, typechecker, analysis session, and renderer surface.</small></a>
    #|  <a class="track" href="reference/language.html"><span>Spec</span><strong>Separate language rules from roadmap status.</strong><small>Syntax, semantics, compatibility notes, and pkspec contract sources.</small></a>
    #|</section>
  )
}

///|
fn brand_sigil_html() -> String {
  (
    #|<svg class="brand-sigil" viewBox="0 0 420 420" role="img" aria-label="pkl-mbt parser analysis renderer brand mark">
    #|  <g class="sigil-orbit" transform-origin="210 210">
    #|    <circle cx="210" cy="210" r="142"></circle>
    #|    <path d="M210 68v-42M210 394v-42M68 210H26M394 210h-42"></path>
    #|    <animateTransform attributeName="transform" type="rotate" from="0 210 210" to="360 210 210" dur="28s" repeatCount="indefinite"></animateTransform>
    #|  </g>
    #|  <g class="sigil-flow">
    #|    <path d="M105 210h72"></path>
    #|    <path d="M243 210h72"></path>
    #|    <path d="M210 105v72"></path>
    #|    <path d="M210 243v72"></path>
    #|  </g>
    #|  <image href="assets/pkl-icon.svg" x="164" y="164" width="92" height="92"></image>
    #|  <text x="210" y="48" text-anchor="middle">parser</text>
    #|  <text x="210" y="382" text-anchor="middle">renderer</text>
    #|  <text x="54" y="216" text-anchor="middle">cst</text>
    #|  <text x="366" y="216" text-anchor="middle">api</text>
    #|</svg>
  )
}

///|
fn render_home_page(current : DocPage, pages : Array[DocPage]) -> String {
  let escaped_title = html_escape(page_title(current))
  let escaped_description = html_escape(current.description)
  let top = top_links(current, pages)
  let tracks = home_tracks_html()
  let sigil = brand_sigil_html()
  (
    $|<!doctype html>
    $|<html lang="en">
    $|<head>
    $|  <meta charset="utf-8">
    $|  <meta name="viewport" content="width=device-width, initial-scale=1">
    $|  <title>\{escaped_title}</title>
    $|  <meta name="description" content="\{escaped_description}">
    $|  <link rel="icon" type="image/svg+xml" href="assets/pkl-icon.svg">
    $|  <link rel="stylesheet" href="assets/site.css">
    $|</head>
    $|<body class="home-page" data-section="\{html_escape(current.section)}">
    $|  <main class="home-stage">
    $|    <section class="brand-system" aria-labelledby="home-title">
    $|      <div class="brand-copy">
    $|        <a class="home-brand" href="index.html" aria-label="pkl-mbt home"><img src="assets/pkl-icon.svg" alt=""><span>pkl-mbt</span><strong>Unofficial</strong></a>
    $|        <p class="home-kicker">MoonBit port / documentation sourcebook</p>
    $|        <h1 id="home-title">pkl-mbt</h1>
    $|        <p class="home-lede">Learn the implemented Pkl subset, read the MoonBit package API, and track compatibility without blending this fork into Apple's official docs.</p>
    $|      </div>
    $|      \{sigil}
    $|    </section>
    $|    <nav class="home-index" aria-label="Primary">\{top}</nav>
    $|    \{tracks}
    $|    <div class="home-meta" aria-label="Implementation stack">
    $|      <span>parser: mizchi/cst</span>
    $|      <span>analysis cache: mizchi/ripple</span>
    $|      <span>source: Markdown</span>
    $|    </div>
    $|    <article class="home-notes markdown-body">\{current.html}</article>
    $|  </main>
    $|  <script src="assets/site.js"></script>
    $|</body>
    $|</html>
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
  if current.slug == "index" {
    return render_home_page(current, pages)
  }
  let escaped_title = html_escape(page_title(current))
  let escaped_description = html_escape(current.description)
  let nav = nav_html(current, pages)
  let top = top_links(current, pages)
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
    #|  color-scheme: dark;
    #|  --paper: #0d0d0b;
    #|  --bg: var(--paper);
    #|  --surface: #171714;
    #|  --ink: #f3efe6;
    #|  --muted: #969188;
    #|  --line: rgba(243, 239, 230, 0.16);
    #|  --line-strong: rgba(243, 239, 230, 0.34);
    #|  --accent: #df8b96;
    #|  --code: #050505;
    #|  --code-text: #f3efe6;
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
    #|body.home-page {
    #|  background: var(--paper);
    #|}
    #|
    #|.home-stage {
    #|  position: relative;
    #|  width: min(1240px, 100%);
    #|  min-height: 100vh;
    #|  margin: 0 auto;
    #|  padding: clamp(34px, 6vw, 76px) clamp(20px, 4vw, 42px) 90px;
    #|}
    #|
    #|.brand-system {
    #|  display: grid;
    #|  grid-template-columns: minmax(0, 1fr) minmax(280px, 420px);
    #|  gap: clamp(36px, 7vw, 96px);
    #|  align-items: center;
    #|}
    #|
    #|.home-brand {
    #|  display: inline-flex;
    #|  align-items: center;
    #|  gap: 10px;
    #|  margin-bottom: clamp(42px, 8vh, 74px);
    #|  font-size: 15px;
    #|  font-weight: 720;
    #|}
    #|
    #|.home-brand img {
    #|  width: 28px;
    #|  height: 28px;
    #|}
    #|
    #|.home-brand strong {
    #|  border: 1px solid rgba(223, 139, 150, 0.35);
    #|  border-radius: 999px;
    #|  color: var(--accent);
    #|  padding: 3px 8px;
    #|  font-size: 11px;
    #|  line-height: 1;
    #|}
    #|
    #|.home-index {
    #|  display: flex;
    #|  flex-wrap: wrap;
    #|  gap: 18px;
    #|  justify-content: center;
    #|  border-top: 1px solid var(--line);
    #|  border-bottom: 1px solid var(--line);
    #|  margin-top: clamp(42px, 7vh, 70px);
    #|  padding: 13px 0;
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 650;
    #|}
    #|
    #|.home-index a:hover {
    #|  color: var(--ink);
    #|  text-decoration: underline;
    #|  text-underline-offset: 4px;
    #|}
    #|
    #|.home-kicker {
    #|  margin: 0 0 18px;
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 780;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.brand-copy h1 {
    #|  margin: 0;
    #|  font-size: clamp(52px, 8vw, 90px);
    #|  line-height: 0.96;
    #|  letter-spacing: 0;
    #|}
    #|
    #|.home-lede {
    #|  width: min(720px, 100%);
    #|  margin: 26px 0 0;
    #|  color: #d5d0c6;
    #|  font-size: clamp(17px, 1.8vw, 21px);
    #|  line-height: 1.48;
    #|}
    #|
    #|.brand-sigil {
    #|  width: min(420px, 100%);
    #|  justify-self: center;
    #|  overflow: hidden;
    #|}
    #|
    #|.brand-sigil circle,
    #|.brand-sigil path {
    #|  fill: none;
    #|  stroke: var(--line-strong);
    #|  stroke-width: 1.5;
    #|  vector-effect: non-scaling-stroke;
    #|}
    #|
    #|.brand-sigil .sigil-flow path {
    #|  stroke: rgba(243, 239, 230, 0.28);
    #|  stroke-dasharray: 6 10;
    #|  animation: brand-dash 7s linear infinite;
    #|}
    #|
    #|.brand-sigil text {
    #|  fill: var(--muted);
    #|  font: 700 11px ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    #|  text-transform: uppercase;
    #|}
    #|
    #|@keyframes brand-dash {
    #|  to {
    #|    stroke-dashoffset: -96;
    #|  }
    #|}
    #|
    #|.track-grid {
    #|  display: grid;
    #|  grid-template-columns: repeat(3, minmax(0, 1fr));
    #|  gap: 1px;
    #|  margin-top: clamp(38px, 6vh, 62px);
    #|  background: var(--line);
    #|}
    #|
    #|.track {
    #|  display: grid;
    #|  align-content: start;
    #|  gap: 10px;
    #|  min-height: 190px;
    #|  background: var(--paper);
    #|  padding: 20px 20px 22px 0;
    #|}
    #|
    #|.track + .track {
    #|  padding-left: 20px;
    #|}
    #|
    #|.track span {
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 780;
    #|  text-transform: uppercase;
    #|}
    #|
    #|.track strong {
    #|  max-width: 330px;
    #|  font-size: clamp(20px, 2.4vw, 30px);
    #|  line-height: 1.08;
    #|}
    #|
    #|.track small {
    #|  max-width: 330px;
    #|  color: var(--muted);
    #|  font-size: 14px;
    #|  line-height: 1.48;
    #|}
    #|
    #|.track:hover strong {
    #|  text-decoration: underline;
    #|  text-underline-offset: 4px;
    #|}
    #|
    #|.home-meta {
    #|  display: flex;
    #|  flex-wrap: wrap;
    #|  gap: 10px 24px;
    #|  border-top: 1px solid var(--line);
    #|  border-bottom: 1px solid var(--line);
    #|  margin-top: 46px;
    #|  padding: 13px 0;
    #|  color: var(--muted);
    #|  font-size: 12px;
    #|  font-weight: 680;
    #|}
    #|
    #|.home-notes {
    #|  width: min(760px, 100%);
    #|  margin-top: 44px;
    #|  padding-bottom: 0;
    #|}
    #|
    #|.topbar {
    #|  position: static;
    #|  z-index: 20;
    #|  display: flex;
    #|  align-items: center;
    #|  justify-content: space-between;
    #|  width: min(1280px, 100%);
    #|  min-height: 58px;
    #|  margin: 0 auto;
    #|  padding: 24px clamp(20px, 4vw, 42px) 0;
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
    #|  border: 1px solid rgba(223, 139, 150, 0.34);
    #|  border-radius: 999px;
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
    #|  outline: 2px solid rgba(243, 239, 230, 0.1);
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
    #|  color: #d5d0c6;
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
    #|  .brand-system {
    #|    grid-template-columns: 1fr;
    #|  }
    #|
    #|  .brand-sigil {
    #|    width: min(300px, 100%);
    #|  }
    #|
    #|  .home-index {
    #|    justify-content: flex-start;
    #|  }
    #|
    #|  .track-grid {
    #|    grid-template-columns: 1fr;
    #|  }
    #|
    #|  .track,
    #|  .track + .track {
    #|    min-height: 0;
    #|    padding: 18px 0;
    #|  }
    #|}
    #|
    #|@media (max-width: 560px) {
    #|  .topbar {
    #|    padding: 18px 16px 0;
    #|  }
    #|
    #|  .brand strong,
    #|  .search-box {
    #|    display: none;
    #|  }
    #|
    #|  .brand-copy h1 {
    #|    font-size: 50px;
    #|  }
    #|
    #|}
  )
}
