--
-- PostgreSQL database dump
--

\restrict d5oXTTBJLeEerqijLFcbjfbagZeUbvzm7DXlXBsxnvwDVWykT96IfJVSaraDzlz

-- Dumped from database version 17.10
-- Dumped by pg_dump version 17.10

-- Started on 2026-06-23 16:14:11

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 231 (class 1259 OID 16554)
-- Name: Anexo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Anexo" (
    id_anexo integer NOT NULL,
    tipo text,
    arquivo bytea,
    id_linha integer,
    id_parada integer
);


ALTER TABLE public."Anexo" OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16434)
-- Name: Campus; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Campus" (
    id_campus integer NOT NULL,
    nome_campus text,
    id_ra integer
);


ALTER TABLE public."Campus" OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16404)
-- Name: Empresa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Empresa" (
    id_empresa integer NOT NULL,
    nome_empresa text
);


ALTER TABLE public."Empresa" OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16510)
-- Name: Horario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Horario" (
    id_horario integer NOT NULL,
    horario_saida time without time zone,
    horario_chegada time without time zone,
    dia_semana text,
    id_linha integer
);


ALTER TABLE public."Horario" OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16495)
-- Name: Itinerario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Itinerario" (
    id_linha integer NOT NULL,
    id_parada integer NOT NULL,
    ordem_parada integer
);


ALTER TABLE public."Itinerario" OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16480)
-- Name: Linha_veiculo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Linha_veiculo" (
    id_linha integer NOT NULL,
    id_veiculo integer NOT NULL
);


ALTER TABLE public."Linha_veiculo" OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16463)
-- Name: Linhas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Linhas" (
    id_linha integer NOT NULL,
    codigo text,
    id_ponto_partida integer,
    id_ponto_chegada integer,
    status text
);


ALTER TABLE public."Linhas" OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16522)
-- Name: Linhas_Favoritadas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Linhas_Favoritadas" (
    id_usuario integer NOT NULL,
    id_linha integer NOT NULL,
    data_criacao date
);


ALTER TABLE public."Linhas_Favoritadas" OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16537)
-- Name: Ocorrencia; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Ocorrencia" (
    id_ocorrencia integer NOT NULL,
    tipo text,
    descricao text,
    data_hora time without time zone,
    id_usuario integer,
    id_linha integer
);


ALTER TABLE public."Ocorrencia" OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16446)
-- Name: Parada_de_Onibus; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Parada_de_Onibus" (
    id_parada integer NOT NULL,
    nome_parada text,
    parada_local text,
    id_ra integer,
    id_camp integer
);


ALTER TABLE public."Parada_de_Onibus" OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 16395)
-- Name: Regiao_Administrativa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Regiao_Administrativa" (
    id_ra integer NOT NULL,
    nome_ra text
);


ALTER TABLE public."Regiao_Administrativa" OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16417)
-- Name: Usuario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Usuario" (
    id_usuario integer NOT NULL,
    nome text,
    user_login text,
    tipo text
);


ALTER TABLE public."Usuario" OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16424)
-- Name: Veiculo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Veiculo" (
    id_veiculo integer NOT NULL,
    placa character varying(8),
    acessibilidade boolean,
    ar_condicionado boolean,
    num_assentos integer,
    id_emp integer
);


ALTER TABLE public."Veiculo" OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 16394)
-- Name: clientes_id_cliente_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.clientes_id_cliente_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clientes_id_cliente_seq OWNER TO postgres;

--
-- TOC entry 4986 (class 0 OID 0)
-- Dependencies: 217
-- Name: clientes_id_cliente_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.clientes_id_cliente_seq OWNED BY public."Regiao_Administrativa".id_ra;


--
-- TOC entry 219 (class 1259 OID 16403)
-- Name: departamento_id_depto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.departamento_id_depto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.departamento_id_depto_seq OWNER TO postgres;

--
-- TOC entry 4987 (class 0 OID 0)
-- Dependencies: 219
-- Name: departamento_id_depto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.departamento_id_depto_seq OWNED BY public."Empresa".id_empresa;


--
-- TOC entry 4792 (class 2604 OID 16407)
-- Name: Empresa id_empresa; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Empresa" ALTER COLUMN id_empresa SET DEFAULT nextval('public.departamento_id_depto_seq'::regclass);


--
-- TOC entry 4791 (class 2604 OID 16398)
-- Name: Regiao_Administrativa id_ra; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Regiao_Administrativa" ALTER COLUMN id_ra SET DEFAULT nextval('public.clientes_id_cliente_seq'::regclass);


--
-- TOC entry 4818 (class 2606 OID 16560)
-- Name: Anexo Anexo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Anexo"
    ADD CONSTRAINT "Anexo_pkey" PRIMARY KEY (id_anexo);


--
-- TOC entry 4802 (class 2606 OID 16440)
-- Name: Campus Campus_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Campus"
    ADD CONSTRAINT "Campus_pkey" PRIMARY KEY (id_campus);


--
-- TOC entry 4812 (class 2606 OID 16516)
-- Name: Horario Horario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Horario"
    ADD CONSTRAINT "Horario_pkey" PRIMARY KEY (id_horario);


--
-- TOC entry 4810 (class 2606 OID 16509)
-- Name: Itinerario Itinerario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Itinerario"
    ADD CONSTRAINT "Itinerario_pkey" PRIMARY KEY (id_linha, id_parada);


--
-- TOC entry 4808 (class 2606 OID 16484)
-- Name: Linha_veiculo Linha_veiculo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linha_veiculo"
    ADD CONSTRAINT "Linha_veiculo_pkey" PRIMARY KEY (id_linha, id_veiculo);


--
-- TOC entry 4814 (class 2606 OID 16526)
-- Name: Linhas_Favoritadas Linhas_Favoritadas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linhas_Favoritadas"
    ADD CONSTRAINT "Linhas_Favoritadas_pkey" PRIMARY KEY (id_usuario, id_linha);


--
-- TOC entry 4806 (class 2606 OID 16469)
-- Name: Linhas Linhas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linhas"
    ADD CONSTRAINT "Linhas_pkey" PRIMARY KEY (id_linha);


--
-- TOC entry 4816 (class 2606 OID 16543)
-- Name: Ocorrencia Ocorrencia_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Ocorrencia"
    ADD CONSTRAINT "Ocorrencia_pkey" PRIMARY KEY (id_ocorrencia);


--
-- TOC entry 4804 (class 2606 OID 16452)
-- Name: Parada_de_Onibus Parada_de_Onibus_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Parada_de_Onibus"
    ADD CONSTRAINT "Parada_de_Onibus_pkey" PRIMARY KEY (id_parada);


--
-- TOC entry 4794 (class 2606 OID 16402)
-- Name: Regiao_Administrativa clientes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Regiao_Administrativa"
    ADD CONSTRAINT clientes_pkey PRIMARY KEY (id_ra);


--
-- TOC entry 4796 (class 2606 OID 16411)
-- Name: Empresa departamento_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Empresa"
    ADD CONSTRAINT departamento_pkey PRIMARY KEY (id_empresa);


--
-- TOC entry 4798 (class 2606 OID 16423)
-- Name: Usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Usuario"
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4800 (class 2606 OID 16428)
-- Name: Veiculo veiculo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Veiculo"
    ADD CONSTRAINT veiculo_pkey PRIMARY KEY (id_veiculo);


--
-- TOC entry 4834 (class 2606 OID 16561)
-- Name: Anexo Anexo_id_linha_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Anexo"
    ADD CONSTRAINT "Anexo_id_linha_fkey" FOREIGN KEY (id_linha) REFERENCES public."Linhas"(id_linha) NOT VALID;


--
-- TOC entry 4835 (class 2606 OID 16566)
-- Name: Anexo Anexo_id_parada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Anexo"
    ADD CONSTRAINT "Anexo_id_parada_fkey" FOREIGN KEY (id_parada) REFERENCES public."Parada_de_Onibus"(id_parada) NOT VALID;


--
-- TOC entry 4820 (class 2606 OID 16441)
-- Name: Campus Campus_id_ra_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Campus"
    ADD CONSTRAINT "Campus_id_ra_fkey" FOREIGN KEY (id_ra) REFERENCES public."Regiao_Administrativa"(id_ra) NOT VALID;


--
-- TOC entry 4829 (class 2606 OID 16517)
-- Name: Horario Horario_id_linha_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Horario"
    ADD CONSTRAINT "Horario_id_linha_fkey" FOREIGN KEY (id_linha) REFERENCES public."Linhas"(id_linha) NOT VALID;


--
-- TOC entry 4827 (class 2606 OID 16498)
-- Name: Itinerario Itinerario_id_linha_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Itinerario"
    ADD CONSTRAINT "Itinerario_id_linha_fkey" FOREIGN KEY (id_linha) REFERENCES public."Linhas"(id_linha) NOT VALID;


--
-- TOC entry 4828 (class 2606 OID 16503)
-- Name: Itinerario Itinerario_id_parada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Itinerario"
    ADD CONSTRAINT "Itinerario_id_parada_fkey" FOREIGN KEY (id_parada) REFERENCES public."Parada_de_Onibus"(id_parada) NOT VALID;


--
-- TOC entry 4825 (class 2606 OID 16485)
-- Name: Linha_veiculo Linha_veiculo_id_linha_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linha_veiculo"
    ADD CONSTRAINT "Linha_veiculo_id_linha_fkey" FOREIGN KEY (id_linha) REFERENCES public."Linhas"(id_linha) NOT VALID;


--
-- TOC entry 4826 (class 2606 OID 16490)
-- Name: Linha_veiculo Linha_veiculo_id_veiculo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linha_veiculo"
    ADD CONSTRAINT "Linha_veiculo_id_veiculo_fkey" FOREIGN KEY (id_veiculo) REFERENCES public."Veiculo"(id_veiculo) NOT VALID;


--
-- TOC entry 4830 (class 2606 OID 16532)
-- Name: Linhas_Favoritadas Linhas_Favoritadas_id_linha_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linhas_Favoritadas"
    ADD CONSTRAINT "Linhas_Favoritadas_id_linha_fkey" FOREIGN KEY (id_linha) REFERENCES public."Linhas"(id_linha);


--
-- TOC entry 4831 (class 2606 OID 16527)
-- Name: Linhas_Favoritadas Linhas_Favoritadas_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linhas_Favoritadas"
    ADD CONSTRAINT "Linhas_Favoritadas_id_usuario_fkey" FOREIGN KEY (id_usuario) REFERENCES public."Usuario"(id_usuario);


--
-- TOC entry 4823 (class 2606 OID 16470)
-- Name: Linhas Linhas_id_ponto_chegada_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linhas"
    ADD CONSTRAINT "Linhas_id_ponto_chegada_fkey" FOREIGN KEY (id_ponto_chegada) REFERENCES public."Parada_de_Onibus"(id_parada) NOT VALID;


--
-- TOC entry 4824 (class 2606 OID 16475)
-- Name: Linhas Linhas_id_ponto_partida_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Linhas"
    ADD CONSTRAINT "Linhas_id_ponto_partida_fkey" FOREIGN KEY (id_ponto_partida) REFERENCES public."Parada_de_Onibus"(id_parada) NOT VALID;


--
-- TOC entry 4832 (class 2606 OID 16549)
-- Name: Ocorrencia Ocorrencia_id_linha_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Ocorrencia"
    ADD CONSTRAINT "Ocorrencia_id_linha_fkey" FOREIGN KEY (id_linha) REFERENCES public."Linhas"(id_linha) NOT VALID;


--
-- TOC entry 4833 (class 2606 OID 16544)
-- Name: Ocorrencia Ocorrencia_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Ocorrencia"
    ADD CONSTRAINT "Ocorrencia_id_usuario_fkey" FOREIGN KEY (id_usuario) REFERENCES public."Usuario"(id_usuario) NOT VALID;


--
-- TOC entry 4821 (class 2606 OID 16458)
-- Name: Parada_de_Onibus Parada_de_Onibus_id_camp_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Parada_de_Onibus"
    ADD CONSTRAINT "Parada_de_Onibus_id_camp_fkey" FOREIGN KEY (id_camp) REFERENCES public."Campus"(id_campus) NOT VALID;


--
-- TOC entry 4822 (class 2606 OID 16453)
-- Name: Parada_de_Onibus Parada_de_Onibus_id_ra_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Parada_de_Onibus"
    ADD CONSTRAINT "Parada_de_Onibus_id_ra_fkey" FOREIGN KEY (id_ra) REFERENCES public."Regiao_Administrativa"(id_ra) NOT VALID;


--
-- TOC entry 4819 (class 2606 OID 16429)
-- Name: Veiculo veiculo_id_emp_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Veiculo"
    ADD CONSTRAINT veiculo_id_emp_fkey FOREIGN KEY (id_emp) REFERENCES public."Empresa"(id_empresa) NOT VALID;


-- Completed on 2026-06-23 16:14:12

--
-- PostgreSQL database dump complete
--

\unrestrict d5oXTTBJLeEerqijLFcbjfbagZeUbvzm7DXlXBsxnvwDVWykT96IfJVSaraDzlz

