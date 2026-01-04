function t = get_interarrival_nonpeak(r)
    if r < 0.10
        t = 1;
    elseif r < 0.30
        t = 2;
    elseif r < 0.70
        t = 3;
    else
        t = 4;
    end
end
