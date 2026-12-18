# 1_agreement_checks_export.R
# export data to Excel for human and LLM checking
# called by 1_categorise_complaints.R
# November 2026
library(openxlsx)

# random sample for human/robot checking
rsample = arrange(data, source_pages) %>%
  select(id, issue, text) %>%
  mutate(
    type1 = '', # add blank text for completion, do not add repeated as too hard to judge in a small sample
    type2 = '',
    type3 = '',
    type4 = '',
    type5 = '',
    type6 = '',
    type7 = '',
    type8 = '',
    type9 = '',
    serious = '',
    notes = '' # notes for checker
  )
# export
excel_filename = "checks/1_check_agreement_v2.xlsx"
wb = createWorkbook(creator = 'Adrian Barnett')
addWorksheet(wb, sheetName = "random sample")
writeDataTable(wb, sheet = 1, x = rsample, colNames = TRUE, rowNames = FALSE)
setColWidths(
  wb,
  sheet = 1,
  cols = 1:11,
  widths = c(5, 30, 90, 8, 8, 8, 8, 8, 8, 8, 8)
) # add wrap text format manually
saveWorkbook(wb, excel_filename, overwrite = TRUE)
