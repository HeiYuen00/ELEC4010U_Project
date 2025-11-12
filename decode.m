function msg_hat = decode(R, n, k, G, trt)
% Linear block code decoder using syndrome decoding
% Input: R - row vector of received n-bit words
%        n - codeword length
%        k - message length
%        G - generator matrix (k x n)
%        trt - syndrome decoding table
% Output: msg_hat - row vector of decoded messages

R_length = length(R);
if mod(R_length, n) ~= 0
    msg_hat = zeros(1, k);
    msg_hat(1) = 1;  % Error code
    warning('Input length not divisible by n, returning error code');
    return;
end

% Get parity check matrix from generator matrix (assuming systematic form)
P = G(:, k+1:end);
H = [P' eye(n-k)];

num_words = R_length / n;
msg_hat = zeros(1, num_words * k);

% Reshape received vector into n-bit blocks
R_matrix = reshape(R, n, num_words)';

for i = 1:num_words
    received_word = R_matrix(i, :);
    
    % Calculate syndrome
    syndrome = mod(received_word * H', 2);
    
    % Convert syndrome to decimal index
    syndrome_str = num2str(syndrome);
    syndrome_dec = bin2dec(syndrome_str);
    
    % Get error pattern from syndrome table
    error_pattern = trt(syndrome_dec + 1, :);
    
    % Correct errors
    corrected_word = mod(received_word + error_pattern, 2);
    
    % Extract systematic part (first k bits) as decoded message
    decoded_message = corrected_word(1:k);
    msg_hat((i-1)*k+1 : i*k) = decoded_message;
end

end