function [labels, myPeaks] = meanshift(data, r)

fprintf("Meanshift:\n");

labels = zeros(length(data),1);  % Create flags for each pixel
myPeaks = [;;];                     % Create empty arrays for the peaks

% Start checking pixels that have not been flagged
for index=1:size(data,1)

    if(labels(index) == 0)   % Only check if it hasn't been flagged
        [peaklocation,newFlags] = findpeak(data, index, r);
        fprintf("=== peaklocation = %d %d %d\n", peaklocation);
        % flags = flags | newFlags; % Update knowledge of flags

        % Check whether we have received any peaks yet
        % this is so that we don't add repeated peaks
        if (isempty(myPeaks)) % If no this is the first peak
            myPeaks = [myPeaks, peaklocation];  % add it to the list
            label = 1;                          % This label is the first one
        else
        % Otherwise, if we had found peaks before
            
            % Check if this peak is one we have seen before
            peakExists = find(all(myPeaks == peaklocation, 2));
            
            % If we had not seen it before
            if (isempty(peakExists))
                myPeaks = [myPeaks; peaklocation];
                label = find(all(myPeaks == peaklocation, 2));
            else
                % If we had seen it, then we know what it's label should be
                label = peakExists;
            end
        end
        
        % Check the list of labels
        for i = 1:length(labels)
            % If the flags were set for the current peak, then
            % we store the label
            if(newFlags(i) == 1)
                labels(i) = label;
            end
        end
    end
end

fprintf("# of Peaks = %d\n", size(myPeaks,1));
for i =1:size(myPeaks,1)
    plot3(myPeaks(i,1), myPeaks(i,2), myPeaks(i,3), 'o', 'MarkerSize', 10, 'MarkerFaceColor', 'magenta');
end


end