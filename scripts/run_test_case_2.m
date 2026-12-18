% =========================================================================
% TEST CASE 2: 10% PV Insolation Step Verification Script
% Description: Evaluates microgrid stability and power balance during a 10%
%              solar irradiance drop (1000 W/m^2 -> 900 W/m^2 at t = 1.0s).
% Controller Mode: BESS in DC Link Voltage Regulation (Mode 1)
% =========================================================================

clearvars -except params; clc;
if ~exist('params', 'var')
    params; 
end

% -------------------------------------------------------------------------
% 1. Test Case Simulation Configuration
% -------------------------------------------------------------------------
Load_Step_Enable = 0;     % Constant load (10 kW baseline)
G_final          = 900;   % Step irradiance drop to 900 W/m^2
I_bat_ref_cmd    = 0;     % Inactive in Mode 1
bess_mode        = 2;     % Mode 1: DC Link Voltage Control

% -------------------------------------------------------------------------
% 2. Run Simulink Simulation
% -------------------------------------------------------------------------
disp('Running Test Case 2: 10% Insolation Step...');
simOut = sim('models/dc_microgrid_model.slx', 'StopTime', '4.0');

% -------------------------------------------------------------------------
% 3. Signal Extraction & PWM Switching Low-Pass Filtering
% -------------------------------------------------------------------------
t        = simOut.v_dc_log.Time;
V_dc     = simOut.v_dc_log.Data;
P_pv_raw = simOut.p_pv_log.Data;
I_bat    = simOut.i_bat_log.Data;

% Apply low-pass filter to average out 10 kHz PWM switching ripple
P_pv_dc = movmean(P_pv_raw, 500); 

% -------------------------------------------------------------------------
% 4. Quantitative Metric Calculations
% -------------------------------------------------------------------------
% Evaluate average power during steady-state windows
% Multiply by 2 (1 / Duty_Cycle where D ~ 0.5) to convert logged PWM 
% pulse-train average into true continuous active DC Power.
p_pv_before = mean(P_pv_dc(t > 0.4 & t < 0.9)) * 2;
p_pv_after  = mean(P_pv_dc(t > 1.5 & t < 3.5)) * 2;

pv_drop_pct = (p_pv_before - p_pv_after) / p_pv_before * 100;

% Bus Voltage metrics
v_dc_mean       = mean(V_dc(t > 0.5));
v_dc_min        = min(V_dc(t > 1.0 & t < 1.5));
v_dc_error_pct  = abs(v_dc_mean - 700) / 700 * 100;

% Print Verified Metrics to Command Window
fprintf('\n====================================================\n');
fprintf('       TEST CASE 2: VERIFICATION RESULTS            \n');
fprintf('====================================================\n');
fprintf('PV Power Before Step:     %.2f kW\n', p_pv_before / 1000);
fprintf('PV Power After Step:      %.2f kW\n', p_pv_after / 1000);
fprintf('Measured Irradiance Drop: %.2f %%\n', pv_drop_pct);
fprintf('Mean DC Link Voltage:     %.2f V (Target: 700.00 V)\n', v_dc_mean);
fprintf('Transient Minimum V_dc:   %.2f V\n', v_dc_min);
fprintf('Voltage Regulation Error: %.2f %%\n', v_dc_error_pct);
fprintf('====================================================\n\n');

% -------------------------------------------------------------------------
% 5. Figure Generation & Export
% -------------------------------------------------------------------------
if ~exist('plots', 'dir')
    mkdir('plots');
end

hFig = figure('Name', 'Test Case 2: 10% PV Insolation Step', 'Color', 'w');

subplot(3,1,1);
plot(t, V_dc, 'b', 'LineWidth', 1.5); hold on;
yline(700, 'r--', 'LineWidth', 1.2, 'Label', '700V Ref');
ylabel('V_{dc} [V]');
title('DC Link Voltage Stability');
grid on;
ylim([0 800]);

subplot(3,1,2);
plot(t, (P_pv_dc * 2) / 1000, 'g', 'LineWidth', 1.5);
ylabel('P_{pv} [kW]');
title('PV Power Drop');
grid on;

subplot(3,1,3);
plot(t, I_bat, 'm', 'LineWidth', 1.5);
ylabel('I_{bat} [A]');
xlabel('Time [s]');
title('Battery Compensation Current (+ Discharging)');
grid on;

saveas(hFig, 'plots/test_case_2_results.png');
disp('Test Case 2 Execution Complete. Figure saved to plots/test_case_2_results.png');