%% Run Deliverable 5: Tower Structural Analysis
fprintf('\n');
fprintf('************************************************************\n');
fprintf('Running Deliverable 5: Tower Structural Analysis\n');
fprintf('************************************************************\n');

try
    % Use thrust force from Deliverable 4
    results_5 = deliverable_5(results_4.Thrust_controlled, results_4.V_wind);
    fprintf('✓ Deliverable 5 completed successfully\n');

    % Generate stress plot
    figure('Name', 'Deliverable 5 - Tower Stress', 'Position', [100, 100, 800, 600]);
    plot(results_5.stress_max / 1e6, results_5.z, 'b-', 'LineWidth', 2);
    hold on;
    [max_stress, idx] = max(results_5.stress_max);
    plot(max_stress / 1e6, results_5.z(idx), 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
    xline(results_5.sigma_y / 1e6, 'r--', 'Yield Strength', 'LineWidth', 1.5);
    xlabel('Maximum Bending Stress [MPa]');
    ylabel('Height [m]');
    title('Deliverable 5: Tower Stress Distribution');
    grid on;

    % Save stress figure
    print(gcf, fullfile(figures_dir, 'deliverable_5_tower_stress.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_5_tower_stress.png\n');

    % Generate deflection plot
    figure('Name', 'Deliverable 5 - Tower Deflection', 'Position', [100, 100, 800, 600]);
    plot(results_5.deflection * 1000, results_5.z, 'b-', 'LineWidth', 2);
    hold on;
    plot(results_5.deflection_tip * 1000, results_5.z(end), 'ro', ...
        'MarkerSize', 12, 'MarkerFaceColor', 'r');
    xlabel('Deflection [mm]');
    ylabel('Height [m]');
    title('Deliverable 5: Tower Deflection Profile');
    grid on;
    yline(0, 'k-', 'Ground', 'LineWidth', 2);

    % Save deflection figure
    print(gcf, fullfile(figures_dir, 'deliverable_5_tower_deflection.png'), '-dpng', '-r300');
    fprintf('  → Figure saved: deliverable_5_tower_deflection.png\n');

catch ME
    fprintf('✗ Deliverable 5 failed: %s\n', ME.message);
    rethrow(ME);
end