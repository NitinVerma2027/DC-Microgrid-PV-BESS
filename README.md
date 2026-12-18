# DC Microgrid with PV and Battery Energy Storage System (BESS)

A MATLAB/Simulink-based design and simulation of a DC microgrid integrating a 10 kW photovoltaic (PV) array and a 5 kWh Battery Energy Storage System (BESS), featuring MPPT-based PV control, bidirectional battery power management, and DC-link voltage regulation.

## Overview

This project focuses on the design and simulation of a PV-battery-based DC microgrid consisting of a photovoltaic array, battery energy storage system, power electronic converters, and a common DC link.

The PV array is connected to a 700 V DC link through a boost converter operating under Maximum Power Point Tracking (MPPT) control. A 5 kWh battery with a nominal voltage of 400 V is interfaced with the DC link through a bidirectional buck-boost converter.

The battery control system supports two operating modes:
- **SOC Control:** Governs battery operation according to its state-of-charge control objective.
- **DC-Link Voltage Control:** Regulates the DC-link voltage by adjusting battery charging or discharging power.

A selector switch allows selection between the two control modes.

## System Specifications

| Parameter | Specification |
|---|---:|
| PV Array Rating | 10 kW |
| PV Nominal Voltage | 450 V |
| DC-Link Reference Voltage | 700 V |
| Battery Capacity | 5 kWh |
| Battery Nominal Voltage | 400 V |
| PV Converter | Boost Converter |
| Battery Converter | Bidirectional Buck-Boost |
| MPPT Algorithm | Perturb and Observe (P&O) |
| Control System | PI Controllers |

## System Architecture

### 1. Photovoltaic Generation and MPPT

The PV array generates DC power according to solar irradiance and temperature conditions. A Perturb and Observe (P&O) MPPT algorithm adjusts the PV operating point to extract power close to the maximum power point.

### 2. Boost Converter

The PV array is connected to the 700 V DC link through a boost converter, which steps up the PV terminal voltage from approximately 450 V to the DC-link reference voltage.

### 3. Battery Energy Storage System

A 400 V, 5 kWh battery is integrated into the DC microgrid to balance generation and load demand. It stores excess energy during charging and supplies power during discharging.

### 4. Bidirectional Buck-Boost Converter

The bidirectional converter enables power transfer in both directions:
- **Discharging:** Transfers energy from the battery to the DC link.
- **Charging:** Transfers energy from the DC link to the battery.

### 5. DC-Link Voltage Regulation

The DC link provides a common 700 V bus connecting the PV system, battery storage, and load. PI-based control regulates battery power exchange to maintain the DC-link voltage when generation or load demand changes.

## Simulation Studies and Results

The system was evaluated under three test cases using MATLAB/Simulink.

### Test Case 1: 20% Load Step Change

A 20% increase in load demand was introduced to evaluate DC-link voltage regulation and battery response.

**Test conditions:**
- Initial load power: 10 kW
- Final load power: 12 kW
- Load change time: 2.0 seconds
- Simulation duration: 4 seconds
- DC-link reference voltage: 700 V

**Results and observations:**
- Before the load step, the DC-link voltage remained at approximately 700 V.
- Following the load increase, the DC-link voltage experienced a transient dip.
- The measured minimum DC-link voltage was **680.52 V**.
- The voltage subsequently recovered to a steady-state value of **699.98 V**.
- The MPPT-controlled PV array continued supplying approximately 10 kW.
- The BESS supplied additional power through discharging to compensate for the increased load demand.
- The system settled at the higher 12 kW load demand without persistent oscillations.

**Simulation Result:**

![Test Case 1 Results](plots/test_case_1_results.png)

### Test Case 2: 10% PV Irradiance Reduction

A step reduction in solar irradiance was introduced to evaluate the microgrid response to variations in PV generation.

**Test conditions:**
- Initial irradiance: 1000 W/m²
- Final irradiance: 900 W/m²
- Irradiance change time: 1.0 second
- DC-link reference voltage: 700 V

**Results and observations:**
- PV generation decreased from **10.19 kW to 9.09 kW**.
- The measured irradiance reduction was 10.73%.
- The BESS increased its discharging power to compensate for the approximately 1.1 kW generation deficit.
- The mean DC-link voltage remained at **699.93 V**.
- The minimum transient DC-link voltage was **689.63 V**.
- The reported voltage regulation error was **0.01%**.

These results demonstrate the role of battery storage in maintaining power balance during variations in solar generation.

**Simulation Result:**

![Test Case 2 Results](plots/test_case_2_results.png)

### Test Case 3: Battery Storage Control

The battery converter was evaluated under direct current-control mode (`bess_mode = 1`) to examine battery current tracking and SOC variation during discharge.

**Test conditions and results:**

| Parameter | Measured Value |
|---|---:|
| Battery Current Command | 12.50 A |
| Measured Steady-State Current | -12.38 A |
| Current Tracking Error | 0.98% |
| Initial SOC | 50.00% |
| Final SOC | 49.89% |
| Total SOC Trajectory | -0.1054% |

**Results and observations:**
- The measured battery current closely tracked the reference current command, with a reported steady-state tracking error of 0.98%.
- The battery SOC decreased from 50.00% to 49.89% over the 4-second simulation.
- The SOC trajectory confirms energy extraction from the battery during constant-current discharge operation.

**Simulation Result:**

![Test Case 3 Results](plots/test_case_3_results.png)

## Simulation Procedure

### Prerequisites

- MATLAB
- Simulink
- Required Simscape Electrical libraries/toolboxes

### Running the Simulation

1. Navigate to the `models` directory.
2. Open the Simulink model:

   `dc_microgrid_model.slx`

3. Navigate to the `scripts` directory.
4. Run `params.m` to initialize the system parameters.
5. Execute the required test-case script:

| Script | Simulation |
|---|---|
| `run_test_case_1.m` | 20% load step change |
| `run_test_case_2.m` | 10% PV irradiance reduction |
| `run_test_case_3.m` | Battery current-control and SOC response |

Ensure that the MATLAB working directory and file paths are correctly configured before executing the scripts.

## Repository Structure

```text
DC-Microgrid-PV-BESS/
│
├── README.md
│
├── models/
│   └── dc_microgrid_model.slx
│
├── scripts/
│   ├── params.m
│   ├── run_test_case_1.m
│   ├── run_test_case_2.m
│   └── run_test_case_3.m
│
└── plots/
    ├── test_case_1_results.png
    ├── test_case_2_results.png
    └── test_case_3_results.png
```

*The structure above represents the expected organisation based on the simulation procedure. Include any additional supporting files required to execute the model.*

## Conclusion

The project demonstrates the design and simulation of a PV-battery-based DC microgrid with a 700 V DC link.

The 20% load-step test demonstrated battery support during increased load demand, with the DC-link voltage recovering from a measured minimum of 680.52 V to a steady-state value of 699.98 V.

The 10% irradiance reduction test demonstrated the role of BESS in compensating for reduced PV generation. Despite PV power decreasing from 10.19 kW to 9.09 kW, the mean DC-link voltage remained close to its 700 V reference at 699.93 V.

The battery current-control test demonstrated close tracking of the commanded current, with a reported steady-state error of 0.98%. The battery SOC decreased from 50.00% to 49.89%, consistent with energy extraction during discharge.

Overall, the simulation results demonstrate the operation of integrated PV generation, battery storage, power conversion, and control subsystems under load and irradiance disturbances.

## Tools & Technologies

- MATLAB
- Simulink
- Simscape Electrical
- Power Electronics
- DC Microgrids
- Solar Photovoltaic Systems
- Battery Energy Storage Systems
- Perturb and Observe (P&O) MPPT
- PI Control
- Bidirectional DC-DC Conversion

## References

1. MathWorks, [Simulink Documentation](https://www.mathworks.com/help/simulink/).
2. MathWorks, [Simscape Electrical Documentation](https://www.mathworks.com/help/sps/).
3. G. M. Masters, *Renewable and Efficient Electric Power Systems*, 2nd Edition, Wiley.

---

**Project:** Term Project – 2  
**Course:** Selected Topics in Distributed Generation (EEL7640)  
**Author:** Nitin Verma
