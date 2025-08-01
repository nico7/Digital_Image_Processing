function [peaklocation, flag] = findpeak(data, indx, r)

%fprintf("findpeak:\n");

done = 0;       % Flag that tells the program when to stop
counter = 0;    % Counter to ensure this doesn't run forever if I have a bug
threshold = 1e-10;  % Threshold for detecting convergence of means
flag = zeros(length(data),1);   % Create local array of flags

mean = data(indx, :);       % Use center of window as initial mean

while(done == 0)            % While not done:

    counter = counter + 1;  % Keep track of iterations
    numsum = 0;             % numerator of KDE
    densum = 0;             % denominator of KDE


 %   fprintf("Iteration #%d\n", counter);
  %  fprintf("Beggining Index = %d\n", myIndex);

    % Go through every pixel in the window
    for i = 1:length(data)
        % Calculate the distance of each point in the data to make sure
        % whether it is in the radius of the sphere (within the bandwidth)
        delta = pdist2(mean,data(i, :));
        %fprintf("Δ = %d\n", delta);
        if(delta <= r)
            %fprintf("flag(%d) = 1\n", i);
            flag(i) = 1;    % Mark pixel as checked

            % Calculate weighted mean of the window using gaussian kernel

            g = kernel(delta, r);
            numsum = numsum + (data(i, :) .* g);
            densum = densum + g;

        end
    end


    % Hold older value of mean to determine convergence
    oldMean = mean;
    %oldIndex = myIndex;

    % Calculate new mean
    mean = numsum./densum;

    % Find pixel that is closest to the new mean

    % Check for convergence
    if (norm(oldMean - mean) <= threshold)

        %plot3(mean(1), mean(2), mean(3), 'o', 'MarkerSize', 20, 'MarkerFaceColor', 'magenta');
        peaklocation = mean;
        done = true;
    end


    if(counter > length(data))
        done = true;

        fprintf("Failure at indx = %d!\n", indx);
    end
end % while(1)
end

