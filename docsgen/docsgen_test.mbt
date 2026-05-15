///|
test "page metadata comes from markdown frontmatter" {
  let page = page_from_markdown(
    "docs/content/learn/index.md",
    (
      #|---
      #|title: Learning Path
      #|section: Learn
      #|description: A guided route through Pkl.
      #|order: 20
      #|---
      #|
      #|# Learning Path
      #|
      #|Start from values, then modules.
    ),
  )
  inspect(page.slug, content="learn/index")
  inspect(page.href, content="learn/")
  inspect(page.path, content="learn/index.html")
  inspect(page.title, content="Learning Path")
  inspect(page.section, content="Learn")
  inspect(page.description, content="A guided route through Pkl.")
  inspect(page.order, content="20")
  inspect(page.html.contains("<h1>Learning Path</h1>"), content="true")
}

///|
test "rendered site shell exposes learning api and spec routes" {
  let pages = [
    page_from_markdown(
      "docs/content/index.md", "---\ntitle: Home\nsection: Start\ndescription: Overview\norder: 1\n---\n# Home",
    ),
    page_from_markdown(
      "docs/content/learn/index.md", "---\ntitle: Learning Path\nsection: Learn\ndescription: Learn Pkl\norder: 10\n---\n# Learning Path",
    ),
    page_from_markdown(
      "docs/content/reference/api.md", "---\ntitle: API\nsection: Reference\ndescription: API surface\norder: 20\n---\n# API",
    ),
    page_from_markdown(
      "docs/content/reference/language.md", "---\ntitle: Language Spec\nsection: Reference\ndescription: Language rules\norder: 30\n---\n# Language Spec",
    ),
  ]
  let rendered = render_site(pages)
  inspect(rendered.length(), content="4")
  let home = rendered[0]
  inspect(home.path, content="index.html")
  inspect(home.html.contains("Learning Path"), content="true")
  inspect(home.html.contains("API"), content="true")
  inspect(home.html.contains("Language Spec"), content="true")
  inspect(home.html.contains("data-section=\"Start\""), content="true")
  inspect(home.html.contains("Unofficial"), content="true")
  inspect(home.html.contains("assets/pkl-icon.svg"), content="true")
  inspect(home.html.contains("A calm, modern"), content="false")
  inspect(home.html.contains("hero-card"), content="false")
  inspect(home.html.contains("class=\"hero\""), content="false")
  inspect(home.html.contains("hero-lede"), content="false")
  inspect(home.html.contains("Documentation for the MoonBit implementation"), content="false")
  inspect(home.html.contains("pkl-mbt documentation"), content="true")
  inspect(home.html.contains("home-overview"), content="true")
  inspect(home.html.contains("doc-map"), content="true")
  inspect(home.html.contains("status-rail"), content="true")
}

///|
test "site theme uses editorial light surface instead of generic dark shell" {
  let css = site_assets()[0].content
  inspect(css.contains("color-scheme: light"), content="true")
  inspect(css.contains("color-scheme: dark"), content="false")
  inspect(css.contains("--paper"), content="true")
}
