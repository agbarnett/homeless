# 0_read_data.R
# read the table data from the PDF provided by Moreton Bay council
# used Claude to extract the CSV file from the PDF provided by council
# Sep 2026
library(dplyr)
library(stringr)
library(janitor)
source('R/get_text.R')
source('R/get_enquiry.R')
source('R/get_other_text.R')

# first read of data
raw = read.csv('data/extracted_data.csv') %>%
  clean_names() %>%
  mutate(
    id = 1:n(),
    # multiple date formats
    date_created = case_when(
      !str_detect(date_created, '[A-Z|a-z]') ~ as.Date(
        date_created,
        format = "%d/%m/%Y"
      ), # 01/01/2024
      str_detect(date_created, '[A-Z|a-z]') &
        nchar(date_created) <= 9 ~ as.Date(date_created, format = "%d-%b-%y"), # 01-Jul-24
      str_detect(date_created, '[A-Z|a-z]') &
        nchar(date_created) >= 10 ~ as.Date(date_created, format = "%d-%b-%Y"), # 01-Jul-2024
    )
  )
# string split loop for pages, did not work in dplyr; source pages can be two pages, e.g., 188,189
for (k in 1:nrow(raw)) {
  raw$source_pages[k] = str_split(raw$source_pages[k], pattern = ',')[[1]][1]
}
raw = mutate(
  raw,
  source_pages = as.numeric(source_pages),
  number = '', # place-holders
  type = '',
  text = '',
  how_help = '',
  related_to = '',
  issue = '',
  person_id = '',
  councillor_request = ''
)

## for consistency of investigation number
raw = mutate(
  raw,
  linked_entity_description = str_replace(
    linked_entity_description,
    '^Investogations?|^Investigators?|Investiations?|Investiigations?|Investiations?|Inestigations?|Invetigators?',
    'Investigation'
  ), # fix typos and other errors
  linked_entity_description = str_replace(
    linked_entity_description,
    '^Investigations?:',
    'Investigation'
  ), # remove colon
  linked_entity_description = str_replace(
    linked_entity_description,
    '^Investigations? - ',
    'Investigation '
  ),
  linked_entity_description = str_replace(
    linked_entity_description,
    'PEH - Invest',
    'PEH\nInvest' # new line to get number
  )
)

# brief check, any line with number should also have "investigation"
filter(raw, str_detect(linked_entity_description, 'REQ202|IN/202')) %>%
  filter(!str_detect(linked_entity_description, 'Investigation'))

# make spacing consistent; add carriage return after 'Investigation [number]'
pattern = "(?<=Investigation (REQ202[0-9]-\\d{6}|IN/202[0-9]/\\d{6}))" # match two number styles, regex look behind
replacement = "\n"
raw = mutate(
  raw,
  linked_entity_description = str_replace(
    linked_entity_description,
    pattern,
    replacement
  )
)

## process the text
# now split detailed linked_entity_description, sometimes there is a form
N = nrow(raw)
#N = 100 # for testing
#raw = slice_sample(raw, prop = 1) # random re-order for bug spotting
for (k in 1:N) {
  # pull out key text, split at carriage return
  this = str_split(raw$linked_entity_description[k], pattern = '\\n')[[1]]
  # remove duplicate lines
  this = unique(this)
  # remove references to previous queries
  index = !str_detect(this, '^(o|O)riginal request:')
  this = this[index]
  # remove references to geography
  index = !str_detect(this, '^Closest Property to pin drop')
  this = this[index]

  # flag councillor requests
  raw$councillor_request[k] = any(str_detect(
    tolower(this),
    '(ceo|councillor) req|(request(ed)?|lodged) by pslo|departmental response"' # `req` for shorter version of request
  ))

  # complaint number
  which_i = which(str_detect(this, '^Invest'))[1] # which row has number on it
  if (length(which_i) == 0) {
    raw$number[k] = "None"
    look_ahead = '.*' # no need for look ahead, so take everything (used below)
  }
  if (length(which_i) > 0) {
    this_number = str_remove(this[which_i], ' -') # slight tidy, helps with string split
    this_number = str_split(this_number, pattern = ' ')[[1]][2]
    raw$number[k] = this_number
    look_ahead = paste('(?<=', this_number, ' ).*', sep = '') # take everything after number (used below)
  }

  # empty entry, removed by information officer; no text to extract
  if (raw$flag[k] == 'empty_description') {
    raw$type[k] = 'Complaint removed by information officer'
    next
  }

  # is the response very short?
  if (length(this) == 1) {
    raw$type[k] = 'Short'
    potential_text = str_extract(this, pattern = look_ahead) # try removing investigation number
    if (is.na(potential_text) == TRUE) {
      potential_text = this
    }
    raw$text[k] = potential_text
    next # skip to next
  }

  # did the response use a form? give-away is 'Q' format
  which_q = which(str_detect(this, pattern = '^Q: '))
  if (length(which_q) == 0) {
    raw$type[k] = 'No form'
    if (any(str_detect(this, 'EXTERNAL MESSAGE'))) {
      raw$type[k] = 'Email'
    }
    raw$text[k] = get_other_text(this) # remove number
    next # skip to next
  }

  # what type of form was used
  is_form_type1 = any(str_detect(
    this,
    pattern = 'Q: What is the request in relation to\\?'
  ))
  is_form_type2 = any(str_detect(
    this,
    pattern = 'Q: What can we help you with\\?'
  ))
  if (is_form_type1 & is_form_type2) {
    cat('Two forms for ', k, '\n', sep = '')
    is_form_type2 = FALSE # temporary?
  }

  # extract the other columns for form type 1
  if (is_form_type1 == TRUE) {
    raw$type[k] = 'Form 1'
    raw$related_to[k] = get_text(
      this,
      'Q: What is the request in relation to\\? \\| A: '
    )
    raw$how_help[k] = get_text(this, 'Q: How can we help you\\? \\| A: ')
    main_issue1 = get_text(this, 'Q: What is the main issue\\? \\| A: ')
    raw$issue[k] = get_text(this, 'Q: Select from the list \\| A: ')

    # ID for person completing the form
    index = which(str_detect(this, 'Q: Provide your details'))
    if (length(index) == 0) {
      raw$person_id[k] = NA
    }
    if (length(index) > 0) {
      raw$person_id[k] = str_remove(
        this[index],
        'Q: Provide your details \\| A: '
      ) # number that might be useful for tracking repeat
    }
  }

  # extract the other columns for form type 2
  if (is_form_type2 == TRUE) {
    raw$type[k] = 'Form 2'
    raw$how_help[k] = get_text(this, 'Q: What can we help you with\\? \\| A: ')
    raw$issue[k] = get_text(this, 'Q: Select from the list \\| A: ')
  }

  # get the main enquiry (same for both forms)
  if (is_form_type1 == TRUE | is_form_type2 == TRUE) {
    raw$text[k] = get_enquiry(this, which_q)
  }

  # if not one of the recognised forms
  if (is_form_type1 == FALSE & is_form_type2 == FALSE) {
    raw$type[k] = "Other"
    raw$text[k] = get_other_text(this)
  }

  # change type for councillor requests
  if (raw$councillor_request[k] == TRUE) {
    raw$type[k] = 'Councillor request'
  }

  # check for missing type
  if (raw$type[k] == '') {
    cat('No type', k, '\n')
  }

  # if text is still missing, then paste whatever was in description
  if (
    raw$text[k] == '' &
      raw$type[k] != 'Complaint removed by information officer'
  ) {
    this = this[!str_detect(this, '^Investigation')] # remove number
    this = paste(this, collapse = ' ') %>% str_squish()
    raw$text[k] = this
  }

  # safety net for loop
  this = this_number = NULL
}


# some tidying and calculations
raw = mutate(
  raw,
  text = str_remove_all(
    text,
    "Sent from my iPhone|(r|R)efer attached email - ?|\\*\\* refer to attached email \\*\\*"
  ), # to remove
  text = str_remove_all(
    text,
    "See attached email - |EXTERNAL MESSAGE: Please be cautious when opening links or attachments in email\\."
  ), # standard text to remove
  text = str_replace_all(text, "\\bPH\\b", 'PEH'), # change PH to PEH
  text = str_replace_all(text, "\\b(P|p)eh\\b", 'PEH'), # make sure PEH is in capitals
  text = str_replace_all(text, "\\. ?(:|\\.)", '. '), # double punctuation
  text = str_replace_all(text, "\\. ?(:|\\.)", '. '), # double punctuation (in case of treble)
  text = str_replace_all(text, "\\(cid:431\\)", 'ff'), # error for ff
  text = str_squish(text),
  # repeat all above for issue
  issue = str_replace_all(issue, "\\bPH\\b", 'PEH'), # change PH to PEH
  issue = str_replace_all(issue, "\\b(P|p)eh\\b", 'PEH'), # make sure PEH is in capitals
  issue = str_remove_all(issue, "Report an issue\\. "), # generic text that is not useful
  issue = str_remove_all(issue, "Something else\\. "), # generic text that is not useful
  issue = str_squish(issue),
  n_words = str_count(text, '\\w+')
) # number of words

## checks
source('0_checks.R')

# minor fix (drop plural)
raw = mutate(
  raw,
  issue = ifelse(
    issue == 'Illegal camping or caravans',
    'Illegal camping or caravan',
    issue
  )
)

## save
data = raw
save(data, file = 'data/0_council_data.RData')
