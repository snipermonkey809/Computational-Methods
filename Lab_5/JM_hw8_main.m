clc; 
clear; 
close all;

s = settings;
s.matlab.appearance.figure.GraphicsTheme.TemporaryValue = "light";
rng(0);   % fixed seed so the neural net trains the same way every run

outDir = fullfile(fileparts(mfilename('fullpath')), 'hw 8 plots');
if ~isfolder(outDir)
    mkdir(outDir);
end

%1a
data = load('lab5_nist_vtec.mat');
t  = data.nist_vtec.t_hr(:);   % time, hr UTC
tec = data.nist_vtec.vtec(:);  % vertical TEC, TECU

%1b
[coef, ~] = linearRegression(t, tec);
a0 = coef(1);
a1 = coef(2);
linFit = @(tt) a1*tt + a0;

%1c
net = fitrnet(t, tec, ...
    'LayerSizes',  [100 100], ...
    'Activations', 'tanh', ...
    'Standardize', true);

%1d
tGrid = linspace(min(t), max(t), 1000)';   % smooth curves across the full day

figure; hold on; grid on; box on;
plot(t, tec, '.', 'Color', [0.4 0.4 0.4], 'DisplayName', 'Measured VTEC');
plot(tGrid, linFit(tGrid), 'b--', 'LineWidth', 1.5, ...
    'DisplayName', sprintf('Linear: %.2f t + %.2f', a1, a0));
plot(tGrid, predict(net, tGrid), 'r-', 'LineWidth', 1.5, ...
    'DisplayName', 'Neural network (2 x 100, tanh)');
xlabel('Time [hr UTC]');
ylabel('VTEC [TECU]');
title('Whole-Day VTEC: Linear vs. Neural Network Fit');
legend('Location', 'best');
exportgraphics(gcf, fullfile(outDir, 'hw8_fits.pdf'), 'ContentType', 'vector');

rmse = @(y, yhat) sqrt(mean((y - yhat).^2));
rmseLin = rmse(tec, linFit(t));
rmseNN  = rmse(tec, predict(net, t));
fprintf('Whole-day RMSE, linear fit:     %.3f TECU\n', rmseLin);
fprintf('Whole-day RMSE, neural network: %.3f TECU\n', rmseNN);