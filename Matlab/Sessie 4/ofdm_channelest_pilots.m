
% Channel estimation using pilot tones
%% Cleanup
clear; clc; close all;

%% Parameters
fs = 48000;
N = 2048;
Lcp = 500;
Nq = 4;
M = 2^Nq;
SNR = Inf;
nbOFDMsymb = 100;
acoustic_transmission = 1;

%% Construct training frames
ON_OFF_mask = zeros(N/2-1,1);
ON_OFF_mask(1:2:end) = 1;
train_bits = randi([0 1],sum(ON_OFF_mask)*Nq,1);
train_block = qam_mod(train_bits,M);
train_block = train_block(:);
train_stream = repmat(train_block,nbOFDMsymb,1);
Tx = ofdm_mod(train_stream,N,Lcp,ON_OFF_mask);
Tx = Tx(:);
%% Transmit
if ~acoustic_transmission
    load('channel_session4.mat','h');
    aligned_Rx = fftfilt(h,Tx);
    aligned_Rx = awgn(aligned_Rx,SNR,'measured');
else
    sync_pulse = sinc((-1000:1000)'/20);
    [simin,nbsecs] = initparams(Tx,fs,sync_pulse);
    out=sim('recplay');
    Rx = out.simout.signals.values(:,1);
    aligned_Rx = alignIO(Rx,sync_pulse,fs);
    aligned_Rx = aligned_Rx(1:length(Tx));
end

%% OFDM demodulation and channel estimation
[rxQamStream,CHANNELS]=ofdm_demod_pilots(aligned_Rx,N,Lcp,length(train_stream),train_block,nbOFDMsymb);

%% QAM demodulation
rx_bits = qam_demod(rxQamStream,M);

%% BER
BER = ber(repmat(train_bits,nbOFDMsymb,1),rx_bits)

%% Plot channel
est_channel = mean(CHANNELS,2);

if ~acoustic_transmission
    H = fft(h,N);
    figure;
    plot(abs(H(2:N/2)));
    hold on;
    plot(abs(est_channel));
    legend('Real channel','Estimated channel');
    title('Channel frequency response');
    xlabel('Frequency bin');
    ylabel('|H(k)|');
    grid on;
end

figure;
subplot(2,1,1)
plot(real(ifft([0; est_channel; 0; conj(flipud(est_channel))])));
title('Estimated impulse response');
xlabel('Sample');
ylabel('Amplitude');

subplot(2,1,2)
plot(abs(est_channel));
title('Estimated frequency response');
xlabel('Frequency bin');
ylabel('|H(k)|');

