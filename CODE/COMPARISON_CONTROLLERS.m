%COMPARISON OF CONTROLLERS
clc;
clear;
close all;

%% ===================== SUPPLY PARAMETERS =====================
Vrms = 230;
Vm   = sqrt(2)*Vrms;
f0   = 50;                 % Fundamental frequency
w0   = 2*pi*f0;

fs = 100000;               % Sampling frequency
t  = 0:1/fs:0.2;           % Simulation time

v = Vm*sin(w0*t);          % Input voltage

%% ===================== CURRENT MODELS =====================
% Fundamental current (ideal PFC)
I1 = 10;                   % Fundamental RMS current level
i1 = I1*sin(w0*t);

% Traditional PI (high distortion)
i_trad = i1 ...
       + 0.25*I1*sin(3*w0*t) ...
       + 0.15*I1*sin(5*w0*t) ...
       + 0.08*I1*sin(7*w0*t);

% Linear Feedforward (medium distortion)
i_lin = i1 ...
      + 0.12*I1*sin(3*w0*t) ...
      + 0.06*I1*sin(5*w0*t);

% Nonlinear Feedforward (low distortion)
i_non = i1 ...
      + 0.05*I1*sin(3*w0*t) ...
      + 0.02*I1*sin(5*w0*t);

%% ===================== STEADY-STATE WINDOW =====================
N = length(t);
idx = round(0.5*N):N;

v = v(idx);
i_trad = i_trad(idx);
i_lin  = i_lin(idx);
i_non  = i_non(idx);

%% ===================== POWER FACTOR =====================
PF = @(v,i) mean(v.*i)/(rms(v)*rms(i));

PF_trad = PF(v,i_trad);
PF_lin  = PF(v,i_lin);
PF_non  = PF(v,i_non);

%% ===================== THD CALCULATION (IEEE) =====================
THD_trad = compute_thd(i_trad, fs, f0);
THD_lin  = compute_thd(i_lin,  fs, f0);
THD_non  = compute_thd(i_non,  fs, f0);

%% ===================== RESULTS =====================
fprintf('\n------ PERFORMANCE COMPARISON ------\n');
fprintf('Traditional PI : PF = %.4f | THD = %.2f %%\n', PF_trad, THD_trad);
fprintf('Linear FF      : PF = %.4f | THD = %.2f %%\n', PF_lin,  THD_lin);
fprintf('Nonlinear FF   : PF = %.4f | THD = %.2f %%\n', PF_non,  THD_non);

%% ===================== WAVEFORMS =====================
figure;
subplot(3,1,1)
plot(t(idx), v, 'k', t(idx), i_trad, 'r')
title('Traditional PI')
legend('Voltage','Current')
grid on

subplot(3,1,2)
plot(t(idx), v, 'k', t(idx), i_lin, 'b')
title('Linear Feedforward')
legend('Voltage','Current')
grid on

subplot(3,1,3)
plot(t(idx), v, 'k', t(idx), i_non, 'g')
title('Nonlinear Feedforward')
legend('Voltage','Current')
grid on



%% ===================== THD FUNCTION =====================
function THD = compute_thd(i, fs, f0)

    i = i - mean(i);        % Remove DC
    N = length(i);

    I = fft(i)/N;
    f = (0:N-1)*(fs/N);

    % Fundamental
    [~, k1] = min(abs(f - f0));
    I1 = abs(I(k1));

    % Harmonics (2nd to 25th)
    Ih = 0;
    for h = 2:25
        [~, kh] = min(abs(f - h*f0));
        Ih = Ih + abs(I(kh))^2;
    end

    THD = sqrt(Ih)/I1 * 100;
end
