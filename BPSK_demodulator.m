function r = BPSK_demodulator(y)
    % BPSK demodulator with hard decision
    % Input: y - received symbol
    % Output: r - demodulated bit (0 or 1)
    
    if y > 0
        r = 0;
    else
        r = 1;
    end
end