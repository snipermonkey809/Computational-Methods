clc
clear
close all

data = readmatrix("lab5_nist_vtec.csv");

x_all = data(:,1);
y_all = data(:,2);
x = data(85:109,1);
y = data(85:109,2);
[a0, a1, r_sqrd_win] = linear_regression(x, y);

%predictions
y_hat_win = a0 + a1 * x;
y_hat_all = a0 + a1 * x_all;

fprintf('a_0 = %.4f [TECU]\n', a0);
fprintf('a_1 = %.4f [TECU/hr]\n', a1);


%the whole day r^2
sr_all = sum((y_all - y_hat_all).^2);
st_all = sum((y_all - mean(y_all)).^2);
r_sqrd_all = 1 - (sr_all / st_all);

% window RMSE and full day RMSE
RMSE_win = sqrt(mean((y - y_hat_win).^2));
RMSE_all = sqrt(mean((y_all - y_hat_all).^2));

fprintf('Window R^2 = %.4f \n, RMSE = %.4f [TECU]\n', r_sqrd_win, RMSE_win);
fprintf('Full-Day R^2 = %.4f \n, RMSE = %.4f [TECU]\n', r_sqrd_all, RMSE_all);

figure
plot(x_all,y_all,'-or', 'DisplayName', 'Whole Model');
hold on
plot(x_all, y_hat_all, '-*y', 'DisplayName', 'Linear Fit (14-18 hr)');
xline(14, '--g', 'DisplayName', '14 hr UTC');
xline(18, '--g', 'DisplayName', '18 hr UTC');
xlabel('Time [hours UTC]');
ylabel('VTEC [TECU]');
title('NIST VTEC Full-Day Data and 14–18 hr Linear Fit');
legend('Location', 'best');


function [a0, a1, r] = linear_regression(x, y)
n = length(x);

%switched to .* and .^ so its element by element
a1 = (n.*sum(x.*y) - sum(x).*sum(y)) / (n.*sum(x.^2) - sum(x).^2);
a0 = (sum(y) - a1.*sum(x))/ n; %same thing here

yhat = a1.*x + a0;
ybar = mean(y);
theta = [a0 ; a1]; %their code was missing theta so we added it

sr = sum((yhat - y).^2);
st = sum((y - ybar).^2);
r = (st - sr)./st; %changed to ./

%added the end so it works at the bottom of our script
end
