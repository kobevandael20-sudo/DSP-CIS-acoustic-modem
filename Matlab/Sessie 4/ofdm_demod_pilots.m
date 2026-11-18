function [data_seq, CHANNELS] = ofdm_demod_pilots( OFDM_seq, N, Lcp, streamLength, trainblock,nbOFDMsymb)
% OFDM demodulation using pilot tones
% INPUT:
% OFDM_seq      T1X1            Time domain OFDM sequence of length T1 samples.
% N             1X1             Total number of symbols in a single OFDM frame.
% Lcp           1X1             Cyclic prefix length [samples] (you can ignore this until exercise 3.2.4)
% streamLength  1X1             Length of QAM sequence after call to qammod [samples].
% varargin  
% 
% Session 5
% trainblock    T2X1            Training block of T2 QAM symbols (you can
%                               ignore this until exercise 6.1.1)
% nbOFDMsymb    1X1             Number of OFDM frames.
%
% OUTPUT:
% data_seq      T3X1            QAM sequence of T3 symbols.
% CHANNELS      N/2-1XnbOFDMsymbFrequency domain estimated channel for each frame. (
%                               you can ignore this until exercise 5.2.4)   

%% Perform OFDM demodulation
% Reshape the received OFDM sequence (serial to parallel conversion)
OFDM_matrix =reshape(OFDM_seq,N+Lcp,[]);
% Remove the cyclic prefix (you can ignore this until exercise 3.2.4)
OFDM_matrix =OFDM_matrix(Lcp+1:end,:);
% Apply fft operation
QAM_matrix = fft(OFDM_matrix);
% Remove the redundant parts of QAM_matrix
QAM_matrix =QAM_matrix(2:N/2,:);
pilotIdx=(1:2:N/2-1)';

data_matrix =zeros(length(trainblock),nbOFDMsymb); % Placeholder for data
CHANNELS = zeros(N/2-1,nbOFDMsymb); % Plaecholder for channels

for pIdx = 1:nbOFDMsymb % Loop across frames
    % Extract packet.
    dataFrames =QAM_matrix(:,pIdx);
    % Channel estimation
    Hpilots = dataFrames(pilotIdx)./trainblock(:);
    CHANNELS(:,pIdx) = interp1(pilotIdx,Hpilots,(1:N/2-1)','linear');
    % Equalization of data frames
    data_matrix(:,pIdx) = dataFrames(pilotIdx)./CHANNELS(pilotIdx,pIdx);
end
data_seq=reshape(data_matrix,[],1); % Return data sequence
data_seq=data_seq(1:streamLength);
end




