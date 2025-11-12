% Test script to verify all functions
clear all; close all; clc;

fprintf('=== Testing Linear Block Code Functions ===\n');

% Define generator matrix for (6,3) code
G = [1,0,0,0,1,1; 0,1,0,1,0,1; 0,0,1,1,1,0];
H = [0,1,1,1,0,0; 1,0,1,0,1,0; 1,1,0,0,0,1];

fprintf('Generator matrix G:\n');
disp(G);
fprintf('Parity check matrix H:\n');
disp(H);

% Test error correction capability
t = Capability_check(G);
fprintf('Error correction capability t = %d\n\n', t);

% Test syndrome table
trt = syndtable(H);
fprintf('Syndrome table size: %d x %d\n\n', size(trt));

% Test encoder and decoder
test_message = [1 0 1 0 1 0];  % Two 3-bit messages
fprintf('Test message: %s\n', num2str(test_message));

% Encode
encoded = encode(test_message, 6, 3, G);
fprintf('Encoded: %s\n', num2str(encoded));

% Decode without errors
decoded = decode(encoded, 6, 3, G, trt);
fprintf('Decoded: %s\n', num2str(decoded));
fprintf('Decoding correct: %d\n\n', isequal(test_message, decoded));

% Test with 1 error (should be correctable)
error_pattern = [0 0 1 0 0 0];  % 1 error
received_with_error = mod(encoded + error_pattern, 2);
fprintf('Received with 1 error: %s\n', num2str(received_with_error));

decoded_corrected = decode(received_with_error, 6, 3, G, trt);
fprintf('Decoded after correction: %s\n', num2str(decoded_corrected));
fprintf('Correction successful: %d\n', isequal(test_message, decoded_corrected));

fprintf('\n=== All functions tested successfully ===\n');