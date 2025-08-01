%% Select Source Image


% Prompt the user to select an image file
[srcFilename, srcFilepath] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.gif', 'Image Files (*.jpg, *.jpeg, *.png, *.bmp, *.gif)'}, 'Select Source Image');

% Check if the user canceled the operation
if isequal(srcFilename,0) || isequal(srcFilepath,0)
    disp('User canceled the operation');
    return;
end

% Read the selected image file
oSrcImage = imread(fullfile(srcFilepath, srcFilename));
figure;
imshow(oSrcImage);
title('Original Src')
oSrcImage = double(oSrcImage);

%% Select Target Image

% Prompt the user to select an image file
[dstFilename, dstFilepath] = uigetfile({'*.jpg; *.jpeg; *.png;*.bmp;*.gif', 'Image Files (*.jpg, *.jpeg, *.png, *.bmp, *.gif)'}, 'Select Target Image');

% Check if the user canceled the operation
if isequal(dstFilename,0) || isequal(dstFilepath,0)
    disp('User canceled the operation');
    return;
end

% Read the selected image file
oDstImage = imread(fullfile(dstFilepath, dstFilename));
figure;
imshow(oDstImage);
title('Original Target')
oDstImage = double(oDstImage);

[dstHeight, dstWidth, channels] = size(oDstImage);


for i = 1

    if(i == 1)
        srcImage = oSrcImage;
        dstImage = oDstImage;
        descString = "RBG ";
    elseif (i == 2)
        srcImage = rgb2hsv(oSrcImage);
        dstImage = rgb2hsv(oDstImage);
        descString = "HSV ";
    else
        srcImage = rgb2lab(oSrcImage);
        dstImage = rgb2lab(oDstImage);
        descString = "lαβ ";
    end

    %% %%%%%%%%%%%%%%%%%%% Now calculate Statistics %%%%%%%%%%%%%%%%%

    %% Source Image %%%

    % Vectorize src's red channel
    crs = srcImage(:, :, 1);
    crs = crs(:);

    % Find mean of src's red channel
    rs = mean(crs);

    % Vectorize src's green channel
    cgs = srcImage(:, :, 2);
    cgs = cgs(:);

    % Find mean of src's green channel
    gs = mean(cgs);

    % Vectorize src's blue channel
    cbs = srcImage(:, :, 3);
    cbs = cbs(:);

    % Find mean of src's blue channel
    bs = mean(cbs);

    % Get Source Matrix
    S = horzcat(crs, cgs, cbs);

    % Get covariance matrix for S
    Cs = cov(S);

    % Singular Value Decomposition
    [Us, Ds, Vs] = svd(Cs);

    % Building the 4x4 Matrices
    Ms = eye(4);
    Ms(1, 4) = rs;
    Ms(2, 4) = gs;
    Ms(3, 4) = gs;

    zero_column = [0.0, 0.0, 0.0]';
    zeroRow_with_one = [0, 0, 0, 1];

    Rs = horzcat(Us, zero_column);
    Rs = vertcat(Rs, zeroRow_with_one);

    Ws = sqrt(Ds);
    Ws = horzcat(Ws, zero_column);
    Ws = vertcat(Ws, zeroRow_with_one);

    %% Destination Image %%

    % Vectorize dst's red channel
    crt = dstImage(:, :, 1);
    crt = crt(:);

    % Find mean of src's red channel
    rt = mean(crt);

    % Vectorize src's green channel
    cgt = dstImage(:, :, 2);
    cgt = cgt(:);

    % Find mean of src's green channel
    gt = mean(cgt);

    % Vectorize src's blue channel
    cbt = dstImage(:, :, 3);
    cbt = cbt(:);

    % Find mean of src's blue channel
    bt = mean(cbt);

    % Get Target Matrix
    T = horzcat(crt, cgt, cbt);

    % Get covariance matrix for T
    Ct = cov(T);

    % Singular Value Decomposition
    [Ut, Dt, Vt] = svd(Ct);

    % Building the 4x4 Matrices
    Mt = eye(4);
    Mt(1, 4) = -rt;
    Mt(2, 4) = -gt;
    Mt(3, 4) = -gt;

    Rt = horzcat(Ut, zero_column);
    Rt = vertcat(Rt, zeroRow_with_one);
    Rt = inv(Rt);

    Wt = sqrt(Dt);

    % Initialize the 'reciprocal' diagonal matrix
    Wt_rec = zeros(size(Wt));

    % Find the indices where Wt is non-zero
    nonzero_indices = (Wt ~= 0);

    % Take the reciprocal of each non-zero element
    Wt_rec(nonzero_indices) = 1 ./ Wt(nonzero_indices);

    Wt = Wt_rec;
    Wt = horzcat(Wt, zero_column);
    Wt = vertcat(Wt, zeroRow_with_one);


    %% Now we build the equation %%%

    F = Ms * Rs * Ws * Wt * Rt * Mt;



    % Create a row vector of ones with the same number of columns as A
    ones_row = ones(1, size(T', 2));

    % Concatenate the row vector of ones with the original matrix A
    Ta = [T'; ones_row];


    %% Obtain New Image

    Tnew = F * Ta;

    TnewR = reshape(Tnew(1, :), [dstHeight, dstWidth]);
    TnewG = reshape(Tnew(2, :), [dstHeight, dstWidth]);
    TnewB = reshape(Tnew(3, :), [dstHeight, dstWidth]);

    Tnew = cat(3, TnewR, TnewG, TnewB);

    % Round the pixels
    Tnew = round(Tnew);

    % Cast pixels to uint8
    Tnew = uint8(Tnew);
  
    figure;
    imshow(Tnew);
    title(descString + "Output");


end