% Transmission of a picture across the channel
%% Cleanup
clear; close all; clc;

%% Parameters.
N = 2048; % Total number of symbols in a single OFDM frame, i.e., the DFT size
Lcp = 500; % Cyclic prefix length [samples].
Nq=4;
M = 2^Nq; %  constellation size.
SNR = 10; % SNR of transmission [dB].
Lt =5; % Number of training frames.
Ld =5; % Number of data frames.
fs = 48000; % Sampling frequency [Hz].
channel ='acoustic'; % acoustic or simulation

% Bitloading
ON_OFF_mask =ones(N/2-1,1); % Default all bins to one for regular transmission
bitloading_flag =1; % If 1 then on-off/adaptive bitloading is enabled.
bitloading_type ='on-off'; % on-off or adaptive 
BW_usage = 0.9; % Fraction of bins to use for on-off bitloading
Nswitch = (Lt+Ld)*(N+Lcp); % The simulated channel changes every Nswitch number of samples.
smoothing_factor = .99; % Smoothing factor for simulated channel (see simulate_channel.m)

%% Determine bit loading
% Channel estimation based on a dummy transmission for bitloading
train_bits = randi([0,1],(N/2-1)*Nq,1); % Generate a random vector of bits
train_block= qam_mod(train_bits, M);

if bitloading_flag
    % OFDM modulation of the trainblock
    trainStream = ofdm_mod(repmat(train_block,10,1),N,Lcp,ON_OFF_mask);
    if channel == "simulation"
        aligned_Rx = simulate_channel(trainStream, Nswitch,'channel_session7.mat',smoothing_factor);
        aligned_Rx = awgn(aligned_Rx,SNR,'measured');
    else
        sync_pulse = sinc((-1000:1000)'/20);
        [simin,nbsecs]=initparams(trainStream,fs,sync_pulse);
        sim('recplay');
        out=simout.signals.values;
        Rx= out(:,1);
        aligned_Rx =alignIO(Rx,sync_pulse,fs);
        aligned_Rx =aligned_Rx(1:length(trainStream));
    end
    % Extract the estimated channels
    [~,~,CHANNELS] = ofdm_demod(aligned_Rx,N,Lcp,length(train_block),ON_OFF_mask,train_block);
    if bitloading_type == "on-off"
        % Only keep bins of high energy
        [~,indexes]=sort(abs(CHANNELS),'descend');
        N_active =floor(BW_usage*(N/2-1));
        ON_OFF_mask =zeros(N/2-1,1);
        ON_OFF_mask(indexes(1:N_active)) = 1;    
    elseif bitloading_type == "adaptive"
        M = 2^Nq;     % Constellation sizes
    end
    train_block = train_block(ON_OFF_mask==1);
end

%% Construct QAM symbol stream.
% Data blocks
[bitStream, imageData, colorMap, imageSize, bitsPerPixel] = imagetobitstream('image.bmp');
qamStream = qam_mod(bitStream,M);

%% OFDM modulation
[Tx,nbPackets] =ofdm_mod(qamStream,N,Lcp,ON_OFF_mask,Lt,Ld,train_block);

%% Transmit OFDM sequence.
if channel == "simulation"
    aligned_Rx = simulate_channel(Tx, Nswitch,'channel_session7.mat',smoothing_factor);
    aligned_Rx = awgn(aligned_Rx,SNR,'measured');
elseif channel == "acoustic"
    sync_pulse=sinc((-1000:1000)'/20);
    [simin,nbsecs] = initparams(Tx,fs,sync_pulse);
    sim('recplay');
        out=simout.signals.values;
        Rx= out(:,1);
    aligned_Rx=alignIO(Rx,sync_pulse,fs);
    aligned_Rx = aligned_Rx(1:length(Tx));
end

%% OFDM Demodulate
[rxQamStream,rxQamStreamOld,CHANNELS] =ofdm_demod(aligned_Rx,N,Lcp,length(qamStream),ON_OFF_mask,train_block,Lt,Ld,nbPackets);
%% QAM Demodulate
rx_bits = qam_demod(rxQamStream,M);
rx_bits_old = qam_demod(rxQamStreamOld,M);
%% Bit error rate
BER =ber(rx_bits,bitStream)
imageRx = bitstreamtoimage(rx_bits, imageSize, bitsPerPixel);
figure;
subplot(2,1,1); colormap(colorMap); image(imageData); axis image; title('Original image'); drawnow;
subplot(2,1,2); colormap(colorMap); image(imageRx); axis image; title(['Received image']); drawnow;
if bitloading_flag
    fprintf('Active bins: %d / %d\n',sum(ON_OFF_mask),length(ON_OFF_mask));

    figure;
    plot(abs(CHANNELS(:,1)));
    hold on;
    plot(find(ON_OFF_mask==1),abs(CHANNELS(ON_OFF_mask==1,1)),'ro');
    legend('Channel response','Selected bins');
    xlabel('Frequency bin');
    ylabel('|H(k)|');
    grid on;
end
