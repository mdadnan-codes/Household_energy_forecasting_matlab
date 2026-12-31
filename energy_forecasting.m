%% Smart Energy Consumption Analysis and Forecasting System
% Appendix A: main script
% Dataset: UCI Individual Household Electric Power Consumption
% Run this script first, then run additional_analysis.m

clear; clc; close all;

%% 1. Load data and create derived variable
% matlab.mat contains the table household_power_consumption
load('matlab.mat')
household_power_consumption.EnergyConsumption = ...
    household_power_consumption.Global_active_power * 1000/60;   % Wh per minute

%% 2. Clean missing values
disp(sum(ismissing(household_power_consumption)))
household_power_consumption = rmmissing(household_power_consumption);

%% 3. Min-max normalisation (0 to 1)
E = household_power_consumption.EnergyConsumption;
E_normalised = (E - min(E)) / (max(E) - min(E));

%% 4. Basic statistics and peak values
fprintf('Mean: %.2f  Max: %.2f  Min: %.2f\n', mean(E), max(E), min(E));
[maxEnergy, index] = max(E);
top10 = sort(E, 'descend');
top10 = top10(1:10);
disp(top10)

figure
plot(E), xlabel('Sample Number'), ylabel('Energy Consumption')
title('Historical Energy Consumption'), grid on

%% 5. Date-time and daily energy
household_power_consumption.DateTime = datetime( ...
    strcat(string(household_power_consumption.Date), " ", ...
    string(household_power_consumption.Time)), ...
    'InputFormat', 'dd/MM/yyyy HH:mm:ss.S');
household_power_consumption.Day = dateshift( ...
    household_power_consumption.DateTime, 'start', 'day');
DailyEnergy = groupsummary(household_power_consumption, 'Day', ...
    'sum', 'EnergyConsumption');

figure
plot(DailyEnergy.Day, DailyEnergy.sum_EnergyConsumption)
xlabel('Date'), ylabel('Daily Energy Consumption')
title('Daily Energy Consumption Analysis'), grid on

%% 6. 80/20 chronological train-test split
E = household_power_consumption.EnergyConsumption;
N = length(E);
trainSize = floor(0.8 * N);
TrainData = E(1:trainSize);
TestData  = E(trainSize+1:end);

%% 7. Linear Regression
xTrain = (1:trainSize)';
mdl = fitlm(xTrain, TrainData);
disp(mdl)
xTest = (trainSize+1:N)';
PredictedEnergy = predict(mdl, xTest);

figure
plot(TestData), hold on, plot(PredictedEnergy)
legend('Actual Energy', 'Predicted Energy')
xlabel('Time'), ylabel('Energy Consumption')
title('Linear Regression Forecasting'), grid on

%% 8. ARIMA(2,1,2)
model = arima(2,1,2);
EstModel = estimate(model, TrainData);
Forecast = forecast(EstModel, length(TestData), 'Y0', TrainData);

figure
plot(TestData), hold on, plot(Forecast)
legend('Actual Energy', 'ARIMA Forecast')
xlabel('Time'), ylabel('Energy Consumption')
title('ARIMA Forecasting'), grid on

%% 9. Evaluation
RMSE_Linear = sqrt(mean((TestData - PredictedEnergy).^2));
RMSE_ARIMA  = sqrt(mean((TestData - Forecast).^2));
MAE_Linear  = mean(abs(TestData - PredictedEnergy));
MAE_ARIMA   = mean(abs(TestData - Forecast));

disp('Linear Regression RMSE:'), disp(RMSE_Linear)
disp('ARIMA RMSE:'),             disp(RMSE_ARIMA)
disp('Linear Regression MAE:'),  disp(MAE_Linear)
disp('ARIMA MAE:'),              disp(MAE_ARIMA)
