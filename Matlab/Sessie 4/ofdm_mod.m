function [ OFDM_seq, nbPackets ] = ofdm_mod( QAM_seq, N, Lcp,varargin)
% OFDM modulation
%
% INPUT:
% QAM_seq       T1X1        Sequence containing QAM symbols
% N             1X1         Total number of symbols in a single OFDM frame.
% Lcp           1X1         Cyclic prefix length [samples] (you can ignore this until exercise 3.2.4)
    % varargin
% 
% Session 5 and Session 6
% ON_OFF_mask   (N/2-1)X1   Mask denoting the bins to use in range (X_1...X_(N/2-1)) with a 1 denothing
%                           that a bin should be used and a 0 denoting that a bin should not be used.
%                           (you can ignore this until exercise 5.1)
% Session 7
% ON_OFF_mask   (N/2-1)X1   Mask denoting the bins to use in range (X_1...X_(N/2-1)) with a 1 denothing
%                           that a bin should be used and a 0 denoting that a bin should not be used.
%                           (you can ignore this until exercise 7.1.1)
% Lt            1X1         Number of training frames (you can ignore this
%                           until exercise 7.1.1)
% Ld            1X1         Number of data frames (you can ignore this
%                           until exercise 7.1.1)
% trainblock    T2X1        Training block of T2 QAM symbols (you can
%                           ignore this until exercise 7.1.1)
% OUTPUT:
% OFDM_seq      T3X1        Time domain OFDM sequence of length T3 samples.
% nbPackets     1X1         Number of packets, where one packet consist of
%                           a training and data frame. (you can ignore 
%                           this until exercise 7.1.1)

%% Extract data
if nargin == 4 % Session 5 and Session 6
    ON_OFF_mask = varargin{1};
elseif nargin == 7 % Session 7
    ON_OFF_mask = varargin{1};
    Lt = varargin{2};
    Ld = varargin{3};
    trainblock = varargin{4};
end
if nargin < 4
    ON_OFF_mask = ones(N/2-1,1);
else
    ON_OFF_mask = varargin{1};
end

%% Construct the OFDM sequence
% Put the QAM symbols into matrix of N/2-1 rows
% Pad QAM sequence with zeros to fill the last OFDM frame
symbolsPerFrame = N/2 - 1;
streamLength = numel(QAM_seq);

paddingLength = mod(-streamLength, symbolsPerFrame*sum(ON_OFF_mask,1)/size(ON_OFF_mask,1));
QAM_seq = [QAM_seq(:); zeros(paddingLength,1)];

N_active = sum(ON_OFF_mask);

QAM_matrix = reshape(QAM_seq, N_active, []);
save('QAM1',"QAM_matrix")
QAM_matrix_new = zeros(length(ON_OFF_mask), size(QAM_matrix,2));

QAM_matrix_new(ON_OFF_mask == 1,:) = QAM_matrix;
save('QAM4',"QAM_matrix_new")

P=size(QAM_matrix_new,2);
% Construct the OFDM frames according to Figure 2 in session 3
fOFDM_frame = [zeros(1,P);QAM_matrix_new;zeros(1,P);flipud(conj(QAM_matrix_new))];

% Apply the inverse Fourier transform (IFFT)
OFDM_frame = ifft(fOFDM_frame);
% Add in the cyclic prefix
OFDM_frame = [OFDM_frame(end-Lcp+1:end,:);OFDM_frame];
% Serialize the set of OFDM frames
OFDM_seq = reshape(OFDM_frame,size(OFDM_frame,1)*size(OFDM_frame,2),1);

end

