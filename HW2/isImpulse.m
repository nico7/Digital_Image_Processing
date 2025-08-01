function [noiseDesition, mean] = isImpulse(window)

[h,w]=size(window);
midwindow = ((h-1)/2) + 1;
%[stats]1 contain the statistical calculations including the middle pixel
%[stats]2 contain the statistical calculations excluding the middle pixel
sum1 = 0;
sum2 = 0;

for i=1:h
    for j = 1:w
            sum1 = sum1 + window(i,j);  
            if(~((i == j) && (i == midwindow))) % if not at the middle pixel
                sum2 = sum2 + window(i, j);
            end
    end
end

avg1 = sum1/(w*h);
avg2 = sum2/((w*h)-1);


variance1 = 0;
variance2 = 0;
for i=1:h
    for j=1:w
        temp_var1 = (window(i, j) - avg1)^2;
        temp_var1 = temp_var1 / (w*h);
        variance1 = variance1 + temp_var1;

        if(~((i == j) && (i == midwindow))) % if not at the middle pixel
                temp_var2 = (window(i,j) - avg2)^2;
                temp_var2 = temp_var2 / ((w*h)-1);
                variance2 = variance2 + temp_var2;
        end
    end
end

if(variance1 > variance2)
    noiseDesition = true;
    mean = uint8(avg1);
else
    noiseDesition = false;
    mean = window(midwindow, midwindow);
end

%fprintf("mean1 = %f\nvar1 = %f\n", avg1, variance1);


end