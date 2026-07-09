# 🚌 UnB no Ponto - Dashboard Interativo

O **UnB no Ponto** é uma plataforma desenvolvida para
auxiliar o deslocamento da comunidade acadêmica
até a universidade. O sistema permite a consulta de
rotas e horários de ônibus, além de oferecer um
canal direto para relatar eventuais problemas com a
frota.



## 👥 Integrantes do Grupo 
* Erick Coutinho - 231021502
* Caroline Felipe do Carmo de Oliveira - 242012074
* Cecília Teixeira Paranhos - 242027415
* Lucahs Ubiratã M. S. F Janse - 241036465



## 🚀 Arquitetura do Sistema e Persistência

O projeto foi construído seguindo o modelo cliente-servidor para isolar as responsabilidades e garantir a segurança do SGBD:

**Front-end (Interface Gráfica):** Roda em HTML5, CSS3 e JavaScript puro (Vanilla ES6), oferecendo uma experiência limpa para o usuário leigo.

 **Back-end (Camada de Persistência):** Desenvolvido em Python com o micro-framework Flask. Utiliza o driver `psycopg2` para gerenciar o pool de conexões, executar consultas parametrizadas e persistir dados fisicamente no disco.

**Banco de Dados:** PostgreSQL de estrutura relacional.



## 📊 Mapeamento das Funcionalidades (CRUD)

O sistema executa operações completas de manipulação de dados cruzando entidades para garantir a integridade referencial:

 **Create (Inserção):** * Registro de novos perfis na tabela `Usuario` vinculando dados institucionais (Nome, Login e Tipo de Vínculo).

  * Envio de alertas de trânsito ou problemas operacionais na tabela `Ocorrencia` amarrados obrigatoriamente ao ID de uma linha existente.

 **Read (Leitura):** Autenticação e validação de sessão de usuário via e-mail corporativo.

  * Listagem dinâmica de linhas de ônibus disponíveis filtradas cirurgicamente por combinações de Origem (RA) e Campus de Destino.
* **Update (Atualização):** Modificação e correção de textos descritivos de ocorrências diretamente pela interface.

* **Delete (Remoção):**  Exclusão em lote de alertas antigos associados a uma linha específica usando rotinas internas do banco.



## ⚡ Elementos Avançados de Banco de Dados

### 1. Junção e Abstração com Views (`vw_itinerario_completo`)
Para renderizar a linha do tempo de paradas no front-end, o sistema consome uma **View** que realiza o `INNER JOIN` entre as tabelas relacionais do sistema. Isso evita que o back-end processe queries complexas repetidamente, deixando a otimização a cargo do PostgreSQL.

### 2. Automação com Stored Procedures e Triggers
O botão administrativo de limpeza dispara a procedure `limpar_ocorrencias_antigas(%s)` no banco de dados. Ao remover os registros da tabela filha (`Ocorrencia`), uma **Trigger** interna do SGBD é acionada para atualizar de forma automática o status da tabela pai (`Linhas`), alterando a string da linha de volta para `'Operando'`.

### 3. Manipulação de Dados Binários (BLOB / BYTEA)
O sistema cumpre o requisito de armazenamento binário permitindo que o estudante anexe fotos como evidência ao reportar problemas[cite: 15, 56]. O arquivo é transformado em bytes puros pelo Flask (`psycopg2.Binary`), injetado diretamente em uma coluna do tipo `BYTEA` no Postgres e decodificado em string Base64 pelo JavaScript no momento da leitura.



## 🏃 Como Executar o Projeto Localmente

1. **Configurar o Banco de Dados:**
   * Certifique-se de ter o PostgreSQL rodando.
   * Execute os scripts SQL localizados na pasta `/database` para gerar o schema estrutural limpo e popular os registros mínimos obrigatórios.

2. **Iniciar o Back-end (API Flask):**
   * Instale as dependências essenciais do Python:
     ```bash
     pip install flask flask-cors psycopg2
     ```
   * Execute o servidor de desenvolvimento:
     ```bash
     python app.py
     ```

3. **Executar o Front-end:**
   * Abra o arquivo `unbnoponto.html` no seu navegador (recomendado utilizar a extensão *Live Server* do VS Code para evitar restrições de protocolo).