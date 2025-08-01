%
% Complete this matlab script to perform the steps as instructed
%
%
ITERATIONS = 1
Levels = 10   % This is for the for loop that will look at noise vs snr

NOISE_LVL = 0.07;
%MODE = 'replicate'; 
MODE = 0

KERNEL_SIZE = 3;


for n = 1:Levels
    noise_setting(n) = NOISE_LVL * 100
    % Setting up the padding
    padding = fix((KERNEL_SIZE - 1)/2);
    fprintf("Padding = %d\n", padding);

    % Read the image
    im = imread('einstein.png');

    % Show image
    %imshow(im)

    % Create noisy image
    %figure
    noisyIm = imnoise(im,'salt & pepper', NOISE_LVL);
    %imshow(noisyIm)

    % Create padded array for normal image
    imArray = double(im);
    imArray = padarray(imArray, [padding padding], MODE, 'both');
    pimg = (uint8(imArray));

    % Show original image (with padding)
    imshow(pimg)
    title('Padded original');

    % Create padded array for noisy image
    nImArray = double(noisyIm);
    nImArray = padarray(nImArray, [padding padding], 0, 'both');

    nimg = (uint8(nImArray));
    %subplot(1, 3, 2);

    figure
    % Show the noisy image (with padding)
    imshow(nimg)
    title('Padded noisy');


    % Using our filter
    nimg = switchmedfilt2(nImArray, KERNEL_SIZE);

    % Creating a possible graph of SNR vs iterations
    snr = zeros(ITERATIONS, 1);
    snr(1) = mysnr(im, nimg((padding+1):end-padding, (padding+1):end-padding));
    for i=2:ITERATIONS
        nimg = switchmedfilt2(nimg, KERNEL_SIZE);
        snr(i) = mysnr(im, nimg((padding+1):end-padding, (padding+1):end-padding));
    end
    loop_snr(n) = snr;
    %subplot(1, 3, 3)
    figure;

    % Show filtered Image (with padding)
    imshow(uint8(nimg))
    title('Filtered Image');

    figure;

    % Show SNR graph
    bar(snr)
    xlabel('iteration');
    ylabel('dB');
    title('SNR vs Iteration');

    figure;

    % Show SNR comparison between our filter and MATLAB's medfilt2
    scatter(NOISE_LVL *100, snr, 'filled');
    hold on

    % Using MATLAB's medfilt2
    matlabFilt = medfilt2(noisyIm, [KERNEL_SIZE KERNEL_SIZE]);

    % Calculate SNR of MATLAB's medfilt2
    matSnr = mysnr(im, matlabFilt);

    %imshow(matlabFilt);
    scatter(NOISE_LVL * 100, matSnr, 'filled')
    legend('myFilter', 'medfilt2', 'location', 'best')
    title('Noise vs SNR')
    xlabel('Noise level %')
    ylabel('dB')
    ylim([0 20])

    NOISE_LVL = NOISE_LVL + 0.05
end

figure;
plot(noise_setting, loop_snr, '-o')
xlabel('Noise (%)')
ylabel('SNR (dB)')