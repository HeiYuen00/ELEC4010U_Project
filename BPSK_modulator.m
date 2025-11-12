function x = BPSK_modulator(c)
    % BPSK modulator: maps 0 -> +1, 1 -> -1
    % Input: c - binary digit (0 or 1)
    % Output: x - modulated symbol
    
    x = 1 - 2 * c;

end