% DG-Project-2 / scripts / params.m
% Initialization Script for 10 kW DC Microgrid Simulation

clear; clc;

%% 1. Grid & Operating Parameters
V_dc_ref = 700;          % Nominal DC Link Voltage [V]
P_load_nom = 10000;       % Nominal Load Power [W]
R_load_nom = (V_dc_ref^2) / P_load_nom; % Nominal Load Resistance [Ohms] (49 Ohms)

%% 2. PV System Parameters (Boost Stage)
P_pv_nom = 10000;        % Peak PV Power [W]
V_pv_nom = 450;          % PV Terminal Voltage at MPPT [V]
f_sw_pv = 10000;         % Switching Frequency [Hz]

% Duty Ratio Calculation
D_pv = 1 - (V_pv_nom / V_dc_ref); % approx 0.3571

% Boost Inductor Sizing (15% Ripple Peak-to-Peak)
I_pv_max = P_pv_nom / V_pv_nom;  % 22.22 A
delta_I_pv = 0.15 * I_pv_max;    % 3.33 A ripple
L_boost = (V_pv_nom * D_pv) / (delta_I_pv * f_sw_pv); % ~4.8 mH

% Input Capacitor (PV Terminal Capacitor)
C_pv = 470e-6;           % 470 uF

%% 3. Battery Energy Storage System (Bidirectional Buck-Boost Stage)
V_bat_nom = 400;         % Battery Nominal Voltage [V]
E_bat_kwh = 5;           % Battery Energy Rating [kWh]
Cap_Ah = (E_bat_kwh * 1000) / V_bat_nom; % 12.5 Ah Capacity
f_sw_bat = 10000;        % Switching Frequency [Hz]

% Bidirectional Converter Inductor Sizing (20% Ripple)
I_bat_max = P_pv_nom / V_bat_nom; % 25 A max charge/discharge
delta_I_bat = 0.20 * I_bat_max;   % 5.0 A
D_buck = V_bat_nom / V_dc_ref;    % 0.5714
L_bat = (V_dc_ref - V_bat_nom) * D_buck / (delta_I_bat * f_sw_bat); % ~3.43 mH

%% 4. DC Link Capacitance
% Sized to maintain voltage dip < 2% during a 2 kW load step
C_dc = 2200e-6;          % 2200 uF / 1000V rated

%% 5. PI Controller Tuning Parameters
% DC Link Voltage Controller (Outer Loop)
Kp_v_dc = 0.2;
Ki_v_dc = 5;
I_bat_ref_cmd = 0;
% Battery Current Controller (Inner Loop)
Kp_i_bat = 0.1;
Ki_i_bat = 10;

% PV MPPT P&O Parameters
delta_V_mppt = 1.0;      % Voltage step size [V]
sample_time_mppt = 0.005;% Execution period [s] (200 Hz)

disp('All parameters loaded successfully into workspace.');