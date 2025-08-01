function denoisedim=switchmedfilt2(noisyim,wsize)
% 
% This function takes as input a noisy image (noisyim) and the window size
% (wsize) to perform Switching Median Filtering on the noisy image, and
% outputs the denoised image (denoisedim) with the resulting value of the
% signal-to-noise (snrval)
%
% Read the instructions carefully to implement this function.
% 
% write a separate matlab script to call this function for testing and 
% saving the results for each step, as instructed
%

% Get the image dimensions
[h,w]=size(noisyim);
% It's always a good idea to allocate space for the output
denoisedim=zeros(size(noisyim));

half_window_size = 1 + fix((wsize-1)/2);
kernel = [0 0 0; 0 0 0; 0 0 0];

%fprintf("Initial: i = j = %d\n", 1+(wsize-1));
% replicate pad the image
for i=1+(wsize-1)/2:h-(wsize-1)/2
    for j=1+(wsize-1)/2:w-(wsize-1)/2
        % do SMF
        
        for k = 1:wsize
            for l = 1:wsize
                kernel(k,l) = noisyim(i + k - half_window_size, j + l - half_window_size);
            end
        end

        [isNoisy, newValue] = isImpulse(kernel);

        denoisedim(i, j) = uint8(newValue);
        % if(isNoisy == true)
        %     denoisedim(i, j) = uint8(newValue);
        % else
        %     denoisedim(i, j) = uint8(noisyim(i, j));
        % end

    end
end
%fprintf("Initial: i = j = %d\n", i);
%make sure you round and cast denoisedim as unsigned 8-bit integer

end
