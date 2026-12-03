clc
clear
close all

table = readtable("lab5_gnss_obs.csv");
load("lab5_gnss.mat", "NIST");

data = table(abs(table.t_hr - 16) < 1e-8, :);
sats = [data.SatX, data.SatY, data.SatZ];
P = data.C1C_corr;
I = 0;

p0 = lla2ecef_simple(40, -105, 0);

b0 = 10; %changed from b0 = 0 because stuff gets stuck otherwise

theta0 = [p0; b0];
iono = @(sats,p) zeros(size(sats,1),1);
options = optimset('TolX',1e-3,'TolFun',1e-8,'MaxFunEvals',5000,'MaxIter',2000);


tic
[theta_hat, J, exitflag, output] = fminsearch(@(theta) gps_cost(theta, sats, P, iono), theta0, options);
runtime = toc;

p_est = theta_hat(1:3);
b_est = theta_hat(4);
p_true = NIST.p_true;

error_ecef = p_est - p_true;

%converting ECEF to ENU
[lat, lon, h_true] = ecef2lla_simple(p_true);

E = enu_matrix(lat, lon);

error_enu = E * error_ecef;

east_error = error_enu(1);
north_error = error_enu(2);
up_error = error_enu(3);

%initial guess distance from true position
initial_error = norm(p0 - p_true);

fprintf('\nGPS Position Results (16:00 UTC)\n');
fprintf('East Error: %.4f m\n', east_error);
fprintf('North Error: %.4f m\n', north_error);
fprintf('Up Error: %.4f m\n', up_error);
fprintf('Clock Offset: %.4f m\n', b_est);
fprintf('Iterations: %d\n', output.iterations);
fprintf('Function Evaluations: %d\n', output.funcCount);
fprintf('Runtime: %.4f seconds\n', runtime);
fprintf('Initial Guess Distance: %.4f m\n', initial_error);

%function for 2.1
function J = gps_cost(theta, sats, P, iono)

p = theta(1:3);
b = theta(4);

geometric_distance = sqrt(sum((sats - p').^2, 2));
iono_delays = iono(sats, p);
P_predicted = geometric_distance + b + iono_delays;
residual = P - P_predicted;

J = mean(residual.^2);
end
