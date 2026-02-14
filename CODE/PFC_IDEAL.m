clc; clear; close all;

%% =====================================================
% PARAMETERS
%% =====================================================
Vac_rms  = 230;
Vac_peak = sqrt(2)*Vac_rms;
f_line   = 50;
w        = 2*pi*f_line;

Vo_ref = 400;            % DC bus
L  = 3e-3;
C  = 470e-6;

P_levels = [150 300 500];

Ts = 5e-6;
t  = 0:Ts:0.3;           % >15 cycles

%% INPUT VOLTAGE
vin = Vac_peak*sin(w*t);
vs  = abs(vin);

%% =====================================================
% LOOP OVER LOADS
%% =====================================================
for k = 1:length(P_levels)

    Pout  = P_levels(k);
    Rload = Vo_ref^2/Pout;

    fprintf('\nLOAD POWER = %d W\n',Pout);

    %% Feedforward gain (paper)
    Ge = Pout / Vac_rms^2;

    %% Current reference (unity PF target)
    iL_ref = Ge * vs;

    %% States
    iL = zeros(size(t));
    Vo = Vo_ref*ones(size(t));

    %% =================================================
    % AVERAGE PFC MODEL WITH CURRENT ENFORCEMENT
    %% =================================================
    for n = 2:length(t)

        % ---- CURRENT LOOP (IDEALIZED) ----
        % Enforce current tracking (average model assumption)
        iL(n) = iL_ref(n);

        % ---- NONLINEAR FEEDFORWARD DUTY ----
        d = 1 - vs(n)/Vo(n-1);
        d = min(max(d,0),0.95);

        % ---- OUTPUT VOLTAGE DYNAMICS ----
        dVo = ((1-d)*iL(n) - Vo(n-1)/Rload)/C;
        Vo(n) = Vo(n-1) + Ts*dVo;
    end

    %% INPUT CURRENT (AC SIDE)
    iin = iL .* sign(vin);

    %% =================================================
    % STEADY-STATE WINDOW (LAST CYCLE)
    %% =================================================
    Tline = 1/f_line;
    Ns = round(Tline/Ts);

    vin_ss = vin(end-Ns+1:end);
    iin_ss = iin(end-Ns+1:end);
    iin_ss = iin_ss - mean(iin_ss);

    %% POWER FACTOR
    V_rms = rms(vin_ss);
    I_rms = rms(iin_ss);
    P_avg = mean(vin_ss .* iin_ss);

    PF = P_avg/(V_rms*I_rms);

    %% THD
    N = length(iin_ss);
    Fs = 1/Ts;

    I_fft = fft(iin_ss)/N;
    I_mag = abs(I_fft);
    f = (0:N-1)*(Fs/N);

    [~,idx1] = min(abs(f - 50));
    I1 = I_mag(idx1);

    Ih = I_mag(2:floor(N/2));
    THD = sqrt(sum(Ih.^2) - I1^2)/I1*100;

    %% PRINT
    fprintf('==============================\n');
    fprintf('PFC PERFORMANCE RESULTS\n');
    fprintf('------------------------------\n');
    fprintf('Input Voltage RMS  : %.2f V\n',V_rms);
    fprintf('Input Current RMS  : %.2f A\n',I_rms);
    fprintf('Average Power      : %.2f W\n',P_avg);
    fprintf('Power Factor (PF)  : %.5f\n',PF);
    fprintf('THD of Input Curr. : %.2f %%\n',THD);
    fprintf('==============================\n');

end
