% Decision direction mode of adaptive linear filtering
%% Cleanup
clc; clear; close all;

%% Parameters.
M = 16; % QAM constelllation size
nbQAMsymb = 4000; % Number of QAM symbols 
t = (0:1:3999);
Hk = 0.5+0.3i* sin(t*2*pi/500);
%Hk = 0.5+0.3i; % Channel to consider (Only one frequency bin will be considered here)
alpha = 0.5; % Regularisation constant
SNR = 30 ; % Signal-to-noise-ratio [dB]

%% Construct data sequences.
nbBits = nbQAMsymb * log2(M); % Number of bits required to generate nbQAMsymb symbols
bitstream = randi([0 1],nbBits,1); % bitstream of nbBits bits
Xk = qam_mod(bitstream,M); % QAM symbol sequence
Yk = awgn(Hk*Xk,30,"measured"); % REcorded QAM symbol sequence
iN = 1; % Counter of stepsizes

for mu = [0.02 0.1 0.2 0.5 1 4 5 10] % List of stepsizes
    % NMLS filter implementation.
    % Initialise filters, reconstructed transmitted signal and error
    w = zeros(length(Xk),1); 
    rec_Xk = zeros(length(Xk),1); Ek = zeros(length(Xk),1);
    w(1) = (1+0.2)/conj(Hk(1)); 
    for n = 1:length(Xk)-1
        Yk = awgn(Hk(n)*Xk,30,"measured");
        
        % Apply filter.
        estXk = conj(w(n))*Yk;
        % Reconstruct transmitted signal.
        rec_Xk(n) = Yk(n)/Hk(n);
        % Calculate error signal.
        Ek(n) = rec_Xk(n) - estXk(n);
        % Update filter.
        w(n+1) = w(n)+mu/(alpha+conj(transpose(Yk(n)))*Yk(n))*Yk(n)*Ek(n)';
    end
     
    legendCell{iN} = num2str(mu,'mu=% .2f');
    iN = iN + 1;

% Plot results.
figure(1);
semilogy(abs(1./w'-Hk));
title('NMLS estimation error.');
xlabel('Iteration'); ylabel('Error magnitude');
hold on
legend(legendCell)


end


