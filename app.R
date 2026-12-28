library(shiny)
library(bslib)

# Files in R/ are sourced automatically by Shiny when the app starts.

# Sections made of many Markdown files. The names are used in three places:
# the folder under content/, the tab's internal value, and the URL (#tech-blog).
collections <- list(
  "projects"      = list(title = "Projects",      empty = "No projects yet."),
  "tech-blog"     = list(title = "Tech Blog",     empty = "No posts yet."),
  "movie-reviews" = list(title = "Movie Reviews", empty = "No reviews yet."),
  "personal-blog" = list(title = "Personal Blog", empty = "No posts yet.")
)

# Read once at startup, so a broken post fails at deploy time, not on a visitor.
entries <- lapply(
  setNames(nm = names(collections)),
  function(id) read_collection(file.path("content", id))
)
resume <- read_entry("content/resume/resume.md")

collection_panels <- lapply(names(collections), function(id) {
  nav_panel(collections[[id]]$title, value = id, collection_ui(id))
})

ui <- do.call(page_navbar, c(
  list(
    title = "Levi",
    id = "page",
    window_title = "Levi",
    nav_panel("Resume", value = "resume", entry_body(resume))
  ),
  unname(collection_panels)
))

server <- function(input, output, session) {
  pages <- c("resume", names(collections))

  # The URL hash is the source of truth: "#tech-blog" or "#tech-blog/my-post".
  route <- reactive(parse_route(session$clientData$url_hash, pages))

  observeEvent(route(), {
    nav_select("page", route()$page)
  })

  # Clicking a tab updates the URL, unless the URL already points at that tab.
  observeEvent(input$page, {
    if (!identical(input$page, route()$page)) {
      updateQueryString(paste0("#", input$page), mode = "push")
    }
  }, ignoreInit = TRUE)

  lapply(names(collections), function(id) {
    collection_server(
      id,
      entries = entries[[id]],
      empty = collections[[id]]$empty,
      slug = reactive(if (route()$page == id) route()$slug)
    )
  })
}

shinyApp(ui, server)
