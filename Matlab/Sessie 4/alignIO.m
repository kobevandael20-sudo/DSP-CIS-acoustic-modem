function [ out_aligned ] = alignIO( out, sync_pulse, fs )
% Aligns output based on a syncronization pulse.
%
% INPUT:
% out           T1x1    Recorded stream of T1 samples.
% sync_pulse    T2x1    Synchronization pulse of T2 samples (your choice of sync_pulse determines T2).
% fs            1x1     Sampling frequency [Hz].
% 
% OUTPUT:
% out_aligned   T3x1    Aligned output of T3 samples.

%% Align I/O
safety_margin = 50; % Safety margin [samples]

out = out(:);
sync_pulse = sync_pulse(:);

[corr,lags] =xcorr(out,sync_pulse); % Find cross-correlation between output and synchronisation pulse
[~,maxIdx]=max(abs(corr)); % Find index of maximum cross-correlation
delay =lags(maxIdx); % Find delay corresponding to that lag of maximum cross-correlation
startIdx =delay+length(sync_pulse)+0.05*fs-safety_margin+1; % Find start index
out_aligned=out(startIdx:end); % Align output
end

