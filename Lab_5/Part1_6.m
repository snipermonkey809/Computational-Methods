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
