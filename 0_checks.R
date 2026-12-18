# 0_checks.R
# Checks of the complaint data read in from the CSV file
# Sep 2026
library(openxlsx)

# should all be 1
table(table(raw$number))
which(table(raw$number) > 1)
filter(raw, str_detect(number, '330954')) # looks like a system glitch with a duplicate

# random checks
summary(raw)
sample_n(raw, 1) %>% str()

# odd spacing (none now)
filter(raw, str_detect(linked_entity_description, "I nvest"))

# questions still in text (handful plus those that would otherwise be empty)
filter(raw, str_detect(text, 'Q: ')) %>% nrow()
filter(raw, str_detect(text, 'Q: ')) %>% sample_n(1) %>% select(id, text)

# emails still in text (none)
filter(raw, str_detect(text, 'donotreply')) %>% nrow()

# potentially garbled text by LLM, fixed manually, does pick up Scottish "Mc"
filter(raw, str_count(linked_entity_description, '[a-z][A-Z]') > 1) %>%
  filter(
    !str_detect(
      linked_entity_description,
      '^Investigation|McKillop|McDonald|iPhone|iPad|GoPro|SlSC'
    )
  ) %>% # avoid false positives
  nrow()
filter(raw, str_count(linked_entity_description, '[a-z][A-Z]') > 1) %>%
  filter(
    !str_detect(
      linked_entity_description,
      '^Investigation|McKillop|McDonald|iPhone|iPad|GoPro|SlSC'
    )
  ) %>% # avoid false positives
  sample_n(1) %>%
  select(id, source_pages, linked_entity_description)

# find zero text, should be rare (now eliminated)
filter(raw, n_words == 0 | is.na(n_words)) %>%
  filter(type != "Complaint removed by information officer") %>% # these are always zero
  nrow()
filter(raw, n_words == 0 | is.na(n_words)) %>%
  filter(type != "Complaint removed by information officer") %>%
  filter(nchar(linked_entity_description) > 200) %>% # looking for longer complaints that should be in text
  #  sample_n(1) %>%
  pull(linked_entity_description)
filter(raw, str_detect(number, '189451')) %>% str()
filter(raw, str_detect(number, '189451')) %>% pull(linked_entity_description)

# look at empty complaints, these are always "Complaint removed by information officer"
filter(raw, n_words == 0 | is.na(n_words)) %>%
  filter(linked_entity_description == '') %>%
  nrow()
filter(raw, n_words == 0 | is.na(n_words)) %>%
  filter(linked_entity_description == '') %>%
  sample_n(1) %>%
  str()

# check for very long issues
filter(raw, nchar(issue) > 100) %>%
  str()

# Any entries that start with a number
filter(raw, str_detect(linked_entity_description, '^[0-9]')) %>%
  sample_n(1) %>%
  str()

## random check of the text of 20 complaints
# random sample
TeachingDemos::char2seed('shrewsbury')
rsample = sample_n(raw, size = 20, replace = FALSE) %>%
  arrange(source_pages) %>%
  select(source_pages, number, issue, text)
# export
filename = "checks/0_check_text.xlsx"
wb = createWorkbook(creator = 'Adrian Barnett')
addWorksheet(wb, sheetName = "random sample")
writeDataTable(wb, sheet = 1, x = rsample, colNames = TRUE, rowNames = FALSE)
setColWidths(wb, sheet = 1, cols = 1:4, widths = c(8, 17, 30, 90))
saveWorkbook(wb, filename, overwrite = TRUE)
