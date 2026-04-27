%% ===== URUCHOMIENIE MODELU =====
model = 'MesurementCard_2';

load_system(model)
simOut = sim(model);

%% ===== POBRANIE DANYCH =====

% --- BEFORE ---
if isa(simOut.Vbefore, 'timeseries')
    x1 = simOut.Vbefore.Data;
    t1 = simOut.Vbefore.Time;
else
    x1 = simOut.Vbefore;
    t1 = simOut.tout;
end

% --- AFTER ---
if isa(simOut.Vafter, 'timeseries')
    x2 = simOut.Vafter.Data;
    t2 = simOut.Vafter.Time;
else
    x2 = simOut.Vafter;
    t2 = simOut.tout;
end

%% ===== (opcjonalnie) WYCIĘCIE STANU USTALONEGO =====
t_start = 0.2; % zmień jeśli trzeba

idx1 = t1 >= t_start;
idx2 = t2 >= t_start;

x1 = x1(idx1);
t1 = t1(idx1);

x2 = x2(idx2);
t2 = t2(idx2);

%% ===== NORMALIZACJA AMPLITUDY =====
scale = rms(x1) / rms(x2);
x2_norm = x2 * scale;

%% ===== FUNKCJA THD =====
function thd_val = calculate_thd_simple(x, t)

    x = x(:);
    x = x - mean(x); % usuń DC

    f0 = 50;
    w = 2*pi*f0;

    % referencje
    sin_ref = sin(w * t);
    cos_ref = cos(w * t);

    % projekcja na 50 Hz
    a = 2/length(x) * sum(x .* cos_ref);
    b = 2/length(x) * sum(x .* sin_ref);

    A1 = sqrt(a^2 + b^2);

    U1_rms = A1 / sqrt(2);
    U_rms  = rms(x);

    Uh = sqrt(max(U_rms^2 - U1_rms^2, 0));

    thd_val = Uh / U1_rms * 100;
end

%% ===== OBLICZENIA =====

THD_before = calculate_thd_simple(x1, t1);
THD_after  = calculate_thd_simple(x2_norm, t2);

%% ===== WYNIKI =====

fprintf('\n=== THD (po normalizacji) ===\n');
fprintf('THD przed filtrem: %.3f %%\n', THD_before);
fprintf('THD po filtrze:   %.3f %%\n', THD_after);

fprintf('\n=== DEBUG ===\n');
fprintf('RMS before: %.3f\n', rms(x1));
fprintf('RMS after:  %.3f\n', rms(x2_norm));
fprintf('Skala: %.3f\n', scale);