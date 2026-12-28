# A section with a list of entries, where each entry opens on its own URL.
# Used by Projects, Tech Blog, Movie Reviews and Personal Blog.

collection_ui <- function(id) {
  uiOutput(NS(id, "view"))
}

collection_server <- function(id, title, entries, empty, slug) {
  moduleServer(id, function(input, output, session) {
    output$view <- renderUI({
      if (is.null(slug())) {
        return(entry_list(id, title, entries, empty))
      }

      back <- tags$p(class = "back", tags$a(href = paste0("#", id), paste("Back to", title)))
      entry <- entries[[slug()]]
      if (is.null(entry)) {
        return(tagList(back, tags$div(class = "pane", "That page doesn't exist.")))
      }
      tagList(back, entry_body(entry))
    })
  })
}

entry_list <- function(id, title, entries, empty) {
  heading <- tags$h1(class = "page-title", title)
  if (length(entries) == 0) {
    return(tagList(heading, tags$div(class = "pane", empty)))
  }

  tagList(heading, lapply(unname(entries), function(entry) {
    thumbnail <- if (is.null(entry$thumbnail)) section_image(id) else entry$thumbnail
    tags$article(
      class = "pane entry",
      tags$img(class = "entry-thumbnail", src = thumbnail, alt = ""),
      tags$div(
        tags$h2(tags$a(
          class = "pane-link",
          href = paste0("#", id, "/", entry$slug),
          entry$title
        )),
        entry_meta(entry),
        if (!is.null(entry$summary)) tags$p(entry$summary)
      )
    )
  }))
}

# The drawing for a section, used where an entry or link has no image of its own.
section_image <- function(id) {
  paste0("images/thumbnails/", id, ".svg")
}

entry_body <- function(entry) {
  tags$article(
    class = "pane reading",
    tags$h1(entry$title),
    entry_meta(entry),
    HTML(entry$html)
  )
}

# Shows only the header fields that the entry has.
entry_meta <- function(entry) {
  tagList(
    if (!is.na(entry$date)) tags$p(class = "entry-date", format_date(entry$date)),
    if (!is.null(entry$rating)) tags$p(class = "entry-rating", "Rating: ", entry$rating),
    if (!is.null(entry$link)) tags$p(class = "entry-link", tags$a(href = entry$link, entry$link))
  )
}

# "December 28, 2026"
format_date <- function(date) {
  paste0(format(date, "%B "), as.integer(format(date, "%d")), format(date, ", %Y"))
}
