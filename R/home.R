# The Home page. Everything on it comes from content/home/home.md, and any part
# that is missing from that file is left out.

home_ui <- function(home, sections) {
  tags$div(
    class = "home",
    tags$section(
      class = "pane hero",
      if (!is.null(home$portrait)) {
        tags$img(class = "hero-portrait", src = home$portrait$image, alt = image_alt(home$portrait))
      },
      tags$div(class = "hero-intro", tags$h1(home$title), HTML(home$html))
    ),
    home_section(home$links_title, home$links, "home-links", function(link) {
      home_link(link, sections)
    }),
    home_section(home$facts_title, home$facts, "pane home-facts", home_fact),
    home_section(home$pictures_title, home$pictures, "home-pictures", home_picture)
  )
}

home_section <- function(title, items, class, render) {
  if (length(items) == 0) {
    return(NULL)
  }
  tags$section(
    if (!is.null(title)) tags$h2(class = "page-title", title),
    tags$div(class = class, lapply(items, render))
  )
}

# 'to' is a section ("projects"), an entry ("tech-blog/my-post") or a web address.
home_link <- function(link, sections) {
  section <- strsplit(link$to, "/", fixed = TRUE)[[1]][1]
  external <- grepl("^(https?://|mailto:)", link$to)

  image <- link$image
  if (is.null(image) && section %in% c("resume", sections)) {
    image <- section_image(section)
  }

  tags$article(
    class = "pane home-link",
    if (!is.null(image)) tags$img(src = image, alt = ""),
    tags$div(
      tags$h3(tags$a(
        class = "pane-link",
        href = if (external) link$to else paste0("#", link$to),
        link$title
      )),
      if (!is.null(link$text)) tags$p(link$text)
    )
  )
}

home_fact <- function(fact) {
  tags$div(tags$h3(fact$label), tags$p(fact$text))
}

home_picture <- function(picture) {
  tags$figure(
    class = "pane",
    tags$img(src = picture$image, alt = image_alt(picture)),
    if (!is.null(picture$caption)) tags$figcaption(picture$caption)
  )
}

image_alt <- function(image) {
  if (is.null(image$alt)) "" else image$alt
}
