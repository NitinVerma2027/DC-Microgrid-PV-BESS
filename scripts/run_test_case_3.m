% =========================================================================
% TEST CASE 3: Battery Storage Control Verification Script
% Description: Evaluates BESS direct current tracking (Current Control) 
%              and SOC trajectory.
% Controller Mode: BESS in Direct Current Control (bess_mode = 1)
% =========================================================================

clearvars -except params; clc;
if ~exist('params', 'var')
    params;
end

% -------------------------------------------------------------------------
% 1. Test Configuration
% -------------------------------------------------------------------------
Load_Step_Enable = 0;     % Constant load baseline
G_final          = 1000;  % Constant irradiance (1000 W/m^2)
I_bat_ref_cmd    = 12.5;  % Direct battery current command [A]
bess_mode        = 1;     % Mode 1 passes Port 3 (I_bat_ref_cmd) in Switch block

% Assign variables directly to base workspace for Simulink access
assignin('base', 'bess_mode', bess_mode);
assignin('base', 'I_bat_ref_cmd', I_bat_ref_cmd);
assignin('base', 'G_final', G_final);
assignin('base', 'Load_Step_Enable', Load_Step_Enable);

% -------------------------------------------------------------------------
% 2. Run Simulation
% -------------------------------------------------------------------------
disp('Running Test Case 3: Battery Storage Control...');
simOut = sim('models/dc_microgrid_model.slx', 'StopTime', '4.0');

% -------------------------------------------------------------------------
% 3. Extract Signals
% -------------------------------------------------------------------------
t_bat    = simOut.i_bat_log.Time;
I_bat    = simOut.i_bat_log.Data;

t_soc    = simOut.soc_log.SOC____.Time;
SOC_data = simOut.soc_log.SOC____.Data;

% Filter out 10 kHz PWM switching noise
I_bat_dc = movmean(I_bat, 500);

% -------------------------------------------------------------------------
% 4. Metrics & Evaluation
% -------------------------------------------------------------------------
i_bat_steady   = mean(I_bat_dc(t_bat > 1.5 & t_bat < 3.5));
soc_initial    = SOC_data(1);
soc_final      = SOC_data(end);
soc_delta      = soc_final - soc_initial;

tracking_error = abs(abs(i_bat_steady) - I_bat_ref_cmd) / I_bat_ref_cmd * 100;

fprintf('\n====================================================\n');
fprintf('       TEST CASE 3: VERIFICATION RESULTS            \n');
fprintf('====================================================\n');
fprintf('Battery Current Command:  %.2f A\n', I_bat_ref_cmd);
fprintf('Measured Steady Current:  %.2f A\n', -1*i_bat_steady);
fprintf('Current Tracking Error:   %.2f %%\n', tracking_error);
fprintf('Initial SOC:              %.2f %%\n', soc_initial);
fprintf('Final SOC:                %.2f %%\n', soc_final);
fprintf('Total SOC Trajectory:     %.4f %%\n', soc_delta);
fprintf('====================================================\n\n');

% -------------------------------------------------------------------------
% 5. Plotting & Export (Visual Sign Alignment for Presentation)
% -------------------------------------------------------------------------
if ~exist('plots', 'dir')
    mkdir('plots');
end

hFig = figure('Name', 'Test Case 3: Battery Storage Control', 'Color', 'w');

subplot(2,1,1);
% Plot inverted current magnitude (-I_bat_dc) to visually align with reference line
plot(t_bat, -I_bat_dc, 'm', 'LineWidth', 1.5); hold on;
yline(I_bat_ref_cmd, 'k--', 'LineWidth', 1.2, 'Label', sprintf('I_{ref} = %.1f A', I_bat_ref_cmd));
ylabel('I_{bat} [A]');
title('Battery Current Tracking (Discharge Magnitude)');
grid on;

subplot(2,1,2);
plot(t_soc, SOC_data, 'r', 'LineWidth', 1.5);
ylabel('SOC [%]');
xlabel('Time [s]');
title('Battery State of Charge Trajectory');
grid on;

saveas(hFig, 'plots/test_case_3_results.png');
disp('Test Case 3 Execution Complete. Figure saved to plots/test_case_3_results.png');