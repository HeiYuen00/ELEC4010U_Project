% Uncoded BPSK system simulation
clear all; close all; clc;

% Simulation parameters
num_bits = 5e6;  % Total number of bits to simulate
EbN0_dB = 0:1:10;  % Eb/N0 range in dB
BER_sim = zeros(size(EbN0_dB));
BER_analytical = zeros(size(EbN0_dB));

% For uncoded system, code rate = 1 (k/n = 1)
k = 1; n = 1;
code_rate = k/n;

for idx = 1:length(EbN0_dB)
    % Convert Eb/N0 from dB to linear
    EbN0_linear = 10^(EbN0_dB(idx)/10);
    
    % Calculate noise variance
    sigma_sq = 1/(2 * code_rate * EbN0_linear);
    sigma = sqrt(sigma_sq);
    
    % Generate random bits
    tx_bits = randi([0 1], 1, num_bits);
    
    % Modulate
    tx_symbols = BPSK_modulator(tx_bits);
    
    % Add AWGN noise
    noise = sigma * randn(1, num_bits);
    rx_symbols = tx_symbols + noise;
    
    % Demodulate
    rx_bits = zeros(1, num_bits);
    for i = 1:num_bits
        rx_bits(i) = BPSK_demodulator(rx_symbols(i));
    end
    
    % Calculate BER
    bit_errors = sum(rx_bits ~= tx_bits);
    BER_sim(idx) = bit_errors / num_bits;
    
    % Analytical BER
    BER_analytical(idx) = qfunc(1/sigma);
    
    fprintf('Eb/N0 = %d dB: BER_sim = %e, BER_analytical = %e\n', ...
            EbN0_dB(idx), BER_sim(idx), BER_analytical(idx));
end

% Plot results
figure;
semilogy(EbN0_dB, BER_sim, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
hold on;
semilogy(EbN0_dB, BER_analytical, 'r--', 'LineWidth', 2);
grid on;
xlabel('E_b/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('Uncoded BPSK System Performance');
legend('Simulated BER', 'Analytical BER', 'Location', 'southwest');