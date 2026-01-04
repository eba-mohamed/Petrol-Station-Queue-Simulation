function t = get_refuel_time(r)
    if r < 0.30
        t = 2;
    elseif r < 0.60
        t = 3;
    elseif r < 0.85
        t = 4;
    else
        t = 5;
    end
end
