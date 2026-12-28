# Reading Markdown files with a YAML header from content/.

# Splits a file into its header fields and its body, converted to HTML.
read_markdown <- function(path) {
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

  body <- paste(lines[-seq_len(fences[2])], collapse = "\n")
  list(meta = meta, html = commonmark::markdown_html(body, extensions = TRUE))
}

# Images are web addresses or files in www/. File names are case-sensitive on
# the host even where they are not on your computer, so check them at startup.
check_image <- function(image, path) {
  if (!is.null(image) && !grepl("^https?://", image) &&
      !basename(image) %in% list.files(file.path("www", dirname(image)))) {
    stop(path, " uses the image '", image, "', which is not in www/.", call. = FALSE)
  }
  image
}

# Returns list(slug, title, date, summary, rating, link, thumbnail, html).
# The slug is the file name without ".md" and becomes part of the URL.
read_entry <- function(path) {
  page <- read_markdown(path)
  meta <- page$meta

  date <- as.Date(NA)
  if (!is.null(meta$date)) {
    date <- as.Date(as.character(meta$date), format = "%Y-%m-%d")
    if (is.na(date)) {
      stop(path, " has a 'date' that is not YYYY-MM-DD.", call. = FALSE)
    }
  }

  list(
    slug = tools::file_path_sans_ext(basename(path)),
    title = as.character(meta$title),
    date = date,
    summary = meta$summary,
    rating = meta$rating,
    link = meta$link,
    thumbnail = check_image(meta$thumbnail, path),
    html = page$html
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

# Reads the Home page: every header field, plus the intro as html.
read_home <- function(path) {
  page <- read_markdown(path)
  home <- c(page$meta, html = page$html)

  check_image(home$portrait$image, path)
  for (item in c(home$pictures, home$links)) {
    check_image(item$image, path)
  }
  home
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
