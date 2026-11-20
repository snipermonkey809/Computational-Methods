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
