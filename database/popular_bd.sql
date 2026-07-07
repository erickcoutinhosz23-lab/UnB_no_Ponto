
-- 1. TABELA: Campus

CREATE TABLE public."Campus" (
    id_campus SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

-- 2. TABELA: Empresa
CREATE TABLE public."Empresa" (
    id_empresa SERIAL PRIMARY KEY,
    nome_empresa VARCHAR(100) NOT NULL,
    regiao_adm VARCHAR(100) NOT NULL
);

-- 3. TABELA: Veiculo
CREATE TABLE public."Veiculo" (
    id_veiculo SERIAL PRIMARY KEY,
    placa VARCHAR(10) UNIQUE NOT NULL,
    num_assentos INTEGER NOT NULL,
    ar_condicionado BOOLEAN DEFAULT FALSE,
    acessibilidade BOOLEAN DEFAULT TRUE
);

-- 4. TABELA: Usuario
CREATE TABLE public."Usuario" (
    id_usuario SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    tipo VARCHAR(50) NOT NULL -- Estudante, Professor, etc.
);

-- 5. TABELA: PontoParada
CREATE TABLE public."PontoParada" (
    id_ponto SERIAL PRIMARY KEY,
    nome_ponto VARCHAR(100) NOT NULL,
    id_campus INTEGER,
    CONSTRAINT fk_ponto_campus FOREIGN KEY (id_campus) 
        REFERENCES public."Campus"(id_campus) ON DELETE SET NULL
);

-- 6. TABELA: Linha
CREATE TABLE public."Linha" (
    id_linha SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL,
    nome VARCHAR(150) NOT NULL,
    origem VARCHAR(100) NOT NULL,
    destino VARCHAR(100) NOT NULL,
    status VARCHAR(50) DEFAULT 'Operando',
    id_empresa INTEGER,
    id_veiculo INTEGER,
    CONSTRAINT fk_linha_empresa FOREIGN KEY (id_empresa) 
        REFERENCES public."Empresa"(id_empresa) ON DELETE RESTRICT,
    CONSTRAINT fk_linha_veiculo FOREIGN KEY (id_veiculo) 
        REFERENCES public."Veiculo"(id_veiculo) ON DELETE SET NULL
);

-- 7. TABELA: Horario
CREATE TABLE public."Horario" (
    id_horario SERIAL PRIMARY KEY,
    dia_semana VARCHAR(50) NOT NULL,
    horario_partida TIME NOT NULL,
    horario_chegada TIME NOT NULL,
    id_linha INTEGER NOT NULL,
    CONSTRAINT fk_horario_linha FOREIGN KEY (id_linha) 
        REFERENCES public."Linha"(id_linha) ON DELETE CASCADE
);

-- 8. TABELA: Itinerario (Tabela Intermediária / Relacionamento N:N)
CREATE TABLE public."Itinerario" (
    id_linha INTEGER NOT NULL,
    id_ponto INTEGER NOT NULL,
    ordem_parada INTEGER NOT NULL,
    PRIMARY KEY (id_linha, id_ponto),
    CONSTRAINT fk_itinerario_linha FOREIGN KEY (id_linha) 
        REFERENCES public."Linha"(id_linha) ON DELETE CASCADE,
    CONSTRAINT fk_itinerario_ponto FOREIGN KEY (id_ponto) 
        REFERENCES public."PontoParada"(id_ponto) ON DELETE CASCADE
);

-- 9. TABELA: Ocorrencia
CREATE TABLE public."Ocorrencia" (
    id_ocorrencia SERIAL PRIMARY KEY,
    tipo VARCHAR(100) NOT NULL, -- Ex: Ônibus Quebrado, Atraso
    descricao TEXT NOT NULL,
    horario_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_linha INTEGER NOT NULL,
    id_usuario INTEGER NOT NULL,
    CONSTRAINT fk_ocorrencia_linha FOREIGN KEY (id_linha) 
        REFERENCES public."Linha"(id_linha) ON DELETE CASCADE,
    CONSTRAINT fk_ocorrencia_usuario FOREIGN KEY (id_usuario) 
        REFERENCES public."Usuario"(id_usuario) ON DELETE CASCADE
);

-- 10. TABELA: Favorito (Relacionamento N:N)
CREATE TABLE public."Favorito" (
    id_usuario INTEGER NOT NULL,
    id_linha INTEGER NOT NULL,
    PRIMARY KEY (id_usuario, id_linha),
    CONSTRAINT fk_favorito_usuario FOREIGN KEY (id_usuario) 
        REFERENCES public."Usuario"(id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_favorito_linha FOREIGN KEY (id_linha) 
        REFERENCES public."Linha"(id_linha) ON DELETE CASCADE
);

-- 11. TABELA: Anexo (Exigência do Dado Binário BYTEA)
CREATE TABLE public."Anexo" (
    id_anexo SERIAL PRIMARY KEY,
    tipo VARCHAR(100) NOT NULL, -- Ex: PDF, Imagem
    arquivo BYTEA,               -- Campo binário obrigatório do edital
    id_linha INTEGER,
    id_ponto INTEGER,
    CONSTRAINT fk_anexo_linha FOREIGN KEY (id_linha) 
        REFERENCES public."Linha"(id_linha) ON DELETE CASCADE,
    CONSTRAINT fk_anexo_ponto FOREIGN KEY (id_ponto) 
        REFERENCES public."PontoParada"(id_ponto) ON DELETE CASCADE
);



-- Executa a limpeza respeitando as chaves estrangeiras
TRUNCATE TABLE public."Anexo", public."Ocorrencia", public."Linhas_Favoritadas", 
               public."Itinerario", public."Horario", public."Linha_veiculo", 
               public."Veiculo", public."Empresa", public."Linhas", 
               public."Parada_de_Onibus", public."Campus", 
               public."Regiao_Administrativa", public."Usuario" RESTART IDENTITY CASCADE;

-- 1. TABELA: Regiao_Administrative (Base para pontos e rotas)
INSERT INTO public."Regiao_Administrativa" (id_ra, nome_ra) VALUES
(1, 'Plano Piloto'),
(2, 'Taguatinga'),
(3, 'Ceilândia'),
(4, 'Gama'),
(5, 'Planaltina');

-- 2. TABELA: Campus (Depende de Regiao_Administrativa)
INSERT INTO public."Campus" (id_campus, nome_campus, id_ra) VALUES
(1, 'Darcy Ribeiro', 1),
(2, 'Campus Ceilândia', 3),
(3, 'Campus Gama', 4),
(4, 'Campus Planaltina', 5),
(5, 'Anexo Taguatinga', 2);

-- 3. TABELA: Parada_de_Onibus (Pontos base + Conexões com os Campi)
INSERT INTO public."Parada_de_Onibus" (id_parada, nome_parada, parada_local, id_ra, id_camp) VALUES
(1, 'ICC Norte - Parada Central', 'Em frente a FT', 1, 1),
(2, 'FGA - Entrada Principal', 'Próximo ao Estacionamento Central', 4, 3),
(3, 'FCE - Bloco de Salas', 'Em frente ao Prédio Principal', 3, 2),
(4, 'Praça do Relógio', 'Ponto da RAs Central', 2, 5),
(5, 'FUP - Entrada Campus', 'Perto da Guarita Principal', 5, 4),
(10, 'Plataforma Superior - Rodoviária', 'Box de Embarque Linhas UnB', 1, 1),
(11, 'FGA - Campus Gama', 'Estacionamento Central da FGA', 4, 3),
(12, 'FCE - Campus Ceilândia', 'UAC - Entrada Principal', 3, 2),
(13, 'FUP - Campus Planaltina', 'Prédio Acadêmico Central', 5, 4),
(14, 'ICC Sul - Campus Darcy Ribeiro', 'Próxima a praça Chico Mendes', 1, 1),
(101, 'Terminal Rodoviário do Plano Piloto - Plataforma B3', 'Box de Embarque Circular UnB', 1, 1),
(102, 'Eixo Monumental S1 - Biblioteca Nacional', 'Parada da Biblioteca', 1, 1),
(103, 'Via L2 Norte - EMI, Bloco J', 'Ministério da Indústria e Comércio', 1, 1),
(104, 'Via L2 Norte - SGAN 601 (SERPRO)', 'Em frente ao SERPRO', 1, 1),
(105, 'UnB Área 1 - CDT', 'Centro de Desenvolvimento Tecnológico', 1, 1),
(106, 'UnB Área 1 - CESPE', 'Antigo Cebraspe', 1, 1),
(107, 'UnB Área 1 - Faculdade de Saúde', 'Próximo à FS', 1, 1),
(108, 'ICC Sul', 'Oposto aos Pavilhões Multiuso', 1, 1),
(109, 'UnB - ICC Norte', 'Faculdade de Tecnologia (FT)', 1, 1),
(110, 'Postinho da UnB', 'Oposto à FT', 1, 1),
(111, 'Via L3 Norte - SGAN 607', 'Parada da L3', 1, 1),
(112, 'Via L3 Norte (HUB)', 'Hospital Universitário de Brasília', 1, 1),
(113, 'Via L3 Norte - SGAN 604', 'Próximo à entrada secundária', 1, 1),
(114, 'Via L2 Norte - SAUN 3 (DNIT)', 'Próximo ao DNIT', 1, 1),
(115, 'Via L2 Norte - SCTN, Lote 2', 'Acesso à Esplanada', 1, 1),
(116, 'Eixo Monumental N1 - Teatro Nacional', 'Próximo ao Teatro Nacional', 1, 1);

-- 4. TABELA: Linhas (Mapeamento de Rotas Tradicionais e Intercampi)
INSERT INTO public."Linhas" (id_linha, codigo, id_ponto_partida, id_ponto_chegada, status) VALUES
(1, '310.1', 4, 1, 'Operando'),
(2, '0.884', 3, 1, 'Operando'),
(3, 'TR20', 2, 3, 'Manutenção'),
(4, '0.116', 5, 1, 'Manutenção'),
(10, '0.110', 10, 14, 'Operando'),  
(11, '2203', 10, 11, 'Operando'),   
(12, '0.385', 10, 12, 'Operando'),   
(13, '0.522', 10, 13, 'Operando'),   
(14, '110.2', 10, 14, 'Operando'); -- Linha Circular Executiva Rodoviária/Darcy
(15, '339', 1, 2, 'Operando'),
(16, '348.1', 1, 2, 'Operando'),
(17, '349', 1, 2, 'Operando'),
(18, '338', 1, 2, 'Operando'),
(19, '0.347', 1, 2, 'Operando'),
(20, '0.363', 1, 2, 'Operando'),
(21, '933.2', 1, 2, 'Operando'),
(22, '933.3', 1, 2, 'Operando');

-- 5. TABELA: Empresa (Base para o cadastro de frotas)
INSERT INTO public."Empresa" (id_empresa, nome_empresa) VALUES
(1, 'TCB - Transp. Coletivo de Brasília'),
(2, 'Viação Piracicabana'),
(3, 'Urbi Mobilidade'),
(4, 'Marechal'),
(5, 'Consórcio HP-ITA');

-- 6. TABELA: Veiculo (Depende de Empresa)
INSERT INTO public."Veiculo" (id_veiculo, placa, acessibilidade, ar_condicionado, num_assentos, id_emp) VALUES
(1, 'JJK-1234', TRUE, FALSE, 50, 1),
(2, 'PAX-5678', TRUE, TRUE, 45, 2),
(3, 'OZW-9012', TRUE, TRUE, 45, 3),
(4, 'PQY-3456', FALSE, FALSE, 42, 4),
(5, 'NRE-7890', TRUE, TRUE, 48, 5);

-- 7. TABELA: Linha_veiculo (Tabela associativa NxM)
INSERT INTO public."Linha_veiculo" (id_linha, id_veiculo) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(10, 5);

-- 8. TABELA: Horario (Grades horárias de atendimento)
INSERT INTO public."Horario" (id_horario, horario_saida, horario_chegada, dia_semana, id_linha) VALUES
(1, '07:00:00', '07:20:00', 'Segunda a Sexta', 1),
(2, '06:45:00', '07:30:00', 'Segunda a Sexta', 2),
(3, '11:30:00', '12:15:00', 'Segunda a Sexta', 2),
(4, '18:10:00', '19:00:00', 'Segunda a Sexta', 3),
(5, '07:15:00', '08:00:00', 'Segunda a Sexta', 4),
(10, '06:30:00', '07:15:00', 'Segunda a Sexta', 11), -- Saída Gama
(11, '06:40:00', '07:30:00', 'Segunda a Sexta', 12), -- Saída Ceilândia
(12, '06:15:00', '07:10:00', 'Segunda a Sexta', 13), -- Saída Planaltina
(13, '07:10:00', '07:25:00', 'Segunda a Sexta', 14); -- Horário extra Darcy

-- 9. TABELA: Itinerario (Ordem das paradas exigida para alimentar a VIEW)
DELETE FROM public."Itinerario";

INSERT INTO public."Itinerario" (id_linha, id_parada, ordem_parada) VALUES
(1, 4, 1),
(2, 3, 1),
(3, 2, 1),
(4, 5, 1),
(10, 101, 1), 
(10, 102, 2),
(10, 103, 3),
(10, 104, 4),
(10, 105, 5),
(10, 106, 6),
(10, 107, 7),
(10, 108, 8), 
(10, 109, 9), 
(10, 110, 10),
(10, 111, 11),
(10, 112, 12), 
(10, 113, 13),
(10, 114, 14),
(10, 115, 15),
(10, 116, 16), 
(11, 10, 1), 
(11, 11, 2), 
(12, 10, 1), 
(12, 12, 2), 
(13, 10, 1), 
(13, 13, 2);

-- 10. TABELA: Usuario (Base para os registros do CRUD)
INSERT INTO public."Usuario" (id_usuario, nome, user_login, tipo) VALUES
(1, 'Erick', 'erick@aluno.unb.br', 'Estudante'),
(2, 'Caroline Felipe', 'carol.lipe@unb.br', 'Professor'),
(3, 'Cecilia', 'ceci@aluno.unb.br', 'Estudante'),
(4, 'Lvxas', 'lxvas@unb.br', 'Professor'),
(5, 'Fulano Ciclano', 'random@aluno.unb.br', 'Estudante');

-- 11. TABELA: Linhas_Favoritada (Depende de Usuario e Linhas)
INSERT INTO public."Linhas_Favoritadas" (id_usuario, id_linha, data_criacao) VALUES
(1, 10, '2026-07-01'),
(1, 11, '2026-07-02'),
(3, 10, '2026-07-04'),
(5, 12, '2026-07-04'),
(2, 13, '2026-07-03');

-- 12. TABELA: Ocorrencia (União relacional de Linha e Usuário)
INSERT INTO public."Ocorrencia" (id_ocorrencia, tipo, descricao, data_hora, id_usuario, id_linha) VALUES
(1, 'Atraso Crítico', 'Trânsito intenso na via EPTG devido a obras.', '07:15:00', 1, 11),
(2, 'Avaria Mecânica', 'Ônibus quebrou logo após a saída da rodoviária.', '08:30:00', 3, 10),
(3, 'Lotação Excedida', 'Passageiros não conseguiram embarcar no horário das 18h.', '18:15:00', 5, 12),
(4, 'Ar-condicionado Defeituoso', 'Veículo operando com o sistema de refrigeração desligado.', '12:00:00', 1, 13),
(5, 'Outros', 'Bloqueio na via principal atrasou a chegada ao campus.', '09:00:00', 4, 14);

-- 13. TABELA: Anexo (Inclusão de Dado Binário BYTEA exigido no projeto)
INSERT INTO public."Anexo" (id_anexo, tipo, arquivo, id_linha, id_parada) VALUES
(1, 'image/webp', DECODE('5249464614000000574542505650384C', 'hex'), 10, 10), -- Mapa 0.110
(2, 'image/jpeg', DECODE('FFD8FFE000104A46494600010101006000600000', 'hex'), 12, 12), -- Mapa 0.385
(3, 'image/webp', DECODE('52494646280000005745425056503858', 'hex'), 14, 14), -- Mapa 110.2
(4, 'image/webp', DECODE('52494646300000005745425056503846', 'hex'), 11, 11), -- Mapa 2203
(5, 'image/webp', DECODE('52494646400000005745425056503820', 'hex'), 13, 13); -- 0.884



-- Storage Procedure do Banco de Dados
DROP PROCEDURE IF EXISTS public.limpar_ocorrencias_antigas(INT);

CREATE OR REPLACE PROCEDURE public.limpar_ocorrencias_antigas(id_linha_alvo INT)
LANGUAGE plpgsql AS $$
BEGIN
    -- Deleta todas as ocorrências da linha selecionada
    DELETE FROM public."Ocorrencia"
    WHERE id_linha = id_linha_alvo;
    
    RAISE NOTICE 'Limpeza da linha % concluída com sucesso!', id_linha_alvo;
END;
$$;


-- Trigger que muda o estado de funcionamento do ônibus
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