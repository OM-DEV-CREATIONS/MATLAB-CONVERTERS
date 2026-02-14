L  = 200e-6;   
C  = 100e-6;     
R  = 20;         
Vg = 200;        
D  = 0.6;        
s = tf('s');

wz = R*(1-D)^2/L;

Gvd = (Vg/(1-D)^2) * (1 - s/wz) /(L*C*s^2 + (L/R)*s + (1-D)^2);
figure;
bode(Gvd);
grid on;
title('EV Charger Boost Converter: Control-to-Output G_{vd}(s)');

Gvg = (1/(1-D)) /(L*C*s^2 + (L/R)*s + (1-D)^2);
figure;
bode(Gvg);
grid on;
title('EV Charger Boost Converter: Input-to-Output G_{vi}(s)');
