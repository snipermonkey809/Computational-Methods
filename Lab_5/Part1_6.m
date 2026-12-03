function [a0, a1, r] = linear_regression(x, y)
n = length(x);

a1 = (n.*sum(x.*y) - sum(x).*sum(y)) / (n.*sum(x.^2) - sum(x).^2);
a0 = (sum(y) - a1.*sum(x))/ n;

yhat = a1.*x + a0;
ybar = mean(y);

theta = [a0 ; a1];

sr = sum((yhat - y).^2);
st = sum((y - ybar).^2);
r = (st - sr)./st;
end
