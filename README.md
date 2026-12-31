# Smart Energy Consumption Analysis and Forecasting System (MATLAB)

Analysis and forecasting of household electricity consumption using MATLAB. The project cleans four years of minute-level smart-meter data, studies daily, weekly and seasonal patterns, identifies peak consumption, and compares **Linear Regression** and **ARIMA** forecasting models using RMSE and MAE.

Project 1 of the MATLAB internship at Vaidsys Technologies.

## Dataset

[UCI Individual Household Electric Power Consumption](https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption)

- One household, one reading per minute, 16 Dec 2006 to 26 Nov 2010
- 2,075,259 records, 9 attributes (date, time, active and reactive power, voltage, current, three sub-meters)
- 25,979 records (1.25%) have missing values, marked `?` in the source

The dataset is not included in this repository because the files are too large for GitHub. Download it from the link above (see [Running the project](#running-the-project)).

## What the project does

1. **Preprocessing:** imports the data, creates `EnergyConsumption` (Wh per minute = Global_active_power × 1000 / 60), removes rows with missing values with `rmmissing`, applies min-max normalisation, and builds a `DateTime` column.
2. **Analysis:** daily energy totals, hourly profile, weekday and monthly patterns, peak consumption, sub-meter shares and correlation analysis.
3. **Forecasting:** an 80/20 chronological train-test split, then Linear Regression (`fitlm`) and ARIMA(2,1,2) (`arima`, `estimate`, `forecast`).
4. **Evaluation:** RMSE and MAE on the test set.

## Key results

| Item | Value |
|---|---|
| Records used after cleaning | 2,049,280 |
| Training / test samples | 1,639,424 / 409,856 |
| Mean consumption | 18.19 Wh per minute (about 26 kWh per day) |
| Maximum consumption | 185.37 Wh per minute |
| Daily peak window | 19:00 to 22:00 (highest hourly average at 20:00) |
| Largest metered load | Water heater and air conditioner, 35.5% of total energy |

| Model | RMSE (Wh per minute) | MAE (Wh per minute) |
|---|---|---|
| Linear Regression | 14.94 | 11.93 |
| ARIMA(2,1,2) | 23.02 | 17.31 |

Consumption is highest in winter and lowest in summer, and weekends use more energy than weekdays.

## Figures

| | |
|---|---|
| ![Daily energy](figures/fig_daily_energy.png) | ![Hourly profile](figures/fig_hourly_profile.png) |
| ![Linear Regression](figures/fig_linear_regression.png) | ![ARIMA](figures/fig_arima.png) |

More figures are in the [`figures`](figures) folder.

## Limitations

- Linear Regression is only slightly better than predicting a constant average. It uses the time index as its only predictor, so it cannot follow daily or seasonal cycles.
- ARIMA(2,1,2) forecasts the whole test period (about 9.7 months) in one step. The forecast turns into a falling straight line and goes below zero, which is not physically possible. The model order was not tuned with AIC or BIC and has no seasonal term.
- The data comes from one household only.

## Future work

- SARIMA or SARIMAX with daily and weekly seasonality, or forecasting hourly or daily totals instead of minute data
- Extra predictors (hour, weekday, month, lagged consumption, weather) and short-horizon rolling forecasts
- ARIMA order selection with ACF, PACF and AIC or BIC
- Neural network models such as LSTM
- Real-time data integration and multi-region forecasting

## Repository structure

```
.
├── README.md
├── src/
│   ├── energy_forecasting.m       Main script: cleaning, models, RMSE and MAE
│   └── additional_analysis.m      Hourly, weekday, monthly, peak, sub-meter and correlation analysis
├── figures/                       Result plots
├── report/                        Full project report (PDF)
└── data/                          Place the dataset here (not included)
```

## Running the project

**Requirements:** MATLAB R2025b (earlier recent versions should also work), Statistics and Machine Learning Toolbox, Econometrics Toolbox.

1. Download the dataset from the link above and convert the semicolon-separated text file to a table named `household_power_consumption` (for example with `readtable`, treating `?` as missing, using `'Delimiter', ';'` and `'TreatAsMissing', '?'`). Save it as `matlab.mat`, or edit the `load` line in `energy_forecasting.m` to match your file.
2. Open MATLAB in the `src` folder, with `matlab.mat` in the same folder or on the path.
3. Run `energy_forecasting.m`. This builds both models and prints the RMSE and MAE values.
4. Run `additional_analysis.m` without clearing the workspace. It produces the hourly, weekday and monthly figures and the error comparison chart.

Note that fitting ARIMA on about 1.6 million samples can take a few minutes.

## Author

**Md Adnan**
B.Tech Electrical Engineering, Zakir Husain College of Engineering and Technology, Aligarh Muslim University
