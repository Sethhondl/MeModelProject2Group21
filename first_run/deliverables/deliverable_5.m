function results = deliverable_5(thrust_force, V_wind)
% DELIVERABLE_5 Tower Structural Analysis with Mohr's Circle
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
% Method: 
%   - Cantilever beam with point load at top + distributed wind load
%   - Reynolds-dependent drag coefficient (cylinderCD function)
%   - Mohr's circle analysis for principal stresses
%   - von Mises failure criterion
%   - Fatigue analysis using Miner's Rule
%
% Author: First Run Prototype
% Date: October 26, 2025

fprintf('\n=== DELIVERABLE 5: Tower Structural Analysis ===\n');

%% Load turbine specifications
% Get the directory of this script
script_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(script_dir, '..', 'data'));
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

% Section properties at each height (circular tube)
I = (pi / 64) * (D.^4 - D_inner.^4);  % Second moment of area
c = D / 2;                             % Distance from neutral axis to outer fiber
A = (pi / 4) * (D.^2 - D_inner.^2);   % Cross-sectional area
Q = (D.^3 - D_inner.^3) / 12;         % First moment of area (max at neutral axis)

%% Calculate wind speed profile on tower (with atmospheric boundary layer)
z_ref = specs.hub_height;         % Reference height [m]
alpha = specs.shear_exponent;     % Shear exponent (0.14 for open terrain)

% Wind speed profile with small offset to avoid z=0 singularity
% Use z + 0.1m offset to prevent zero wind speed at ground level
z_offset = 0.1;  % Small offset [m] to avoid singularity
V_tower = V_wind * ((z + z_offset) / z_ref).^alpha;  % Wind speed at each tower station [m/s]

%% Calculate Reynolds-dependent drag coefficient for tower
rho = specs.air_density;          % Air density [kg/m³]
mu = specs.dynamic_viscosity;     % Dynamic viscosity [Pa·s]

% Calculate Reynolds number at each tower station
% Re = ρ × V × D / μ
Re_tower = rho * V_tower .* D / mu;

% Calculate drag coefficient at each station using cylinderCD function
Cd_tower = zeros(size(z));
for j = 1:length(z)
    % Ensure Reynolds number is valid (not zero or negative)
    if Re_tower(j) > 100  % Minimum Re for cylinderCD validity
        Cd_tower(j) = cylinderCD(Re_tower(j));
    else
        % For very low Re (near ground), use conservative constant value
        Cd_tower(j) = 1.2;  % Conservative drag coefficient for low Re
    end
end

% Distributed drag load [N/m]
% q(z) = 0.5 × ρ × Cd(z) × D(z) × V(z)²
q = 0.5 * rho * Cd_tower .* D .* V_tower.^2;

fprintf('\n--- Tower Wind Loading ---\n');
fprintf('  Wind shear exponent: α = %.2f\n', alpha);
fprintf('  Reynolds number range: %.2e - %.2e\n', min(Re_tower(Re_tower>0)), max(Re_tower));
fprintf('  Drag coefficient range: Cd = %.3f - %.3f (Re-dependent)\n', min(Cd_tower), max(Cd_tower));
fprintf('  Wind at base (z=%.1f m): %.2f m/s (Cd=%.3f)\n', z(1), V_tower(1), Cd_tower(1));
fprintf('  Wind at top (z=%.1f m): %.2f m/s (Cd=%.3f)\n', z(end), V_tower(end), Cd_tower(end));
fprintf('  Max distributed load: %.2f N/m (at z=%.1f m)\n', max(q), z(find(q == max(q), 1)));

%% Calculate shear force distribution
% V(z) = F_thrust + ∫[z to H] q(z') dz'
V_shear = zeros(size(z));
for i = 1:n_stations
    z_above = z(i:end);
    q_above = q(i:end);
    
    if length(z_above) > 1
        V_shear(i) = F_thrust + trapz(z_above, q_above);
    else
        V_shear(i) = F_thrust;  % At top, only thrust force
    end
end

%% Calculate bending moment distribution
% Point load moment from thrust
M_thrust = F_thrust * (H - z);

% Distributed load moment from tower drag (numerical integration)
M_drag = zeros(size(z));
for i = 1:n_stations
    z_above = z(i:end);
    q_above = q(i:end);
    moment_arm = z_above - z(i);
    integrand = q_above .* moment_arm;
    
    if length(z_above) > 1
        M_drag(i) = trapz(z_above, integrand);
    else
        M_drag(i) = 0;
    end
end

% Total bending moment
M = M_thrust + M_drag;

%% Calculate stress components
% BENDING STRESS (normal stress in axial direction)
sigma_bending = M .* c ./ I;  % [Pa]

% SHEAR STRESS (from transverse shear force)
tau_shear = 2 * V_shear ./ A;  % [Pa]

% Debug: Check stress distribution
fprintf('\n--- Stress Distribution Debug ---\n');
fprintf('  At base (z=%.1f m): M=%.1f kN·m, D=%.2f m, t=%.1f mm, I=%.3e m^4, σ=%.2f MPa\n', ...
    z(1), M(1)/1e3, D(1), t(1)*1000, I(1), sigma_bending(1)/1e6);
idx_quarter = round(length(z)/4);
fprintf('  At z=%.1f m: M=%.1f kN·m, D=%.2f m, t=%.1f mm, I=%.3e m^4, σ=%.2f MPa\n', ...
    z(idx_quarter), M(idx_quarter)/1e3, D(idx_quarter), t(idx_quarter)*1000, I(idx_quarter), sigma_bending(idx_quarter)/1e6);
fprintf('  At top (z=%.1f m): M=%.1f kN·m, D=%.2f m, t=%.1f mm, I=%.3e m^4, σ=%.2f MPa\n', ...
    z(end), M(end)/1e3, D(end), t(end)*1000, I(end), sigma_bending(end)/1e6);

fprintf('\n--- Stress Components ---\n');
fprintf('  Max bending stress: %.2f MPa (at z = %.1f m)\n', max(sigma_bending) / 1e6, z(find(sigma_bending == max(sigma_bending), 1)));
fprintf('  Bending stress at base: %.2f MPa (at z = %.1f m)\n', sigma_bending(1) / 1e6, z(1));
fprintf('  Max shear stress: %.2f MPa (at z = %.1f m)\n', max(tau_shear) / 1e6, z(find(tau_shear == max(tau_shear), 1)));

%% MOHR'S CIRCLE ANALYSIS
sigma_x = sigma_bending;
sigma_y_stress = zeros(size(sigma_x));  % No hoop stress from bending
tau_xy = tau_shear;

% Center of Mohr's circle
sigma_avg = (sigma_x + sigma_y_stress) / 2;

% Radius of Mohr's circle
R_mohr = sqrt(((sigma_x - sigma_y_stress) / 2).^2 + tau_xy.^2);

% Principal stresses
sigma_1 = sigma_avg + R_mohr;  % Maximum principal stress
sigma_2 = sigma_avg - R_mohr;  % Minimum principal stress
sigma_3 = zeros(size(sigma_1)); % Out-of-plane stress (zero for thin-walled)

fprintf('\n--- Mohr''s Circle Analysis ---\n');
[max_sigma_1, idx_principal] = max(sigma_1);
fprintf('  Max principal stress (σ₁): %.2f MPa at z = %.1f m\n', max_sigma_1 / 1e6, z(idx_principal));
fprintf('  Min principal stress (σ₂): %.2f MPa at z = %.1f m\n', sigma_2(idx_principal) / 1e6, z(idx_principal));
fprintf('  Mohr circle radius: %.2f MPa\n', R_mohr(idx_principal) / 1e6);

%% VON MISES FAILURE CRITERION
sigma_vm = sqrt(sigma_1.^2 - sigma_1.*sigma_2 + sigma_2.^2);

% Find location of maximum von Mises stress
[sigma_vm_max, idx_max] = max(sigma_vm);
z_max_stress = z(idx_max);

% Factor of safety based on von Mises criterion
FOS_vm = sigma_y / sigma_vm_max;

fprintf('\n--- von Mises Failure Analysis ---\n');
fprintf('  Max von Mises stress: %.2f MPa\n', sigma_vm_max / 1e6);
fprintf('  Location: z = %.2f m (%.1f%% of height)\n', z_max_stress, 100 * z_max_stress / H);
fprintf('  Yield strength: %.2f MPa\n', sigma_y / 1e6);
fprintf('  Factor of Safety (von Mises): %.2f\n', FOS_vm);

% Keep traditional variables for compatibility
stress_max = sigma_bending;
stress_max_value = sigma_bending(idx_max);
factor_of_safety = FOS_vm;

%% Calculate deflection using moment-area method
kappa = M ./ (E * I);

% Slope at each point (integrate curvature from top down)
theta = zeros(size(z));
for i = 1:(n_stations-1)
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

deflection_tip = deflection(end);

%% Fatigue Analysis (Dynamic - Miner's Rule)
fprintf('\n--- FATIGUE ANALYSIS (Miner''s Rule) ---\n');

% Extract fatigue parameters
m = specs.tower.fatigue_m;
logC = specs.tower.fatigue_logC;
design_life = specs.tower.design_life;
capacity_factor = specs.tower.capacity_factor;
Kt = specs.tower.Kt;
stress_amp_frac = specs.tower.stress_amplitude_fraction;

fprintf('Fatigue Parameters:\n');
fprintf('  S-N Curve: DNV Class D (m=%.1f, log10(C)=%.2f)\n', m, logC);
fprintf('  Design life: %d years\n', design_life);
fprintf('  Capacity factor: %.0f%%\n', capacity_factor * 100);
fprintf('  Stress concentration factor: %.1f\n', Kt);
fprintf('  Stress amplitude fraction: %.0f%% of mean stress\n', stress_amp_frac * 100);

% Calculate fatigue stress
sigma_mean = sigma_vm_max;
sigma_amplitude = Kt * stress_amp_frac * sigma_mean;

fprintf('\nFatigue Stress:\n');
fprintf('  Location: z = %.2f m (max stress location)\n', z_max_stress);
fprintf('  Mean stress (constant): %.2f MPa\n', sigma_mean / 1e6);
fprintf('  Stress amplitude (cyclic): %.2f MPa\n', sigma_amplitude / 1e6);

% Calculate operating cycles
rpm_representative = (specs.rotor_speed_min + specs.rotor_speed_max) / 2;
num_blades = specs.num_blades;
hours_per_year = 365.25 * 24;
total_hours = design_life * hours_per_year * capacity_factor;
cycles_per_hour = rpm_representative * 60 * num_blades;
n_cycles = cycles_per_hour * total_hours;

fprintf('\nOperating Cycles:\n');
fprintf('  Representative rotor speed: %.1f rpm\n', rpm_representative);
fprintf('  Blade passing frequency: %.0f×RPM = 3P\n', num_blades);
fprintf('  Total operating hours: %.2e hr (%d years)\n', total_hours, design_life);
fprintf('  Total stress cycles: %.2e cycles\n', n_cycles);

% S-N curve prediction
sigma_amplitude_MPa = sigma_amplitude / 1e6;
N_failure = 10^(logC - m * log10(sigma_amplitude_MPa));

fprintf('\nS-N Curve Prediction:\n');
fprintf('  Cycles to failure: %.2e cycles\n', N_failure);

% Miner's Rule
D = n_cycles / N_failure;
FS_fatigue = 1 / D;

fprintf('\nMiner''s Rule Damage:\n');
fprintf('  Damage ratio: D = %.4f\n', D);
fprintf('  Fatigue safety factor: FS = %.2f\n', FS_fatigue);

%% Package results
results = struct();
results.tower_height = H;
results.V_wind = V_wind;
results.Thrust = F_thrust;
results.RNA_weight = W_RNA;
results.z = z;
results.D = D;
results.t = t;
results.I = I;
results.A = A;
results.V_tower = V_tower;
results.Re_tower = Re_tower;
results.Cd_tower = Cd_tower;
results.q = q;
results.V_shear = V_shear;
results.M_thrust = M_thrust;
results.M_drag = M_drag;
results.M = M;
results.stress_max = stress_max;
results.stress_max_value = stress_max_value;
results.stress_max_location = z_max_stress;
results.sigma_bending = sigma_bending;
results.tau_shear = tau_shear;
results.sigma_1 = sigma_1;
results.sigma_2 = sigma_2;
results.sigma_vm = sigma_vm;
results.sigma_vm_max = sigma_vm_max;
results.sigma_y = sigma_y;
results.factor_of_safety = factor_of_safety;
results.FOS_vm = FOS_vm;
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
fprintf('\n=== STRUCTURAL ANALYSIS RESULTS ===\n');

% Moment contribution analysis
M_thrust_base = M_thrust(1);
M_drag_base = M_drag(1);
M_total_base = M(1);
thrust_contribution = M_thrust_base / M_total_base * 100;
drag_contribution = M_drag_base / M_total_base * 100;

fprintf('\nBending Moment at Tower Base:\n');
fprintf('  From rotor thrust:     %.1f kN·m (%.1f%%)\n', M_thrust_base / 1e3, thrust_contribution);
fprintf('  From tower drag:       %.1f kN·m (%.1f%%)\n', M_drag_base / 1e3, drag_contribution);
fprintf('  Total moment:          %.1f kN·m\n', M_total_base / 1e3);

fprintf('\nStress State at Critical Location (z = %.2f m):\n', z_max_stress);
fprintf('  Bending stress (σ_x):  %.2f MPa\n', sigma_bending(idx_max) / 1e6);
fprintf('  Shear stress (τ_xy):   %.2f MPa\n', tau_shear(idx_max) / 1e6);
fprintf('  Principal stress (σ₁): %.2f MPa\n', sigma_1(idx_max) / 1e6);
fprintf('  Principal stress (σ₂): %.2f MPa\n', sigma_2(idx_max) / 1e6);
fprintf('  von Mises stress:      %.2f MPa\n', sigma_vm(idx_max) / 1e6);

fprintf('\nDeflection:\n');
fprintf('  Tower tip deflection:  %.1f mm (%.3f m)\n', deflection_tip * 1000, deflection_tip);
fprintf('  Deflection/Height:     %.4f (%.3f%%)\n', results.deflection_ratio, 100 * results.deflection_ratio);

fprintf('\n=== VALIDATION ===\n');

fprintf('\nStatic Analysis (von Mises Criterion):\n');
if factor_of_safety >= 4.0
    fprintf('  ✓ Factor of safety ≥ 4.0: EXCELLENT (very safe)\n');
elseif factor_of_safety >= 3.0
    fprintf('  ✓ Factor of safety ≥ 3.0: PASS (adequate for design)\n');
elseif factor_of_safety >= 2.0
    fprintf('  ⚠ Factor of safety ≥ 2.0: MARGINAL (consider redesign)\n');
elseif factor_of_safety > 1.0
    fprintf('  ⚠ Factor of safety > 1.0 but < 2.0: UNSAFE (redesign required)\n');
else
    fprintf('  ✗ Factor of safety < 1.0: FAILURE (yielding predicted)\n');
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