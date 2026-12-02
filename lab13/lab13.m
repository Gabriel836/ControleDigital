
clear
clc
close all

% Matrizes do sistema discreto
Ad = [0.8672 -0.0496; 0.0836 0.9977];
Bd = [0.0836; 0.0038];
Cd = [0 0.5929];
Dd = 0;

% 1. Montagem do sistema aumentado com ação integrativa
Aa = [Ad zeros(2,1); -Cd 1];
Ba = [Bd; 0];

% 2. Verificar a controlabilidade do sistema aumentado
Co = ctrb(Aa, Ba);

if rank(Co) == size(Aa, 1)
    disp('Sistema aumentado controlável!');
else
    error('Sistema aumentado não controlável.');
end

% 3. Escolher os polos desejados
p1 = 0.9204 + 0.0597i;
p2 = 0.9204 - 0.0597i;
p3 = 0.95;

polos = [p1 p2 p3];

% 4. Calcular os ganhos por alocação de polos
Ka = place(Aa, Ba, polos);

% 5. Separar os ganhos
K = Ka(1:2);
Ki = -Ka(3);

disp('Ganho de realimentação de estados K:')
disp(K)

disp('Ganho de ação integrativa Ki:')
disp(Ki)

% 6. Verificar os polos da malha fechada
Amf = Aa - Ba*Ka;
polos_mf = eig(Amf);

disp('Polos da malha fechada:')
disp(polos_mf)

% 7. Verificar estabilidade
if all(abs(polos_mf) < 1)
    disp('Sistema em malha fechada estável!');
else
    disp('Sistema em malha fechada instável!');
end

% 8. Executar a simulação do Simulink
out = sim('simulink13');

% 9. Extrair os dados da simulação

% Entrada da planta
tu = out.u.Time;
u = out.u.Data;

% Estados do sistema
tx = out.x.Time;
x = out.x.Data;

% Saída da planta
ty = out.y.Time;
y = out.y.Data;

% 10. Gráfico dos estados do sistema
figure(1)
stairs(tx, x(:,1), 'b', 'LineWidth', 1.5)
hold on
stairs(tx, x(:,2), 'r', 'LineWidth', 1.5)
grid on
xlabel('Tempo (s)')
ylabel('Estados')
title('Estados discretos do sistema')
legend('x_1(k)', 'x_2(k)', 'Location', 'best')
hold off

% 11. Gráfico da saída do sistema
figure(2)
stairs(ty, y, 'b', 'LineWidth', 1.5)
grid on
xlabel('Tempo (s)')
ylabel('y(k)')
title('Saída do sistema com ação integrativa')

% 12. Gráfico da entrada da planta
figure(3)
stairs(tu, u, 'b', 'LineWidth', 1.5)
grid on
xlabel('Tempo (s)')
ylabel('u(k)')
title('Entrada da planta com ação integrativa')

end
