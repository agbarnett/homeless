# get_enquiry.R
# function to get enquiry
# text details may go over multiple lines; might also be two enquiry entries

get_enquiry = function(input, which_q) {
  # remove email/address remnants (not actual emails, but template text related to emails)
  pattern = "^Contact name: ?|^Contact address: ?|^Contact phone: ?|^To: ?|^Sent: ?|^From: ?|^Date: ?|^Attachments: ?|^EXTERNAL MESSAGE|^-------- Forwarded Message"
  index = which(!str_detect(input, pattern))
  input = input[index]

  # different ways that an enquiry can start; can be multiple per form
  starts = c(
    "Q: Details of the issue \\| A: ?",
    "Q: Details of the wandering animal \\(how often, when and where\\) \\| A: ?",
    "Q: Details of the attack/incident. Please note: A written statement may be required to be provided \\| A: ?",
    'Q: Details of your enquiry \\| A: ?',
    'Q: Please describe what and where the items are. \\| A: ?',
    'Q: Add any further details related to this request here\\.',
    'Q: Select from the list \\| A: '
  )
  all_starts_text = paste(starts, collapse = '|')
  #
  ends = c(
    '^Q: Provide your details',
    '^Q: What is the best number or email to reach you'
  )
  ends = paste(ends, collapse = '|')

  # where does the enquiry start
  all_starts = which(str_detect(input, all_starts_text))

  # nothing to return
  if (length(all_starts) == 0) {
    text = ''
    return(text)
  }

  # loop through
  potential_text = NULL
  for (w_start in all_starts) {
    #
    q_index = which_q[which_q > w_start] # where is next question
    if (length(q_index) > 0) {
      enquiry_end = min(q_index) - 1 # looking for last question row
      truncated = FALSE
    }
    if (length(q_index) == 0) {
      # if no last question
      enquiry_end = length(input)
      truncated = TRUE
    }
    this_text = input[w_start:enquiry_end]
    potential_text = c(potential_text, this_text)
  }
  # tidy text
  potential_text = potential_text[!is.na(potential_text)]
  potential_text = unique(potential_text)
  potential_text = str_remove(potential_text, all_starts_text)
  potential_text = potential_text[!str_detect(potential_text, ends)]
  all_text = paste(potential_text, collapse = ' ') # collapse if multiple

  # another tidy
  remove = "\\| A:|If you have other matters to raise with Council, please submit this request and create a new request on the next screen "
  all_text = str_remove_all(all_text, pattern = remove)
  all_text = str_remove_all(all_text, pattern = all_starts_text)
  all_text = str_squish(all_text)

  # if still empty
  if (all_text == '') {}

  #
  return(all_text)
}
