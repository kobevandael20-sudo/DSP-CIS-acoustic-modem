function [OFDM_seq, nbOFDMsymb] = ofdm_mod_pilots(QAM_seq, N, Lcp, trainblock)
% OFDM modulation baed on pilots.
%
% INPUT:
% QAM_seq       T1X1        Sequence containing QAM symbols
% N             1X1         Total number of symbols in a single OFDM frame.
% Lcp           1X1         Cyclic prefix length [samples] (you can ignore this until exercise 3.2.4)
% trainblock    T2X1        Training block of T2 QAM symbols 
%
% OUTPUT:
% data_seq      T3X1        QAM sequence of T3 symbols.
% nbOFDMsymb    1X1         Number of OFDM frames.

%% Extract data
pilotIdx = 1:2:N/2-1;
dataIdx = 2:2:N/2-1;
paddingLength = mod(-numel(QAM_seq),length(dataIdx));
QAM_seq = [QAM_seq(:); zeros(paddingLength,1)];
data_matrix =reshape(QAM_seq,length(dataIdx),[]);
nbOFDMsymb =size(data_matrix,2);
QAM_matrix=zeros(N/2-1,nbOFDMsymb);
QAM_matrix(dataIdx,:) = data_matrix;
QAM_matrix(pilotIdx,:) =repmat(trainblock(:),1,nbOFDMsymb);
% Construct the OFDM frames
fOFDM_frame = [zeros(1,nbOFDMsymb);QAM_matrix;zeros(1,nbOFDMsymb);flipud(conj(QAM_matrix))];
% Apply the inverse Fourier transform (IFFT)
OFDM_frame = ifft(fOFDM_frame);
% Add in the cyclic prefix
OFDM_frame=[OFDM_frame(end-Lcp+1:end,:); OFDM_frame];

% Serialize the set of OFDM frames
OFDM_seq = reshape(OFDM_frame,[],1);
end

