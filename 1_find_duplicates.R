# 1_find_duplicates.R
# using fuzzy matching to find duplicate complaints
# using trial-and-error testing, but could not find good algorithm; so used the LLM instead
# Sep 2026
library(stringdist)
library(dplyr)

# get the data, from 0_read_data.R
load('data/0_council_data.RData')
for_comparison = filter(data, nchar(text) >= 70) # remove short text
for_comparison = sample_n(for_comparison, size = 200) # temporary
strings = pull(for_comparison, text)
strings = tolower(strings) # not concerned about capitals
ids = pull(for_comparison, id)
dates = pull(for_comparison, id)

# loop takes a while
all_pairs = NULL
for (k in 1:length(strings)) {
  # look through texts
  # jaccard does not work well, tried up to 0.7
  dist_matrix <- stringdistmatrix(strings[-k], strings[k], method = "cosine") # -k to remove exact match
  #  dist_matrix <- dist_matrix / nchar(strings[k])
  rownames(dist_matrix) <- NULL
  colnames(dist_matrix) <- k
  pairs <- which(dist_matrix <= 0.0025, arr.ind = TRUE) # remove exact matches?
  if (nrow(pairs) == 0) {
    next
  }
  # collect actual text
  pairs = data.frame(pairs) %>%
    select(-col) %>%
    mutate(
      row.id = ids[row], # add ID numbers
      row = strings[row],
      row.date = dates[row], # add date
      col.id = ids[k],
      col = strings[k],
      col.date = dates[k]
    )
  # progress
  if (k %% 100 == 0) {
    cat('Up to ', k, '\r', sep = '')
  }
  #
  all_pairs = bind_rows(all_pairs, pairs)
}
cat('There are ', nrow(all_pairs), ' matches.\n', sep = '')

# save
#save(all_pairs, file = 'data/1_duplicates.RData')
