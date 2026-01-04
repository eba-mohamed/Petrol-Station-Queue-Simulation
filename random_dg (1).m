mode = 'nonpeak';  % or 'nonpeak' depending on what you're testing
% random_data_generator.freemat
n = 10;
useLCG = true;
rng = lcg(seed, a, c, m, 3 * n);
% true = use LCG, false = use rand

% LCG settings
a = 1664525;
c = 1013904223;
m = 2^32;
seed = 12345;

% Generate random numbers
if useLCG
    rng = lcg(seed, a, c, m, 3 * n);
else
    rng = rand(1, 3 * n);
end

rng_arrival = rng(1:n);
rng_refuel = rng(n+1:2*n);
rng_petrol = rng(2*n+1:3*n);

printf('\nInter-arrival Time Table (%s Hours)\n', upper(mode));
printf('\n%-10s | %-12s | %-20s\n', 'Vehicle', 'Random No', 'Inter-arrival Time');
printf('%s\n', repmat('-', 1, 50)); % horizontal line

for i = 1:n
    if strcmp(mode, 'peak')
        time = get_interarrival_peak(rng_arrival(i));
    else
        time = get_interarrival_nonpeak(rng_arrival(i));
    end
    printf('%-10d | %-12.4f | %-20d\n', i, rng_arrival(i), time);
end


printf('\nPetrol Type and Price Table\n');
printf('\n%-10s | %-12s | %-18s | %-10s\n', 'Vehicle', 'Random No', 'Petrol Type', 'Price (RM)');
printf('%s\n', repmat('-', 1, 65));
for i = 1:n
    [ptype, price] = get_petrol(rng_petrol(i));
    printf('%-10d | %-12.4f | %-18s | %-10.2f\n', i, rng_petrol(i), ptype, price);
end


printf('\nRefueling Time Table\n');
printf('\n%-10s | %-12s | %-17s\n', 'Vehicle', 'Random No', 'Refueling Time');
printf('%s\n', repmat('-', 1, 45));
for i = 1:n
    printf('%-10d | %-12.4f | %-17d\n', i, rng_refuel(i), get_refuel_time(rng_refuel(i)));
end


