# 2_data_process.R
# processing and checking the data from chatgpt
# November 2026
library(dplyr)
library(stringr)

# data from 1_categorise_complaints.R
load('data/1_categorised_by_gpt.RData')

# check some empty, these were all "Complaint removed by information officer"
sample_n(empty, 2)

## checking a few results based on my notes
# 344481, should be not enough information -- correct
filter(llm_answers, str_detect(number, '344481')) %>%
  select(starts_with('type'), 'reasoning')
# check that model classifies 359193 as temporary camping with no homeless -- correct
filter(llm_answers, str_detect(number, '359193')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')
# 349538 is about people looking for help for PEH -- correct
filter(llm_answers, str_detect(number, '349538')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')
# 291856 the complaint says "seems to think they are owned by PEH" -- the model has categorised as a type1
filter(llm_answers, str_detect(number, '291856')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')
# 349116 "may belong to a person known to them that is experiencing homelessness" -- the model has categorised as a type1
filter(llm_answers, str_detect(number, '349116')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')
# 350223 cross-references 349116 -- the model correctly classified as a repeat
filter(llm_answers, str_detect(number, '350223')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')
# 329540 -- the model has categorised as not a complaint about homeless which is likely correct
filter(llm_answers, str_detect(number, '329540')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')
# 214728 - correctly classified as type 3
filter(llm_answers, str_detect(number, '214728')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')
# 191881 - very long complaint, correctly classified as long-term camping
filter(llm_answers, str_detect(number, '191881')) %>%
  select(starts_with('type'), 'repeated', 'serious', 'reasoning')


## look at some 'others'
filter(llm_answers, type9) %>% sample_n(1) %>% str()

## look at some 'repeated'
filter(llm_answers, repeated) %>% sample_n(1) %>% pull(text, reasoning)

# random checks
id_random = sample(data$id, 1)
filter(llm_answers, id == id_random) %>% select(starts_with('type')) %>% str()
filter(llm_answers, id == id_random) %>% pull(text, reasoning)

# check some that I thought were repeated
# did not get this, text is too different?
filter(llm_answers, str_detect(number, '278520|278519')) %>%
  select('repeated', 'text')
# did not get this:
filter(llm_answers, str_detect(number, '025068|025069')) %>%
  select('repeated', 'text')
# got this
filter(llm_answers, str_detect(number, '319529|319522')) %>%
  select('repeated', 'text')
#
filter(llm_answers, id %in% c(56, 57)) %>%
  select('repeated', 'text')

# no save needed, as no changes made
