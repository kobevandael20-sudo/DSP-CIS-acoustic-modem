% Training frames for channel estimation and equalization 
%% Cleanup
clear; clc; close all;

%% Parameters
fs = 48000; % Sampling frequency [Hz]
N = 2048; % Total number of symbols in a single OFDM frame, i.e., the DFT size
Lcp = 500; % Cyclic prefix length [samples]
Nq=4;
M = 2^Nq; % QAM constellation size
SNR = Inf; % SNR of transmission [dB]
% Only adjust the next variable Session 6 onwards
acoustic_transmission = 1; % If 1 acoustic transmission occurs, if 0 a simulated transmission.

%% Construct train block.
train_bits=randi([0 1], (N/2-1) *Nq, 1); % Generate a random vector of bits corresponding to a single OFDM frame
train_block= qam_mod(train_bits, M);
train_block= train_block(:);
train_stream= repmat(train_block, 100, 1);
Tx = ofdm_mod(train_stream, N, Lcp);
Tx = Tx(:);
%% Transmit train block.
if ~acoustic_transmission % Exercise 5.3
    load('channel_session4.mat');
    aligned_Rx = fftfilt(h,Tx);
    aligned_Rx = awgn(aligned_Rx,SNR);
else % Exercise 6.1
    sync_pulse=sinc((-1000:1000)'/20);
    [simin,nbsecs] = initparams(Tx,fs,sync_pulse);
    out = sim('recplay');
    Rx = out.simout.signals.values(:,1);
    aligned_Rx=alignIO(Rx,sync_pulse,fs); % Align input and output
    aligned_Rx = aligned_Rx(1:length(Tx));
end

%% OFDM Demodulate
ON_OFF_mask = ones(N/2-1,1);

[rxQamStream, ~,est_channel] = ofdm_demod(aligned_Rx, N, Lcp,length(train_stream),ON_OFF_mask,train_block); 
%% QAM Demodulate
rx_bits = qam_demod(rxQamStream,M);

%% BER
BER=ber(repmat(train_bits,100,1),rx_bits)
%% Plot (real and) estimated channel.
if ~acoustic_transmission
    figure;
    subplot(2,1,1)
    plot(h);
    title('Real impulse response')
    xlabel('Sample')
    ylabel('Amplitude')
    subplot(2,1,2)
    plot(abs(fft(h,N)));    
    title('Real frequency response')
    xlabel('Frequency bin')
    ylabel('|H(k)|')
end

figure;
subplot(2,1,1)
plot(real(ifft([0; est_channel; 0; conj(flipud(est_channel))])));
title('Estimated impulse response')
xlabel('Sample')
ylabel('Amplitude')
subplot(2,1,2)
plot(abs([0; est_channel; 0; conj(flipud(est_channel))]));
title('Estimated frequency response')
xlabel('Frequency bin')
ylabel('|H(k)|')
