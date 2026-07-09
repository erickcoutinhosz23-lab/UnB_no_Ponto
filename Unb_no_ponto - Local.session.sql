-- 1. Remove os veículos das linhas antigas (Tabela Filha 1)
DELETE FROM public."Linha_veiculo"
WHERE id_linha IN (1, 2, 3, 4, 11, 12, 13)
   OR id_linha IN (SELECT id_linha FROM public."Linhas" WHERE codigo IN ('310.1', '0.884', 'TR20', '0.116', '2203', '0.385', '0.522'));

-- 2. NOVA INCLUSÃO: Remove as paradas de itinerários das linhas antigas (Tabela Filha 2)
DELETE FROM public."Itinerario"
WHERE id_linha IN (1, 2, 3, 4, 11, 12, 13)
   OR id_linha IN (SELECT id_linha FROM public."Linhas" WHERE codigo IN ('310.1', '0.884', 'TR20', '0.116', '2203', '0.385', '0.522'));

-- 3. Agora sim, remove com segurança as linhas da tabela pai principal
DELETE FROM public."Linhas" 
WHERE id_linha IN (1, 2, 3, 4, 11, 12, 13) 
   OR codigo IN ('310.1', '0.884', 'TR20', '0.116', '2203', '0.385', '0.522');



