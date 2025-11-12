function trt = syndtable(H)
% Generate syndrome decoding table
% Input: H - parity check matrix (n-k x n)
% Output: trt - decoding table

[n_k, n] = size(H);

% Calculate error correction capability
% First get G from H (assuming systematic form)
P = H(:, 1:n_k)';  % Extract P^T and transpose to get P
G = [eye(n_k) P];   % Generator matrix G = [I|P]
t = Capability_check(G);

% Generate all possible error patterns with up to t errors
all_error_patterns = [];
for num_errors = 0:t
    % Generate all combinations of error positions
    error_positions = nchoosek(1:n, num_errors);
    num_combinations = size(error_positions, 1);
    
    for i = 1:num_combinations
        error_pattern = zeros(1, n);
        error_pattern(error_positions(i, :)) = 1;
        all_error_patterns = [all_error_patterns; error_pattern];
    end
end

num_patterns = size(all_error_patterns, 1);
trt = zeros(2^(n_k), n);  % Initialize decoding table

% Calculate syndromes for all error patterns
for i = 1:num_patterns
    error_pattern = all_error_patterns(i, :);
    syndrome = mod(error_pattern * H', 2);
    
    % Convert syndrome to decimal index
    syndrome_str = num2str(syndrome);
    syndrome_dec = bin2dec(syndrome_str);
    
    % Store in table (index + 1 because MATLAB indices start at 1)
    trt(syndrome_dec + 1, :) = error_pattern;
end

fprintf('Syndrome table generated with %d error patterns (up to t=%d errors)\n', ...
        num_patterns, t);

end