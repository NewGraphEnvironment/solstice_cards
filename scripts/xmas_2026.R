# Build the 2026 card: the image and the email body. Nothing in this script sends,
# so it is safe to run whole. Run it from the repo root.
#
# The 2025 card, with a wrapped present laid over the middle of it at 30% opacity,
# and a new quote. Both pictures are ready made: the moons (fig/peace_2025.png) came from an
# AI image generator with the prompt in scripts/prompt_2025.txt, and the present
# (fig/present.png) was drawn with a separate Python script.
#
# Leaves behind:
#   fig/peace_2026_quote.jpg   the finished card image
#   card_subject, card_html    the email; its images are referenced as cid:card and cid:logo
#   card_images                the files behind those two references
# and opens a preview in the browser when run interactively.

# the image ---------------------------------------------------------------

present <- magick::image_read("fig/present.png") |>
  magick::image_resize("540x")

quote_text <- paste(
  "“Peace cannot be kept by force;",
  "it can only be achieved by understanding.”",
  "— Albert Einstein",
  sep = "\n"
)

magick::image_read("fig/peace_2025.png") |>
  # dissolve 30 = the present at 30% opacity
  magick::image_composite(
    present,
    operator = "dissolve",
    compose_args = "30",
    offset = "+235+467"
  ) |>
  magick::image_annotate(
    text = quote_text,
    gravity = "south",
    location = "+0+10",
    size = 40,
    font = "Georgia",
    style = "italic",
    color = "white"
  ) |>
  magick::image_write("fig/peace_2026_quote.jpg", format = "jpeg", quality = 92)

# the email ---------------------------------------------------------------

card_subject <- "Happy Solstice and Merry Christmas from New Graph"

card_images <- c(
  card = "fig/peace_2026_quote.jpg",
  logo = "fig/nge-full_black.png"
)

script_url <- "https://github.com/NewGraphEnvironment/solstice_cards/blob/main/scripts/xmas_2026.R"

card_html <- paste0(
  "<div style='max-width:600px; margin:0 auto; text-align:center; line-height:1.4; font-family:Helvetica,Arial,sans-serif;'>",
  "<div style='font-size:24px; font-weight:700; letter-spacing:0.3px;'>",
  "<span style='color:#0b7d2b;'>Happy Solstice</span>",
  "<span style='color:#333333;'> and </span>",
  "<span style='color:#b22222;'>Merry Christmas</span>",
  "</div>",
  "<div style='font-size:15px; color:#444444; margin:8px 0 16px;'>",
  "Thanks for the work we got to do together this year. ",
  "Hope the holidays bring good food, good rest and good company.",
  "</div>",
  "<img src='cid:card' width='450' style='width:100%; max-width:450px; height:auto;' ",
  "alt='Holiday card: a ring of moons in a starry sky around the word Peace, with a faint wrapped present over it. ",
  "The quote reads: Peace cannot be kept by force; it can only be achieved by understanding. Albert Einstein.'>",
  "<div style='font-size:12px; color:#666666; margin-top:16px;'>",
  "See how this card was made: ",
  "<a href='", script_url, "'>Script</a>",
  "</div>",
  "<a href='https://www.newgraphenvironment.com'>",
  "<img src='cid:logo' width='150' style='width:150px; height:auto; margin-top:12px; border:0;' alt='New Graph website'>",
  "</a>",
  "<div style='font-size:12px; color:#666666; margin-top:8px;'>New Graph Environment Ltd.</div>",
  "</div>"
)

# preview -----------------------------------------------------------------

# the same email with the image files put inline, so a browser can show it
card_preview <- card_html
for (id in names(card_images)) {
  card_preview <- gsub(
    paste0("cid:", id),
    paste0("data:image/", if (grepl("jpg$", card_images[[id]])) "jpeg" else "png", ";base64,", jsonlite::base64_enc(readBin(card_images[[id]], "raw", file.size(card_images[[id]])))),
    card_preview,
    fixed = TRUE
  )
}
card_preview <- gsub("\n", "", card_preview, fixed = TRUE)
preview_path <- file.path(tempdir(), "xmas_2026_preview.html")
writeLines(paste0("<!doctype html><meta charset='utf-8'><title>", card_subject, "</title>", card_preview), preview_path)
if (interactive()) utils::browseURL(preview_path)
