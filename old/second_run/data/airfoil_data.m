function airfoil_db = airfoil_data()
% AIRFOIL_DATA Returns lift and drag coefficients for all DU-series airfoils
%
% Output:
%   airfoil_db - Structure containing airfoil data for each airfoil type
%                Fields: DU97_W_300, DU91_W2_250, DU93_W_210, DU96_W_180, circle
%                Each field contains subfields: alpha, Cl, Cd
%
% Data loaded from CSV files in WindTurbineSpec directory:
%   - DU97-W-300.csv (30% thickness, inner blade)
%   - DU91-W2-250.csv (25% thickness)
%   - DU93-W-210.csv (21% thickness)
%   - DU96-W-180.csv (18% thickness, outer blade)
%   - circle (synthetic data for root sections)
%
% ✅ REAL DATA - Wind tunnel measurements at Re ≈ 3-6 × 10⁶
%
% Author: Second Run - Production Analysis
% Date: October 22, 2025

%% Initialize structure
airfoil_db = struct();

%% Base path to CSV files
% Path: go up from data/ to second_run/ to Project2/ then to WindTurbineSpec/
% Get path to this file (airfoil_data.m in second_run/data/)
this_file = mfilename('fullpath');
% Go up: data/ -> second_run/ -> Project2/
data_dir = fileparts(this_file);           % .../second_run/data
second_run_dir = fileparts(data_dir);      % .../second_run
project_root = fileparts(second_run_dir);  % .../Project2
base_path = fullfile(project_root, 'WindTurbineSpec');

fprintf('  Loading airfoil data from: %s\n', base_path);

%% Load DU97-W-300 (30% thickness - inner blade)
airfoil_file = fullfile(base_path, 'DU97-W-300.csv');
data = readmatrix(airfoil_file);
airfoil_db.DU97_W_300.alpha = data(:, 1);  % Angle of attack [deg]
airfoil_db.DU97_W_300.Cl = data(:, 2);     % Lift coefficient
airfoil_db.DU97_W_300.Cd = data(:, 3);     % Drag coefficient

%% Load DU91-W2-250 (25% thickness)
airfoil_file = fullfile(base_path, 'DU91-W2-250.csv');
data = readmatrix(airfoil_file);
airfoil_db.DU91_W2_250.alpha = data(:, 1);
airfoil_db.DU91_W2_250.Cl = data(:, 2);
airfoil_db.DU91_W2_250.Cd = data(:, 3);

%% Load DU93-W-210 (21% thickness)
airfoil_file = fullfile(base_path, 'DU93-W-210.csv');
data = readmatrix(airfoil_file);
airfoil_db.DU93_W_210.alpha = data(:, 1);
airfoil_db.DU93_W_210.Cl = data(:, 2);
airfoil_db.DU93_W_210.Cd = data(:, 3);

%% Load DU96-W-180 (18% thickness - outer blade)
airfoil_file = fullfile(base_path, 'DU96-W-180.csv');
data = readmatrix(airfoil_file);
airfoil_db.DU96_W_180.alpha = data(:, 1);
airfoil_db.DU96_W_180.Cl = data(:, 2);
airfoil_db.DU96_W_180.Cd = data(:, 3);

%% Create synthetic "circle" airfoil for root sections
% Root sections are cylindrical (non-aerodynamic structural components)
% Use simple flat plate / cylinder characteristics
alpha_circle = (-20:2:40)';  % Wide range for robustness
Cl_circle = zeros(size(alpha_circle));  % No lift for circular section
Cd_circle = 1.2 * ones(size(alpha_circle));  % High drag (typical for cylinder)

airfoil_db.circle.alpha = alpha_circle;
airfoil_db.circle.Cl = Cl_circle;
airfoil_db.circle.Cd = Cd_circle;

%% Display summary
airfoil_names = fieldnames(airfoil_db);
fprintf('Airfoil Database Loaded:\n');
fprintf('  Number of airfoils: %d\n', length(airfoil_names));
for i = 1:length(airfoil_names)
    name = airfoil_names{i};
    alpha_range = airfoil_db.(name).alpha;
    Cl_range = airfoil_db.(name).Cl;
    Cd_range = airfoil_db.(name).Cd;

    fprintf('  %s:\n', strrep(name, '_', '-'));
    fprintf('    Alpha: [%.1f, %.1f]°  ', min(alpha_range), max(alpha_range));
    fprintf('Cl: [%.3f, %.3f]  ', min(Cl_range), max(Cl_range));
    fprintf('Cd: [%.4f, %.4f]\n', min(Cd_range), max(Cd_range));
end
fprintf('\n  ✅ REAL airfoil data from CSV files (wind tunnel data)\n\n');

end
