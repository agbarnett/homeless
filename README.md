# Verifying Moreton Bay Regional Council’s number of complaints about homelessness

The R code is in execution order:

* 0_ reading the complaint data
* 1_ categorising the complaints
* 2_ verifying the LLM's categorisations 
* 3_ run the descriptive analyses and report the results

Subfolders:
* `ethics` ethics exemption application
* `figures` figures produced by R
* `LLM` prompt used to instruct the large language model
* `R` R functions
* `results` results produced by R

The complaint data cannot be shared. 

<details><summary>R version and packages</summary>
<p>

```
R version 4.5.2 (2025-10-31 ucrt)
Platform: x86_64-w64-mingw32/x64
Running under: Windows 11 x64 (build 26100)

Matrix products: default
  LAPACK version 3.12.1

locale:
[1] LC_COLLATE=English_Australia.utf8  LC_CTYPE=English_Australia.utf8   
[3] LC_MONETARY=English_Australia.utf8 LC_NUMERIC=C                      
[5] LC_TIME=English_Australia.utf8    

time zone: Australia/Brisbane
tzcode source: internal

attached base packages:
[1] stats     graphics  grDevices utils     datasets  methods   base     

other attached packages:
[1] paletteer_1.6.0    irrCAC_1.0         ggcorrplot_0.3.0 
[4] ggupset_0.4.1      scales_1.4.0       ggplot2_4.0.3     
[7] flextable_0.9.10   season_0.3.16.9000 janitor_2.2.1     
[10] tidyr_1.3.1       stringr_1.6.0      dplyr_1.1.4       

loaded via a namespace (and not attached):
 [1] generics_0.1.4          fontLiberation_0.1.0    xml2_1.5.1             
 [4] stringi_1.8.7           digest_0.6.39           magrittr_2.0.4         
 [7] RColorBrewer_1.1-3      evaluate_1.0.5          grid_4.5.2             
[10] timechange_0.3.0        fastmap_1.2.0           zip_2.3.3              
[13] purrr_1.2.0             fontBitstreamVera_0.1.1 textshaping_1.0.4      
[16] cli_3.6.5               rlang_1.1.6             fontquiver_0.2.1       
[19] withr_3.0.2             yaml_2.3.11             gdtools_0.5.0          
[22] tools_4.5.2             officer_0.7.2           uuid_1.2-1             
[25] vctrs_0.6.5             R6_2.6.1                lifecycle_1.0.5        
[28] lubridate_1.9.4         snakecase_0.11.1        ragg_1.5.0             
[31] pkgconfig_2.0.3         pillar_1.11.1           gtable_0.3.6           
[34] rsconnect_1.8.0         data.table_1.17.8       glue_1.8.0             
[37] Rcpp_1.1.1-1.1          TeachingDemos_2.13      systemfonts_1.3.1      
[40] xfun_0.54               tibble_3.3.0            tidyselect_1.2.1       
[43] rstudioapi_0.18.0       knitr_1.50              farver_2.1.2           
[46] htmltools_0.5.9         rmarkdown_2.30          compiler_4.5.2         
[49] S7_0.2.1                askpass_1.2.1           openssl_2.3.4 
```

</p>
</details>