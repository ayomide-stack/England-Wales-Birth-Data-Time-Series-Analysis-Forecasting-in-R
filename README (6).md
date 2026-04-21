# England & Wales Birth Data — Time Series Analysis & Forecasting in R

**Time series decomposition, model comparison (Naive, ARIMA, ETS), and 10-year forecasting of live births in England & Wales.**

## Overview

This project applies time series analysis and forecasting techniques in R to annual live birth data for England and Wales. Five forecasting models are trained, evaluated on a held-out test set, and compared using accuracy metrics — with the best-performing model used to generate a 10-year forward forecast.

## Tools & Libraries

| Category | Stack |
|---|---|
| Language | R |
| Data Import | readxl |
| Time Series | forecast (auto.arima, ets, checkresiduals) |
| Visualisation | ggplot2 (autoplot, autolayer) |
| Stationarity | tseries (ADF test awareness) |
| Dataset | ONS Vital Statistics — England and Wales Births |

## Project Structure

```
england-wales-births-timeseries-r/
├── England_and_Wales_Birth_Data.R
├── Vital statistics in the UK.xlsx
├── outputs/
│   ├── data/               # Cleaned time series data, final forecast values CSV
│   ├── plots/              # Forecast plots for each model, ARIMA/ETS residual diagnostics
│   ├── summaries/          # ARIMA and ETS model summaries, best model summary
│   └── accuracy/           # Accuracy metrics CSV for each model
└── README.md
```

## Methodology

### 1. Data Import & Cleaning
- Loaded ONS Vital Statistics Excel file (Birth sheet)
- Cleaned year column, filtered England & Wales live births
- Constructed annual time series object (`ts()`)

### 2. Exploratory Analysis
- Time series plot of historical births
- Trend identification (long-run decline from 1960s peak, post-2000 recovery, post-2012 decline)

### 3. Train / Test Split
- Training set: all years up to hold-out window
- Test set: final years reserved for out-of-sample evaluation

### 4. Models Fitted & Evaluated

| Model | Description |
|---|---|
| Naive | Last observed value carried forward |
| Mean | Historical mean as flat forecast |
| Random Walk with Drift | Naive + trend component |
| ARIMA | Auto-selected via `auto.arima()`, non-seasonal |
| ETS | Error-Trend-Seasonal decomposition via `ets()` |

All models evaluated using:
- RMSE (Root Mean Squared Error)
- MAE (Mean Absolute Error)
- MAPE (Mean Absolute Percentage Error)

### 5. Residual Diagnostics
- `checkresiduals()` applied to ARIMA and ETS models
- Ljung-Box test for autocorrelation in residuals
- ACF plots for residual independence

### 6. Final Forecast
- Best model (ARIMA) refitted on full time series
- 10-year forward forecast generated with 80% and 95% confidence intervals
- Forecast values exported to CSV

## Key Findings

- ARIMA outperformed all benchmark models (Naive, Mean, Drift) and ETS on RMSE and MAE on the test set
- Residual diagnostics confirmed ARIMA residuals approximate white noise — no significant autocorrelation remaining
- 10-year forecast projects a continued gradual decline in England & Wales live births, consistent with observed post-2012 trend

## How to Run

```r
# Install dependencies (run once)
install.packages(c("readxl", "forecast", "ggplot2", "tseries"))

# Open England_and_Wales_Birth_Data.R in RStudio
# Set working directory to project folder before running
```

Data source: [ONS Vital Statistics in the UK](https://www.ons.gov.uk/peoplepopulationandcommunity/populationandmigration/populationestimates/datasets/vitalstatisticspopulationandhealthreferencetables)

---

*MSc Data Science — Applied Statistics & Statistical Modelling module | University of Salford*
