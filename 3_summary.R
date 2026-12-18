# 3_summary.R
# run the main results
# Sep 2026
library(rmarkdown)

render(
  input = "3_summary.Rmd",
  output_format = 'word_document',
  output_dir = 'results', # into separate results directory
  output_file = "3_summary.docx"
)
