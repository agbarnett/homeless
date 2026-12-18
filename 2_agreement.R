# 2_agreement.R
# examine the agreement between human and LLM raters
# Nov 2026
library(rmarkdown)

render(
  input = "2_agreement.Rmd",
  output_format = 'word_document',
  output_dir = 'checks', # into separate results directory
  output_file = "2_agreement_v2.docx" # second version
)
