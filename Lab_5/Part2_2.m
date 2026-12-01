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

b0 = 0;

theta0 = [p0; b0];

% Equation

iono = @(sats,p) zeros(size(sats,1),1);

options = optimset('TolX',1e-3,'TolFun',1e-8,'MaxFunEvals',5000,'MaxIter',2000);

% Solve GPS position

tic

[theta_hat, J, exitflag, output] = fminsearch(@(theta) gps_cost(theta, sats, P, iono), theta0, options);

runtime = toc;

% Theta Hats

p_est = theta_hat(1:3);
b_est = theta_hat(4);

% Position error in ECEF

p_true = NIST.p_true;

error_ecef = p_est - p_true;

% Convert ECEF error to ENU error

[lat, lon, h_true] = ecef2lla_simple(p_true);

E = enu_matrix(lat, lon);

error_enu = E * error_ecef;

east_error = error_enu(1);
north_error = error_enu(2);
up_error = error_enu(3);

% Initial guess distance from true position

initial_error = norm(p0 - p_true);

% Display results

fprintf('\nGPS Position Results (16:00 UTC)\n');

fprintf('East Error: %.4f m\n', east_error);
fprintf('North Error: %.4f m\n', north_error);
fprintf('Up Error: %.4f m\n', up_error);

fprintf('Clock Offset: %.4f m\n', b_est);

fprintf('Iterations: %d\n', output.iterations);
fprintf('Function Evaluations: %d\n', output.funcCount);

fprintf('Runtime: %.4f seconds\n', runtime);

fprintf('Initial Guess Distance: %.4f m\n', initial_error);

fprintf('Final Cost: %.6f m^2\n', J);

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
