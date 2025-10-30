clc
clear all
close all
warning off
Fs = 16000;
ch = 1;
nbits = 16;
Nseconds = 10;
recorder = audiorecorder(Fs, nbits, ch);
disp('Start speaking.')
recordblocking(recorder, Nseconds);
disp('End of Recording.');
x = getaudiodata(recorder);
audiowrite('audiofile_1.wav', x, Fs);