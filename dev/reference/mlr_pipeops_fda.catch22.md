# Catch22 Feature Extraction

This `PipeOp` extracts the 22 (or 24) canonical time series
characteristics (catch22) from functional columns. For more details, see
[`Rcatch22::catch22_all()`](https://rdrr.io/pkg/Rcatch22/man/catch22_all.html),
which is called internally on each curve.

The catch22 set is a low-redundancy subset of the hctsa features,
selected for their performance across a diverse collection of time
series classification tasks, but applicable as general-purpose features
for other tasks such as regression.

For other time series feature extractors, see
[`PipeOpFDATsfeatures`](https://mlr3fda.mlr-org.com/dev/reference/mlr_pipeops_fda.tsfeats.md).

## State

The `$state` is a named `list` with the `$state` elements inherited from
[`PipeOpTaskPreproc`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreproc.html).

## Parameters

The parameters are the parameters inherited from
[`PipeOpTaskPreprocSimple`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreprocSimple.html),
as well as the following parameters:

- `catch24` :: `logical(1)`  
  If `TRUE`, additionally compute the mean and standard deviation (the
  catch24 set), yielding 24 features instead of 22. Default is `FALSE`.

## Naming

The new names generally append a `_{feature}` to the corresponding
column name. If a column was called `"x"` and the feature is
`"DN_HistogramMode_5"`, the corresponding new column will be called
`"x_DN_HistogramMode_5"`.

## Super classes

[`mlr3pipelines::PipeOp`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html)
-\>
[`mlr3pipelines::PipeOpTaskPreproc`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreproc.html)
-\>
[`mlr3pipelines::PipeOpTaskPreprocSimple`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreprocSimple.html)
-\> `PipeOpFDACatch22`

## Methods

### Public methods

- [`PipeOpFDACatch22$new()`](#method-PipeOpFDACatch22-initialize)

- [`PipeOpFDACatch22$clone()`](#method-PipeOpFDACatch22-clone)

Inherited methods

- [`mlr3pipelines::PipeOp$help()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-help)
- [`mlr3pipelines::PipeOp$predict()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-predict)
- [`mlr3pipelines::PipeOp$print()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-print)
- [`mlr3pipelines::PipeOp$train()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-train)

------------------------------------------------------------------------

### `PipeOpFDACatch22$new()`

Initializes a new instance of this Class.

#### Usage

    PipeOpFDACatch22$new(id = "fda.catch22", param_vals = list())

#### Arguments

- `id`:

  (`character(1)`)  
  Identifier of resulting object, default `"fda.catch22"`.

- `param_vals`:

  (named [`list()`](https://rdrr.io/r/base/list.html))  
  List of hyperparameter settings, overwriting the hyperparameter
  settings that would otherwise be set during construction. Default
  [`list()`](https://rdrr.io/r/base/list.html).

------------------------------------------------------------------------

### `PipeOpFDACatch22$clone()`

The objects of this class are cloneable with this method.

#### Usage

    PipeOpFDACatch22$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
task = tsk("fuel")
po_catch22 = po("fda.catch22")
task_catch22 = po_catch22$train(list(task))[[1L]]
task_catch22$data()
#>       heatan    h2o NIR_DN_HistogramMode_5 NIR_DN_HistogramMode_10
#>        <num>  <num>                  <num>                   <num>
#>   1: 26.7810 2.3000             0.65903335              0.89906525
#>   2: 27.4720 3.0000             0.71703535              0.94042738
#>   3: 23.8400 2.0002             0.02528152              0.46411421
#>   4: 18.1680 1.8500             0.69290369              0.19460377
#>   5: 17.5170 2.3898             0.80524970              0.46384198
#>  ---                                                              
#> 125: 23.8340 2.1100             0.85636010             -0.08530435
#> 126: 11.8050 1.6200             0.27729198              1.03383936
#> 127:  8.8315 1.4200             0.40673834              1.14766444
#> 128: 11.3450 1.4800             0.33106776              1.05249251
#> 129: 28.9940 2.5000             0.07346596              0.36660341
#>      NIR_DN_OutlierInclude_p_001_mdrmd NIR_DN_OutlierInclude_n_001_mdrmd
#>                                  <num>                             <num>
#>   1:                        0.06493506                        -0.8181818
#>   2:                        0.57142857                        -0.8701299
#>   3:                       -0.61904762                         0.6103896
#>   4:                        0.20346320                        -0.9047619
#>   5:                        0.59740260                        -0.8528139
#>  ---                                                                    
#> 125:                        0.63636364                        -0.8441558
#> 126:                        0.74025974                        -0.8008658
#> 127:                        0.74458874                        -0.7619048
#> 128:                        0.34199134                        -0.8441558
#> 129:                       -0.70562771                         0.7424242
#>      NIR_CO_FirstCrossing_acf_1e_pointOfCrossing NIR_CO_FirstMin_ac
#>                                            <num>              <num>
#>   1:                                  27.9083196                  5
#>   2:                                  42.5898397                  4
#>   3:                                   0.8811922                  1
#>   4:                                   0.9952760                  1
#>   5:                                  40.1622160                 13
#>  ---                                                               
#> 125:                                  41.5533285                  4
#> 126:                                  49.0079511                164
#> 127:                                  49.0055475                161
#> 128:                                  41.8657480                128
#> 129:                                  44.1349240                  1
#>      NIR_SP_Summaries_fft_area_5_1 NIR_SP_Summaries_fft_wq_50
#>                              <num>                      <num>
#>   1:                     0.9008997                 0.02454369
#>   2:                     0.9510495                 0.02454369
#>   3:                     0.5400617                 0.41724277
#>   4:                     0.4995210                 0.61359232
#>   5:                     0.9138659                 0.02454369
#>  ---                                                         
#> 125:                     0.8769697                 0.02454369
#> 126:                     0.9584479                 0.02454369
#> 127:                     0.9601427                 0.02454369
#> 128:                     0.9500425                 0.02454369
#> 129:                     0.8184063                 0.02454369
#>      NIR_FC_LocalSimple_mean3_stde NIR_FC_LocalSimple_mean1_taurat
#>                              <num>                           <num>
#>   1:                     0.2574234                     0.015163819
#>   2:                     0.2316203                     0.008317446
#>   3:                     0.8196781                     0.008683116
#>   4:                     0.7764270                     0.013471552
#>   5:                     0.2193613                     0.009356760
#>  ---                                                              
#> 125:                     0.4340053                     0.009499618
#> 126:                     0.1365554                     0.007717672
#> 127:                     0.1197464                     0.009540979
#> 128:                     0.2470460                     0.011140264
#> 129:                     0.5195790                     0.008723136
#>      NIR_MD_pNN_pnn40 NIR_SB_BinaryStats_mean_longstretch1
#>                 <num>                                <num>
#>   1:        0.5826087                                  132
#>   2:        0.5217391                                  134
#>   3:        0.8000000                                   87
#>   4:        0.8565217                                   84
#>   5:        0.4695652                                  139
#>  ---                                                      
#> 125:        0.6521739                                  117
#> 126:        0.3608696                                  118
#> 127:        0.2869565                                  118
#> 128:        0.5217391                                  127
#> 129:        0.7043478                                  102
#>      NIR_SB_BinaryStats_diff_longstretch0 NIR_SB_MotifThree_quantile_hh
#>                                     <num>                         <num>
#>   1:                                   28                      1.319624
#>   2:                                    3                      1.399101
#>   3:                                    7                      1.836856
#>   4:                                    5                      2.019594
#>   5:                                    3                      1.187448
#>  ---                                                                   
#> 125:                                    4                      1.381946
#> 126:                                    3                      1.187448
#> 127:                                    3                      1.187448
#> 128:                                    9                      1.344888
#> 129:                                    4                      1.690229
#>      NIR_CO_HistogramAMI_even_5bin_ami2 NIR_CO_trev_1_num
#>                                   <num>             <num>
#>   1:                          0.7073256       0.029297693
#>   2:                          0.8972157      -0.018612421
#>   3:                          0.4208087      -0.751222239
#>   4:                          0.1120413       1.200472070
#>   5:                          0.6351849       0.024270760
#>  ---                                                     
#> 125:                          0.6500222       0.027756341
#> 126:                          1.0851100       0.009860880
#> 127:                          1.2553285       0.009078954
#> 128:                          0.9799220       0.053411233
#> 129:                          0.5221737      -0.042982742
#>      NIR_IN_AutoMutualInfoStats_40_gaussian_fmmi
#>                                            <num>
#>   1:                                           2
#>   2:                                           4
#>   3:                                           3
#>   4:                                           4
#>   5:                                           5
#>  ---                                            
#> 125:                                           2
#> 126:                                           3
#> 127:                                           5
#> 128:                                           2
#> 129:                                           5
#>      NIR_SB_TransitionMatrix_quantile_3_ac_sumdiagcov
#>                                                 <num>
#>   1:                                       0.07961424
#>   2:                                       0.09438802
#>   3:                                       0.05222120
#>   4:                                       0.03313840
#>   5:                                       0.09992818
#>  ---                                                 
#> 125:                                       0.09992818
#> 126:                                       0.09992818
#> 127:                                       0.09992818
#> 128:                                       0.08423105
#> 129:                                       0.08464143
#>      NIR_PD_PeriodicityWang_th0_01 NIR_CO_Embed2_Dist_tau_d_expfit_meandiff
#>                              <num>                                    <num>
#>   1:                             6                               0.31941066
#>   2:                            11                               0.21365611
#>   3:                             4                               0.05956630
#>   4:                             5                               0.09145565
#>   5:                             7                               0.36366096
#>  ---                                                                       
#> 125:                             5                               0.29048432
#> 126:                             0                               0.37069033
#> 127:                             0                               0.28025738
#> 128:                             0                               0.21974212
#> 129:                             9                               0.18586675
#>      NIR_SC_FluctAnal_2_rsrangefit_50_1_logi_prop_r1
#>                                                <num>
#>   1:                                       0.4883721
#>   2:                                       0.3023256
#>   3:                                       0.5348837
#>   4:                                       0.5116279
#>   5:                                       0.4883721
#>  ---                                                
#> 125:                                       0.6279070
#> 126:                                       0.2558140
#> 127:                                       0.2790698
#> 128:                                       0.2558140
#> 129:                                       0.4418605
#>      NIR_SC_FluctAnal_2_dfa_50_1_2_logi_prop_r1 UVVIS_DN_HistogramMode_5
#>                                           <num>                    <num>
#>   1:                                  0.2702703              -0.76548767
#>   2:                                  0.4054054              -0.12166606
#>   3:                                  0.6216216              -0.34608325
#>   4:                                  0.4054054               0.05213633
#>   5:                                  0.5135135              -0.20955628
#>  ---                                                                    
#> 125:                                  0.4864865              -0.02941924
#> 126:                                  0.2702703              -0.93299156
#> 127:                                  0.2432432              -0.91466419
#> 128:                                  0.2432432              -1.09097308
#> 129:                                  0.4864865               0.58989058
#>      UVVIS_DN_HistogramMode_10 UVVIS_DN_OutlierInclude_p_001_mdrmd
#>                          <num>                               <num>
#>   1:                -0.9871653                          0.80970149
#>   2:                -0.3494141                          0.76492537
#>   3:                -0.1002909                          0.65671642
#>   4:                -0.5373287                          0.76119403
#>   5:                -0.4947164                          0.75373134
#>  ---                                                              
#> 125:                -0.3306580                          0.77611940
#> 126:                -0.6707784                         -0.01492537
#> 127:                -1.1307727                          0.58955224
#> 128:                -1.2774383                          0.81343284
#> 129:                 0.9084865                          0.71641791
#>      UVVIS_DN_OutlierInclude_n_001_mdrmd
#>                                    <num>
#>   1:                         -0.43656716
#>   2:                         -0.59701493
#>   3:                         -0.62686567
#>   4:                         -0.53731343
#>   5:                         -0.64179104
#>  ---                                    
#> 125:                         -0.68656716
#> 126:                         -0.20149254
#> 127:                         -0.10447761
#> 128:                         -0.08955224
#> 129:                         -0.64179104
#>      UVVIS_CO_FirstCrossing_acf_1e_pointOfCrossing UVVIS_CO_FirstMin_ac
#>                                              <num>                <num>
#>   1:                                     27.544177                    2
#>   2:                                     27.338698                    5
#>   3:                                     18.841067                    1
#>   4:                                     20.263534                    1
#>   5:                                     24.893403                    1
#>  ---                                                                   
#> 125:                                      1.835635                    2
#> 126:                                     10.860308                    1
#> 127:                                     18.247700                    1
#> 128:                                     19.569486                   51
#> 129:                                     26.669540                    3
#>      UVVIS_SP_Summaries_fft_area_5_1 UVVIS_SP_Summaries_fft_wq_50
#>                                <num>                        <num>
#>   1:                       0.9253508                   0.04908739
#>   2:                       0.8613387                   0.04908739
#>   3:                       0.7655866                   0.04908739
#>   4:                       0.6961815                   0.04908739
#>   5:                       0.7931314                   0.04908739
#>  ---                                                             
#> 125:                       0.5152646                   0.46633016
#> 126:                       0.6871757                   0.07363108
#> 127:                       0.8273428                   0.04908739
#> 128:                       0.8864801                   0.04908739
#> 129:                       0.7373111                   0.04908739
#>      UVVIS_FC_LocalSimple_mean3_stde UVVIS_FC_LocalSimple_mean1_taurat
#>                                <num>                             <num>
#>   1:                       0.2896300                        0.01663365
#>   2:                       0.4476950                        0.01521161
#>   3:                       0.6284882                        0.01572771
#>   4:                       0.6596766                        0.01599406
#>   5:                       0.4611458                        0.01418664
#>  ---                                                                  
#> 125:                       0.8954584                        0.01720860
#> 126:                       0.6667376                        0.02297786
#> 127:                       0.4409287                        0.02097969
#> 128:                       0.4126393                        0.02222572
#> 129:                       0.5796865                        0.01542354
#>      UVVIS_MD_pNN_pnn40 UVVIS_SB_BinaryStats_mean_longstretch1
#>                   <num>                                  <num>
#>   1:          0.7819549                                     54
#>   2:          0.8345865                                     59
#>   3:          0.8571429                                     56
#>   4:          0.9022556                                     48
#>   5:          0.8571429                                     53
#>  ---                                                          
#> 125:          0.9097744                                     28
#> 126:          0.9022556                                     27
#> 127:          0.8796992                                     17
#> 128:          0.8646617                                     41
#> 129:          0.8721805                                     61
#>      UVVIS_SB_BinaryStats_diff_longstretch0 UVVIS_SB_MotifThree_quantile_hh
#>                                       <num>                           <num>
#>   1:                                      3                        1.572895
#>   2:                                      3                        1.593587
#>   3:                                      4                        1.929474
#>   4:                                      5                        1.893530
#>   5:                                      3                        1.586125
#>  ---                                                                       
#> 125:                                      4                        1.903759
#> 126:                                      3                        1.941522
#> 127:                                      3                        1.771347
#> 128:                                      6                        1.625555
#> 129:                                      3                        1.619259
#>      UVVIS_CO_HistogramAMI_even_5bin_ami2 UVVIS_CO_trev_1_num
#>                                     <num>               <num>
#>   1:                            0.8415146         0.005250231
#>   2:                            0.6990555        -0.182501427
#>   3:                            0.4218852        -0.169553664
#>   4:                            0.2627804        -0.481512206
#>   5:                            0.5413151        -0.053878703
#>  ---                                                         
#> 125:                            0.1384813         0.081184787
#> 126:                            0.4142025         0.110193043
#> 127:                            0.5214941        -0.046863292
#> 128:                            0.6660259        -0.096419953
#> 129:                            0.4077043        -0.963771103
#>      UVVIS_IN_AutoMutualInfoStats_40_gaussian_fmmi
#>                                              <num>
#>   1:                                             2
#>   2:                                             3
#>   3:                                             3
#>   4:                                             4
#>   5:                                             4
#>  ---                                              
#> 125:                                             2
#> 126:                                             3
#> 127:                                             5
#> 128:                                             5
#> 129:                                             3
#>      UVVIS_SB_TransitionMatrix_quantile_3_ac_sumdiagcov
#>                                                   <num>
#>   1:                                         0.06221304
#>   2:                                         0.06007040
#>   3:                                         0.05111723
#>   4:                                         0.03642485
#>   5:                                         0.07162534
#>  ---                                                   
#> 125:                                         0.03213958
#> 126:                                         0.04568411
#> 127:                                         0.06741659
#> 128:                                         0.06450872
#> 129:                                         0.06190695
#>      UVVIS_PD_PeriodicityWang_th0_01 UVVIS_CO_Embed2_Dist_tau_d_expfit_meandiff
#>                                <num>                                      <num>
#>   1:                               3                                 0.16013792
#>   2:                               6                                 0.06798112
#>   3:                               5                                 0.08787045
#>   4:                               5                                 0.10609852
#>   5:                               5                                 0.10488212
#>  ---                                                                           
#> 125:                               6                                 0.06634722
#> 126:                               4                                 0.12655614
#> 127:                               6                                 0.12114124
#> 128:                               6                                 0.13601447
#> 129:                               5                                 0.07632239
#>      UVVIS_SC_FluctAnal_2_rsrangefit_50_1_logi_prop_r1
#>                                                  <num>
#>   1:                                         0.3589744
#>   2:                                         0.4615385
#>   3:                                         0.4358974
#>   4:                                         0.4615385
#>   5:                                         0.3076923
#>  ---                                                  
#> 125:                                         0.6666667
#> 126:                                         0.4871795
#> 127:                                         0.5128205
#> 128:                                         0.6153846
#> 129:                                         0.7435897
#>      UVVIS_SC_FluctAnal_2_dfa_50_1_2_logi_prop_r1
#>                                             <num>
#>   1:                                    0.5357143
#>   2:                                    0.2857143
#>   3:                                    0.2857143
#>   4:                                    0.3928571
#>   5:                                    0.3571429
#>  ---                                             
#> 125:                                    0.4642857
#> 126:                                    0.3571429
#> 127:                                    0.3571429
#> 128:                                    0.5000000
#> 129:                                    0.3571429
```
