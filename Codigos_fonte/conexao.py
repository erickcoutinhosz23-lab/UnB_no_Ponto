import psycopg2
from psycopg2.extras import RealDictCursor

def obter_conexao():
    """ Abre uma conexão com o banco de dados PostgreSQL local """
    try:
        conexao = psycopg2.connect(
            host="localhost",
            port="5432",
            database="unb_no_ponto",
            user="postgres",
            password="2326"  
                        )
        return conexao
    except Exception as e:
        print(f"❌ Erro ao conectar ao banco de dados: {e}")
        return None

def executar_consulta(sql, parametros=None):
    """ Executa um comando SELECT e retorna os resultados como dicionários """
    conexao = obter_conexao()
    if not conexao:
        return []
    
    try:
        # O RealDictCursor faz o Python retornar os dados com o nome da coluna
        with conexao.cursor(cursor_factory=RealDictCursor) as cursor:
            cursor.execute(sql, parametros)
            resultados = cursor.fetchall()
            return resultados
    except Exception as e:
        print(f"Erro na consulta SQL: {e}")
        return []
    finally:
        conexao.close()