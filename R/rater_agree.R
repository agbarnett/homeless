# rater_agree.R
# rater agreement function
# Nov 2026

rater_agree = function(indata, complaint_type) {
  
  # set up data
  to_agree = select(indata, 'id', contains(complaint_type))
  names(to_agree) = c('id','copilot','adrian','katherine','gpt')
  
  # cross-tabulations
  tab1 = table(to_agree[,c('copilot','adrian')]) # 
  tab2 = table(to_agree[,c('copilot','katherine')])
  tab3 = table(to_agree[,c('copilot','gpt')])
  tab4 = table(to_agree[,c('adrian','katherine')]) # 
  tab5 = table(to_agree[,c('adrian','gpt')])
  tab6 = table(to_agree[,c('katherine','gpt')])
  
  # agreement
  gwet1 = gwet.ac1.raw(to_agree[,c('copilot','adrian')]) # 
  gwet2 = gwet.ac1.raw(to_agree[,c('copilot','katherine')])
  gwet3 = gwet.ac1.raw(to_agree[,c('copilot','gpt')])
  gwet4 = gwet.ac1.raw(to_agree[,c('adrian','katherine')]) # 
  gwet5 = gwet.ac1.raw(to_agree[,c('adrian','gpt')])
  gwet6 = gwet.ac1.raw(to_agree[,c('katherine','gpt')])

  # combine stats
  gwet = bind_rows(gwet1$est, gwet2$est, gwet3$est, gwet4$est, gwet5$est, gwet6$est, .id = 'agree') %>%
    select(agree, pa, coeff.val, conf.int) %>%
    mutate(type = complaint_type)
  
  # differences
  diffs = filter(to_agree, adrian!=copilot | adrian!=katherine | adrian!=gpt | copilot!=katherine | copilot!=gpt | katherine!=gpt) %>%
    mutate(type = complaint_type)
  
  # list of things
  to_return = list()
  to_return$stats = gwet
  to_return$differences = diffs
  return(to_return)
  
}
