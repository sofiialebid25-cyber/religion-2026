# Methodology

## Data and sample

The analysis uses the **European Values Study (EVS) Trend File 1981–2017**, dataset `ZA7503_v3-0-0.dta` (GESIS Study ZA7503). The dataset covers five survey waves: 1981, 1990, 1999, 2008, and 2017.

The selected country is the Netherlands (`S003 = 528`). The Dutch subsample contains 7,199 respondents: 1,221 in 1981, 1,017 in 1990, 1,003 in 1999, 1,554 in 2008, and 2,404 in 2017.

An important deviation from the original assignment is that the analysis uses the EVS Trend File rather than the requested joint EVS/WVS file. Therefore, the data-source requirement was not fully met, and the findings should be interpreted with this limitation in mind.

## Operationalization of religiosity

Following the three dimensions specified in the assignment — believing, belonging, and practice — religiosity was measured using three EVS variables.

- **Believing — belief in God (`F050`).** Responses were coded as 1 = yes and 0 = no.
- **Belonging — religious denomination membership (`F024`).** Responses were coded as 1 = yes and 0 = no.
- **Practice — frequency of attending religious services (`F028`).** Responses indicating attendance more than once a week, once a week, or once a month (codes 1–3) were grouped as regular attendance (1). Attendance only on religious holidays, once a year, less often, or never (codes 4–8) was grouped as less-than-monthly attendance or non-attendance (0). Thus, regular practice was defined as attending religious services at least once a month.

Negative codes representing missing, unknown, or inapplicable responses were treated as missing values and excluded from the relevant calculations. Consequently, the number of valid observations differs across indicators.

## Analysis by survey wave and birth cohort

Respondents were grouped into seven birth cohorts: before 1930, 1930–1939, 1940–1949, 1950–1959, 1960–1969, 1970–1979, and 1980 or later.

A coding issue in the 2017 EVS wave required special treatment. For some respondents, the value 1937 represented the category “1937 and earlier” rather than an exact birth year. Since their exact birth years could not be established, 96 such cases were excluded from cohort analysis. Together with 26 other cases with missing or invalid birth-year information, this resulted in 122 exclusions from the cohort analysis. These respondents remained in the wave-level analysis if they had valid responses for the respective religiosity indicators.

For each survey wave and birth cohort, the percentage of respondents reporting belief in God, religious denomination membership, and regular religious service attendance was calculated. The analysis used the EVS weight variable `S017`. The number of valid observations was also recorded for each indicator.

## Forecasting to 2036

Separate linear models with a logit transformation of the outcome percentage were used to forecast each of the three dimensions of religiosity. This transformation keeps predicted percentages within the 0–100% range.

The models were fitted using the five available EVS waves from 1981 to 2017. For each dimension, a 2036 point forecast and an 80% prediction interval were calculated. Therefore, the forecast is presented as a range rather than as a single value.

## Forecast validation

A holdout back-cast was conducted to assess the predictive performance of the models. The models were re-estimated using the first four survey waves (1981, 1990, 1999, and 2008), and the 2017 values were predicted. These predictions were then compared with the observed values in the 2017 wave.

The difference between predicted and observed percentages was used to assess forecast error. This validation is limited because it uses only one held-out survey wave and four waves for model estimation. It should therefore be interpreted as a basic assessment of predictive performance rather than definitive evidence of the accuracy of the 2036 forecasts.
