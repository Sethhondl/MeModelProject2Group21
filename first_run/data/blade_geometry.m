function [r, chord, twist] = blade_geometry(specs, num_stations)
% BLADE_GEOMETRY Returns blade geometry (chord and twist distributions)
%
% Inputs:
%   specs        - Turbine specifications structure (from turbine_specs)
%   num_stations - Number of radial stations (default: 25)
%
% Outputs:
%   r     - Radial positions [m], vector of length num_stations
%   chord - Chord length at each station [m], vector of length num_stations
%   twist - Twist angle at each station [deg], vector of length num_stations
%
% NOTE: These are ASSUMED values based on typical 2.5 MW turbine blades
%       Real blade data should be obtained from Clipper specifications
%       See ASSUMPTIONS.md for details
%
% Author: First Run Prototype
% Date: October 15, 2025

if nargin < 2
    num_stations = 25;  % Default number of stations
end

%% Radial stations from hub to tip
r_hub = specs.hub_radius;
r_tip = specs.rotor_radius;
r = linspace(r_hub, r_tip, num_stations)';  % Column vector

%% ASSUMED: Representative chord distribution for 2.5 MW turbine
% Typical features:
%   - Wide at root for structural strength (~4 m)
%   - Gradually tapers toward tip for aerodynamic efficiency
%   - Narrow at tip (~0.8 m)
%
% Reference points (ASSUMED based on typical modern blade designs):
r_ref = [r_hub; 15; 30; 45; r_tip];       % Reference radial positions [m]
c_ref = [4.0; 3.5; 2.5; 1.2; 0.8];        % Reference chord lengths [m]

% Interpolate to all stations using piecewise cubic hermite (shape-preserving)
chord = interp1(r_ref, c_ref, r, 'pchip');

%% ASSUMED: Representative twist distribution for optimized blade
% Typical features:
%   - High twist at root (~14°) to maintain angle of attack
%   - Gradually decreases along span
%   - Slightly negative at tip (-2°) for optimal operation
%
% Reference points (ASSUMED based on typical modern blade designs):
theta_ref = [14; 8; 3; -1; -2];           % Reference twist angles [deg]

% Interpolate to all stations using piecewise cubic hermite
twist = interp1(r_ref, theta_ref, r, 'pchip');

%% Validation checks
if any(chord <= 0)
    error('blade_geometry:InvalidChord', 'Chord must be positive everywhere');
end

if max(chord) > 6
    warning('blade_geometry:LargeChord', 'Maximum chord (%.2f m) seems large for this turbine', max(chord));
end

if min(chord) < 0.5
    warning('blade_geometry:SmallChord', 'Minimum chord (%.2f m) seems small', min(chord));
end

%% Display summary
fprintf('Blade Geometry Generated:\n');
fprintf('  Number of stations: %d\n', num_stations);
fprintf('  Radial range: %.2f m to %.2f m\n', min(r), max(r));
fprintf('  Chord range: %.2f m to %.2f m\n', min(chord), max(chord));
fprintf('  Twist range: %.2f° to %.2f°\n', min(twist), max(twist));
fprintf('\n  *** ASSUMED VALUES - see ASSUMPTIONS.md ***\n\n');

end
