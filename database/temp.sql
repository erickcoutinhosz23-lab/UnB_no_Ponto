-- 1. Inserir uma Parada de Ônibus de teste com ID livre
INSERT INTO public."Parada_de_Onibus" (id_parada, nome_parada, parada_local) 
VALUES (99, 'ICC Norte - Parada Central', 'Campus Darcy Ribeiro');

-- 2. Inserir uma Linha de teste com ID livre
INSERT INTO public."Linhas" (id_linha, codigo, id_ponto_partida, id_ponto_chegada, status) 
VALUES (99, '0.110', NULL, NULL, 'Operando');

-- 3. Vincular a linha à parada através do Itinerario usando os IDs novos
INSERT INTO public."Itinerario" (id_linha, id_parada, ordem_parada) 
VALUES (99, 99, 1);

SELECT * FROM public.vw_itinerario_completo;