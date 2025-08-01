r = 10;


% Prompt the user to select an image file
[srcFilename, srcFilepath] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.gif', 'Image Files (*.jpg, *.jpeg, *.png, *.bmp, *.gif)'}, 'Select Source Image');

% Check if the user canceled the operation
if isequal(srcFilename,0) || isequal(srcFilepath,0)
    disp('User canceled the operation');
    return;
end

% Read the selected image file
SrcImage = imread(fullfile(srcFilepath, srcFilename));
fprintf("Read image");


rgb_image = meanshiftSegment(SrcImage, r);

% Display the resulting image
figure;
imshow(rgb_image);

% Construct a graph representation
graph = construct_graph(SrcImage);

% Perform graph cut segmentation
segmentation = graph_cut(graph);

% Postprocess the segmentation (if needed)
figure;
% Visualize the results
imshow(segmentation);