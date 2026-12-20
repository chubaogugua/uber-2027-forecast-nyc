# Uber trips in New York City: 2027 forecast

By Chuba Aniwetalu Ogugua.

This follows on from my final-year analysis of Uber pickups ([read my dissertation](https://github.com/chubaogugua/uber-trips-analysis-nyc/blob/main/DISSERTATION.md)). It forecasts Uber trips for each month of 2027.

**Result:** about 189 million trips, up 2.2% on 2026, with a range of 177 to 200 million.

![Dashboard preview](dashboard_preview.png)

The picture is a layout preview drawn in Python, not a Power BI screenshot.

## Files

| File | What it is |
|---|---|
| `Uber_2027_Forecast.ipynb` | Method tests, forecast and charts (Python) |
| `Uber_2027_Forecast.R` | The same forecast, as a cross-check (R) |
| `Uber_2027_Forecast_Dashboard.pbit` | Dashboard template (Power BI Desktop, Windows) |
| `forecast_2027.csv` | Forecast by month |
| `history_and_forecast.csv` | Uber trips per day, 2022 to 2027 |
| `backtest.csv` | Test results for the seven methods |

The notebook and R script need no data files.

## Method

Seven methods were tested on past months, from 21 starting points, using only the data available at each point.

| Method | Average monthly error | Average yearly error | Worst yearly error |
|---|---|---|---|
| Same as last year | 4.7% | 2.5% | 7.2% |
| Last year + 3% | 4.6% | 2.5% | 5.3% |
| Recent growth continues | 5.8% | 4.8% | 9.9% |
| **Half of recent growth (used)** | **4.5%** | **2.6%** | **5.8%** |
| Exponential smoothing | 4.8% | 4.2% | 7.2% |
| Theta | 5.4% | 4.3% | 10.9% |
| SARIMA | 6.9% | 6.9% | 14.5% |

The chosen rule has the lowest monthly error. "Last year + 3%" scores about the same, but its 3% was picked by hand, while this rule takes its growth rate from the data.

## What changed from the first version

The first version forecast 191 million. It took 72% of combined Uber and Lyft trips and added 3%. This version uses Uber's own counts, because the two companies moved apart: in 2025 Uber's trips fell 1.8% while Lyft's rose 12%.

## Limits

- The range is 6% either side, based on the worst yearly miss in the tests. The tests overlap and cover less than five years, so a bigger miss is possible.
- About two in three single months stayed within 6%.
- November and December 2026 are estimated.
- Fares, driver pay rules, the economy, severe weather and robotaxis are not modelled.

## Data

NYC Taxi & Limousine Commission trip records. Monthly Uber and Lyft counts come from [Todd W. Schneider's dashboard](https://toddwschneider.com/dashboards/nyc-taxi-ridehailing-uber-lyft-data/) and match the city's [monthly data report](https://www.nyc.gov/assets/tlc/downloads/csv/data_reports_monthly.csv).
