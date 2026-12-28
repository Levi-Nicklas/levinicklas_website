# Personal website

An R Shiny site with six sections: Home, Resume, Projects, Tech Blog, Movie Reviews and Personal Blog. All the text lives in Markdown files under `content/`, so adding a post needs no R code.

## Folders

```
app.R                      The app: section names, tabs and URLs
R/                         Helper code, loaded automatically by Shiny
  content.R                Reads the Markdown files
  collection.R             The list view and the single-entry view
  home.R                   The Home page
content/
  home/home.md             The Home page: intro, facts, pictures and links
  resume/resume.md         The resume
  projects/                One .md file per project
  tech-blog/               One .md file per post
  movie-reviews/           One .md file per review
  personal-blog/           One .md file per post
www/
  style.css                Colours, fonts and layout
  site.js                  Scrolls to the top and closes the menu on page changes
  fonts/                   Kings and Noto Serif, with their licences
  images/                  Images used in posts
  images/home/             Placeholder pictures for the Home page
  images/thumbnails/       Drawings used when a post has no thumbnail
  images/theme/            Stars and ornaments used by style.css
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

## Edit the Home page

Everything on it is in `content/home/home.md`. The text below the header is your intro. The header holds the rest:

- `portrait`: the large picture beside the intro.
- `facts`: small things about you, each with a `label` and `text`.
- `pictures`: each with an `image`, an `alt` description and an optional `caption`.
- `links`: each with a `title`, optional `text` and a `to`, which is a section (`projects`), a post (`tech-blog/my-post`) or a web address. Add an `image` to replace the section's drawing.

Delete any part you don't want and it disappears from the page. If a text contains a colon, put quotes around it.

## Add a post

Create a `.md` file in the section's folder:

```
---
title: My post
date: 2026-12-28
summary: One line for the list page.
thumbnail: images/my-post.jpg
---

The post, in Markdown.
```

- `title` is required. `date` must be YYYY-MM-DD. The newest post is listed first.
- `thumbnail` is optional. Put the file in `www/images/`. Without one, the post gets its section's drawing. Pictures are cropped to 4:3, and about 800 pixels wide is enough.
- `rating` and `link` are optional and work in every section.
- The file name becomes the address: `my-post.md` in `tech-blog` opens at `#tech-blog/my-post`.
- A file whose name starts with `_` stays off the site. It is still visible in a public repository.
- Restart the app to see a new post.

If the site stops with a message that an image is not in `www/`, check the spelling. Capital letters matter.

To check that every file can be read, run `Rscript tests/test_content.R`.

## Change the look

The two colours are at the top of `www/style.css`, as `--black` and `--sulphur`. The drawings in `www/images/` are SVG files with the same colours written inside them.

## Put it online

The site is set up for [Posit Connect Cloud](https://connect.posit.cloud), which runs Shiny apps straight from GitHub.

1. Create a GitHub repository and upload the contents of this folder, so that `app.R` is at the top level. The free plan needs the repository to be public.
2. Sign in to Connect Cloud, click **Publish** and choose **Shiny**.
3. Select the repository and the `main` branch, with `app.R` as the primary file.
4. Leave **Automatically publish on push** on, and click **Publish**.

After that, each push to `main` updates the site.

When you add or update an R package, run `Rscript scripts/write_manifest.R` and commit the new `manifest.json`.
