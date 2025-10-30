clc;
clear all;
close all;

% Time domain analysis for m1(t) and m2(t)
[m1, Fs] = audioread('audiofile_1.wav');
[m2, Fs] = audioread('audiofilex_2.wav');
N = 160000;
dt = 1/Fs;
t1 = 0:dt:(length(m1)*dt)-dt;
t2 = 0:dt:(length(m2)*dt)-dt;
M1 = fft(m1', N);
M2 = fft(m2', N);
figure(1)
subplot 211
plot(t1, m1);
xlabel('Time (s)'); ylabel('Amplitude'); title(' Time Domain of Message Signal 1');
subplot 212;
plot(t2, m2);
xlabel('Time (s)'); ylabel('Amplitude'); title('Time Domain of Message Signal 2');

% Frequency domain analysis for m1(t) and m2(t)
L1 = size(m1, 1);
L2 = size(m2, 1);
Fn = Fs/2;
FTm1 = fft(m1)/L1;
FTm2 = fft(m2)/L2;
Fv1 = linspace(0, 1, fix(L1/2) + 1)*Fn;
Fv2 = linspace(0, 1, fix(L2/2) + 1)*Fn;
Iv1 = 1:numel(Fv1);
Iv2 = 1:numel(Fv2);
figure(2)
subplot 211
plot(Fv1, abs(FTm1(Iv1,:))*2);
xlabel('Frequency (Hz)'); ylabel('Amplitude'); title('Frequency Spectrum of Message Signal 1');
subplot 212
plot(Fv2, abs(FTm2(Iv2,:))*2);
xlabel('Frequency (Hz)'); ylabel('Amplitude'); title('Frequency Spectrum of Message Signal 2');
 
% Low Pass Filter 1 and 2
fs = 160000;
fcut = 4000; % cut off frequency of the low pass filter
ncut = floor(fcut*fs/N); 
HLP = zeros(1,N); % Filter vector
HLP(1:ncut) = ones(1,ncut); % Low pass filter with gain 1
HLP(ncut+1:N) = zeros(1, N-ncut); 

A = M1.*HLP;
B = M2.*HLP;
a = ifft(A, N);
b = ifft(B, N);
fn = [0:1/N:1-1/N]*fs-fs/2;
figure(3)
subplot 211 
plot(fn, abs(fftshift(A))); xlabel('Frequency (Hz)'); ylabel('Magnitude Response');
title('Output of LPF1');

subplot 212 
plot(fn, abs(fftshift(B))); xlabel('Frequency (Hz)'); ylabel('Magnitude Response');
title('Output of LPF2');


% Modulation before LPF
fc1 = 77000;
fc2 = 100000;
fs1 = 300000;
fs2 = 300000;
ts1 = 1/fs1;
ts2 = 1/fs2;
A1 = length(m1)/2 ;
A2 = length(m2)/2;
to1 = -A1*ts1 : ts1 : A1*ts1-ts1;
to2 = -A2*ts2 : ts2 : A2*ts2-ts2;
c1 = cos(2*pi*fc1*to1); 
c2 = cos(2*pi*fc2*to2);
a = [a zeros(1, length(c1)-length(a))];
b = [b zeros(1, length(c2)-length(b))];
c = a.*c1;
d = b.*c2;
C = fft(c, N);
D = fft(d, N);

fn1 = [0:1/N:1-1/N]*fs1-fs1/2;
fn2 = [0:1/N:1-1/N]*fs2-fs2/2;
fn =   [0:1/N:1-1/N]*Fs-Fs/2;

figure(4)
subplot 211
plot(fn1, abs(fftshift(C)), 'Linewidth', 2);
title('Spectrum of the modulated signal 1');

subplot 212
plot(fn2, abs(fftshift(D)), 'Linewidth', 2);
title('Spectrum of the modulated signal 2');

figure(5)
e = c+d;
fs3=5*7700000;
E=fft(e,N);
E=E/fs3;
fn3 = [0:1/N:1-1/N]*fs3-fs3/2;
plot(fn2, abs(fftshift(E)), 'Linewidth', 2); 
title('Spectrum of the added signal')

% %BAND PASS FILTER 1

N = 160000;


 fcut1 = 50000; %Lower cut off Frequency 
 fcut2=100000; %Higher cut off Frequency 

 HBPF1 = zeros(1,N); % Filter vector
 HBPF1(1:fcut1) = zeros(1,fcut1); 
 HBPF1(fcut1+1:fcut2) = ones(1, fcut2-fcut1); 
 HBPF1(fcut2+1:N) = zeros(1,N-fcut2); 
 figure(6)
 subplot(2,1,1)
 plot(HBPF1,'linewidth',2);
 title('BPF1');

 
 % %BAND PASS FILTER 2
 
N = 160000;
fcut1 = 102000;
fcut2=150000;
 HBPF2 = zeros(1,N); % Filter vector
 HBPF2(1:fcut1) = zeros(1,fcut1); 
 HBPF2(fcut1+1:fcut2) = ones(1, fcut2-fcut1); 
  HBPF2(fcut2+1:N) = zeros(1,N-fcut2); 
  figure(6)
  subplot(2,1,2)
   plot(HBPF2,'linewidth',2);
   title('BPF2');


%   %F Output
  
  F=E.*HBPF1;
  F=F/fs3;
  f = ifft(F, N);
  figure(7)
subplot 211 
plot(fn2, abs(fftshift(F))); xlabel('Frequency (Hz)'); ylabel('Magnitude Response');
title('Output of BPF1');

   %G Output
  
  G=E.*HBPF2;
  G=G/fs3;
  g = ifft(G, N);
  figure(7)
subplot 212
plot(fn2, abs(fftshift(G))); xlabel('Frequency (Hz)'); ylabel('Magnitude Response');
title('Output of BPF2');

%H Output
h=f.*c1;
H = fft(h, N);
fn1 = [0:1/N:1-1/N]*fs1-fs1/2;
figure(8)
subplot 211
plot(fn1, abs(fftshift(H)), 'Linewidth', 2);
title('Output of Demodulation of F');


%I Output
i=g.*c2;
I = fft(i, N);
fn1 = [0:1/N:1-1/N]*fs2-fs2/2;
figure(8)
subplot 212
plot(fn2, abs(fftshift(I)), 'Linewidth', 2);
title('Output of Demodulation of G');

% Low Pass Filter 3 
fs = 160000;
fcut = 42000; % cut off frequency of the low pass filter
ncut = floor(fcut*fs/N); 
HLP3 = zeros(1,N); % Filter vector
HLP3(1:ncut) = ones(1,ncut); % Low pass filter with gain 1
HLP3(ncut+1:N) = zeros(1, N-ncut); 

% Low Pass Filter 4
fs = 160000;
fcut = 11000; % cut off frequency of the low pass filter
ncut = floor(fcut*fs/N); 
HLP4 = zeros(1,N); % Filter vector
HLP4(1:ncut) = ones(1,ncut); % Low pass filter with gain 1
HLP4(ncut+1:N) = zeros(1, N-ncut); 

M1R=H.*HLP3;
m1r = ifft(M1R, N);
fn = [0:1/N:1-1/N]*fs-fs/2;
figure(9)
subplot 211 
plot(fn, abs(fftshift(M1R))); xlabel('Frequency (Hz)'); ylabel('Magnitude Response');
title('Frequency Spectrum of Recovered Message 1');

M2R=I.*HLP4;
m2r = ifft(M2R, N);
fn = [0:1/N:1-1/N]*fs-fs/2;
figure(9)
subplot 212 
plot(fn, abs(fftshift(M2R))); xlabel('Frequency (Hz)'); ylabel('Magnitude Response');
title('Frequency Spectrum of Recovered Message 1');


