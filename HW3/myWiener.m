function deblurredim = myWiener(imname, len, theta, SNR)
%Function to restore the image using Wiener Filter
%
% INPUTS:
%
% imname:       Name of the input blurred image file in the current directory
% theta:        For motion blur this is the blurring angle. 
%               For Gaussian Blur this is the standard deviation
%               For average blur, this is ignored
% len:          Blur length (width of the PSF) 
% SNR:          signal to noise ratio
%
% OUTPUT:
% deblurredim:  Restored image
%


%%% NOTE: I added the SWAPPING because I noticed I get better gaussian
%%% reverse filtering if I swap the theta and the len (unlike the homework
%%% directions)
SWAPPING = true; % Change this to swap len and theta for gaussian blur


MOTION_AVERAGE = false;
% Load the input image using matlab's "imread" function
img = imread(imname);

%%% title_name is used to label the images as they are shown
title_name = strrep(imname, "blurred_lena_", "Lena: ");
title_name = strrep(title_name, "_", " ");
title_name = strrep(title_name, ".bmp", "");

% Filter the input image using matlab's "medfilt2" 
% or using your SMF function with a 3x3 window
filtimg = medfilt2(img, [3 3]);
figure;
imshow(filtimg);  % Show input image
if SWAPPING == true
    title_str = " | θ=" + len + " | len= " + theta;
else
    title_str = " | θ=" + theta + " | len= " + len;
end
title(title_name + " unf" + title_str);
% Transform the filtered image to the Fourier domain using matlab's "fft2"
fftimg = fft2(filtimg);

% Create the PSF of the degradation using matlab's fspecial function
% The type of PSF and its parameters will depend on the input test image 
% (see above).


%%% I am using the params variable to determine which kind of PSF I will
%%% use
params = split(imname{1}(14:end), '_');

first_param = params{1}(1);  % Get the first letter shown 
                             % after the second '_'

if first_param == 'm'
   PSF = fspecial("motion", len, theta);
elseif first_param == 'g'
   if SWAPPING == true
        PSF = fspecial("gaussian", theta, len);
   else
        PSF = fspecial("gaussian", len, theta);
   end
else %% if first_param == 'a'

   if MOTION_AVERAGE == true
       PSF = fspecial("motion", len, 90);
       PSF1 = fspecial("motion", len, 0);
   else
       PSF = fspecial("average", len);
   end
end

   
% Convert the PSF to OTF of the same width and height as the input image
% using matlab's psf2otf function (make sure you make the OTF the correct
% size)
 OTF = psf2otf(PSF,size(img));

 if MOTION_AVERAGE == true
    OTF1 = psf2otf(PSF1, size(img));
 end
% Find the zeros of the OTF and replace them with eps 
%(eps is a reserved word in matlab for the smallest number that your 
% computer can represent) 
for i=1:size(OTF)
    for j=1:size(OTF)
        if OTF(i,j) == 0
            OTF(i,j) = eps;
        end
    end
end
if MOTION_AVERAGE == true
    for i=1:size(OTF1)
        for j=1:size(OTF1)
            if OTF1(i,j) == 0
                OTF1(i,j) = eps;
            end
        end
    end
end
% Find the conjugate of the OTF using matlabs conj function and then use
% the equation provided in the assignment description to find the wiener
% filter H
OTFconj = conj(OTF);

Hnum = OTF.*OTFconj;
Hden = Hnum + SNR;     % reuse Hnum since the numerator 
                       % is part of the denominator
Hden = OTF.*Hden;

H = Hnum./Hden;


if MOTION_AVERAGE == true
    OTF1conj = conj(OTF1);
    Hnum1 = OTF1.*OTF1conj;
    Hden1 = Hnum1 + SNR;
    Hden1 = OTF1.*Hden1;
    H1 = Hnum1./Hden1;
end
% Deblur the fourier transform of the image using the Wiener filter H
% (pointwise multiplication using .*)

    deblurfft = fftimg.*H;


% Inverse Fourier transform the debulrred Fourier image and extract the
% real part. Use ifft2 and real.

deblurredim = ifft2(deblurfft);
deblurredim = real(deblurredim);


% I have included the following two lines for further image enhancement in
% terms of image contrast and dynamic range. 
% No need to alter these. 
% I assumed that the output from the previous step is called deblurredim 

% Use matlab's adapthisteq function to adjust histogram
deblurredim = adapthisteq(rescale(deblurredim,0,1),'clipLimit',eps,'Distribution','exponential');
% Use matlab's imadjust function to adjust dynamic range between [0 1]
deblurredim = imadjust(deblurredim,stretchlim(deblurredim),[0 1]);

% Doing it all over again for the second angle
if MOTION_AVERAGE  == true
    deblurredim1fft = fft2(deblurredim);
    deblurfft2 = deblurredim1fft.*H1;
    deblurredim2 = ifft2(deblurfft2);
    deblurredim2 = real(deblurredim2);
    deblurredim = adapthisteq(rescale(deblurredim2,0,1),'clipLimit',eps,'Distribution','exponential');
    deblurredim = imadjust(deblurredim,stretchlim(deblurredim),[0 1]);
end


figure;
imshow(deblurredim);
title(title_name + " filt" + title_str);
end