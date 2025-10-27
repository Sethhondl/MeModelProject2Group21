function specs = turbine_specs()
% TURBINE_SPECS Returns specifications for UMN Clipper C96 2.5 MW turbine
%
% Output:
%   specs - Structure containing turbine specifications
%
% NOTE: Uses REAL specifications from WindTurbineSpec/ CSV files
%       Remaining assumptions documented in second_run/ASSUMPTIONS.md
%       Wind shear DISABLED for basic BEM implementation (second_run)
%
% Author: Second Run - Basic BEM Implementation
% Date: October 23, 2025

specs = struct();

%% Basic Turbine Parameters (From Project Document)
specs.name = 'UMN Clipper Liberty C96';
specs.rated_power = 2.5e6;          % Rated power [W]
specs.rotor_radius = 48;            % Rotor radius [m]
specs.hub_height = 80.4;            % Hub height [m]
specs.cut_in_speed = 4;             % Cut-in wind speed [m/s]
specs.rated_speed = 11;             % Rated wind speed [m/s]
specs.cut_out_speed = 25;           % Cut-out wind speed [m/s]
specs.rotor_speed_min = 9.6;        % Minimum rotor speed [rpm]
specs.rotor_speed_max = 15.5;       % Maximum rotor speed [rpm]
specs.num_blades = 3;               % Number of blades [-]

%% Blade Parameters (From BladeProfile.csv)
specs.hub_radius = 1.3;             % Hub radius [m] (from real blade data)
specs.blade_length = specs.rotor_radius - specs.hub_radius;  % Blade length [m]

%% Environmental Conditions (From MatrialProperties.png - Site-Specific)
% Rosemount, MN at ~900 ft elevation
specs.air_density = 1.1;            % Air density [kg/m³] (site-specific, NOT 1.225!)
specs.dynamic_viscosity = 1.8e-5;   % Dynamic viscosity [N·s/m²]
specs.kinematic_viscosity = specs.dynamic_viscosity / specs.air_density;  % [m²/s]

%% Atmospheric Boundary Layer Wind Shear Parameters
% Power law model: V(z) = V_ref × (z/z_ref)^α
% NOTE: Disabled for second_run to match basic BEM assumptions (uniform wind field)
specs.wind_shear_enabled = false;   % Disabled for basic BEM (was true in first_run)
specs.shear_exponent = 0.14;        % Shear exponent α (ASSUMED: 0.14 = open/rural terrain)
                                     % Typical values:
                                     %   0.10 = smooth/water
                                     %   0.14 = open terrain (Rosemount, MN)
                                     %   0.20 = suburban
                                     %   0.30 = urban/forest
specs.wind_ref_height = specs.hub_height;  % Reference height for wind speed [m]
                                            % V_wind in BEM solver refers to speed at this height

%% Derived Parameters
specs.swept_area = pi * specs.rotor_radius^2;  % Rotor swept area [m²]
specs.omega_min = specs.rotor_speed_min * 2*pi/60;  % Min angular velocity [rad/s]
specs.omega_max = specs.rotor_speed_max * 2*pi/60;  % Max angular velocity [rad/s]

%% Tower Structural Parameters (From towerSpecs.csv and MatrialProperties.png)
specs.tower = struct();

% Load tower geometry from CSV
% Path: go up from data/ to second_run/ to Project2/ then to WindTurbineSpec/
% Get path to this file (turbine_specs.m in second_run/data/)
this_file = mfilename('fullpath');
% Go up: data/ -> second_run/ -> Project2/
data_dir = fileparts(this_file);           % .../second_run/data
second_run_dir = fileparts(data_dir);      % .../second_run
project_root = fileparts(second_run_dir);  % .../Project2
tower_csv_path = fullfile(project_root, 'WindTurbineSpec', 'towerSpecs.csv');

% Debug output
fprintf('  Loading tower specs from: %s\n', tower_csv_path);
if ~isfile(tower_csv_path)
    error('Tower specs file not found at: %s', tower_csv_path);
end

tower_data = readmatrix(tower_csv_path);

% Extract and convert units (mm to m)
specs.tower.z = tower_data(:, 1) / 1000;           % Height from base [m]
specs.tower.outer_diameter = tower_data(:, 2) / 1000;  % Outer diameter [m]
specs.tower.wall_thickness = tower_data(:, 3) / 1000;  % Wall thickness [m]
specs.tower.height = max(specs.tower.z);           % Total tower height [m]

% Convenience values for simple calculations
specs.tower.base_diameter = specs.tower.outer_diameter(1);  % Base diameter [m]
specs.tower.top_diameter = specs.tower.outer_diameter(end); % Top diameter [m]

% Material properties: ASTM A572 Grade 50 (from MatrialProperties.png - NOT S355!)
specs.tower.material = 'ASTM A572 Grade 50';  % Steel grade
specs.tower.E = 200e9;              % Young's modulus [Pa] (steel property)
specs.tower.yield_strength = 345e6; % Yield strength [Pa] (345 MPa from spec)
specs.tower.tensile_strength = 450e6; % Tensile strength [Pa] (450 MPa from spec)
specs.tower.density = 7850;         % Steel density [kg/m³] (from spec)
specs.tower.poisson = 0.3;          % Poisson's ratio [-] (steel property)
specs.tower.Cd = 0.7;               % Drag coefficient [-] (smooth circular cylinder)
                                     % Typical values: 0.5-1.2 for circular cylinders
                                     % 0.7 is standard for smooth cylinder in turbulent flow

% Fatigue Analysis Parameters (for Mohr's circle analysis)
specs.tower.fatigue_m = 3.0;         % S-N curve slope parameter [-] (welded steel, DNV Class D)
specs.tower.fatigue_logC = 12.18;    % S-N curve intercept log10(C) (DNV Class D: ~12.18)
                                     % S-N equation: N = 10^(logC - m*log10(sigma))
                                     % DNV Classes: C=12.48 (high quality), D=12.18 (normal), E=11.90 (low quality)
specs.tower.design_life = 20;        % Design lifetime [years]
specs.tower.capacity_factor = 0.35;  % Capacity factor [-] (assume 35% operation)
                                     % Typical wind turbine capacity: 25-40%
specs.tower.Kt = 1.0;                % Stress concentration factor [-] (no concentration for now)
specs.tower.stress_amplitude_fraction = 0.10;  % Stress amplitude as fraction of mean stress [-]
                                     % Tower has mean stress from thrust + small cyclic variations
                                     % Typical: 5-20% for blade passing, wake effects, turbulence
                                     % Using 10% as representative value

%% Mass Properties (ASSUMED: Scaled from Industry Data)
% See ASSUMPTIONS.md for details
% Scaled from GE 1.5MW (nacelle 56t, rotor 36t) to 2.5MW using power scaling
% GE 1.5MW data: nacelle 56,000 kg, rotor 36,000 kg
% Scaling factor: (2.5/1.5)^0.67 ≈ 1.38 (sub-linear scaling with power)
specs.nacelle_mass = 78000;         % Nacelle mass [kg] (ASSUMED: ±12-15% uncertainty)
specs.rotor_mass = 42000;           % Rotor mass (hub+blades) [kg] (ASSUMED)
specs.RNA_mass = specs.nacelle_mass + specs.rotor_mass;  % Total RNA mass [kg] = 120,000 kg

%% Display summary
fprintf('Turbine Specifications Loaded:\n');
fprintf('  Turbine: %s\n', specs.name);
fprintf('  Rated Power: %.2f MW\n', specs.rated_power/1e6);
fprintf('  Rotor Radius: %.1f m\n', specs.rotor_radius);
fprintf('  Swept Area: %.1f m²\n', specs.swept_area);
fprintf('  Number of Blades: %d\n', specs.num_blades);
fprintf('  Air Density: %.2f kg/m³ (site-specific)\n', specs.air_density);
fprintf('  Tower: %s (%.1f m, %d stations)\n', specs.tower.material, specs.tower.height, length(specs.tower.z));
if specs.wind_shear_enabled
    fprintf('  Wind Shear: Enabled (α = %.2f, power law)\n', specs.shear_exponent);
else
    fprintf('  Wind Shear: Disabled (uniform wind field)\n');
end
fprintf('  RNA Mass: %.0f kg (ASSUMED, see ASSUMPTIONS.md)\n', specs.RNA_mass);
fprintf('\n  ✅ Using REAL specifications from WindTurbineSpec/ CSV files\n\n');

end
