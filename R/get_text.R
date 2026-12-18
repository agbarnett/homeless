# get_text.R
# function to get text

get_text = function(input, pattern) {
  # find row
  index = which(str_detect(input, pattern))
  if (length(index) == 0) {
    text = ''
    return(text)
  }
  text = str_remove_all(input[index], pattern) %>%
    str_squish() %>%
    unique() %>% # remove duplicates
    paste(collapse = '. ') # for multiple matches
  return(text)
}
