function el = elevation_deg(S,p)
    [lat,lon] = ecef2lla_simple(p(:)');
    up = [cosd(lat)*cosd(lon); cosd(lat)*sind(lon); sind(lat)];
    d = S - p(:)';
    el = asind((d*up)./vecnorm(d,2,2));
end