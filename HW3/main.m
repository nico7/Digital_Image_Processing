% Note that each of the blurring types has 2 experiments:
% Motion Blur can have the normal experiment (DIFF_ANGLE = 0) or 
%             the experiment where we change the angle a little
%             by changing the value of DIFF_ANGLE
% Gaussian Blur can have the normal experiment (SWAPPING=false)
%             in the _myWiener.m_ file, or it could swap the 
%             PSF size with the standard deviation by setting
%             SWAPPING = true
% Average Blur can have the normal experiment
%             (MOTION_AVERAGE = false) in the _myWiener.m_ file,
%             or it could be treated as a motion average by 
%             setting MOTION_AVERAGE = true


SNR = 0.0001;     % Change this value to change the Wiener filter
                  % Is this regularization?
DIFF_ANGLE = 0;   % Change this value to offset the angle

images = ["blurred_lena_m135_19.bmp" "blurred_lena_m33_29.bmp" ...
          "blurred_lena_g_19_7.bmp"  "blurred_lena_g_11_3.bmp" ...
          "blurred_lena_av19.bmp"    "blurred_lena_av9.bmp"];
refimage = imread("lena.bmp");
grayImage = rgb2gray(refimage);

for i=1:length(images)
    fprintf("%s: ", images(i));
    imname = images(i);
    imname = imname{1};
    params = split(imname(14:end), '_');

    first_param = params(1);
    first_letter = first_param{1}(1);
    if (first_letter == 'm')
        second_param = split(params(2), '.');
        theta = str2num((first_param{1}(2:end)));
        len = str2num(second_param{1});
        fprintf("theta = %d, len = %d\n", theta, len);
    elseif first_letter == 'g'
        theta = str2num((params{2}(1:end)));
        len =split(params{end}, '.');
        len = str2num(len{1});

        fprintf("theta = %d, len = %d\n", theta, len);
    else %% if first_param == 'a'
        theta = 0;

        len = split(first_param{1}(3:end), '.');
        len = str2num(len{1});
        fprintf("len = %d\n", len);

    end

    finalImg = myWiener(images(i), len, theta + DIFF_ANGLE, SNR);
    finalSNR = mysnr(grayImage, finalImg);
    fprintf("For %s:\nSNR = %f\n", images(i), finalSNR);
end
