% Complete Petrol Station Simulation with Comprehensive Visualization
% Fixed version - uses only basic plotting functions that work everywhere

clear all;
clc;

% ========== HELPER FUNCTIONS ==========
function rng_array = lcg(seed, a, c, m, count)
    rng_array = zeros(1, count);
    x = seed;
    for i = 1:count
        x = mod(a * x + c, m);
        rng_array(i) = x / m;
    end
end

function time = get_interarrival_peak(rand_val)
    lambda = 0.2;
    time = -log(1 - rand_val) / lambda;
    time = round(max(1, time));
end

function time = get_interarrival_nonpeak(rand_val)
    lambda = 0.1;
    time = -log(1 - rand_val) / lambda;
    time = round(max(1, time));
end

function [petrol_type, price] = get_petrol(rand_val)
    if rand_val < 0.6
        petrol_type = 'RON95';
        price = 2.50;
    elseif rand_val < 0.85
        petrol_type = 'RON97';
        price = 2.80;
    else
        petrol_type = 'Diesel';
        price = 2.30;
    end
end

function time = get_refuel_time(rand_val)
    time = 3 + floor(rand_val * 6);
end

% ========== MAIN SIMULATION ==========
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

% Generate random numbers
a = 1664525; c = 1013904223; m = 2^32; seed = 12345;

if useLCG
    rng_data = lcg(seed, a, c, m, 4 * n);
else
    rng_data = rand(1, 4 * n);
end

rng_arrival = rng_data(1:n);
rng_refuel = rng_data(n+1:2*n);
rng_petrol = rng_data(2*n+1:3*n);
rng_quantity = rng_data(3*n+1:4*n);

% Initialize simulation
pump_status = [0, 0, 0, 0];
pump_names = {'Pump 1', 'Pump 2', 'Pump 3', 'Pump 4'};
results = zeros(n, 12);
results_text = cell(n, 1);
current_time = 0;
total_wait_time = 0;
vehicles_waited = 0;

fprintf('\n=== Starting Simulation (%s hours) ===\n', upper(mode));

% Main simulation loop
for vehicle_id = 1:n
    % Generate vehicle characteristics
    if strcmp(mode, 'peak')
        inter_arrival = get_interarrival_peak(rng_arrival(vehicle_id));
    else
        inter_arrival = get_interarrival_nonpeak(rng_arrival(vehicle_id));
    end
    
    [petrol_type, price_per_liter] = get_petrol(rng_petrol(vehicle_id));
    refuel_time = get_refuel_time(rng_refuel(vehicle_id));
    quantity = round(5 + rng_quantity(vehicle_id) * 45);
    total_cost = quantity * price_per_liter;
    
    if vehicle_id == 1
        arrival_time = 0;
    else
        current_time = current_time + inter_arrival;
        arrival_time = current_time;
    end
    
    % Lane assignment logic
    lane1_available = (pump_status(1) <= arrival_time) || (pump_status(2) <= arrival_time);
    lane2_available = (pump_status(3) <= arrival_time) || (pump_status(4) <= arrival_time);
    
    if lane1_available && lane2_available
        assigned_lane = 1;
    elseif lane1_available
        assigned_lane = 1;
    elseif lane2_available
        assigned_lane = 2;
    else
        lane1_next_free = min(pump_status(1:2));
        lane2_next_free = min(pump_status(3:4));
        if lane1_next_free <= lane2_next_free
            assigned_lane = 1;
        else
            assigned_lane = 2;
        end
    end
    
    % Pump assignment
    if assigned_lane == 1
        if pump_status(1) <= arrival_time
            assigned_pump = 1;
            service_start_time = arrival_time;
        elseif pump_status(2) <= arrival_time
            assigned_pump = 2;
            service_start_time = arrival_time;
        else
            if pump_status(1) <= pump_status(2)
                assigned_pump = 1;
                service_start_time = pump_status(1);
            else
                assigned_pump = 2;
                service_start_time = pump_status(2);
            end
        end
    else
        if pump_status(3) <= arrival_time
            assigned_pump = 3;
            service_start_time = arrival_time;
        elseif pump_status(4) <= arrival_time
            assigned_pump = 4;
            service_start_time = arrival_time;
        else
            if pump_status(3) <= pump_status(4)
                assigned_pump = 3;
                service_start_time = pump_status(3);
            else
                assigned_pump = 4;
                service_start_time = pump_status(4);
            end
        end
    end
    
    wait_time = max(0, service_start_time - arrival_time);
    service_end_time = service_start_time + refuel_time;
    pump_status(assigned_pump) = service_end_time;
    
    if wait_time > 0
        vehicles_waited = vehicles_waited + 1;
        total_wait_time = total_wait_time + wait_time;
    end
    
    % Store results
    results(vehicle_id, 1) = vehicle_id;           % Vehicle ID
    results(vehicle_id, 2) = arrival_time;         % Arrival time
    results(vehicle_id, 3) = assigned_lane;        % Lane
    results(vehicle_id, 4) = assigned_pump;        % Pump
    results(vehicle_id, 5) = price_per_liter;      % Price per liter
    results(vehicle_id, 6) = quantity;             % Quantity
    results(vehicle_id, 7) = refuel_time;          % Refuel time
    results(vehicle_id, 8) = service_start_time;   % Service start
    results(vehicle_id, 9) = service_end_time;     % Service end
    results(vehicle_id, 10) = wait_time;           % Wait time
    results(vehicle_id, 11) = total_cost;          % Total cost
    results(vehicle_id, 12) = inter_arrival;       % Inter-arrival time
    results_text{vehicle_id} = petrol_type;        % Petrol type
end

% ========== COMPREHENSIVE VISUALIZATION ==========
fprintf('\n=== Generating Comprehensive Analysis Graphs ===\n');

% Extract data for visualization
vehicles = results(:, 1);
arrival_times = results(:, 2);
wait_times = results(:, 10);
service_times = results(:, 7);
service_start_times = results(:, 8);
service_end_times = results(:, 9);
pump_assignments = results(:, 4);
quantities = results(:, 6);
costs = results(:, 11);
inter_arrivals = results(:, 12);

% Calculate pump utilization
simulation_end_time = max(service_end_times);
pump_busy_time = zeros(1, 4);
for i = 1:4
    for j = 1:n
        if results(j, 4) == i
            pump_busy_time(i) = pump_busy_time(i) + results(j, 7);
        end
    end
end
pump_utilization = (pump_busy_time / simulation_end_time) * 100;

% Count petrol types
ron95_count = 0; ron97_count = 0; diesel_count = 0;
for i = 1:n
    if strcmp(results_text{i}, 'RON95')
        ron95_count = ron95_count + 1;
    elseif strcmp(results_text{i}, 'RON97')
        ron97_count = ron97_count + 1;
    else
        diesel_count = diesel_count + 1;
    end
end

% ========== GRAPH 1: Complete Vehicle Timeline ==========
figure(1);
clf;
hold on;
plot(vehicles, arrival_times, 'bo-', 'LineWidth', 2, 'MarkerSize', 6);
plot(vehicles, service_start_times, 'go-', 'LineWidth', 2, 'MarkerSize', 6);
plot(vehicles, service_end_times, 'ro-', 'LineWidth', 2, 'MarkerSize', 6);

% Add waiting periods as vertical lines
for i = 1:n
    if wait_times(i) > 0
        plot([vehicles(i) vehicles(i)], [arrival_times(i) service_start_times(i)], ...
             'r--', 'LineWidth', 3);
    end
end

xlabel('Vehicle Number');
ylabel('Time (minutes)');
title('Complete Vehicle Timeline');
legend('Arrival', 'Service Start', 'Departure', 'Location', 'northwest');
grid on;
hold off;

% ========== GRAPH 2: Waiting Time Analysis ==========
figure(2);
clf;
subplot(2, 1, 1);
% Use plot with markers for bar chart effect
for i = 1:n
    if wait_times(i) > 0
        plot([i i], [0 wait_times(i)], 'r-', 'LineWidth', 8);
        hold on;
    end
end
xlabel('Vehicle Number');
ylabel('Wait Time (minutes)');
title('Individual Vehicle Wait Times');
grid on;
hold off;

subplot(2, 1, 2);
% Simple histogram using plot
wait_times_nonzero = wait_times(wait_times > 0);
if length(wait_times_nonzero) == 0
    plot(0, 0, 'ro', 'MarkerSize', 10);
    text(0.5, 0.5, 'No vehicles waited', 'HorizontalAlignment', 'center');
    xlabel('Wait Time (minutes)');
    ylabel('Frequency');
    title('Wait Time Distribution (No vehicles waited)');
elseif length(unique(wait_times_nonzero)) == 1
    unique_wait = unique(wait_times_nonzero);
    count = length(wait_times_nonzero);
    plot([unique_wait unique_wait], [0 count], 'b-', 'LineWidth', 8);
    xlabel('Wait Time (minutes)');
    ylabel('Frequency');
    title('Wait Time Distribution');
else
    % Create histogram manually
    min_wait = min(wait_times_nonzero);
    max_wait = max(wait_times_nonzero);
    num_bins = min(10, length(unique(wait_times_nonzero)));
    bin_edges = linspace(min_wait, max_wait, num_bins + 1);
    bin_counts = zeros(1, num_bins);
    bin_centers = zeros(1, num_bins);
    
    for i = 1:num_bins
        bin_centers(i) = (bin_edges(i) + bin_edges(i+1)) / 2;
        if i == num_bins
            bin_counts(i) = sum(wait_times_nonzero >= bin_edges(i) & wait_times_nonzero <= bin_edges(i+1));
        else
            bin_counts(i) = sum(wait_times_nonzero >= bin_edges(i) & wait_times_nonzero < bin_edges(i+1));
        end
    end
    
    hold on;
    for i = 1:num_bins
        if bin_counts(i) > 0
            plot([bin_centers(i) bin_centers(i)], [0 bin_counts(i)], 'b-', 'LineWidth', 8);
        end
    end
    hold off;
    xlabel('Wait Time (minutes)');
    ylabel('Frequency');
    title('Wait Time Distribution');
end
grid on;

% ========== GRAPH 3: Pump Utilization & Assignments ==========
figure(3);
clf;
subplot(2, 1, 1);
hold on;
for i = 1:4
    plot([i i], [0 pump_utilization(i)], 'b-', 'LineWidth', 10);
    if pump_utilization(i) > 0
        text(i, pump_utilization(i) + 2, sprintf('%.1f%%', pump_utilization(i)), ...
             'HorizontalAlignment', 'center');
    end
end
hold off;
xlabel('Pump Number');
ylabel('Utilization (%)');
title('Pump Utilization');
grid on;
axis([0.5 4.5 0 max(pump_utilization)*1.2]);

subplot(2, 1, 2);
pump_counts = [sum(pump_assignments == 1), sum(pump_assignments == 2), ...
               sum(pump_assignments == 3), sum(pump_assignments == 4)];
hold on;
for i = 1:4
    plot([i i], [0 pump_counts(i)], 'g-', 'LineWidth', 10);
end
hold off;
xlabel('Pump Number');
ylabel('Number of Vehicles Served');
title('Vehicle Distribution by Pump');
grid on;
axis([0.5 4.5 0 max(pump_counts)*1.2]);

% ========== GRAPH 4: Service Time Analysis ==========
figure(4);
clf;
subplot(2, 1, 1);
plot(vehicles, service_times, 'mo-', 'LineWidth', 2, 'MarkerSize', 6);
xlabel('Vehicle Number');
ylabel('Service Time (minutes)');
title('Service Time per Vehicle');
grid on;

subplot(2, 1, 2);
% Simple histogram for service times
min_service = min(service_times);
max_service = max(service_times);
num_bins = min(10, length(unique(service_times)));
bin_edges = linspace(min_service, max_service, num_bins + 1);
bin_counts = zeros(1, num_bins);
bin_centers = zeros(1, num_bins);

for i = 1:num_bins
    bin_centers(i) = (bin_edges(i) + bin_edges(i+1)) / 2;
    if i == num_bins
        bin_counts(i) = sum(service_times >= bin_edges(i) & service_times <= bin_edges(i+1));
    else
        bin_counts(i) = sum(service_times >= bin_edges(i) & service_times < bin_edges(i+1));
    end
end

hold on;
for i = 1:num_bins
    if bin_counts(i) > 0
        plot([bin_centers(i) bin_centers(i)], [0 bin_counts(i)], 'b-', 'LineWidth', 8);
    end
end
hold off;
xlabel('Service Time (minutes)');
ylabel('Frequency');
title('Service Time Distribution');
grid on;

% ========== GRAPH 5: Fuel Analysis ==========
figure(5);
clf;
subplot(2, 2, 1);
% Simple bar chart for fuel types
petrol_counts = [ron95_count, ron97_count, diesel_count];
total_count = sum(petrol_counts);

hold on;
for i = 1:3
    if petrol_counts(i) > 0
        plot([i i], [0 petrol_counts(i)], 'b-', 'LineWidth', 12);
    end
end
hold off;
set(gca, 'XTick', 1:3);
% Fixed: Use string array instead of cell array
set(gca, 'XTickLabel', 'RON95|RON97|Diesel');
ylabel('Number of Vehicles');
title('Fuel Type Distribution');
grid on;
axis([0.5 3.5 0 max(petrol_counts)*1.3]);

% Add percentage labels
petrol_labels = {'RON95', 'RON97', 'Diesel'};
for i = 1:3
    if petrol_counts(i) > 0
        text(i, petrol_counts(i) + max(petrol_counts)*0.05, ...
             sprintf('%s\n%d (%.1f%%)', petrol_labels{i}, ...
             petrol_counts(i), 100*petrol_counts(i)/total_count), ...
             'HorizontalAlignment', 'center');
    end
end

subplot(2, 2, 2);
plot(vehicles, quantities, 'co-', 'LineWidth', 2, 'MarkerSize', 6);
xlabel('Vehicle Number');
ylabel('Fuel Quantity (L)');
title('Fuel Quantity per Vehicle');
grid on;

subplot(2, 2, 3);
plot(vehicles, costs, 'ko-', 'LineWidth', 2, 'MarkerSize', 6);
xlabel('Vehicle Number');
ylabel('Total Cost (RM)');
title('Cost per Vehicle');
grid on;

subplot(2, 2, 4);
% Simplified quantity distribution - just show range
min_qty = min(quantities);
max_qty = max(quantities);
avg_qty = mean(quantities);
plot([1 2 3], [min_qty avg_qty max_qty], 'bo-', 'LineWidth', 3, 'MarkerSize', 8);
set(gca, 'XTick', [1 2 3]);
% Fixed: Use string with pipe delimiter
set(gca, 'XTickLabel', 'Min|Avg|Max');
ylabel('Fuel Quantity (L)');
title('Quantity Statistics');
grid on;
for i = 1:3
    vals = [min_qty avg_qty max_qty];
    text(i, vals(i) + 1, sprintf('%.1f L', vals(i)), 'HorizontalAlignment', 'center');
end

% ========== GRAPH 6: Arrival Pattern Analysis ==========
figure(6);
clf;
subplot(2, 1, 1);
if n > 1
    % Use only inter-arrivals from vehicle 2 onwards (since first vehicle has inter_arrival = 0)
    inter_arrivals_actual = inter_arrivals(2:end);
    vehicle_numbers = 2:n;
    
    plot(vehicle_numbers, inter_arrivals_actual, 'go-', 'LineWidth', 2, 'MarkerSize', 6);
    xlabel('Vehicle Number');
    ylabel('Inter-arrival Time (minutes)');
    title('Inter-arrival Time Pattern');
    grid on;
else
    text(0.5, 0.5, 'Need at least 2 vehicles for inter-arrival analysis', ...
         'HorizontalAlignment', 'center');
    axis([0 1 0 1]);
    title('Inter-arrival Time Pattern');
end

subplot(2, 1, 2);
if n > 1
    % Calculate statistics for inter-arrivals (excluding first vehicle)
    inter_arrivals_actual = inter_arrivals(2:end);
    min_inter = min(inter_arrivals_actual);
    max_inter = max(inter_arrivals_actual);
    avg_inter = mean(inter_arrivals_actual);
    
    plot([1 2 3], [min_inter avg_inter max_inter], 'bo-', 'LineWidth', 3, 'MarkerSize', 8);
    set(gca, 'XTick', [1 2 3]);
    % Fixed: Use string with pipe delimiter
    set(gca, 'XTickLabel', 'Min|Avg|Max');
    ylabel('Inter-arrival Time (minutes)');
    title('Inter-arrival Time Statistics');
    grid on;
    
    % Add value labels
    text(1, min_inter + 0.5, sprintf('%.1f', min_inter), 'HorizontalAlignment', 'center');
    text(2, avg_inter + 0.5, sprintf('%.1f', avg_inter), 'HorizontalAlignment', 'center');
    text(3, max_inter + 0.5, sprintf('%.1f', max_inter), 'HorizontalAlignment', 'center');
    
    max_val = max([min_inter, avg_inter, max_inter]);
    if max_val > 0
        axis([0.5 3.5 0 max_val*1.3]);
    else
        axis([0.5 3.5 0 1]);
    end
else
    text(0.5, 0.5, 'Need at least 2 vehicles for statistics', ...
         'HorizontalAlignment', 'center');
    axis([0 1 0 1]);
    title('Inter-arrival Time Statistics');
end

% ========== GRAPH 7: Lane Usage Analysis ==========
figure(7);
clf;
lane_assignments = results(:, 3);
lane1_count = sum(lane_assignments == 1);
lane2_count = sum(lane_assignments == 2);

subplot(2, 1, 1);
hold on;
plot([1 1], [0 lane1_count], 'b-', 'LineWidth', 15);
plot([2 2], [0 lane2_count], 'b-', 'LineWidth', 15);

% Add value labels
text(1, lane1_count + max([lane1_count, lane2_count])*0.05, num2str(lane1_count), 'HorizontalAlignment', 'center');
text(2, lane2_count + max([lane1_count, lane2_count])*0.05, num2str(lane2_count), 'HorizontalAlignment', 'center');

hold off;
set(gca, 'XTick', [1, 2]);
% Fixed: Use string with pipe delimiter
set(gca, 'XTickLabel', 'Lane 1|Lane 2');
ylabel('Number of Vehicles');
title('Lane Usage Distribution');
grid on;
max_count = max([lane1_count, lane2_count]);
if max_count > 0
    axis([0.5 2.5 0 max_count*1.2]);
else
    axis([0.5 2.5 0 1]);
end

subplot(2, 1, 2);
% Calculate average wait times by lane
lane1_vehicles = (lane_assignments == 1);
lane2_vehicles = (lane_assignments == 2);

if sum(lane1_vehicles) > 0
    lane1_wait = mean(wait_times(lane1_vehicles));
else
    lane1_wait = 0;
end

if sum(lane2_vehicles) > 0
    lane2_wait = mean(wait_times(lane2_vehicles));
else
    lane2_wait = 0;
end

hold on;
plot([1 1], [0 lane1_wait], 'r-', 'LineWidth', 15);
plot([2 2], [0 lane2_wait], 'r-', 'LineWidth', 15);

% Add value labels
max_wait = max([lane1_wait, lane2_wait]);
text(1, lane1_wait + max_wait*0.05, sprintf('%.2f', lane1_wait), 'HorizontalAlignment', 'center');
text(2, lane2_wait + max_wait*0.05, sprintf('%.2f', lane2_wait), 'HorizontalAlignment', 'center');

hold off;
set(gca, 'XTick', [1, 2]);
% Fixed: Use string with pipe delimiter
set(gca, 'XTickLabel', 'Lane 1|Lane 2');
ylabel('Average Wait Time (minutes)');
title('Average Wait Time by Lane');
grid on;
if max_wait > 0
    axis([0.5 2.5 0 max_wait*1.2]);
else
    axis([0.5 2.5 0 1]);
end

% ========== GRAPH 8: System Performance Dashboard ==========
figure(8);
clf;

% Calculate key metrics
avg_wait_time = mean(wait_times);
avg_system_time = mean(service_end_times - arrival_times);
prob_wait = sum(wait_times > 0) / n;
total_revenue = sum(costs);

subplot(2, 3, 1);
plot([1 1], [0 avg_wait_time], 'r-', 'LineWidth', 20);
ylabel('Minutes');
title('Avg Wait Time');
if avg_wait_time > 0
    text(1, avg_wait_time/2, sprintf('%.2f', avg_wait_time), 'HorizontalAlignment', 'center', 'Color', 'white', 'FontWeight', 'bold');
    axis([0.5 1.5 0 avg_wait_time*1.2]);
else
    text(1, 0.5, '0.00', 'HorizontalAlignment', 'center');
    axis([0.5 1.5 0 1]);
end
set(gca, 'XTick', []);

subplot(2, 3, 2);
plot([1 1], [0 avg_system_time], 'g-', 'LineWidth', 20);
ylabel('Minutes');
title('Avg System Time');
text(1, avg_system_time/2, sprintf('%.2f', avg_system_time), 'HorizontalAlignment', 'center', 'Color', 'white', 'FontWeight', 'bold');
set(gca, 'XTick', []);
axis([0.5 1.5 0 avg_system_time*1.2]);

subplot(2, 3, 3);
plot([1 1], [0 prob_wait * 100], 'b-', 'LineWidth', 20);
ylabel('Percentage');
title('Wait Probability');
if prob_wait > 0
    text(1, prob_wait*50, sprintf('%.1f%%', prob_wait*100), 'HorizontalAlignment', 'center', 'Color', 'white', 'FontWeight', 'bold');
    axis([0.5 1.5 0 (prob_wait*100)*1.2]);
else
    text(1, 50, '0.0%', 'HorizontalAlignment', 'center');
    axis([0.5 1.5 0 100]);
end
set(gca, 'XTick', []);

subplot(2, 3, 4);
hold on;
for i = 1:4
    plot([i i], [0 pump_utilization(i)], 'b-', 'LineWidth', 8);
    if pump_utilization(i) > 1
        text(i, pump_utilization(i) + 1, sprintf('%.1f%%', pump_utilization(i)), 'HorizontalAlignment', 'center', 'FontSize', 8);
    end
end
hold off;
ylabel('Utilization (%)');
title('Pump Usage');
set(gca, 'XTick', 1:4);
% Fixed: Use string with pipe delimiter
set(gca, 'XTickLabel', 'P1|P2|P3|P4');
grid on;
max_util = max(pump_utilization);
if max_util > 0
    axis([0.5 4.5 0 max_util*1.2]);
else
    axis([0.5 4.5 0 10]);
end

subplot(2, 3, 5);
plot([1 1], [0 total_revenue], 'y-', 'LineWidth', 20);
ylabel('RM');
title('Total Revenue');
text(1, total_revenue/2, sprintf('%.0f', total_revenue), 'HorizontalAlignment', 'center', 'Color', 'black', 'FontWeight', 'bold');
set(gca, 'XTick', []);
axis([0.5 1.5 0 total_revenue*1.2]);

subplot(2, 3, 6);
cumulative_arrivals = 1:n;  % Simple cumulative count
plot(arrival_times, cumulative_arrivals, 'b-', 'LineWidth', 2);
xlabel('Time (minutes)');
ylabel('Cumulative Arrivals');
title('Arrival Pattern');
grid on;

% ========== PERFORMANCE SUMMARY ==========
fprintf('\n=== SIMULATION COMPLETE ===\n');
fprintf('8 comprehensive graphs generated:\n');
fprintf('Figure 1: Complete Vehicle Timeline\n');
fprintf('Figure 2: Waiting Time Analysis\n');
fprintf('Figure 3: Pump Utilization & Assignments\n');
fprintf('Figure 4: Service Time Analysis\n');
fprintf('Figure 5: Fuel Analysis (4 subplots)\n');
fprintf('Figure 6: Arrival Pattern Analysis\n');
fprintf('Figure 7: Lane Usage Analysis\n');
fprintf('Figure 8: System Performance Dashboard\n');

fprintf('\n=== KEY METRICS ===\n');
fprintf('Average wait time: %.2f minutes\n', avg_wait_time);
fprintf('Average system time: %.2f minutes\n', avg_system_time);
fprintf('Wait probability: %.1f%%\n', prob_wait * 100);
fprintf('Total revenue: RM %.2f\n', total_revenue);
fprintf('Peak pump utilization: %.1f%%\n', max(pump_utilization));

fprintf('\nAll analysis completed successfully!\n');