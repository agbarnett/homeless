# get_other_text.R
# function to get other text - not related to a form

get_other_text = function(input) {
  # email text
  pattern = "^Contact name: ?|^Contact address: ?|^Contact phone: ?|^To: ?|^Sent: ?|^From: ?|^Attachments: ?|^EXTERNAL MESSAGE|^-------- Forwarded Message"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove this standard text (whole row)
  pattern = "^Q: Provide your details \\| A: ?|^Q: What is the best number or email to reach you\\?"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove this standard text (whole row)
  pattern = "^Q: Is this a P1 Request\\?"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove questions on animal wandering
  pattern = "^Q: Date and time the animal was wandering|Q: Is the animal wandering now"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove this yes/no question (whole row)
  pattern = "^Q: Can you provide any of the above|^Q: Have you reviewed the barking"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove this standard text (whole row)
  pattern = "^Q: What is the best (time|number) ?"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove Investigation (whole row)
  pattern = "^Invest"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove any address (whole row)
  pattern = "\\bQ(LD|ld) 4[0-9][0-9][0-9]\\b"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # remove answer to time
  index = (input == 'Anytime' | input == 'Any time')
  input = input[!index]

  # remove this text
  pattern = "\\*\\*(CR|COUNCILLOR|Councillor|councillor) (REQUEST|Request|request)\\*\\*"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # add full-stops for subject email line
  pattern = "^Subject: "
  index = which(str_detect(input, pattern))
  if (length(index) > 0) {
    input[index + 1] = paste('. ', input[index + 1], sep = '') # add full-stop to next sentence
  }
  with_fp = ". Subject: "
  input = str_replace_all(input, pattern, with_fp)
  #
  text = str_squish(input) %>%
    unique() %>% # remove duplicates
    paste(collapse = ' ') %>% # for multiple matches, do not use full stop (does not always work, could look at difference for first few rows)
    str_squish() %>% # again
    str_replace_all(' \\. ', '\\. ')

  # remove this text from anywhere
  to_remove = c(
    'Q: Add any further details related to this request here\\.',
    'Q: Have you reviewed the barking dog information pack on Council.s website\\? \\| A: ?',
    'If you have other matters to raise with Council, please submit this request and create a new request on the next screen \\| A: ?',
    'Q: Details of your enquiry \\| A: ?',
    'Q: Please describe what and where the items are. \\| A: ?',
    'Q: Where is the dumped material located\\? \\| A: ?',
    'Q: Select from the list \\| A: ?',
    'Q: What is the main issue\\? \\| A: ?',
    'Q: \\| A: ?'
  )
  to_remove = paste(to_remove, collapse = '|')
  text = str_remove_all(text, pattern = to_remove) %>%
    str_squish()

  return(text)
}
