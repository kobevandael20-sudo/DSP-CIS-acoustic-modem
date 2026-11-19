%% Cleanup
clear; clc; close all;
%% Parameters.
N = 2048; % Total number of symbols in a single OFDM frame, i.e., the DFT size
Lcp = 500; % Cyclic prefix length [samples].
Nq=4;
M = 2^Nq; % QAM constellation size.
SNR = 150; % SNR of transmission [dB].
fs = 48000; % Sampling frequency [Hz].
channel = 'simulation'; % simulation or acoustic
Nswitch = N+Lcp; % The simulated channel changes every Nswitch number of samples.
smoothing_factor = 0.99; % Smoothing factor for simulated channel (see simulate_channel.m)
%% Construct QAM symbol stream.
% Data blocks
[bitStream, imageData, colorMap, imageSize, bitsPerPixel] = imagetobitstream('image.bmp');
qamStream =qam_mod(bitStream,M);
pilot_bits =randi([0 1],ceil((N/2-1)/2)*Nq,1);
train_block =qam_mod(pilot_bits,M);
%% OFDM modulation
[Tx,nbOFDMsymb] = ofdm_mod_pilots(qamStream,N,Lcp,train_block);
%% Transmit OFDM sequence.
if channel == "simulation"
    aligned_Rx = simulate_channel(Tx, Nswitch,'channel_session7.mat',smoothing_factor);
    aligned_Rx = awgn(aligned_Rx,SNR,'measured');
elseif channel == "acoustic"
    sync_pulse=sinc((-1000:1000)'/20);
    [simin,nbsecs] =initparams(Tx,fs,sync_pulse);
    out =sim('recplay');
    Rx =out.simout.signals.values(:,1);
    aligned_Rx =alignIO(Rx,sync_pulse,fs);
    aligned_Rx =aligned_Rx(1:length(Tx));
end
%% OFDM Demodulate
[rx_qam, CHANNELS] = ofdm_demod_pilots(aligned_Rx,N,Lcp,length(qamStream),train_block,nbOFDMsymb);

%% QAM Demodulate
rx_bits = qam_demod(rx_qam,M);
%% Bit error rate
BER =ber(bitStream,rx_bits)
imageRx =bitstreamtoimage(rx_bits,imageSize,bitsPerPixel);
figure;
subplot(2,1,1);
colormap(colorMap);
image(imageData);
axis image;
title('Original image');
subplot(2,1,2);
colormap(colorMap);
image(imageRx);
axis image;
title('Received image');
figure;
plot(abs(CHANNELS(:,1)));
xlabel('Frequency bin');
ylabel('|H(k)|');
title('Estimated channel response');
grid on;