clc
clear
close all

TECU = 10 .^16;
f1 = 1575.42 .* 10.^6;
R_E = 6371;
h = 350;

a0 = -58.9654; 
a1 = 5.2659;
times = [14, 16, 18];
vtec_values = a1 * times + a0;
el_deg = 10:90; 

K = (40.3 .* 10.^16) ./ (f1.^2); 

fprintf ('K = %.4f m/TECU \n', K)

%ionesphere values
I_1 = iono_delay(el_deg, vtec_values(1));
I_2 = iono_delay(el_deg, vtec_values(2));
I_3 = iono_delay(el_deg, vtec_values(3));

fprintf('Delay comparison:\n');
fprintf('14:00 \n 10 degrees: %.4f m, \n 90 degrees: %.4f m\n', I_1(1), I_1(end));
fprintf('16:00 \n 10 degrees: %.4f m, \n 90 degrees: %.4f m\n', I_2(1), I_2(end));
fprintf('18:00 \n 10 degrees: %.4f m, \n 90 degrees: %.4f m\n', I_3(1), I_3(end));
fprintf('Change over four hours:\n');
fprintf('10 degrees: %.4f m\n', I_3(1) - I_1(1));
fprintf('90 degrees: %.4f m\n', I_3(end) - I_1(end));

figure
hold on
grid on

plot(el_deg, I_1, 'DisplayName', sprintf('%d:00', times(1)))
plot(el_deg, I_2, 'DisplayName', sprintf('%d:00', times(2)))
plot(el_deg, I_3, 'DisplayName', sprintf('%d:00', times(3)))
xlabel('Elevation angle (degrees)')
ylabel('Ionospheric Delay (m)')
legend('Location', 'best')
title('Ionospheric Delay vs. Elevation Angle')
hold off

%I function
function I = iono_delay(el_deg, vtec)
f1 = 1575.42 .* 10.^6; %Hz
R_E = 6371; %km
h = 350; %km

K = (40.3 .* 10.^16) ./ (f1.^2); 
el = deg2rad(el_deg);
F = 1 ./ (sqrt(1 - ( (R_E .* cos(el)) ./ (R_E + h) ).^2)); % F(el)
I = K .* F .* vtec;
end
