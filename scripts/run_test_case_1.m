% =========================================================================
% TEST CASE 1: 20% Load Step (10 kW -> 12 kW at t = 2.0s)
% Mode: BESS in DC Link Voltage Control (Mode 1)
% =========================================================================
clearvars -except params; clc;
params; % Load electrical parameters

% Test Configurations
Load_Step_Enable = 1;     % Breaker closes at t = 2.0s
G_final = 1000;           % Irradiance stays 1000 W/m^2
I_bat_ref_cmd = 0;        % Mode 1 active
bess_mode = 2;            % Set Simulink Manual Switch to Mode 1

% Run Simulation
disp('Running Test Case 1: 20% Load Step...');
simOut = sim('models/dc_microgrid_model.slx', 'StopTime', '4.0');

% Extract Logged Data
t = simOut.v_dc_log.Time;
V_dc = simOut.v_dc_log.Data;
P_pv = simOut.p_pv_log.Data;
I_bat = simOut.i_bat_log.Data;
P_load = simOut.p_load_log.Data;

% Verification Metrics
v_dc_dip = min(V_dc(t > 2.0 & t < 2.5));
v_dc_ss = mean(V_dc(t > 3.5));
fprintf('Minimum V_dc during step: %.2f V\n', v_dc_dip);
fprintf('Steady-State V_dc: %.2f V\n', v_dc_ss);

% Plot Performance
figure('Name', 'Test Case 1: 20% Load Step Response', 'Color', 'w');
subplot(4,1,1); plot(t, V_dc, 'b', 'LineWidth', 1.5); hold on; yline(700, 'r--'); ylabel('V_{dc} [V]'); title('DC Link Voltage'); grid on;
subplot(4,1,2); plot(t, P_pv/1000, 'g', 'LineWidth', 1.5); ylabel('P_{pv} [kW]'); title('PV Power'); grid on;
subplot(4,1,3); plot(t, I_bat, 'm', 'LineWidth', 1.5); ylabel('I_{bat} [A]'); title('Battery Current (+ Discharging)'); grid on;
subplot(4,1,4); plot(t, P_load/1000, 'k', 'LineWidth', 1.5); ylabel('P_{load} [kW]'); xlabel('Time [s]'); title('Load Power'); grid on;
saveas(gcf, 'plots/test_case_1_results.png');