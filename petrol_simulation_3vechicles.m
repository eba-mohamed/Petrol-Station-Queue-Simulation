clc; clear;

% Vehicle data
vehicle_id = [1 2 3];
rand_arrival = [0.1560, 0.9507, 0.7320];
rand_refuel = [0.9076, 0.6364, 0.3144];
rand_petrol = [0.0885, 0.5979, 0.9395];
rand_quantity = [0.4444, 0.8444, 0.6444];

% Initialization
n = length(vehicle_id);
arrival_time = zeros(1, n);
start_time = zeros(1, n);
end_time = zeros(1, n);
wait_time = zeros(1, n);
refuel_time = zeros(1, n);
quantity = zeros(1, n);
price_per_liter = zeros(1, n);
total_cost = zeros(1, n);
pump_assignment = zeros(1, n);
lane_assignment = zeros(1, n);
petrol_type = cell(1, n);  % use cell array of character vectors

% Pump status (Pump 1–4)
pump_status = [0 0 0 0];

for i = 1:n
    % Inter-arrival time
    if rand_arrival(i) < 0.3
        inter_time = 1;
    elseif rand_arrival(i) < 0.6
        inter_time = 2;
    elseif rand_arrival(i) < 0.85
        inter_time = 3;
    else
        inter_time = 4;
    end

    if i == 1
        arrival_time(i) = 0;
    else
        arrival_time(i) = arrival_time(i-1) + inter_time;
    end

    % Petrol type and price using char array (FreeMat compatible)
    if rand_petrol(i) < 0.4
        petrol_type{i} = 'Primax95';
        price_per_liter(i) = 2.05;
    elseif rand_petrol(i) < 0.7
        petrol_type{i} = 'Primax97';
        price_per_liter(i) = 2.60;
    else
        petrol_type{i} = 'Dynamic Diesel';
        price_per_liter(i) = 2.15;
    end

    % Quantity and cost
    quantity(i) = round(5 + rand_quantity(i) * 45);
    total_cost(i) = quantity(i) * price_per_liter(i);

    % Refuel time
    if rand_refuel(i) < 0.3
        refuel_time(i) = 2;
    elseif rand_refuel(i) < 0.6
        refuel_time(i) = 3;
    elseif rand_refuel(i) < 0.85
        refuel_time(i) = 4;
    else
        refuel_time(i) = 5;
    end

    % Pump assignment
    if i == 1 || i == 3
        lane_assignment(i) = 1;
        pump = 1;
    else
        lane_assignment(i) = 2;
        pump = 4;
    end
    pump_assignment(i) = pump;

    % Timing
    start_time(i) = max(arrival_time(i), pump_status(pump));
    end_time(i) = start_time(i) + refuel_time(i);
    wait_time(i) = start_time(i) - arrival_time(i);
    pump_status(pump) = end_time(i);
end

% === Clean Display ===
fprintf('\n%-8s | %-13s | %-12s | %-10s | %-14s | %-15s | %-11s | %-14s | %-15s | %-6s | %-6s\n', ...
    'Vehicle', 'Arrival Time', 'Start Time', 'End Time', 'Wait Time', 'Fuel Type', 'Quantity', 'Price/Litre', 'Total Cost', 'Lane', 'Pump');
fprintf('%s\n', repmat('-', 1, 140));

for i = 1:n
    fprintf('%-8d | %-13d | %-12d | %-10d | %-14d | %-15s | %-11d | %-14.2f | %-15.2f | %-6d | %-6s\n', ...
        vehicle_id(i), arrival_time(i), start_time(i), end_time(i), wait_time(i), ...
        petrol_type{i}, quantity(i), price_per_liter(i), total_cost(i), ...
        lane_assignment(i), ['P' num2str(pump_assignment(i))]);
end