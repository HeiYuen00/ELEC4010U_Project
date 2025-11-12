% Main simulation for coded communication system using linear block codes
clear all; close all; clc;

fprintf('=== Linear Block Code Simulation ===\n');

% Define generator matrix and parity check matrix for (6,3) code
G = [1,0,0,0,1,1; 0,1,0,1,0,1; 0,0,1,1,1,0];
H = [0,1,1,1,0,0; 1,0,1,0,1,0; 1,1,0,0,0,1];

[k, n] = size(G);
code_rate = k/n;

fprintf('Using (%d,%d) linear block code, code rate = %.2f\n', n, k, code_rate);

% Calculate error correction capability
t = Capability_check(G);

% Generate syndrome table
trt = syndtable(H);

% Simulation parameters
EbN0_dB = 0:1:8;  % Eb/N0 range in dB
min_errors = 100;  % Minimum word errors to collect for each point
max_words = 1e7;   % Maximum words to simulate for each point

BER_coded = zeros(size(EbN0_dB));
WER_coded = zeros(size(EbN0_dB));
WER_bound = zeros(size(EbN0_dB));

fprintf('\nStarting simulation...\n');

for idx = 1:length(EbN0_dB)
    fprintf('Processing Eb/N0 = %d dB... ', EbN0_dB(idx));
    
    % Convert Eb/N0 from dB to linear
    EbN0_linear = 10^(EbN0_dB(idx)/10);
    
    % Calculate noise variance for coded system
    sigma_sq = 1/(2 * code_rate * EbN0_linear);
    sigma = sqrt(sigma_sq);
    
    % Initialize counters
    total_bits = 0;
    total_words = 0;
    bit_errors = 0;
    word_errors = 0;
    
    while (word_errors < min_errors) && (total_words < max_words)
        % Generate random messages (multiple k-bit blocks)
        num_blocks = 1000;  % Process in batches for efficiency
        total_words = total_words + num_blocks;
        
        % Generate messages
        messages = randi([0 1], num_blocks, k);
        messages_vector = reshape(messages', 1, []);
        
        % Encode
        encoded = encode(messages_vector, n, k, G);
        
        % Modulate
        tx_symbols = BPSK_modulator(encoded);
        
        % Add AWGN noise
        noise = sigma * randn(1, length(tx_symbols));
        rx_symbols = tx_symbols + noise;
        
        % Demodulate (hard decision)
        rx_bits = zeros(1, length(rx_symbols));
        for i = 1:length(rx_symbols)
            rx_bits(i) = BPSK_demodulator(rx_symbols(i));
        end
        
        % Decode
        decoded = decode(rx_bits, n, k, G, trt);
        
        % Calculate bit errors
        current_bit_errors = sum(decoded ~= messages_vector);
        bit_errors = bit_errors + current_bit_errors;
        
        % Calculate word errors
        decoded_matrix = reshape(decoded, k, num_blocks)';
        word_errors_batch = sum(any(decoded_matrix ~= messages, 2));
        word_errors = word_errors + word_errors_batch;
        
        total_bits = total_bits + num_blocks * k;
    end
    
    % Calculate BER and WER
    BER_coded(idx) = bit_errors / total_bits;
    WER_coded(idx) = word_errors / total_words;
    
    % Calculate theoretical WER bound (upper bound)
    p = qfunc(1/sigma);  % Crossover probability of BSC
    WER_bound(idx) = 0;
    for i = (t+1):n
        WER_bound(idx) = WER_bound(idx) + nchoosek(n, i) * (p^i) * ((1-p)^(n-i));
    end
    
    fprintf('BER = %.2e, WER = %.2e\n', BER_coded(idx), WER_coded(idx));
end

% Plot results
figure;

% BER comparison
subplot(1,2,1);
semilogy(EbN0_dB, BER_coded, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
grid on;
xlabel('E_b/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('Coded System - BER Performance');
legend('Coded (6,3) system', 'Location', 'southwest');

% WER comparison
subplot(1,2,2);
semilogy(EbN0_dB, WER_coded, 'r-s', 'LineWidth', 2, 'MarkerSize', 6);
hold on;
semilogy(EbN0_dB, WER_bound, 'g--', 'LineWidth', 2);
grid on;
xlabel('E_b/N_0 (dB)');
ylabel('Word Error Rate (WER)');
title('Coded System - WER Performance');
legend('Simulated WER', 'Theoretical Bound', 'Location', 'southwest');

fprintf('\n=== Simulation completed ===\n');

% Display final results table
fprintf('\nSummary Results:\n');
fprintf('Eb/N0 (dB)\tBER\t\tWER\t\tWER Bound\n');
for idx = 1:length(EbN0_dB)
    fprintf('%d\t\t%.2e\t%.2e\t%.2e\n', ...
            EbN0_dB(idx), BER_coded(idx), WER_coded(idx), WER_bound(idx));
end