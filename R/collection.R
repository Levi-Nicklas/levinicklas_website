# A section with a list of entries, where each entry opens on its own URL.
# Used by Projects, Tech Blog, Movie Reviews and Personal Blog.

collection_ui <- function(id) {
  uiOutput(NS(id, "view"))
}

collection_server <- function(id, entries, empty, slug) {
  moduleServer(id, function(input, output, session) {
    output$view <- renderUI({
      if (is.null(slug())) {
        return(entry_list(id, entries, empty))
      }

      back <- tags$p(tags$a(href = paste0("#", id), "Back to list"))
      entry <- entries[[slug()]]
      if (is.null(entry)) {
        return(tagList(back, tags$p("That page doesn't exist.")))
      }
      tagList(back, entry_body(entry))
    })
  })
}

entry_list <- function(id, entries, empty) {
  if (length(entries) == 0) {
    return(tags$p(empty))
  }

  lapply(unname(entries), function(entry) {
    tags$article(
      tags$h2(tags$a(href = paste0("#", id, "/", entry$slug), entry$title)),
      entry_meta(entry),
      if (!is.null(entry$summary)) tags$p(entry$summary)
    )
  })
}

entry_body <- function(entry) {
  tags$article(
    tags$h1(entry$title),
    entry_meta(entry),
    HTML(entry$html)
  )
}

# Shows only the header fields that the entry has.
entry_meta <- function(entry) {
  tagList(
    if (!is.na(entry$date)) tags$p(format(entry$date, "%Y-%m-%d")),
    if (!is.null(entry$rating)) tags$p("Rating: ", entry$rating),
    if (!is.null(entry$link)) tags$p(tags$a(href = entry$link, entry$link))
  )
}
