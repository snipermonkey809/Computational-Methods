% Function for 2.1
function J = gps_cost(theta, sats, P, iono)

p = theta(1:3);
b = theta(4);

geometric_distance = sqrt(sum((sats - p').^2, 2));

iono_delays = iono(sats, p);

P_predicted = geometric_distance + b + iono_delays;

residual = P - P_predicted;

J = mean(residual.^2);
end
