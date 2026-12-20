% ========================================================================
% MATLAB IMAGE DENOISING GUI
% Satellite Image Denoising with Graphical Interface
% ========================================================================

function image_denoising_gui()
    % Create main figure window
    fig = uifigure('Name', 'Satellite Image Denoising GUI', ...
                   'NumberTitle', 'off', ...
                   'Position', [100 100 1200 700], ...
                   'Color', [0.94 0.94 0.94]);
    
    % Create grid layout
    gl = uigridlayout(fig, [4 3], 'Padding', [10 10 10 10], 'RowHeight', {'1x', '1x', '1x', 80});
    
    %% LEFT PANEL - IMAGE DISPLAY
    % Original Image
    ax1 = uiaxes(gl, 'Position', [1 3 1 1]);
    ax1.Title.String = 'Original Image';
    ax1.Title.FontSize = 12;
    ax1.Title.FontWeight = 'bold';
    
    % Denoised Image
    ax2 = uiaxes(gl, 'Position', [2 3 1 1]);
    ax2.Title.String = 'Denoised Image';
    ax2.Title.FontSize = 12;
    ax2.Title.FontWeight = 'bold';
    
    % Difference Map
    ax3 = uiaxes(gl, 'Position', [3 3 1 1]);
    ax3.Title.String = 'Difference Map';
    ax3.Title.FontSize = 12;
    ax3.Title.FontWeight = 'bold';
    
    %% MIDDLE PANEL - METRICS DISPLAY
    % Metrics Info Panel
    info_panel = uipanel(gl, 'Position', [1 2 1 1], 'Title', 'Image Info', ...
                        'BackgroundColor', [0.95 0.95 0.95], 'FontSize', 11);
    info_layout = uigridlayout(info_panel, [5 2], 'Padding', [10 10 10 10]);
    
    uilabel(info_layout, 'Text', 'Image Size:', 'FontWeight', 'bold');
    info_size = uilabel(info_layout, 'Text', 'Load image first');
    
    uilabel(info_layout, 'Text', 'File Name:', 'FontWeight', 'bold');
    info_file = uilabel(info_layout, 'Text', 'No file loaded');
    
    uilabel(info_layout, 'Text', 'Filter Used:', 'FontWeight', 'bold');
    info_filter = uilabel(info_layout, 'Text', 'None');
    
    uilabel(info_layout, 'Text', 'Processing Time:', 'FontWeight', 'bold');
    info_time = uilabel(info_layout, 'Text', '0 ms');
    
    %% METRICS PANEL
    metrics_panel = uipanel(gl, 'Position', [2 2 1 1], 'Title', 'Quality Metrics', ...
                           'BackgroundColor', [0.95 0.95 0.95], 'FontSize', 11);
    metrics_layout = uigridlayout(metrics_panel, [5 2], 'Padding', [10 10 10 10]);
    
    uilabel(metrics_layout, 'Text', 'MSE:', 'FontWeight', 'bold');
    metric_mse = uilabel(metrics_layout, 'Text', '---');
    
    uilabel(metrics_layout, 'Text', 'SSIM:', 'FontWeight', 'bold');
    metric_ssim = uilabel(metrics_layout, 'Text', '---');
    
    uilabel(metrics_layout, 'Text', 'PSNR (dB):', 'FontWeight', 'bold');
    metric_psnr = uilabel(metrics_layout, 'Text', '---');
    
    %% CONTROL PANEL
    control_panel = uipanel(gl, 'Position', [3 2 1 1], 'Title', 'Filter Controls', ...
                           'BackgroundColor', [0.95 0.95 0.95], 'FontSize', 11);
    control_layout = uigridlayout(control_panel, [6 1], 'Padding', [10 10 10 10]);
    
    uilabel(control_layout, 'Text', 'Select Filter:', 'FontWeight', 'bold');
    filter_dropdown = uidropdown(control_layout, ...
                                 'Items', {'Median (3x3)', 'Gaussian (σ=0.5)', ...
                                          'Bilateral', 'Morphological', 'Wiener', 'Averaging'}, ...
                                 'Value', 'Median (3x3)', ...
                                 'FontSize', 10);
    
    uilabel(control_layout, 'Text', 'Intensity (0-1):', 'FontWeight', 'bold');
    intensity_slider = uislider(control_layout, 'Limits', [0 1], 'Value', 0.5);
    
    %% BUTTON PANEL
    button_panel = uipanel(gl, 'Position', [1 1 3 1], 'BackgroundColor', [0.94 0.94 0.94]);
    button_layout = uigridlayout(button_panel, [1 5], 'Padding', [10 10 10 10]);
    
    % Load Image Button
    btn_load = uibutton(button_layout, 'push', ...
                        'Text', '📂 Load Image', ...
                        'FontSize', 11, ...
                        'FontWeight', 'bold', ...
                        'BackgroundColor', [0.2 0.6 1], ...
                        'FontColor', 'white');
    
    % Apply Filter Button
    btn_apply = uibutton(button_layout, 'push', ...
                         'Text', '⚙️ Apply Filter', ...
                         'FontSize', 11, ...
                         'FontWeight', 'bold', ...
                         'BackgroundColor', [0.2 0.8 0.2], ...
                         'FontColor', 'white');
    
    % Save Image Button
    btn_save = uibutton(button_layout, 'push', ...
                        'Text', '💾 Save Result', ...
                        'FontSize', 11, ...
                        'FontWeight', 'bold', ...
                        'BackgroundColor', [1 0.6 0.2], ...
                        'FontColor', 'white');
    
    % Compare All Button
    btn_compare = uibutton(button_layout, 'push', ...
                           'Text', '📊 Compare All', ...
                           'FontSize', 11, ...
                           'FontWeight', 'bold', ...
                           'BackgroundColor', [0.8 0.2 0.8], ...
                           'FontColor', 'white');
    
    % Clear Button
    btn_clear = uibutton(button_layout, 'push', ...
                         'Text', '🗑️ Clear', ...
                         'FontSize', 11, ...
                         'FontWeight', 'bold', ...
                         'BackgroundColor', [0.8 0.2 0.2], ...
                         'FontColor', 'white');
    
    % Store data in figure's UserData
    appdata.original_img = [];
    appdata.denoised_img = [];
    fig.UserData = appdata;
    
    %% BUTTON CALLBACKS
    btn_load.ButtonPushedFcn = @(src, event) load_image_callback(fig, ax1, info_size, info_file);
    
    btn_apply.ButtonPushedFcn = @(src, event) apply_filter_callback(fig, filter_dropdown, ...
                                                           intensity_slider, ax2, ax3, ...
                                                           metric_mse, metric_ssim, metric_psnr, ...
                                                           info_filter, info_time);
    
    btn_save.ButtonPushedFcn = @(src, event) save_image_callback(fig);
    
    btn_compare.ButtonPushedFcn = @(src, event) compare_all_filters_callback(fig);
    
    btn_clear.ButtonPushedFcn = @(src, event) clear_all_callback(fig, ax1, ax2, ax3, info_size, info_file, ...
                                                        info_filter, metric_mse, metric_ssim, ...
                                                        metric_psnr);
end

%% LOAD IMAGE FUNCTION
function load_image_callback(fig, ax1, info_size, info_file)
    [file, path] = uigetfile({'*.jpg;*.png;*.webp;*.tif', 'Image Files'}, ...
                             'Select an Image');
    
    if isequal(file, 0)
        uialert(fig, 'No image selected!', 'Info', 'icon', 'info');
        return;
    end
    
    % Load image
    full_path = fullfile(path, file);
    img = imread(full_path);
    
    % Convert to grayscale if needed
    if size(img, 3) == 3
        img = rgb2gray(img);
    end
    img = im2double(img);
    
    % Get appdata and update it
    appdata = fig.UserData;
    appdata.original_img = img;
    fig.UserData = appdata;
    
    % Display
    cla(ax1);
    imshow(img, [], 'Parent', ax1);
    
    % Update info
    info_size.Text = sprintf('%d × %d pixels', size(img, 1), size(img, 2));
    info_file.Text = file;
    
    % Show success message
    uialert(fig, sprintf('Image loaded successfully!\n%s', file), 'Success', 'icon', 'success');
end

%% APPLY FILTER FUNCTION
function apply_filter_callback(fig, filter_dropdown, intensity_slider, ax2, ax3, ...
                     metric_mse, metric_ssim, metric_psnr, info_filter, info_time)
    
    % Get appdata
    appdata = fig.UserData;
    
    if isempty(appdata.original_img)
        uialert(fig, 'Please load an image first!', 'Error', 'icon', 'error');
        return;
    end
    
    img = appdata.original_img;
    filter_type = filter_dropdown.Value;
    intensity = intensity_slider.Value;
    
    % Start timer
    tic;
    
    % Apply selected filter
    switch filter_type
        case 'Median (3x3)'
            denoised = medfilt2(img, [3 3]);
            
        case 'Gaussian (σ=0.5)'
            h = fspecial('gaussian', [3 3], 0.5);
            denoised = imfilter(img, h, 'replicate');
            
        case 'Bilateral'
            denoised = imbilatfilt(img, 0.05 + intensity*0.1, 0.8);
            
        case 'Morphological'
            se = strel('disk', 2);
            denoised = imopen(img, se);
            denoised = imclose(denoised, se);
            
        case 'Wiener'
            kernel_size = 3 + round(intensity * 4);
            if mod(kernel_size, 2) == 0
                kernel_size = kernel_size + 1;
            end
            denoised = wiener2(img, [kernel_size kernel_size]);
            
        case 'Averaging'
            kernel_size = 3 + round(intensity * 4);
            if mod(kernel_size, 2) == 0
                kernel_size = kernel_size + 1;
            end
            h = fspecial('average', [kernel_size kernel_size]);
            denoised = imfilter(img, h, 'replicate');
    end
    
    % Stop timer
    elapsed_time = toc * 1000; % Convert to ms
    
    % Store denoised image
    appdata.denoised_img = denoised;
    fig.UserData = appdata;
    
    % Display denoised image
    cla(ax2);
    imshow(denoised, [], 'Parent', ax2);
    
    % Display difference map
    cla(ax3);
    diff_map = abs(img - denoised);
    imshow(diff_map, [], 'Parent', ax3);
    
    % Calculate metrics
    mse = immse(denoised, img);
    ssim_val = ssim(denoised, img);
    psnr_val = psnr(denoised, img);
    
    % Update metrics
    metric_mse.Text = sprintf('%.6f', mse);
    metric_ssim.Text = sprintf('%.6f', ssim_val);
    metric_psnr.Text = sprintf('%.2f', psnr_val);
    
    % Update filter info
    info_filter.Text = filter_type;
    info_time.Text = sprintf('%.2f ms', elapsed_time);
end

%% SAVE IMAGE FUNCTION
function save_image_callback(fig)
    appdata = fig.UserData;
    
    if isempty(appdata.denoised_img)
        uialert(fig, 'No denoised image to save! Apply a filter first.', 'Error', 'icon', 'error');
        return;
    end
    
    [file, path] = uiputfile({'*.jpg', 'JPEG Image'; ...
                              '*.png', 'PNG Image'; ...
                              '*.tif', 'TIFF Image'}, ...
                             'Save Denoised Image As');
    
    if isequal(file, 0)
        return;
    end
    
    full_path = fullfile(path, file);
    img_to_save = uint8(appdata.denoised_img * 255);
    imwrite(img_to_save, full_path);
    
    uialert(fig, sprintf('Image saved successfully!\n%s', full_path), 'Success', 'icon', 'success');
end

%% COMPARE ALL FILTERS FUNCTION
function compare_all_filters_callback(fig)
    appdata = fig.UserData;
    
    if isempty(appdata.original_img)
        uialert(fig, 'Please load an image first!', 'Error', 'icon', 'error');
        return;
    end
    
    img = appdata.original_img;
    
    % Create comparison figure
    fig_comp = figure('Name', 'Compare All Filters', 'NumberTitle', 'off', ...
                 'Position', [200 200 1400 800]);
    
    % Apply all filters
    filters_to_apply = {'Median (3x3)', 'Gaussian (σ=0.5)', 'Bilateral', ...
                        'Morphological', 'Wiener', 'Averaging'};
    
    mse_values = [];
    ssim_values = [];
    psnr_values = [];
    
    for i = 1:length(filters_to_apply)
        filter_type = filters_to_apply{i};
        
        % Apply filter
        switch filter_type
            case 'Median (3x3)'
                filtered = medfilt2(img, [3 3]);
            case 'Gaussian (σ=0.5)'
                h = fspecial('gaussian', [3 3], 0.5);
                filtered = imfilter(img, h, 'replicate');
            case 'Bilateral'
                filtered = imbilatfilt(img, 0.05, 0.8);
            case 'Morphological'
                se = strel('disk', 2);
                filtered = imopen(img, se);
                filtered = imclose(filtered, se);
            case 'Wiener'
                filtered = wiener2(img, [5 5]);
            case 'Averaging'
                h = fspecial('average', [5 5]);
                filtered = imfilter(img, h, 'replicate');
        end
        
        % Display
        subplot(2, 3, i);
        imshow(filtered, []);
        title(filter_type, 'FontSize', 11, 'FontWeight', 'bold');
        
        % Calculate metrics
        mse_values(i) = immse(filtered, img);
        ssim_values(i) = ssim(filtered, img);
        psnr_values(i) = psnr(filtered, img);
    end
    
    % Create metrics figure
    fig2 = figure('Name', 'Filter Metrics Comparison', 'NumberTitle', 'off', ...
                  'Position', [200 200 1200 400]);
    
    subplot(1, 3, 1);
    bar(mse_values, 'FaceColor', [0.2 0.6 1], 'EdgeColor', 'black', 'LineWidth', 1.5);
    set(gca, 'XTickLabel', filters_to_apply, 'XTickLabelRotation', 45);
    ylabel('MSE (Lower is Better)', 'FontSize', 11, 'FontWeight', 'bold');
    title('Mean Squared Error', 'FontSize', 12, 'FontWeight', 'bold');
    grid on; grid minor;
    
    subplot(1, 3, 2);
    bar(ssim_values, 'FaceColor', [1 0.6 0.2], 'EdgeColor', 'black', 'LineWidth', 1.5);
    set(gca, 'XTickLabel', filters_to_apply, 'XTickLabelRotation', 45);
    ylabel('SSIM (Higher is Better)', 'FontSize', 11, 'FontWeight', 'bold');
    title('Structural Similarity Index', 'FontSize', 12, 'FontWeight', 'bold');
    set(gca, 'YLim', [0 1]);
    grid on; grid minor;
    
    subplot(1, 3, 3);
    bar(psnr_values, 'FaceColor', [0.2 1 0.6], 'EdgeColor', 'black', 'LineWidth', 1.5);
    set(gca, 'XTickLabel', filters_to_apply, 'XTickLabelRotation', 45);
    ylabel('PSNR (dB) (Higher is Better)', 'FontSize', 11, 'FontWeight', 'bold');
    title('Peak Signal-to-Noise Ratio', 'FontSize', 12, 'FontWeight', 'bold');
    grid on; grid minor;
end

%% CLEAR FUNCTION
function clear_all_callback(fig, ax1, ax2, ax3, info_size, info_file, info_filter, ...
                  metric_mse, metric_ssim, metric_psnr)
    cla(ax1); cla(ax2); cla(ax3);
    
    info_size.Text = 'Load image first';
    info_file.Text = 'No file loaded';
    info_filter.Text = 'None';
    
    metric_mse.Text = '---';
    metric_ssim.Text = '---';
    metric_psnr.Text = '---';
    
    % Clear appdata
    appdata = fig.UserData;
    appdata.original_img = [];
    appdata.denoised_img = [];
    fig.UserData = appdata;
end