function k = kernel(x, radius)
k = exp(-(x.^2) / (2 * radius^2));

end