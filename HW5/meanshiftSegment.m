function segmentIm = meanshiftSegment(Im, r)

plots = 1;

if(plots > 0)
    figure;
    imshow(Im);
end

SrcImage = rgb2hsv(Im) * 255;   % Transform the image to HSV

num_bins = 256;                 % Ensure histograms are in range [0, 255]

% Create Hue Vector
hue_vector = SrcImage(:,:,1);
hue_vector = hue_vector(:);
hue_histcounts = histcounts(hue_vector, num_bins);
hue_multiplier = 255/max(hue_histcounts); %/ sum(hue_histcounts);
hue_pdf = hue_histcounts * hue_multiplier;
hue_pdf = hue_pdf.';

% Create Saturation Vector
saturation_vector = SrcImage(:,:,2);
saturation_vector = saturation_vector(:);
saturation_histcounts = histcounts(saturation_vector, num_bins);
saturation_multiplier = 255/max(saturation_histcounts); %/ sum(saturation_histcounts);
saturation_pdf = saturation_histcounts * saturation_multiplier;
saturation_pdf = saturation_pdf.';

% Create Value Vector
value_vector = SrcImage(:,:,3);
value_vector = value_vector(:);
value_histcounts = histcounts(value_vector, num_bins);
value_multiplier = 255/max(value_histcounts); %/ sum(value_histcounts);
value_pdf = value_histcounts * value_multiplier;
value_pdf = value_pdf.';

% Plot stuff
if(plots > 0)
    figure;
    hold on;
    plot(hue_pdf, 'r');
    plot(saturation_pdf, 'g');
    plot(value_pdf, 'b');
    hold off;
end

%Merge Column Vectors into a single nx3 matrix
myData = horzcat(hue_pdf, saturation_pdf, value_pdf);

% Plot stuff
if(plots > 0)
    figure;
    hold on;
    plot3(myData(:,1), myData(:,2), myData(:,3), 'b');  % Plot points in blue
    plot3(myData(:,1), myData(:,2), myData(:,3), 'r.', 'MarkerSize', 10);  % Plot points in blue


    grid on;


    % Set labels and title
    xlabel('Hue');
    ylabel('Saturation');
    zlabel('Value');
    title('3D Plot of myData');
end

% labels are like flags, but flavored
% each label number represents a location index
[labels, locations] = meanshift(myData, r);


% Preparing array of
segmentIm = zeros(length(hue_vector),3);


for pix_num = 1:length(hue_vector) % For each pixel

    % Get the Hue, Saturation, and Value of the original pixel
    pix_hue = hue_vector(pix_num);
    pix_sat = saturation_vector(pix_num);
    pix_val = value_vector(pix_num);

    % hue_counter = 0;
    % sat_counter = 0;
    % val_counter = 0;
    % 
    % for pix_comp = 1:length(hue_vector)
    %     if(pix_hue == hue_vector(pix_comp))
    %         hue_counter = hue_counter + 1;
    %     end
    % 
    %     if(pix_sat == saturation_vector(pix_comp))
    %         sat_counter = sat_counter + 1;
    %     end
    % 
    %     if(pix_val == value_vector(pix_comp))
    %         val_counter = val_counter + 1;
    %     end
    % end
    % 
    % hue_counter = hue_counter * hue_multiplier;
    % sat_counter = sat_counter * saturation_multiplier;
    % val_counter = val_counter * value_multiplier;

    % Get the pdf values associated with that point
    hue_counter = hue_pdf(uint8(pix_hue)+1);
    sat_counter = saturation_pdf(uint8(pix_sat)+1);
    val_counter = value_pdf(uint8(pix_val)+1);

    pdf_point = [hue_counter, sat_counter, val_counter];
    

    % See which peak that pdf point is closest to
    distances = [];
    label_index = [];
    for loc_index = 1: size(locations,1)
        distances = [distances, pdist2(pdf_point, locations(loc_index,:))];
        label_index = [label_index, loc_index];
    end
    
    % pick the closest peak
    min_d = min(distances);

    % pick the label associated to the closest peak
    myLabel_Index = find(min_d == distances);
    pixel = locations(myLabel_Index,:);
    h = pixel(1);
    s = pixel(2);
    v = pixel(3);
    

    segmentIm(pix_num,:) = [h, s, v];

    if(mod(pix_num, 10000) == 0)
        fprintf("%d%% done...\r", 100*pix_num/length(hue_vector));
    end
end
%reshape all this and make a segmented image
segment_hue = reshape(segmentIm(:,1), size(SrcImage,1), size(SrcImage,2));
segment_sat = reshape(segmentIm(:,2), size(SrcImage,1), size(SrcImage,2));
segment_val = reshape(segmentIm(:,3), size(SrcImage,1), size(SrcImage,2));

hsv_image = cat(3, segment_hue, segment_sat, segment_val);

% Convert the HSV image to RGB for display
hsv_image = hsv_image / 255;
segmentIm = hsv2rgb(hsv_image);
segmentIm = segmentIm * 255;
segmentIm = uint8(segmentIm);

end