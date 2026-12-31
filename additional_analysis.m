%% Smart Energy Consumption Analysis and Forecasting System
% Appendix B: additional analysis (hourly, weekly, monthly, peak,
% sub-meter shares, correlation) and comparison figures.
% Run energy_forecasting.m first, so these variables exist in the workspace:
% household_power_consumption, DailyEnergy, RMSE_Linear, MAE_Linear,
% RMSE_ARIMA, MAE_ARIMA

T = household_power_consumption;
T.Hour = hour(T.DateTime);

%% Average power by hour of day
HourlyMean = groupsummary(T, 'Hour', 'mean', 'Global_active_power');
disp(HourlyMean)

figure
bar(HourlyMean.Hour, HourlyMean.mean_Global_active_power)
xlabel('Hour of day'), ylabel('Average Global\_active\_power (kW)')
title('Average Hourly Consumption Profile'), grid on
saveas(gcf, 'fig_hourly_profile.png');

%% Average daily energy by weekday and month
DailyEnergy.Weekday = weekday(DailyEnergy.Day);   % 1 = Sunday
DailyEnergy.Month   = month(DailyEnergy.Day);
WeekdayMean = groupsummary(DailyEnergy, 'Weekday', 'mean', 'sum_EnergyConsumption');
MonthMean   = groupsummary(DailyEnergy, 'Month',   'mean', 'sum_EnergyConsumption');
disp(WeekdayMean), disp(MonthMean)

figure
subplot(1,2,1)
bar(WeekdayMean.Weekday, WeekdayMean.mean_sum_EnergyConsumption / 1000)
xticks(1:7), xticklabels({'Sun','Mon','Tue','Wed','Thu','Fri','Sat'})
ylabel('Energy per day (kWh)'), title('Average daily energy by day of week'), grid on
subplot(1,2,2)
bar(MonthMean.Month, MonthMean.mean_sum_EnergyConsumption / 1000)
xticks(1:12)
xlabel('Month'), title('Average daily energy by month'), grid on
saveas(gcf, 'fig_weekday_month.png');

%% Peak minutes: top 5% of EnergyConsumption
p95 = prctile(T.EnergyConsumption, 95);
p99 = prctile(T.EnergyConsumption, 99);
fprintf('95th percentile: %.2f   99th percentile: %.2f Wh per minute\n', p95, p99);
PeakRows   = T(T.EnergyConsumption >= p95, :);
PeakByHour = groupcounts(PeakRows, 'Hour');
disp(PeakByHour)

%% Sub-meter share of total energy
totalE = sum(T.EnergyConsumption);
share1 = sum(T.Sub_metering_1) / totalE;
share2 = sum(T.Sub_metering_2) / totalE;
share3 = sum(T.Sub_metering_3) / totalE;
shareOther = 1 - (share1 + share2 + share3);
fprintf('Kitchen %.1f%%  Laundry %.1f%%  Water heater/AC %.1f%%  Other %.1f%%\n', ...
    100*share1, 100*share2, 100*share3, 100*shareOther);

%% Correlation with Global_active_power
vars = {'Global_active_power','Global_reactive_power','Voltage', ...
        'Global_intensity','Sub_metering_1','Sub_metering_2','Sub_metering_3'};
R = corr(T{:, vars});
disp(array2table(R(1,:), 'VariableNames', vars))

%% RMSE and MAE comparison figure
figure
bar([RMSE_Linear MAE_Linear; RMSE_ARIMA MAE_ARIMA])
xticklabels({'Linear Regression','ARIMA'})
legend('RMSE','MAE')
ylabel('Error (Wh per minute)'), title('Forecast error on test data'), grid on
saveas(gcf, 'fig_error_comparison.png');
