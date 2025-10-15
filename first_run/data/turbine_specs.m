function specs = turbine_specs()
% TURBINE_SPECS Returns specifications for UMN Clipper C96 2.5 MW turbine
%
% Output:
%   specs - Structure containing turbine specifications
%
% NOTE: Some values are ASSUMED (see ASSUMPTIONS.md in first_run folder)
%
% Author: First Run Prototype
% Date: October 15, 2025
% Updated: Improved tower specs from Vestas V90-3MW and GE 1.5MW scaling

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

%% ASSUMED: Blade Parameters
specs.hub_radius = 2.4;             % Hub radius [m] (ASSUMED: 5% of R)
specs.blade_length = specs.rotor_radius - specs.hub_radius;  % Blade length [m]

%% Environmental Conditions (ASSUMED: Standard atmosphere)
specs.air_density = 1.225;          % Air density [kg/m³] (ASSUMED: sea level)
specs.kinematic_viscosity = 1.46e-5; % Kinematic viscosity [m²/s] (ASSUMED: 15°C)

%% Derived Parameters
specs.swept_area = pi * specs.rotor_radius^2;  % Rotor swept area [m²]
specs.omega_min = specs.rotor_speed_min * 2*pi/60;  % Min angular velocity [rad/s]
specs.omega_max = specs.rotor_speed_max * 2*pi/60;  % Max angular velocity [rad/s]

%% Tower Structural Parameters (Based on Research)
% Tower dimensions scaled from Vestas V90-3MW (similar 2.5MW class, 80m hub)
% Mass properties scaled from GE 1.5MW with industry scaling relationships
specs.tower = struct();
specs.tower.height = 80;            % Tower height [m] (given in specs)
specs.tower.base_diameter = 4.0;    % Base diameter [m] (scaled from Vestas V90-3MW: 3.98m)
specs.tower.top_diameter = 2.3;     % Top diameter [m] (from Vestas V90-3MW reference)
specs.tower.wall_thickness = 0.035; % Wall thickness [m] (typical for 2.5MW class: 30-40mm)
specs.tower.material = 'S355';      % Steel grade (industry standard)
specs.tower.E = 200e9;              % Young's modulus [Pa] (steel property)
specs.tower.yield_strength = 355e6; % Yield strength [Pa] (S355 specification)
specs.tower.density = 7850;         % Steel density [kg/m³] (steel property)
specs.tower.poisson = 0.3;          % Poisson's ratio [-] (steel property)

%% Mass Properties (Scaled from Industry Data)
% Scaled from GE 1.5MW (nacelle 56t, rotor 36t) to 2.5MW using power scaling
% GE 1.5MW data: nacelle 56,000 kg, rotor 36,000 kg
% Scaling factor: (2.5/1.5)^0.67 ≈ 1.38 (sub-linear scaling with power)
specs.nacelle_mass = 78000;         % Nacelle mass [kg] (scaled from GE 1.5MW)
specs.rotor_mass = 42000;           % Rotor mass (hub+blades) [kg] (scaled from GE 1.5MW)
specs.RNA_mass = specs.nacelle_mass + specs.rotor_mass;  % Total RNA mass [kg] = 120,000 kg

%% Display summary
fprintf('Turbine Specifications Loaded:\n');
fprintf('  Turbine: %s\n', specs.name);
fprintf('  Rated Power: %.2f MW\n', specs.rated_power/1e6);
fprintf('  Rotor Radius: %.1f m\n', specs.rotor_radius);
fprintf('  Swept Area: %.1f m²\n', specs.swept_area);
fprintf('  Number of Blades: %d\n', specs.num_blades);
fprintf('  Air Density: %.3f kg/m³\n', specs.air_density);
fprintf('\n  *** Some values are ASSUMED - see ASSUMPTIONS.md ***\n\n');

end
