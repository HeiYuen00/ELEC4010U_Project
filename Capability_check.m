function t = Capability_check(G)
% Calculate error correction capability t of a linear block code
% Input: G - generator matrix (k x n)
% Output: t - error correction capability

[k, n] = size(G);

% Generate all possible codewords
all_messages = dec2bin(0:2^k-1) - '0';
num_codewords = size(all_messages, 1);

% Calculate all codewords
codewords = zeros(num_codewords, n);
for i = 1:num_codewords
    codewords(i, :) = mod(all_messages(i, :) * G, 2);
end

% Find minimum Hamming weight (excluding all-zero codeword)
min_weight = n;  % Initialize with maximum possible weight

for i = 2:num_codewords  % Start from 2 to exclude all-zero codeword
    weight = sum(codewords(i, :));
    if weight < min_weight
        min_weight = weight;
    end
end

% Calculate error correction capability
d_min = min_weight;
t = floor((d_min - 1) / 2);

fprintf('Minimum Hamming weight: %d\n', d_min);
fprintf('Error correction capability t: %d\n', t);

end