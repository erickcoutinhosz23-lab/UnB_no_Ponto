-- 1. CRIANDO A VIEW
-- Junta as linhas e seus itinerários com os nomes dos pontos
CREATE OR REPLACE VIEW public.vw_itinerario_completo AS
SELECT 
    l.id_linha,
    l.codigo AS linha_codigo, 
    l.status,
    p.nome_parada, 
    i.ordem_parada
FROM public."Linhas" l  
JOIN public."Itinerario" i ON l.id_linha = i.id_linha
JOIN public."Parada_de_Onibus" p ON i.id_parada = p.id_parada;

-- 2. CRIANDO A FUNCAO TRIGGER
-- Define a lógica, se for um atraso ou quebra, muda o status da linha
CREATE OR REPLACE FUNCTION public.atualiza_status_linha_ocorrencia()
RETURNS TRIGGER AS $$
BEGIN
    -- Se for atraso, muda para 'Atrasada'
    IF NEW.tipo = 'Atraso Crítico' THEN
        UPDATE public."Linhas" 
        SET status = 'Atrasada' 
        WHERE id_linha = NEW.id_linha;
        
    -- Se for quebrado, muda para 'Manutenção'
    ELSIF NEW.tipo = 'Ônibus Quebrado' THEN
        UPDATE public."Linhas" 
        SET status = 'Manutenção' 
        WHERE id_linha = NEW.id_linha;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 3. CRIANDO O TRIGGER ATRELADO À TABELA OCORRENCIA
-- Dispara a função automaticamente após cada INSERT
DROP TRIGGER IF EXISTS trg_nova_ocorrencia ON public."Ocorrencia";

CREATE TRIGGER trg_nova_ocorrencia
AFTER INSERT ON public."Ocorrencia"
FOR EACH ROW 
EXECUTE FUNCTION public.atualiza_status_linha_ocorrencia();