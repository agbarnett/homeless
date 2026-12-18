# 1_categorise_complaints.R
# categorise the complaints using a language model
# version using GPT, which did the best in the agreement exercise
# November 2026
library(dplyr)
library(ellmer) # for LLM interaction
library(officer) # for reading word

# get the complaint data, from 0_read_data.R
load('data/0_council_data.RData')

# get the prompt text from the Word document
prompt <- read_docx('LLM/prompt_v2.docx')
summary_paragraphs <- docx_summary(prompt)
prompt_text = paste(
  summary_paragraphs[summary_paragraphs$content_type %in% "paragraph", "text"],
  collapse = '\n'
)

# for structured answers from LLM
my_schema <- type_object(
  type1 = type_boolean(),
  type2 = type_boolean(),
  type3 = type_boolean(),
  type4 = type_boolean(),
  type5 = type_boolean(),
  type6 = type_boolean(),
  type7 = type_boolean(),
  type8 = type_boolean(),
  type9 = type_boolean(),
  serious = type_boolean(),
  repeated = type_boolean(),
  reasoning = type_string()
)

# set up reviewer; credentials are in .Renviron
llm_model = "gpt-4.1"
temperature = 0
meta_reviewer <- chat_openai(
  system_prompt = prompt_text,
  model = llm_model,
  params = params(temperature = temperature)
)
# store the model details
model_details = list()
model_details$company = 'OpenAI'
model_details$llm_model = llm_model
model_details$temperature = temperature
model_details$date = as.Date(Sys.Date())

## random checks of agreement with the model
# sample for testing agreement between the LLM and human reviewers
filename = 'data/1_categorised_by_gpt.RData'
agreement_checks = FALSE # false for full run
if (agreement_checks == TRUE) {
  filename = 'checks/2_agreement_checks_gpt.RData'
  TeachingDemos::char2seed('salford')
  sample_ids = filter(
    data,
    type != 'Complaint removed by information officer'
  ) %>%
    pull(id) %>% # remove empty complaints
    sample(size = 30, replace = FALSE)
  random_sample = filter(data, id %in% sample_ids) %>%
    arrange(id)
  data = random_sample
  source('1_agreement_checks_export.R') # create Excel files for human checking
}

## loop through complaints
llm_answers = empty = NULL
start = 4433 # for re-starts
stop = 4453
for (k in start:stop) {
  # skip if empty text
  if (data$text[k] == '') {
    empty = bind_rows(empty, data[k, ]) # record any empty rows
    next
  }

  # structured for model
  if (data$issue[k] != '') {
    this_text = paste(
      'Issue = ',
      data$issue[k],
      '. Complaint text = ',
      data$text[k],
      sep = ''
    )
  }
  if (data$issue[k] == '') {
    this_text = paste('Complaint text = ', data$text[k], sep = '')
  }

  # run with structured answers
  outg <- meta_reviewer$chat_structured(this_text, type = my_schema) # using my schema
  frame = mutate(
    data[k, ],
    type1 = outg$type1,
    type2 = outg$type2,
    type3 = outg$type3,
    type4 = outg$type4,
    type5 = outg$type5,
    type6 = outg$type6,
    type7 = outg$type7,
    type8 = outg$type8,
    type9 = outg$type9,
    serious = outg$serious,
    repeated = outg$repeated,
    reasoning = outg$reasoning
  ) # add data to LLM answers
  llm_answers = bind_rows(llm_answers, frame)

  # progress
  if (k %% 50 == 0) {
    cat('Up to ', k, '\r', sep = '')
  }
  # sleep to avoid rate limiting, see https://platform.openai.com/settings/organization/limits
  Sys.sleep(15) # in seconds
}

# check of ID overlap; one repeat that is not picked up by unique function because model flagged it as a repeat, so remove id = 1544 with the repeat
llm_answers = filter(llm_answers, !(id == 1544 & repeated == TRUE))
ids1 = data$id
ids2 = c(llm_answers$id, empty$id)
any(!ids1 %in% ids2)
any(!ids2 %in% ids1)
nrow(empty) + nrow(llm_answers) == nrow(data) # check that numbers are right; `empty` are all "Complaint removed by information officer"

## save
llm_answers = unique(llm_answers) # for restarts
empty = unique(empty) # for restarts
llm_answers = rename(llm_answers, 'form_type' = 'type')
llm_answers = select(llm_answers, -type) # no longer needed
save(llm_answers, model_details, empty, file = filename)
