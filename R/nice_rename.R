# nice_rename.R
# rename the type variables
# Nov 2026

#
nice_rename = function(x, line_breaks = FALSE) {
  if (line_breaks == FALSE) {
    y = case_when(
      x == 'type1' ~ '1) Complaint about PEH',
      x == 'type2' ~ '2) Rubbish unrelated to homelessness',
      x == 'type3' ~ '3) Rubbish left behind by PEH',
      x == 'type4' ~ '4) Long-stay camping',
      x == 'type5' ~ '5) Other camping',
      x == 'type6' ~ '6) Complaint about council`s treatment of PEH',
      x == 'type7' ~ '7) People looking for help for PEH',
      x == 'type8' ~ '8) No clear complaint',
      x == 'type9' ~ '9) Other',
      x == 'serious' ~ 'Serious complaint',
      x == 'repeated' ~ 'Repeated complaint',
    )
  }
  if (line_breaks == TRUE) {
    y = case_when(
      TRUE ~ 'Do I need line break versions?'
    )
  }
  return(y)
}
