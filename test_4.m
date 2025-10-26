results_d4 = deliverable_4();

%% Run BEM at required pitch for exact results
    fprintf('\nRunning BEM at required pitch angle (%.3f deg)...\n', pitch_required);
    bem_control = BEM_solver(V_wind, omega, pitch_required, specs, r, chord, twist, airfoil_db, airfoil_names);
    
    %% Debug thrust distribution
    fprintf('\n--- THRUST DISTRIBUTION DEBUG ---\n');
    fprintf('Radial range: %.1f m to %.1f m\n', min(r), max(r));
    fprintf('Active elements: %d/%d converged\n', sum(bem_control.converged), length(r));
    fprintf('Hub radius: %.1f m\n', specs.hub_radius);
    fprintf('Excluded region: r < %.1f m\n', max(specs.hub_radius * 1.5, 10.0));
    
    % Find where thrust is being generated
    active_idx = find(bem_control.converged > 0);
    if ~isempty(active_idx)
        fprintf('Active blade section: r = %.1f to %.1f m (span = %.1f m)\n', ...
            r(active_idx(1)), r(active_idx(end)), r(active_idx(end)) - r(active_idx(1)));
        
        % Show angle of attack distribution
        fprintf('\nAngle of attack at key locations:\n');
        sample_idx = round(linspace(active_idx(1), active_idx(end), 5));
        for idx = sample_idx
            fprintf('  r=%.1fm: alpha=%.2f°, Cl=%.3f, Cd=%.4f, a=%.3f\n', ...
                r(idx), bem_control.alpha(idx), bem_control.Cl(idx), ...
                bem_control.Cd(idx), bem_control.a(idx));
        end
        
        % Check Cn distribution
        Cn_check = bem_control.Cl .* cos(deg2rad(bem_control.phi)) + ...
                   bem_control.Cd .* sin(deg2rad(bem_control.phi));
        fprintf('\nNormal force coefficient (Cn) range: %.3f to %.3f\n', ...
            min(Cn_check(active_idx)), max(Cn_check(active_idx)));
    end
    
    fprintf('\n--- COMPARISON TO LITERATURE ---\n');
    fprintf('Your result: Ct = %.4f (%.1f kN)\n', bem_control.Ct, bem_control.Thrust/1e3);
    fprintf('Expected:    Ct = 0.25-0.40 (320-515 kN)\n');
    if bem_control.Ct < 0.20
        fprintf('⚠ WARNING: Ct significantly lower than expected\n');
        fprintf('  Possible causes:\n');
        fprintf('  - Too much of blade excluded (check hub cutoff)\n');
        fprintf('  - Blade in deep stall (check alpha distribution)\n');
        fprintf('  - Integration issue in BEM_solver\n');
    end