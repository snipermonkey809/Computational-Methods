clc
clear
close all

% Load Data

data = readmatrix("lab5_nist_vtec.csv");
t = data(:,1);
vtec = data(:,2);

% From 14th to 18th hour
idx = (t >= 14) & (t <= 18);
t_win = t(idx);
vtec_win = vtec(idx);

% Call in other team's function
[a0, a1, r2_win] = linear_regression(t_win, vtec_win);

% Report a0 and a1
fprintf('a0 = %.4f TECU\n', a0);
fprintf('a1 = %.4f TECU/hr\n', a1);

% Evaluate model for window and full day
vtec_hat_win = a1 * t_win + a0;
vtec_hat_all = a1 * t + a0;

% Calculate RMSE
rmse_win = sqrt(mean((vtec_win - vtec_hat_win).^2));
rmse_all = sqrt(mean((vtec - vtec_hat_all).^2));

% Calculate full-day r^2
vbar = mean(vtec);
sr = sum((vtec_hat_all - vtec).^2);
st = sum((vtec - vbar).^2);
r2_all = 1 - (sr / st);

fprintf('Window r^2: %.4f, RMSE: %.4f\n', r2_win, rmse_win);
fprintf('Full-day r^2: %.4f, RMSE: %.4f\n', r2_all, rmse_all);

% Plot full-day data and extended fit line
figure;
plot(t, vtec, 'b.', 'DisplayName', 'VTEC Data');
hold on;
plot(t, vtec_hat_all, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Fitted Line');
xline(14, 'k--', '14 hr UTC');
xline(18, 'k--', '18 hr UTC');
xlabel('Time (Hours UTC)');
ylabel('VTEC (TECU)');
legend('Location', 'best');
title('TEC Model Fit Across Full Day');
grid on;

function [a0, a1, r] = linear_regression(x, y)
%%LINEAR_REGRESSION solves for both a values and r^2
%
% x and y should be equal length vectors

n = length(x);

% EDIT: Made the * into .* and ^ to .^ to ensure elemental by element
% multiplication and consistency

a1 = (n.*sum(x.*y) - sum(x).*sum(y)) / (n.*sum(x.^2) - sum(x).^2);

% EDIT: Made the * into .* to ensure elemental by element multiplication 

a0 = (sum(y) - a1.*sum(x))/ n;

yhat = a1.*x + a0;
ybar = mean(y);

% EDIT: NEEDS THETA

theta = [a0 ; a1];

sr = sum((yhat - y).^2);
st = sum((y - ybar).^2);

% EDIT: Made the / into ./ to ensure elemental by element division 

r = (st - sr)./st;

% EDIT: Added the end so when it is implimented into the main code at
% the bottom, it doesn't run into issues later

end
