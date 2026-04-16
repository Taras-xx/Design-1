t = t1;
x = x1;

% poprawne Fs
Fs = 1 / mean(diff(t));

% usuń DC
x = x - mean(x);

% tylko dodatnia połowa FFT
N = length(x);
X = fft(x);

f = (0:N-1)*(Fs/N);

% weź tylko połowę
half = 1:floor(N/2);

f_half = f(half);
X_half = abs(X(half));

% wykres
figure;
plot(f_half, X_half);
xlim([0 500]);
title('FFT TEST');
xlabel('Hz');

% znajdź największy pik
[~, idx] = max(X_half);
fprintf('Peak frequency = %.2f Hz\n', f_half(idx));