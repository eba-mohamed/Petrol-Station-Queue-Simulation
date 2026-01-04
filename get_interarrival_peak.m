function t = get_interarrival_peak(r)
    if r < 0.30
        t = 1;
    elseif r < 0.60
        t = 2;
    elseif r < 0.85
        t = 3;
    else
        t = 4;
    end
end
