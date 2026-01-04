function petrol_station_gui()
    % Simple GUI for FreeMat - using basic approach
    clc;
    fprintf('=== PETROL STATION SIMULATION GUI ===\n\n');
    
    % Get user inputs
    fprintf('Select simulation parameters:\n\n');
    
    % Get mode selection
    fprintf('1. Peak Hours\n');
    fprintf('2. Non-Peak Hours\n');
    mode_choice = input('Enter your choice (1 or 2): ');
    
    if mode_choice == 1
        mode = 'peak';
    else
        mode = 'nonpeak';
    end
    
    % Get RNG selection
    fprintf('\nRandom Number Generator:\n');
    fprintf('1. LCG (Linear Congruential Generator)\n');
    fprintf('2. Built-in rand() function\n');
    rng_choice = input('Enter your choice (1 or 2): ');
    
    if rng_choice == 1
        rng_type = 'LCG';
    else
        rng_type = 'RAND';
    end
    
    % Get number of vehicles
    num_vehicles = input('Enter number of vehicles (1-100): ');
    
    % Validate input
    if isnan(num_vehicles) || num_vehicles <= 0 || num_vehicles > 100
        fprintf('Error: Please enter a valid number of vehicles (1-100)\n');
        return;
    end
    
    num_vehicles = round(num_vehicles);
    
    % Run simulation
    fprintf('\nRunning simulation...\n');
    fprintf('Mode: %s\n', upper(mode));
    fprintf('RNG: %s\n', rng_type);
    fprintf('Vehicles: %d\n\n', num_vehicles);
    
    % LCG settings
    a = 1664525;
    c = 1013904223;
    m = 2^32;
    seed = 12345;
    
    % Generate random numbers
    if strcmp(rng_type, 'LCG')
        rng = lcg(seed, a, c, m, 3 * num_vehicles);
    else
        rng = rand(1, 3 * num_vehicles);
    end
    
    rng_arrival = rng(1:num_vehicles);
    rng_refuel = rng(num_vehicles+1:2*num_vehicles);
    rng_petrol = rng(2*num_vehicles+1:3*num_vehicles);
    
    % Display Inter-arrival Time Table
    fprintf('Inter-arrival Time Table (%s Hours)\n\n', upper(mode));
    fprintf('%-10s | %-12s | %-20s\n', 'Vehicle', 'Random No', 'Inter-arrival Time');
    fprintf('%s\n', repmat('-', 1, 50));
    
    for i = 1:num_vehicles
        if strcmp(mode, 'peak')
            time = get_interarrival_peak(rng_arrival(i));
        else
            time = get_interarrival_nonpeak(rng_arrival(i));
        end
        fprintf('%-10d | %-12.4f | %-20d\n', i, rng_arrival(i), time);
    end
    
    % Display Petrol Type and Price Table
    fprintf('\n\nPetrol Type and Price Table\n\n');
    fprintf('%-10s | %-12s | %-18s | %-10s\n', 'Vehicle', 'Random No', 'Petrol Type', 'Price (RM)');
    fprintf('%s\n', repmat('-', 1, 65));
    
    for i = 1:num_vehicles
        [ptype, price] = get_petrol(rng_petrol(i));
        fprintf('%-10d | %-12.4f | %-18s | %-10.2f\n', i, rng_petrol(i), ptype, price);
    end
    
    % Display Refueling Time Table
    fprintf('\n\nRefueling Time Table\n\n');
    fprintf('%-10s | %-12s | %-17s\n', 'Vehicle', 'Random No', 'Refueling Time');
    fprintf('%s\n', repmat('-', 1, 45));
    
    for i = 1:num_vehicles
        fprintf('%-10d | %-12.4f | %-17d\n', i, rng_refuel(i), get_refuel_time(rng_refuel(i)));
    end
    
    % Display summary
    fprintf('\n\n=== SIMULATION SUMMARY ===\n');
    fprintf('Mode: %s\n', upper(mode));
    fprintf('Random Number Generator: %s\n', rng_type);
    fprintf('Number of Vehicles: %d\n', num_vehicles);
    fprintf('Simulation completed successfully!\n\n');
    
    % Ask if user wants to run another simulation
    another = input('Do you want to run another simulation? (y/n): ', 's');
    if strcmpi(another, 'y') || strcmpi(another, 'yes')
        petrol_station_gui();
    end
end

% Helper functions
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

function r = lcg(seed, a, c, m, n)
    % lcg - Generates 'n' pseudorandom numbers using Linear Congruential Generator
    r = zeros(1,n);
    r(1) = seed;
    for i = 2:n
        r(i) = mod((a * r(i-1) + c), m);
    end
    r = r / m;  % Normalize values to range [0, 1)
end