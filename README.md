# Personal website

An R Shiny site with five sections: Resume, Projects, Tech Blog, Movie Reviews and Personal Blog. All the text lives in Markdown files under `content/`, so adding a post needs no R code.

## Folders

```
app.R                      The app: section names, tabs and URLs
R/                         Helper code, loaded automatically by Shiny
  content.R                Reads the Markdown files
  collection.R             The list view and the single-entry view
content/
  resume/resume.md         The resume
  projects/                One .md file per project
  tech-blog/               One .md file per post
  movie-reviews/           One .md file per review
  personal-blog/           One .md file per post
www/images/                Images used in posts
scripts/write_manifest.R   Updates manifest.json
tests/test_content.R       Checks the content files
manifest.json              R and package versions the host installs
```

## Run it on your computer

In R, once:

```r
install.packages(c("shiny", "bslib", "commonmark", "yaml", "rsconnect"))
```

Then, from this folder:

```r
shiny::runApp()
```

## Add a post

Create a `.md` file in the section's folder:

```
---
title: My post
date: 2026-12-28
summary: One line for the list page.
---

The post, in Markdown.
```

- `title` is required. `date` must be YYYY-MM-DD. The newest post is listed first.
- `rating` and `link` are optional and work in every section.
- The file name becomes the address: `my-post.md` in `tech-blog` opens at `#tech-blog/my-post`.
- A file whose name starts with `_` stays off the site. It is still visible in a public repository.
- Restart the app to see a new post.

To check that every file can be read, run `Rscript tests/test_content.R`.

## Put it online

The site is set up for [Posit Connect Cloud](https://connect.posit.cloud), which runs Shiny apps straight from GitHub.

1. Create a GitHub repository and upload the contents of this folder, so that `app.R` is at the top level. The free plan needs the repository to be public.
2. Sign in to Connect Cloud, click **Publish** and choose **Shiny**.
3. Select the repository and the `main` branch, with `app.R` as the primary file.
4. Leave **Automatically publish on push** on, and click **Publish**.

After that, each push to `main` updates the site.

When you add or update an R package, run `Rscript scripts/write_manifest.R` and commit the new `manifest.json`.
