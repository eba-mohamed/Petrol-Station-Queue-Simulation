% Petrol Station Queue Simulation - Main Script
% CMA6134 Computational Methods Assignment
% Eba's Part: Simulation Process Implementation

clear all;
clc;

% ========== USER INPUT SECTION ==========
fprintf('=== Petrol Station Queue Simulation ===\n');
fprintf('Choose simulation mode:\n');
fprintf('1. Peak hours\n');
fprintf('2. Non-peak hours\n');
mode_choice = input('Enter your choice (1 or 2): ');

if mode_choice == 1
    mode = 'peak';
else
    mode = 'nonpeak';
end

n = input('Enter number of vehicles to simulate: ');

fprintf('Choose random number generator:\n');
fprintf('1. Built-in rand function\n');
fprintf('2. Linear Congruential Generator (LCG)\n');
rng_choice = input('Enter your choice (1 or 2): ');
useLCG = (rng_choice == 2);

% ========== RANDOM NUMBER GENERATION ==========
% LCG parameters (same as Zulaikha's implementation)
a = 1664525;
c = 1013904223;
m = 2^32;
seed = 12345;

% Generate random numbers for all vehicles
if useLCG
    rng_data = lcg(seed, a, c, m, 4 * n); % Need 4 random numbers per vehicle
else
    rng_data = rand(1, 4 * n);
end

% Split random numbers for different purposes
rng_arrival = rng_data(1:n);
rng_refuel = rng_data(n+1:2*n);
rng_petrol = rng_data(2*n+1:3*n);
rng_quantity = rng_data(3*n+1:4*n); % For fuel quantity (5-50 liters)

% ========== SIMULATION INITIALIZATION ==========
fprintf('\n=== Starting Simulation (%s hours) ===\n', upper(mode));
if useLCG
    rng_type = 'LCG';
else
    rng_type = 'Built-in rand';
end
fprintf('Random Number Generator: %s\n', rng_type);
fprintf('Number of vehicles: %d\n\n', n);

% Initialize pump states (0 = available, >0 = busy until that time)
pump_status = [0, 0, 0, 0]; % Pumps 1, 2, 3, 4
pump_names = {'Pump 1', 'Pump 2', 'Pump 3', 'Pump 4'};

% Initialize queues for each lane
lane1_queue = []; % For pumps 1 and 2
lane2_queue = []; % For pumps 3 and 4

% Results storage
results = cell(n, 12); % Store simulation results
results_headers = {'Vehicle', 'Arrival_Time', 'Lane', 'Pump', 'Petrol_Type', ...
                  'Quantity_L', 'Price_RM', 'Refuel_Time', 'Start_Time', ...
                  'End_Time', 'Wait_Time', 'Total_Cost'};

current_time = 0;
total_wait_time = 0;
vehicles_waited = 0;

% ========== MAIN SIMULATION LOOP ==========
for vehicle_id = 1:n
    % Generate vehicle characteristics
    if strcmp(mode, 'peak')
        inter_arrival = get_interarrival_peak(rng_arrival(vehicle_id));
    else
        inter_arrival = get_interarrival_nonpeak(rng_arrival(vehicle_id));
    end
    
    [petrol_type, price_per_liter] = get_petrol(rng_petrol(vehicle_id));
    refuel_time = get_refuel_time(rng_refuel(vehicle_id));
    quantity = round(5 + rng_quantity(vehicle_id) * 45); % 5-50 liters
    total_cost = quantity * price_per_liter;
    
    % Calculate arrival time
    if vehicle_id == 1
        arrival_time = 0;
    else
        current_time = current_time + inter_arrival;
        arrival_time = current_time;
    end
    
    fprintf('Vehicle %d arrived at minute %d\n', vehicle_id, arrival_time);
    
    % ========== LANE ASSIGNMENT LOGIC ==========
    % Check availability of pumps in each lane
    lane1_available = (pump_status(1) <= arrival_time) || (pump_status(2) <= arrival_time);
    lane2_available = (pump_status(3) <= arrival_time) || (pump_status(4) <= arrival_time);
    
    % Assign to lane with shorter queue or better availability
    if lane1_available && lane2_available
        % Both lanes available - choose lane with fewer vehicles
        if length(lane1_queue) <= length(lane2_queue)
            assigned_lane = 1;
        else
            assigned_lane = 2;
        end
    elseif lane1_available
        assigned_lane = 1;
    elseif lane2_available
        assigned_lane = 2;
    else
        % Both lanes busy - assign to lane with earlier availability
        lane1_next_free = min(pump_status(1:2));
        lane2_next_free = min(pump_status(3:4));
        if lane1_next_free <= lane2_next_free
            assigned_lane = 1;
        else
            assigned_lane = 2;
        end
    end
    
    % ========== PUMP ASSIGNMENT AND SERVICE ==========
    if assigned_lane == 1
        % Lane 1: Check pumps 1 and 2
        if pump_status(1) <= arrival_time
            assigned_pump = 1;
            service_start_time = arrival_time;
        elseif pump_status(2) <= arrival_time
            assigned_pump = 2;
            service_start_time = arrival_time;
        else
            % Both pumps busy - assign to the one that becomes free first
            if pump_status(1) <= pump_status(2)
                assigned_pump = 1;
                service_start_time = pump_status(1);
            else
                assigned_pump = 2;
                service_start_time = pump_status(2);
            end
        end
    else
        % Lane 2: Check pumps 3 and 4
        if pump_status(3) <= arrival_time
            assigned_pump = 3;
            service_start_time = arrival_time;
        elseif pump_status(4) <= arrival_time
            assigned_pump = 4;
            service_start_time = arrival_time;
        else
            % Both pumps busy - assign to the one that becomes free first
            if pump_status(3) <= pump_status(4)
                assigned_pump = 3;
                service_start_time = pump_status(3);
            else
                assigned_pump = 4;
                service_start_time = pump_status(4);
            end
        end
    end
    
    % Calculate waiting time and service end time
    wait_time = max(0, service_start_time - arrival_time);
    service_end_time = service_start_time + refuel_time;
    
    % Update pump status
    pump_status(assigned_pump) = service_end_time;
    
    % Track statistics
    if wait_time > 0
        vehicles_waited = vehicles_waited + 1;
        total_wait_time = total_wait_time + wait_time;
    end
    
    % Display simulation messages
    if wait_time > 0
        fprintf('Vehicle %d waited %d minutes in Lane %d\n', vehicle_id, wait_time, assigned_lane);
    end
    fprintf('Vehicle %d began refueling with %s at %s (Lane %d) at minute %d\n', ...
            vehicle_id, petrol_type, pump_names{assigned_pump}, assigned_lane, service_start_time);
    fprintf('Vehicle %d finished refueling and departed at minute %d\n\n', ...
            vehicle_id, service_end_time);
    
    % Store results
    results{vehicle_id, 1} = vehicle_id;
    results{vehicle_id, 2} = arrival_time;
    results{vehicle_id, 3} = assigned_lane;
    results{vehicle_id, 4} = assigned_pump;
    results{vehicle_id, 5} = petrol_type;
    results{vehicle_id, 6} = quantity;
    results{vehicle_id, 7} = sprintf('%.2f', price_per_liter);
    results{vehicle_id, 8} = refuel_time;
    results{vehicle_id, 9} = service_start_time;
    results{vehicle_id, 10} = service_end_time;
    results{vehicle_id, 11} = wait_time;
    results{vehicle_id, 12} = sprintf('%.2f', total_cost);
end

% ========== RESULTS DISPLAY ==========
fprintf('=== SIMULATION RESULTS TABLE ===\n');
fprintf('%-8s | %-12s | %-4s | %-4s | %-15s | %-8s | %-8s | %-11s | %-10s | %-8s | %-9s | %-10s\n', ...
        results_headers{:});
fprintf('%s\n', repmat('-', 1, 140));

for i = 1:n
    fprintf('%-8d | %-12d | %-4d | %-4d | %-15s | %-8d | %-8s | %-11d | %-10d | %-8d | %-9d | %-10s\n', ...
            results{i, 1}, results{i, 2}, results{i, 3}, results{i, 4}, results{i, 5}, ...
            results{i, 6}, results{i, 7}, results{i, 8}, results{i, 9}, results{i, 10}, ...
            results{i, 11}, results{i, 12});
end

% ========== PERFORMANCE METRICS ==========
fprintf('\n=== PERFORMANCE ANALYSIS ===\n');

% Calculate metrics
if vehicles_waited > 0
    avg_wait_time = total_wait_time / vehicles_waited;
else
    avg_wait_time = 0;
end

total_system_time = 0;
for i = 1:n
    system_time = results{i, 10} - results{i, 2}; % End time - Arrival time
    total_system_time = total_system_time + system_time;
end
avg_system_time = total_system_time / n;

prob_wait = vehicles_waited / n;

% Display metrics
fprintf('Average waiting time: %.2f minutes\n', avg_wait_time);
fprintf('Average time in system: %.2f minutes\n', avg_system_time);
fprintf('Probability of waiting: %.2f (%.1f%%)\n', prob_wait, prob_wait * 100);
fprintf('Number of vehicles that waited: %d out of %d\n', vehicles_waited, n);

% Pump utilization
simulation_end_time = max([results{:, 10}]);
fprintf('\nPump Utilization:\n');
for i = 1:4
    % Calculate how long each pump was busy
    busy_time = 0;
    for j = 1:n
        if results{j, 4} == i
            busy_time = busy_time + results{j, 8};
        end
    end
    utilization = (busy_time / simulation_end_time) * 100;
    fprintf('%s: %.1f%% (%.1f minutes busy out of %.1f total)\n', ...
            pump_names{i}, utilization, busy_time, simulation_end_time);
end

fprintf('\nSimulation completed successfully!\n');