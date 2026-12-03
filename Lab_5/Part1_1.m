clc;
clear;
close all;

load("lab5_nist_vtec.mat")
vtec = readmatrix("lab5_nist_vtec.csv");

figure;
plot(vtec(:, 1), vtec(:, 2), 'LineWidth', 1.2);
xlabel('Time UTC');
ylabel('VTEC');
title('Vertical Total Electron Content vs Time')
grid on;

xline(14, Color='r')
xline(18, Color='r')
