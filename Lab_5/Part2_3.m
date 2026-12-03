clc
clear
close all

table = readtable("lab5_gnss_obs.csv");

load("lab5_gnss.mat", "NIST");

% Get 16 hour

data = table(abs(table.t_hr - 16) < 1e-8, :);

sats = [data.SatX, data.SatY, data.SatZ];

P = data.C1C_corr;

% Initial Conditions

I = 0;

p0 = lla2ecef_simple(40, -105, 0);

b0 = 10; % b0 = 0 gets stuck in fminsearch, b0 = 10 works (same as 2.2)

theta0 = [p0; b0];

% TEC from Part 1.5
a0 = -58.9654;
a1 = 5.2659;

vtec = a0 + a1 * 16;

% True position
p_true = NIST.p_true;

% Convert true position to ENU reference
[lat, lon, h_true] = ecef2lla_simple(p_true);
E = enu_matrix(lat, lon);

% Equation

options = optimset('TolX',1e-3,'TolFun',1e-8,'MaxFunEvals',5000,'MaxIter',2000);

iono_none = @(sats,p) zeros(size(sats,1),1);

iono_tec = @(sats,p) iono_delay(elevation_deg(sats,p), vtec);

% Solve GPS position with no correction (same as 2.2, for the comparison table)

theta_none = fminsearch(@(theta) gps_cost(theta, sats, P, iono_none), theta0, options);

p_none = theta_none(1:3);
b_none = theta_none(4);

error_none = E * (p_none - p_true);

% Solve GPS position with the TEC correction

tic
[theta_tec, J_tec, exitflag_tec, output_tec] = fminsearch(@(theta) gps_cost(theta, sats, P, iono_tec), theta0, options);
runtime_tec = toc;

% Theta hats
p_tec = theta_tec(1:3);
b_tec = theta_tec(4);

% Errors

error_tec = E * (p_tec - p_true);

east_tec = error_tec(1);
north_tec = error_tec(2);
up_tec = error_tec(3);
error3D_tec = norm(error_tec);

% Display Results

fprintf('GPS Results at 16:00 UTC\n');
fprintf('East Error: %.4f m\n', east_tec);
fprintf('North Error: %.4f m\n', north_tec);
fprintf('Up Error: %.4f m\n', up_tec);
fprintf('3D Error: %.4f m\n', error3D_tec);
fprintf('Clock Offset: %.4f m\n', b_tec);

% Comparison table (2.3c and 2.3d)

fprintf('\nComparison at 16:00 UTC:\n');
fprintf('%-15s %10s %10s %10s %10s %16s\n', 'Method', 'East (m)', 'North (m)', 'Up (m)', '3D (m)', 'Clock offset (m)');
fprintf('%-15s %10.4f %10.4f %10.4f %10.4f %16.4f\n', 'No correction', error_none, norm(error_none), b_none);
fprintf('%-15s %10.4f %10.4f %10.4f %10.4f %16.4f\n', 'TEC-corrected', error_tec, norm(error_tec), b_tec);

% Convert Corrected Position to Latitude, Longitude, Height

[lat_tec, lon_tec, h_tec] = ecef2lla_simple(p_tec);

fprintf('\nCorrected GPS Position:\n');
fprintf('Latitude: %.6f degrees\n', lat_tec);
fprintf('Longitude: %.6f degrees\n', lon_tec);
fprintf('Height: %.2f m\n', h_tec);

% Function from 2.1
function J = gps_cost(theta, sats, P, iono)

p = theta(1:3);
b = theta(4);

geometric_distance = sqrt(sum((sats - p').^2, 2));

iono_delays = iono(sats, p);

P_predicted = geometric_distance + b + iono_delays;

residual = P - P_predicted;

J = mean(residual.^2);
end

% Function for I

function I = iono_delay(el_deg, vtec)

% Initial Conditions

f1 = 1575.42 .* 10.^6; % Hz

R_E = 6371; % km

h = 350; % km

% Compute K

K = (40.3 .* 10.^16) ./ (f1.^2); % m/TECU

% For cosine
el = deg2rad(el_deg);

F = 1 ./ (sqrt(1 - ( (R_E .* cos(el)) ./ (R_E + h) ).^2)); % F(el)

I = K .* F .* vtec;

end
