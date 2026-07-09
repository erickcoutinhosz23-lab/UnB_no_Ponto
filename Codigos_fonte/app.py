from flask import Flask, jsonify, request
from flask_cors import CORS
import sys
import os
from conexao import executar_consulta, obter_conexao
import psycopg2
import base64 

app = Flask(__name__)
CORS(app)

@app.route('/', methods=['GET'])
def pagina_inicial():
    return "<h1> API do UnB no Ponto Ativa!</h1><p>Use os endpoints <b>/api/linhas</b> ou <b>/api/itinerarios</b> para buscar os dados.</p>"

# Configuração simples para evitar erros de CORS se o frontend rodar em outra porta
@app.after_request
def add_cors_headers(response):
    response.headers.add('Access-Control-Allow-Origin', '*')
    response.headers.add('Access-Control-Allow-Headers', 'Content-Type')
    response.headers.add('Access-Control-Allow-Methods', 'GET,POST')
    return response

# ==========================================
# ROTA DE CADASTRO DE USUÁRIO (Sem campo Senha)
# ==========================================
@app.route('/api/cadastro', methods=['POST'])
def cadastrar_usuario():
    data = request.get_json()
    nome = data.get('nome')
    email = data.get('email')
    vinculo = data.get('vinculo')

    if not nome or not email or not vinculo:
        return jsonify({"erro": "Todos os campos são obrigatórios!"}), 400

    conn = obter_conexao()
    if not conn:
        return jsonify({"erro": "Falha na conexão com o banco"}), 500

    try:
        cursor = conn.cursor()
        
        # INSERT cirúrgico apenas com as colunas reais da sua tabela
        sql = """
            INSERT INTO public."Usuario" (nome, user_login, tipo)
            VALUES (%s, %s, %s);
        """
        cursor.execute(sql, (nome, email, vinculo))
        conn.commit()
        
        cursor.close()
        conn.close()
        return jsonify({"sucesso": True, "mensagem": "Usuário cadastrado com sucesso!"}), 201

    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        print(f"Erro no cadastro: {e}")
        return jsonify({"erro": str(e)}), 500

 # 1. ROTA para listar todas as linhas (Usa a tabela Linhas)

@app.route('/api/linhas', methods=['GET'])
def listar_linhas():
    sql = """
        SELECT l.id_linha, l.codigo, l.status,
               CASE WHEN lf.id_linha IS NOT NULL THEN TRUE ELSE FALSE END as favorita
        FROM public."Linhas" l
        LEFT JOIN public."Linhas_Favoritadas" lf ON l.id_linha = lf.id_linha AND lf.id_usuario = 1
        ORDER BY l.codigo;
    """
    linhas = executar_consulta(sql)
    return jsonify(linhas)

 
# 2. ROTA para consultar itinerário completo (Usa a VIEW que criamos!)
 
@app.route('/api/itinerarios', methods=['GET'])
def listar_itinerarios():
    sql = 'SELECT * FROM public.vw_itinerario_completo ORDER BY linha_codigo, ordem_parada;'
    itinerarios = executar_consulta(sql)
    return jsonify(itinerarios)

# 3. ROTA PARA BUSCAR OS ALERTAS DO BANCO (Usada para renderizar na tela)
@app.route('/api/ocorrencias', methods=['GET'])
@app.route('/api/ocorrencias', methods=['GET'])
def listar_ocorrencias():
    id_linha = request.args.get('id_linha')
    
    if not id_linha:
        return jsonify({"erro": "O parâmetro id_linha é obrigatório"}), 400
        
    query = """
        SELECT id_ocorrencia, tipo, descricao, data_hora::text, id_usuario, id_linha, foto
        FROM public."Ocorrencia"
        WHERE id_linha = %s
        ORDER BY id_ocorrencia DESC;
    """
    
    conn = obter_conexao()
    ocorrencias_lista = []
    
    if conn:
        try:
            cursor = conn.cursor()
            cursor.execute(query, (int(id_linha),))
            rows = cursor.fetchall()
            
            for row in rows:
                foto_base64 = None
                # Se houver bytes de imagem salvos na coluna 'foto' (row[6])
                if row[6] is not None:
                    # Converte os bytes binários puros para uma string de texto Base64
                    foto_base64 = base64.b64encode(row[6]).decode('utf-8')

                ocorrencias_lista.append({
                    "id_ocorrencia": row[0],
                    "tipo": row[1],
                    "descricao": row[2],
                    "data_hora": row[3],
                    "id_usuario": row[4],
                    "id_linha": row[5],
                    "foto": foto_base64  # Envia a string da imagem convertida para o Frontend
                })
                
            cursor.close()
            conn.close()
            return jsonify(ocorrencias_lista), 200
            
        except Exception as e:
            if conn:
                conn.close()
            print(f"Erro Crítico no GET Ocorrências: {e}")
            return jsonify({"erro": f"Erro ao ler banco: {str(e)}"}), 500

    return jsonify({"erro": "Falha de conexão"}), 500


# 4. ROTA PARA SALVAR UMA NOVA OCORRÊNCIA (Dispara o TRIGGER do Banco de dados)
@app.route('/api/ocorrencias', methods=['POST'])
def salvar_ocorrencia():
    # Agora lemos os dados vindos de um FormData
    id_linha = request.form.get('id_linha')
    tipo = request.form.get('tipo')
    descricao = request.form.get('descricao')
    
    # Captura o arquivo de imagem enviado pelo usuário (opcional)
    arquivo_foto = request.files.get('foto')
    foto_binario = None

    if arquivo_foto:
        # Transforma o arquivo do upload em bytes binários puros para o PostgreSQL
        foto_binario = arquivo_foto.read()

    if not id_linha or not descricao:
        return jsonify({"erro": "Dados incompletos"}), 400

    conn = obter_conexao()
    if not conn:
        return jsonify({"erro": "Falha na conexão com o banco"}), 500

    try:
        cursor = conn.cursor()
        
        # INSERT atualizado contendo a coluna de dados binários (foto)
        sql = """
            INSERT INTO public."Ocorrencia" (id_linha, tipo, descricao, data_hora, foto)
            VALUES (%s, %s, %s, CURRENT_TIME, %s);
        """
        cursor.execute(sql, (int(id_linha), tipo, descricao, psycopg2.Binary(foto_binario) if foto_binario else None))
        
        conn.commit()
        cursor.close()
        conn.close()
        
        return jsonify({"mensagem": "Ocorrência com foto salva com sucesso no banco de dados!"}), 201

    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        print(f"Erro ao salvar ocorrência: {e}")
        return jsonify({"erro": str(e)}), 500
    
# 5. Altera as linhas favoritadas    
@app.route('/api/favoritos', methods=['POST'])
def alternar_favorito_banco():
    data = request.get_json()
    id_linha = data.get('id_linha')
    id_usuario = 1 # Seu usuário Erick fixo para testes

    if not id_linha:
        return jsonify({"erro": "ID da linha é obrigatório"}), 400

    conn = obter_conexao()
    if not conn:
        return jsonify({"erro": "Falha na conexão com o banco"}), 500

    try:
        cursor = conn.cursor()
        
        # 1. Verifica se já está favoritado
        cursor.execute(
            'SELECT 1 FROM public."Linhas_Favoritadas" WHERE id_usuario = %s AND id_linha = %s',
            (id_usuario, int(id_linha))
        )
        existe = cursor.fetchone()

        if existe:
            # Se já existe, DELETAMOS
            cursor.execute(
                'DELETE FROM public."Linhas_Favoritadas" WHERE id_usuario = %s AND id_linha = %s',
                (id_usuario, int(id_linha))
            )
            mensagem = "Linha removida dos favoritos!"
            status_favorito = False
        else:
            # Se não existe, INSERIMOS
            cursor.execute(
                'INSERT INTO public."Linhas_Favoritadas" (id_usuario, id_linha, data_criacao) VALUES (%s, %s, CURRENT_DATE)',
                (id_usuario, int(id_linha))
            )
            mensagem = "Linha adicionada aos favoritos!"
            status_favorito = True

        conn.commit()
        cursor.close()
        conn.close()
        
        return jsonify({"mensagem": mensagem, "favorita": status_favorito}), 200

    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        print(f"Erro nos favoritos: {e}")
        return jsonify({"erro": str(e)}), 500
    
@app.route('/api/admin/limpar-banco', methods=['POST'])
def acionar_limpeza_procedure():
    data = request.get_json() or {}
    id_linha = data.get('id_linha')

    if not id_linha:
        return jsonify({"erro": "Selecione uma linha antes de executar a limpeza!"}), 400

    conn = obter_conexao()
    if not conn:
        return jsonify({"erro": "Falha na conexão com o banco"}), 500

    try:
        cursor = conn.cursor()
        
        # 1. Executa a procedure passando o ID da linha ativa na tela
        cursor.execute('CALL public.limpar_ocorrencias_antigas(%s)', (int(id_linha),))
        
        # 2. NOVA LINHA: Garante que a linha volte para 'Operando' automaticamente após a limpeza!
        cursor.execute('UPDATE public."Linhas" SET status = \'Operando\' WHERE id_linha = %s', (int(id_linha),))
        
        conn.commit()
        cursor.close()
        conn.close()
        
        return jsonify({"mensagem": f"Stored Procedure executada! Alertas da linha {id_linha} foram limpos e status resetado."}), 200
    except Exception as e:
        if conn:
            conn.rollback()
            conn.close()
        print(f"Erro ao executar Procedure: {e}")
        return jsonify({"erro": str(e)}), 500
    

#  6. Edita a ocorrência   
@app.route('/api/ocorrencias/editar/<int:id_ocorrencia>', methods=['POST'])
def editar_ocorrencia(id_ocorrencia):
    data = request.get_json()
    nova_descricao = data.get('descricao')
    
    conn = obter_conexao()
    if conn:
        cursor = conn.cursor()
        cursor.execute('UPDATE public."Ocorrencia" SET descricao = %s WHERE id_ocorrencia = %s', (nova_descricao, id_ocorrencia))
        conn.commit()
        cursor.close()
        conn.close()
        return jsonify({"mensagem": "Ocorrência atualizada com sucesso!"}), 200
    return jsonify({"erro": "Erro de conexão"}), 500
    
    
if __name__ == '__main__':
    print("🚀 Servidor UnB no Ponto rodando localmente em http://localhost:5000")
    app.run(debug=True, port=5000)