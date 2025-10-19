function [r, chord, twist, airfoil_names] = blade_geometry(specs, num_stations)
% BLADE_GEOMETRY Returns blade geometry (chord and twist distributions)
%
% Inputs:
%   specs        - Turbine specifications structure (from turbine_specs)
%   num_stations - Number of radial stations (optional, default: use CSV stations)
%
% Outputs:
%   r             - Radial positions [m], vector
%   chord         - Chord length at each station [m], vector
%   twist         - Twist angle at each station [deg], vector
%   airfoil_names - Airfoil name at each station, cell array
%
% Data loaded from BladeProfile.csv in WindTurbineSpec directory
%
% Author: First Run Prototype
% Date: October 15, 2025
% Updated: October 19, 2025 - Load real blade data from CSV

%% Load blade profile from CSV
% Path: go up from data/ to first_run/ to Project2/ then to WindTurbineSpec/
% Get path to this file (blade_geometry.m in first_run/data/)
this_file = mfilename('fullpath');
% Go up: data/ -> first_run/ -> Project2/
data_dir = fileparts(this_file);           % .../first_run/data
first_run_dir = fileparts(data_dir);       % .../first_run
project_root = fileparts(first_run_dir);   % .../Project2
blade_csv_path = fullfile(project_root, 'WindTurbineSpec', 'BladeProfile.csv');

% Debug output
fprintf('  Loading blade geometry from: %s\n', blade_csv_path);
if ~isfile(blade_csv_path)
    error('Blade profile file not found at: %s', blade_csv_path);
end

blade_data = readtable(blade_csv_path, 'VariableNamingRule', 'preserve');

% Extract data and convert units (mm to m)
r_raw = blade_data{:, 1} / 1000;           % DistanceFromCenterOfRotation [m]
chord_raw = blade_data{:, 3} / 1000;       % ChordLength [m]
twist_raw = blade_data{:, 4};              % BladeTwist [deg] (already correct units)
airfoil_raw = blade_data{:, 5};            % Airfoil names (cell array)

%% Optional interpolation to different number of stations
if nargin >= 2 && ~isempty(num_stations)
    % User requested specific number of stations - interpolate
    r = linspace(min(r_raw), max(r_raw), num_stations)';
    chord = interp1(r_raw, chord_raw, r, 'pchip');
    twist = interp1(r_raw, twist_raw, r, 'pchip');

    % For airfoil names, use nearest neighbor interpolation
    airfoil_names = cell(num_stations, 1);
    for i = 1:num_stations
        [~, idx] = min(abs(r_raw - r(i)));
        airfoil_names{i} = airfoil_raw{idx};
    end
else
    % Use CSV stations directly (recommended for accuracy)
    r = r_raw;
    chord = chord_raw;
    twist = twist_raw;
    airfoil_names = airfoil_raw;
end

%% Standardize airfoil names (remove spaces, make valid MATLAB field names)
% "DU 97-W-300" -> "DU97_W_300"
% "circle" -> "circle"
for i = 1:length(airfoil_names)
    airfoil_names{i} = strrep(airfoil_names{i}, ' ', '');  % Remove spaces
    airfoil_names{i} = strrep(airfoil_names{i}, '-', '_'); % Replace hyphens
end

%% Validation checks
if any(chord <= 0)
    error('blade_geometry:InvalidChord', 'Chord must be positive everywhere');
end

%% Display summary
fprintf('Blade Geometry Loaded from CSV:\n');
fprintf('  Number of stations: %d\n', length(r));
fprintf('  Radial range: %.2f m to %.2f m\n', min(r), max(r));
fprintf('  Chord range: %.3f m to %.3f m\n', min(chord), max(chord));
fprintf('  Twist range: %.2f° to %.2f°\n', min(twist), max(twist));
fprintf('  Airfoils used: %s\n', strjoin(unique(airfoil_names), ', '));
fprintf('\n  *** Real blade data from BladeProfile.csv ***\n\n');

end
