function [ptype, price] = get_petrol(r)
    if r < 0.40
        ptype = 'Primax95';
        price = 2.05;
    elseif r < 0.70
        ptype = 'Primax97';
        price = 2.60;
    else
        ptype = 'Dynamic Diesel';
        price = 2.15;
    end
end
