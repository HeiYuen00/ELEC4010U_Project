function code = encode(msg, n, k, G)
% Linear block code encoder
% Input: msg - row vector of k-bit messages
%        n - codeword length
%        k - message length  
%        G - generator matrix (k x n)
% Output: code - row vector of encoded codewords

msg_length = length(msg);
if mod(msg_length, k) ~= 0
    error('Message length must be divisible by k');
end

num_messages = msg_length / k;
code = zeros(1, num_messages * n);

% Reshape message into k-bit blocks
msg_matrix = reshape(msg, k, num_messages)';

% Encode each message block
for i = 1:num_messages
    message = msg_matrix(i, :);
    codeword = mod(message * G, 2);
    code((i-1)*n+1 : i*n) = codeword;
end

end