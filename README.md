# Religion in the Netherlands: A Forecast for 2036

## Project overview

This project examines religious change in the Netherlands and forecasts the levels of religiosity in 2036.

It focuses on three dimensions:
- **Believing:** belief in God.
- **Belonging:** membership in a religious denomination.
- **Practising:** attendance at religious services at least once a month.

## Data

The analysis uses the **European Values Study (EVS) Trend File 1981–2017**, covering five survey waves: 1981, 1990, 1999, 2008, and 2017.

The dataset includes 7,199 respondents from the Netherlands.

**Data limitation:** The assignment requested a joint EVS/WVS dataset. This project uses the EVS Trend File only, which is a deviation from the original requirement.

## Methods

- Calculation of weighted percentages using the EVS survey weight.
- Comparison of religious trends across survey waves and birth cohorts.
- Forecasting to 2036 using a linear model on logit-transformed percentages.
- Forecast uncertainty expressed as 80% prediction intervals.
- Back-cast validation using the 2017 survey wave.

## Main forecast for 2036

| Dimension | Forecast | 80% prediction interval |
|---|---:|---:|
| Believing | 32.9% | 25.5–41.2% |
| Belonging | 28.3% | 18.7–40.5% |
| Practising | 10.4% | 7.9–13.5% |

## Repository contents

- `analysis.R` — analysis code.
- `results/` — statistical results and forecast tables.
- `figures/` — visualizations of religious trends.
- `report/` — written scenario and AI-use log.
- `MY_FORECAST.md` — initial personal forecast.

## Limitations

The forecast is based on five EVS waves and a simple linear model. The back-cast validation uses only one held-out wave. The results should therefore be interpreted as a possible scenario rather than a certain prediction.
