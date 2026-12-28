# Checks the content files and the URL handling.
# Run from the project folder: Rscript tests/test_content.R

source("R/content.R")

write_temp <- function(...) {
  path <- tempfile(fileext = ".md")
  writeLines(c(...), path)
  path
}
fails <- function(expr) inherits(try(expr, silent = TRUE), "try-error")

# Every real content file can be read.
for (id in c("projects", "tech-blog", "movie-reviews", "personal-blog")) {
  read_collection(file.path("content", id))
}
resume <- read_entry("content/resume/resume.md")
home <- read_home("content/home/home.md")

# Headers.
entry <- read_entry(write_temp("---", "title: A", "date: 2026-01-02", "---", "**b**", "", "---", "end"))
stopifnot(entry$title == "A", entry$date == as.Date("2026-01-02"))
stopifnot(grepl("<strong>b</strong>", entry$html), grepl("end", entry$html))
stopifnot(fails(read_entry(write_temp("no header"))))
stopifnot(fails(read_entry(write_temp("---", "date: 2026-01-02", "---"))))
stopifnot(fails(read_entry(write_temp("---", "title: A", "date: Jan 2", "---"))))

# Thumbnails.
thumb <- function(image) read_entry(write_temp("---", "title: A", paste("thumbnail:", image), "---"))
stopifnot(is.null(entry$thumbnail))
stopifnot(thumb("images/thumbnails/projects.svg")$thumbnail == "images/thumbnails/projects.svg")
stopifnot(thumb("https://example.com/a.jpg")$thumbnail == "https://example.com/a.jpg")
stopifnot(fails(thumb("images/missing.jpg")), fails(thumb("images/thumbnails/Projects.svg")))

# Order, drafts and empty folders.
dir <- tempfile()
dir.create(dir)
stopifnot(length(read_collection(dir)) == 0)
writeLines(c("---", "title: Old", "date: 2025-01-01", "---"), file.path(dir, "a-old.md"))
writeLines(c("---", "title: New", "date: 2026-01-01", "---"), file.path(dir, "b-new.md"))
writeLines(c("---", "title: Undated", "---"), file.path(dir, "c-undated.md"))
writeLines("draft without a header", file.path(dir, "_draft.md"))
stopifnot(identical(names(read_collection(dir)), c("b-new", "a-old", "c-undated")))

# URLs.
pages <- c("resume", "tech-blog")
stopifnot(identical(parse_route("", pages), list(page = "resume", slug = NULL)))
stopifnot(identical(parse_route("#nope/x", pages), list(page = "resume", slug = NULL)))
stopifnot(identical(parse_route("#tech-blog", pages), list(page = "tech-blog", slug = NULL)))
stopifnot(identical(parse_route("#tech-blog/my-post", pages), list(page = "tech-blog", slug = "my-post")))

cat("All checks passed.\n")
