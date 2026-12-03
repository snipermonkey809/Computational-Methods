% section 2.4

clc; clear; close all


%% data
obs = readtable("lab5_gnss_obs.csv");

load("lab5_gnss.mat", "NIST");
load("lab5_nist_vtec.mat", "nist_vtec");

p_true = NIST.p_true(:);

[lat0, lon0, ~] = ecef2lla_simple(p_true);

E = enu_matrix(lat0, lon0);


%% TEC fit
inWin = nist_vtec.t_hr >= 14 & nist_vtec.t_hr <= 18;

[thetaTEC, ~] = l_regression(nist_vtec.t_hr(inWin), nist_vtec.vtec(inWin));

a0 = thetaTEC(1);

a1 = thetaTEC(2);
fprintf('TEC fit: a0 = %.4f TECU, a1 = %.4f TECU/hr\n', a0, a1);


%% setting it up
p0 = lla2ecef_simple(40, -105, 0);

theta0 = [p0; 0];

options = optimset('TolX', 1e-3, 'TolFun', 1e-8, 'MaxFunEvals', 5000, 'MaxIter', 2000);

iono_none = @(sats, p) zeros(size(sats, 1), 1);

tol = 1e-8;

epochTimes = unique(obs.t_hr);

epochTimes = epochTimes(epochTimes >= 14 - tol & epochTimes <= 18 + tol);

nEp = numel(epochTimes);

enu_none = zeros(nEp, 3);

enu_tec = zeros(nEp, 3);

J_none = zeros(nEp, 1);

J_tec = zeros(nEp, 1);

%% solve epochs
for k = 1:nEp
    t = epochTimes(k);
    data = obs(abs(obs.t_hr - t) < tol, :);
    sats = [data.SatX, data.SatY, data.SatZ];
    P = data.C1C_corr;
    [th, J_none(k)] = solve_epoch(theta0, sats, P, iono_none, options);
    enu_none(k, :) = (E * (th(1:3) - p_true))';
    vtec = a0 + a1 * t;
    iono_tec = @(sats, p) iono_delay(elevation_deg(sats, p), vtec);
    [th, J_tec(k)] = solve_epoch(theta0, sats, P, iono_tec, options);
    enu_tec(k, :) = (E * (th(1:3) - p_true))';
end
fprintf('Final cost J (m^2): max no-corr = %.3f, max TEC = %.3f\n', max(J_none), max(J_tec));
%% plotting
names = {'East', 'North', 'Up'};
figure
for j = 1:3
    subplot(3, 1, j)
    plot(epochTimes, enu_none(:, j), 'b-', epochTimes, enu_tec(:, j), 'r-')
    grid on
    ylabel([names{j} ' error (m)'])
    if j == 1
        title('GPS error relative to NIST.p\_true, 14-18 hr UTC');
        legend('No correction', 'TEC-corrected', 'Location', 'best');
    end
end
xlabel('Time (hr UTC)')


%% RMS table
rms_h = @(e) sqrt(mean(e(:, 1).^2 + e(:, 2).^2)); 

rms_v = @(e) sqrt(mean(e(:, 3).^2));

rms_3d = @(e) sqrt(mean(sum(e.^2, 2)));

Method = ["No correction"; "TEC-corrected"];

RMS_horizontal_m = [rms_h(enu_none); rms_h(enu_tec)];

RMS_vertical_m = [rms_v(enu_none); rms_v(enu_tec)];

RMS_3d_m = [rms_3d(enu_none); rms_3d(enu_tec)];

disp(table(Method, RMS_horizontal_m, RMS_vertical_m, RMS_3d_m))


%% 3:00 UTC
t_out = 3;

data = obs(abs(obs.t_hr - t_out) < tol, :);

sats = [data.SatX, data.SatY, data.SatZ];

P = data.C1C_corr;

vtec_out = a0 + a1 * t_out;

[~, i_true] = min(abs(nist_vtec.t_hr - t_out));

vtec_actual = nist_vtec.vtec(i_true);
fprintf('\n03:00 UTC: extrapolated VTEC = %.2f TECU, GloTEC VTEC = %.2f TECU\n', vtec_out, vtec_actual);

iono_out = @(sats, p) iono_delay(elevation_deg(sats, p), vtec_out);

th_n = solve_epoch(theta0, sats, P, iono_none, options);

th_c = solve_epoch(theta0, sats, P, iono_out, options);

e_n = E * (th_n(1:3) - p_true);

e_c = E * (th_c(1:3) - p_true);

fprintf('No correction:  E %.2f  N %.2f  U %.2f  3D %.2f m\n', e_n, norm(e_n));
fprintf('TEC-corrected:  E %.2f  N %.2f  U %.2f  3D %.2f m\n', e_c, norm(e_c));

iono_act = @(sats, p) iono_delay(elevation_deg(sats, p), vtec_actual);

th_a = solve_epoch(theta0, sats, P, iono_act, options);

e_a = E * (th_a(1:3) - p_true);

fprintf('GloTEC-corrected: E %.2f  N %.2f  U %.2f  3D %.2f m\n', e_a, norm(e_a));

%% local f(x)s
function [theta, J] = solve_epoch(theta0, sats, P, iono, options)

theta = theta0;
J_prev = inf;
for restart = 1:30
    [theta, J, flag] = fminsearch(@(th) gps_cost(th, sats, P, iono), theta, options);
    if flag == 1 && abs(J_prev - J) < 1e-6
        break
    end
    J_prev = J;
end
end

function J = gps_cost(theta, sats, P, iono)

p = theta(1:3);

b = theta(4);

range = sqrt(sum((sats - p(:)').^2, 2));

Phat = range + b + iono(sats, p);

J = mean((P - Phat).^2);
end

function I = iono_delay(el_deg, vtec)

f1 = 1575.42e6;      % L1 frequency Hz

RE = 6371e3;         % Earth radius m

h = 350e3;           % shell height m

K = 40.3e16 / f1^2;  % m/TECU

F = 1 ./ sqrt(1 - (RE * cosd(el_deg) / (RE + h)).^2);

I = K .* F .* vtec;
end
