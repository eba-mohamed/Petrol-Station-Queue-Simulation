function r = lcg(seed, a, c, m, n)
    % lcg - Generates 'n' pseudorandom numbers using Linear Congruential Generator
    %
    % Inputs:
    %   seed - Initial seed value (X0)
    %   a    - Multiplier
    %   c    - Increment
    %   m    - Modulus
    %   n    - Number of random values to generate
    %
    % Output:
    %   r    - 1 × n array of normalized random numbers in [0, 1)

    r = zeros(1,n);
    r(1) = seed;
    for i = 2:n
        r(i) = mod((a * r(i-1) + c), m);
    end
    r = r / m;  % Normalize values to range [0, 1)
end
