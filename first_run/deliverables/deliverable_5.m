function results = deliverable_5(thrust_force, V_wind)
% DELIVERABLE_5 Tower Structural Analysis
%
% Perform structural analysis of wind turbine tower under loading conditions
% from Deliverable 4 (high wind, maximum thrust with power limiting)
%
% Inputs:
%   thrust_force - Thrust force from Deliverable 4 [N]
%   V_wind       - Wind velocity [m/s]
%
% Output:
%   results - Structure containing structural analysis results
%
% Method: Cantilever beam with point load at top + distributed wind load
%
% Author: First Run Prototype
% Date: October 15, 2025

fprintf('\n=== DELIVERABLE 5: Tower Structural Analysis ===\n');

%% Load turbine specifications
addpath('../data');
specs = turbine_specs();

%% Extract tower parameters
H = specs.tower.height;               % Tower height [m]
E = specs.tower.E;                    % Young's modulus [Pa]
sigma_y = specs.tower.yield_strength; % Yield strength [Pa]
rho_steel = specs.tower.density;      % Steel density [kg/m³]
m_RNA = specs.RNA_mass;               % RNA mass [kg]
g = 9.81;                             % Gravity [m/s²]

% Load actual tower geometry arrays from CSV data
z_tower = specs.tower.z;                      % Height stations [m]
D_tower = specs.tower.outer_diameter;         % Outer diameter at each station [m]
t_tower = specs.tower.wall_thickness;         % Wall thickness at each station [m]

fprintf('\n--- Tower Specifications ---\n');
fprintf('  Height: %.1f m\n', H);
fprintf('  Base diameter: %.2f m\n', D_tower(1));
fprintf('  Top diameter: %.2f m\n', D_tower(end));
fprintf('  Wall thickness: %.1f - %.1f mm (variable)\n', min(t_tower) * 1000, max(t_tower) * 1000);
fprintf('  Material: %s (σ_y = %.0f MPa)\n', specs.tower.material, sigma_y / 1e6);

%% Loading conditions
F_thrust = thrust_force;  % Thrust force at top [N]
W_RNA = m_RNA * g;        % RNA weight [N]

fprintf('\n--- Loading Conditions ---\n');
fprintf('  Wind velocity: %.2f m/s\n', V_wind);
fprintf('  Rotor thrust: %.1f kN\n', F_thrust / 1e3);
fprintf('  RNA weight: %.1f kN\n', W_RNA / 1e3);

%% Discretize tower along height for analysis
n_stations = 50;
z = linspace(0, H, n_stations)';  % Height from base [m]

% Interpolate tower geometry from CSV data to analysis stations
D = interp1(z_tower, D_tower, z, 'pchip');  % Outer diameter at each station [m]
t = interp1(z_tower, t_tower, z, 'pchip');  % Wall thickness at each station [m]
D_inner = D - 2*t;                           % Inner diameter [m]

% Second moment of area at each height (circular tube)
I = (pi / 64) * (D.^4 - D_inner.^4);

% Distance from neutral axis to outer fiber
c = D / 2;

%% Calculate wind speed profile on tower (with atmospheric boundary layer)
% Apply same power law wind shear model used in BEM analysis
z_ref = specs.hub_height;         % Reference height [m]
alpha = specs.shear_exponent;     % Shear exponent (0.14 for open terrain)
V_tower = V_wind * (z / z_ref).^alpha;  % Wind speed at each tower station [m/s]

%% Calculate distributed wind drag load on tower
% q(z) = 0.5 * rho * Cd * D(z) * V(z)^2  [N/m]
rho = specs.air_density;          % Air density [kg/m³]
Cd_tower = specs.tower.Cd;        % Drag coefficient for circular cylinder
q = 0.5 * rho * Cd_tower * D .* V_tower.^2;  % Distributed drag load [N/m]

fprintf('\n--- Tower Wind Loading ---\n');
fprintf('  Wind shear exponent: α = %.2f\n', alpha);
fprintf('  Drag coefficient: Cd = %.2f\n', Cd_tower);
fprintf('  Wind at base (z=%.1f m): %.2f m/s\n', z(1), V_tower(1));
fprintf('  Wind at top (z=%.1f m): %.2f m/s\n', z(end), V_tower(end));
fprintf('  Max distributed load: %.2f N/m (at top)\n', max(q));

%% Calculate bending moment distribution
% M(z) = M_thrust(z) + M_drag(z)
%
% Point load contribution (rotor thrust at top):
%   M_thrust(z) = F_thrust * (H - z)
%
% Distributed load contribution (tower drag):
%   M_drag(z) = ∫[z to H] q(z') * (z' - z) dz'
%
% Total moment combines both effects

% Point load moment from thrust
M_thrust = F_thrust * (H - z);

% Distributed load moment from tower drag (numerical integration)
M_drag = zeros(size(z));
for i = 1:n_stations
    % For each station, integrate distributed load from this point to top
    % M_drag(z_i) = ∫[z_i to H] q(z') * (z' - z_i) dz'
    z_above = z(i:end);           % Heights from current point to top
    q_above = q(i:end);           % Distributed load above current point
    moment_arm = z_above - z(i);  % Moment arm for each element

    % Trapezoidal integration
    integrand = q_above .* moment_arm;

    % Handle edge cases: need at least 2 points for trapz
    if length(z_above) > 1
        M_drag(i) = trapz(z_above, integrand);
    else
        M_drag(i) = 0;  % At top, no load above
    end
end

% Total bending moment
M = M_thrust + M_drag;

%% Calculate bending stress
% sigma = M * c / I
stress_max = M .* c ./ I;  % Maximum bending stress at outer fiber [Pa]

% Find maximum stress location
[stress_max_value, idx_max] = max(stress_max);
z_max_stress = z(idx_max);

%% Calculate factor of safety
factor_of_safety = sigma_y / stress_max_value;

%% Calculate deflection using moment-area method
% For cantilever with point load at tip:
% delta(z) = (F * (3*L*z^2 - z^3)) / (6*E*I)  for constant EI
% For variable I, use numerical integration

% Curvature: kappa = M / (E*I)
kappa = M ./ (E * I);

% Slope at each point (integrate curvature from top down)
theta = zeros(size(z));
for i = 1:(n_stations-1)
    % Trapezoidal integration from top (z=H) to current point
    z_int = z(i:end);
    kappa_int = kappa(i:end);
    theta(i) = trapz(z_int, kappa_int);
end

% Deflection (integrate slope from base up)
deflection = zeros(size(z));
for i = 2:n_stations
    z_int = z(1:i);
    theta_int = theta(1:i);
    deflection(i) = trapz(z_int, theta_int);
end

deflection_tip = deflection(end);  % Tip deflection [m]

%% Fatigue Analysis (Dynamic - Miner's Rule)
% Tower experiences cyclic loading over 20-year design life
% Using S-N curve approach with cumulative damage (Miner's Rule)

fprintf('\n--- FATIGUE ANALYSIS (Miner''s Rule) ---\n');

% Extract fatigue parameters
m = specs.tower.fatigue_m;            % S-N curve slope
logC = specs.tower.fatigue_logC;      % S-N curve intercept log10(C)
design_life = specs.tower.design_life;  % Design lifetime [years]
capacity_factor = specs.tower.capacity_factor;  % Capacity factor [-]
Kt = specs.tower.Kt;                  % Stress concentration factor
stress_amp_frac = specs.tower.stress_amplitude_fraction;  % Stress amplitude fraction

fprintf('Fatigue Parameters:\n');
fprintf('  S-N Curve: DNV Class D (m=%.1f, log10(C)=%.2f)\n', m, logC);
fprintf('  Design life: %d years\n', design_life);
fprintf('  Capacity factor: %.0f%%\n', capacity_factor * 100);
fprintf('  Stress concentration factor: %.1f\n', Kt);
fprintf('  Stress amplitude fraction: %.0f%% of mean stress\n', stress_amp_frac * 100);

% Calculate fatigue stress at critical location (maximum stress location)
% Tower experiences:
%   - Mean stress: sigma_mean (from constant thrust/drag loading)
%   - Stress amplitude: sigma_amplitude (from cyclic blade passing, wake, turbulence)
% S-N curves apply to stress AMPLITUDE, not mean stress
sigma_mean = stress_max_value;  % Mean bending stress [Pa]
sigma_amplitude = Kt * stress_amp_frac * sigma_mean;  % Cyclic stress amplitude [Pa]

fprintf('\nFatigue Stress:\n');
fprintf('  Location: z = %.2f m (max stress location)\n', z_max_stress);
fprintf('  Mean stress (constant): %.2f MPa\n', sigma_mean / 1e6);
fprintf('  Stress amplitude (cyclic): %.2f MPa\n', sigma_amplitude / 1e6);

% Calculate number of operating cycles over design life
% Tower fatigue is primarily driven by blade passing frequency (3P for 3-bladed rotor)
% Each blade passing creates wake effects and pressure pulses on tower
% Use representative rotor speed (mid-range)
rpm_representative = (specs.rotor_speed_min + specs.rotor_speed_max) / 2;  % [rpm]
omega_rep = rpm_representative * 2*pi/60;  % [rad/s]
num_blades = specs.num_blades;  % Number of blades (3)

% Operating hours
hours_per_year = 365.25 * 24;  % [hours/year]
total_hours = design_life * hours_per_year * capacity_factor;  % [hours]

% Cycles at 3P frequency (3 stress cycles per rotor revolution for 3 blades)
cycles_per_hour = rpm_representative * 60 * num_blades;  % [cycles/hour]
n_cycles = cycles_per_hour * total_hours;   % Total cycles over lifetime

fprintf('\nOperating Cycles:\n');
fprintf('  Representative rotor speed: %.1f rpm\n', rpm_representative);
fprintf('  Blade passing frequency: %.0f×RPM = 3P\n', num_blades);
fprintf('  Operating hours/year: %.0f hr (%.0f%% capacity)\n', ...
    hours_per_year * capacity_factor, capacity_factor * 100);
fprintf('  Total operating hours: %.2e hr (%d years)\n', total_hours, design_life);
fprintf('  Cycles per hour (3P): %.2e\n', cycles_per_hour);
fprintf('  Total stress cycles: %.2e cycles\n', n_cycles);

% S-N curve: Calculate cycles to failure
% N = 10^(logC - m * log10(sigma_amplitude))
% sigma in Pa, but S-N curves typically use MPa, so convert
sigma_amplitude_MPa = sigma_amplitude / 1e6;  % [MPa]
N_failure = 10^(logC - m * log10(sigma_amplitude_MPa));  % [cycles]

fprintf('\nS-N Curve Prediction:\n');
fprintf('  Stress amplitude used: %.2f MPa\n', sigma_amplitude_MPa);
fprintf('  Cycles to failure: %.2e cycles\n', N_failure);

% Miner's Rule: Cumulative damage
% D = n / N
% D < 1.0 means no failure expected
% D = 1.0 means failure predicted
% D > 1.0 means failure exceeded
D = n_cycles / N_failure;

fprintf('\nMiner''s Rule Damage:\n');
fprintf('  Damage ratio: D = n/N = %.4f\n', D);

% Fatigue safety factor
% FS_fatigue = 1 / D
% Industry standard: FS_fatigue > 10 for wind turbines
FS_fatigue = 1 / D;

fprintf('  Fatigue safety factor: FS = %.2f\n', FS_fatigue);

%% Package results
results = struct();
results.tower_height = H;
results.V_wind = V_wind;
results.Thrust = F_thrust;
results.RNA_weight = W_RNA;
results.z = z;
results.D = D;
results.I = I;
results.V_tower = V_tower;
results.q = q;
results.M_thrust = M_thrust;
results.M_drag = M_drag;
results.M = M;
results.stress_max = stress_max;
results.stress_max_value = stress_max_value;
results.stress_max_location = z_max_stress;
results.sigma_y = sigma_y;
results.factor_of_safety = factor_of_safety;
results.deflection = deflection;
results.deflection_tip = deflection_tip;
results.deflection_ratio = deflection_tip / H;

% Fatigue results
results.fatigue_stress_mean = sigma_mean;
results.fatigue_stress_amplitude = sigma_amplitude;
results.fatigue_cycles_total = n_cycles;
results.fatigue_cycles_to_failure = N_failure;
results.fatigue_damage_ratio = D;
results.fatigue_safety_factor = FS_fatigue;
results.design_life_years = design_life;
results.capacity_factor = capacity_factor;
results.stress_amplitude_fraction = stress_amp_frac;

%% Display results
fprintf('\n--- STRUCTURAL ANALYSIS RESULTS ---\n');

% Moment contribution analysis (at base where moment is maximum)
M_thrust_base = M_thrust(1);
M_drag_base = M_drag(1);
M_total_base = M(1);
thrust_contribution = M_thrust_base / M_total_base * 100;
drag_contribution = M_drag_base / M_total_base * 100;

fprintf('\nBending Moment at Tower Base:\n');
fprintf('  From rotor thrust:     %.1f kN·m (%.1f%%)\n', M_thrust_base / 1e3, thrust_contribution);
fprintf('  From tower drag:       %.1f kN·m (%.1f%%)\n', M_drag_base / 1e3, drag_contribution);
fprintf('  Total moment:          %.1f kN·m\n', M_total_base / 1e3);

fprintf('\nMaximum Bending Stress:\n');
fprintf('  Location:              z = %.2f m (%.1f%% of height)\n', ...
    z_max_stress, 100 * z_max_stress / H);
fprintf('  Stress:                %.2f MPa\n', stress_max_value / 1e6);
fprintf('  Yield Strength:        %.2f MPa\n', sigma_y / 1e6);
fprintf('  Factor of Safety:      %.2f\n', factor_of_safety);

fprintf('\nDeflection:\n');
fprintf('  Tower tip deflection:  %.1f mm (%.3f m)\n', deflection_tip * 1000, deflection_tip);
fprintf('  Deflection/Height:     %.4f (%.3f%%)\n', results.deflection_ratio, 100 * results.deflection_ratio);

fprintf('\nFatigue Life:\n');
fprintf('  Damage ratio (D):      %.4f\n', D);
fprintf('  Fatigue safety factor: %.2f\n', FS_fatigue);
fprintf('  Design life:           %d years\n', design_life);

fprintf('\n--- VALIDATION ---\n');

fprintf('\nStatic Analysis:\n');
if factor_of_safety > 1.5
    fprintf('  ✓ Factor of safety > 1.5: PASS (adequate)\n');
elseif factor_of_safety > 1.0
    fprintf('  ⚠ Factor of safety > 1.0 but < 1.5: MARGINAL\n');
else
    fprintf('  ✗ Factor of safety < 1.0: FAIL (yielding predicted)\n');
end
if results.deflection_ratio < 0.01
    fprintf('  ✓ Deflection < 1%% of height: PASS (acceptable)\n');
else
    fprintf('  ⚠ Deflection > 1%% of height: HIGH\n');
end

fprintf('\nFatigue Analysis:\n');
if D < 1.0
    fprintf('  ✓ Damage ratio < 1.0: PASS (no fatigue failure)\n');
else
    fprintf('  ✗ Damage ratio ≥ 1.0: FAIL (fatigue failure predicted)\n');
end
if FS_fatigue > 10
    fprintf('  ✓ Fatigue FS > 10: EXCELLENT (industry standard met)\n');
elseif FS_fatigue > 3
    fprintf('  ✓ Fatigue FS > 3: ADEQUATE\n');
elseif FS_fatigue > 1
    fprintf('  ⚠ Fatigue FS > 1 but < 3: MARGINAL\n');
else
    fprintf('  ✗ Fatigue FS < 1: FAIL (fatigue failure predicted)\n');
end

fprintf('\nDesign Criterion:\n');
if factor_of_safety > 1.5 && FS_fatigue > 10
    fprintf('  ✓ BOTH static and fatigue criteria MET\n');
elseif factor_of_safety > 1.0 && FS_fatigue > 1.0
    fprintf('  ⚠ Static/fatigue acceptable but below ideal\n');
else
    fprintf('  ✗ FAILURE predicted (static or fatigue)\n');
end

fprintf('\n');

end
