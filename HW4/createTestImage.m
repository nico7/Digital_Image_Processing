% Define the dimensions of the image
image_height = 256; % Number of distinct values for each color channel
image_width = 256;  % Number of distinct values for each color channel
outImgSize = 4096;   % Desired output image size

% Generate indices for each color channel
[r, g, b] = ndgrid(0:image_height-1, 0:image_width-1, 0:image_width-1);

% Concatenate the indices into an image
image = cat(3, r, g, b);

% Reshape the image
%image = reshape(image, [], 3);

% Concatenate blue, green, and red channels for each pixel
%concatenated_values = image(:,3) + image(:,2)*256 + image(:,1)*256^2;

% Sort the concatenated values
%[sorted_concatenated_values, indices] = sort(concatenated_values);

% Rearrange the pixels in the original image based on the sorted indices
%sorted_image = image(indices, :);



% Create the final image
final_image = reshape(image, [outImgSize, outImgSize, 3]);

% Display the final sorted image
imshow(uint8(final_image));

