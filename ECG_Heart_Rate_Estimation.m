clc;
clear;
close all;

%% Parameters
Fs = 360;                 % Sampling frequency
duration = 10;            % Signal duration in seconds
t = 0:1/Fs:duration-1/Fs;

%% Generate ECG-like signal
heart_rate = 72;          % BPM
beat_interval = 60/heart_rate;

ecg = zeros(size(t));

% Generate QRS-like pulses
peak_times = 0.5:beat_interval:duration;

for k = 1:length(peak_times)
    ecg = ecg + exp(-((t-peak_times(k))/0.025).^2);
end

% Add smaller P and T waves
for k = 1:length(peak_times)
    ecg = ecg + 0.15*exp(-((t-(peak_times(k)-0.20))/0.06).^2);
    ecg = ecg + 0.25*exp(-((t-(peak_times(k)+0.25))/0.10).^2);
end

%% Add noise
noise = 0.15*sin(2*pi*50*t) + 0.08*randn(size(t));
noisy_ecg = ecg + noise;

%% Design bandpass filter
low_cutoff = 5;
high_cutoff = 20;

[b,a] = butter(4, [low_cutoff high_cutoff]/(Fs/2), 'bandpass');

%% Filter ECG
filtered_ecg = filtfilt(b,a,noisy_ecg);

%% R-peak detection
threshold = 0.4 * max(filtered_ecg);

[peaks, locations] = findpeaks(filtered_ecg, ...
    'MinPeakHeight', threshold, ...
    'MinPeakDistance', round(0.4*Fs));

peak_times_detected = t(locations);

%% Calculate heart rate
RR_intervals = diff(peak_times_detected);

average_RR = mean(RR_intervals);

BPM = 60/average_RR;

%% Display result
fprintf('Estimated Heart Rate = %.2f BPM\n', BPM);

%% Plot noisy ECG
figure;
plot(t,noisy_ecg);
xlabel('Time (s)');
ylabel('Amplitude');
title('Noisy ECG Signal');
grid on;

%% Plot filtered ECG
figure;
plot(t,filtered_ecg);
xlabel('Time (s)');
ylabel('Amplitude');
title('Filtered ECG Signal');
grid on;

%% Plot R-peaks
figure;
plot(t,filtered_ecg);
hold on;
plot(peak_times_detected,peaks,'ro');
xlabel('Time (s)');
ylabel('Amplitude');
title('R-Peak Detection');
legend('Filtered ECG','Detected R-Peaks');
grid on;
