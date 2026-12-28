# Reading Markdown files with a YAML header from content/.

# Returns list(slug, title, date, summary, rating, link, html).
# The slug is the file name without ".md" and becomes part of the URL.
read_entry <- function(path) {
  lines <- readLines(path, encoding = "UTF-8", warn = FALSE)
  fences <- which(trimws(lines) == "---")

  if (length(fences) < 2 || fences[1] != 1) {
    stop(path, " must start with a YAML header between two '---' lines.", call. = FALSE)
  }

  header <- lines[seq_len(fences[2] - 1)][-1]
  meta <- yaml::yaml.load(paste(header, collapse = "\n"))
  if (is.null(meta$title)) {
    stop(path, " needs a 'title' in its header.", call. = FALSE)
  }

  date <- as.Date(NA)
  if (!is.null(meta$date)) {
    date <- as.Date(as.character(meta$date), format = "%Y-%m-%d")
    if (is.na(date)) {
      stop(path, " has a 'date' that is not YYYY-MM-DD.", call. = FALSE)
    }
  }

  body <- paste(lines[-seq_len(fences[2])], collapse = "\n")

  list(
    slug = tools::file_path_sans_ext(basename(path)),
    title = as.character(meta$title),
    date = date,
    summary = meta$summary,
    rating = meta$rating,
    link = meta$link,
    html = commonmark::markdown_html(body, extensions = TRUE)
  )
}

# Reads every .md file in a folder, newest first. Undated entries go last.
# Files starting with "_" are skipped, so they can be used as drafts.
read_collection <- function(dir) {
  paths <- list.files(dir, pattern = "^[^_].*\\.md$", full.names = TRUE)
  entries <- lapply(paths, read_entry)
  names(entries) <- vapply(entries, `[[`, character(1), "slug")

  dates <- vapply(entries, function(e) as.numeric(e$date), numeric(1))
  entries[order(dates, decreasing = TRUE, na.last = TRUE)]
}

# Turns "#tech-blog/my-post" into list(page = "tech-blog", slug = "my-post").
# Unknown pages fall back to the first page.
parse_route <- function(hash, pages) {
  hash <- if (is.null(hash)) "" else utils::URLdecode(sub("^#", "", hash))
  parts <- strsplit(hash, "/", fixed = TRUE)[[1]]

  if (length(parts) == 0 || !parts[1] %in% pages) {
    return(list(page = pages[1], slug = NULL))
  }
  list(page = parts[1], slug = if (length(parts) > 1) parts[2])
}
