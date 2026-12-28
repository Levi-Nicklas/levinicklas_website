# Records the R version and package versions that the host should install.
# Run from the project folder: Rscript scripts/write_manifest.R
# Needs the rsconnect package. The app itself does not.

rsconnect::writeManifest(
  appFiles = c(
    "app.R",
    list.files(c("R", "content", "www"), recursive = TRUE, full.names = TRUE)
  ),
  appPrimaryDoc = "app.R"
)
