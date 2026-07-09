// Variáveis globais do sistema
let bancoDadosSimulado = { linhas: [], ocorrencias: [] };
let linhaSelecionadaId = null;
let linhasFiltradas = [];

// 1. INICIALIZAÇÃO: Busca dados reais do seu Backend Flask
async function inicializarSistemaComDadosReais() {
    try {
        const responseLinhas = await fetch('http://localhost:5000/api/linhas');
        const linhasDoBanco = await responseLinhas.json();
        
        bancoDadosSimulado.linhas = linhasDoBanco.map(l => ({
            id_linha: l.id_linha,
            codigo: l.codigo,
            status: l.status,
            nome: l.codigo === "0.110" ? "Rodoviária Plano Piloto / UnB" :
                  l.codigo === "110.2" ? "Rodoviária Plano Piloto / UnB (Via L2 Norte)" :
                  l.codigo === "339"   ? "Ceilândia / UnB (Darcy Ribeiro)" :
                  l.codigo === "348.1" ? "Ceilândia-Taguatinga / UnB" :
                  l.codigo === "349"   ? "Taguatinga-Ceilândia / UnB (Direto)" :
                  l.codigo === "338"   ? "Taguatinga / UnB (Darcy Ribeiro)" :
                  l.codigo === "0.347" ? "Taguatinga / Ceilândia" :
                  l.codigo === "0.363" ? "Circular Taguatinga / Ceilândia" :
                  l.codigo === "0.300" ? "Taguatinga / UnB (Darcy Ribeiro)" :
                  l.codigo === "0.336" ? "Ceilândia / UnB (Via EPTG)" :
                  l.codigo === "600.8" ? "Planaltina / Terminal Asa Sul (UnB L2)" :
                  l.codigo === "0.620" ? "Plano Piloto / Campus Planaltina" : `Linha Executiva ${l.codigo}`,
            
            // Define dinamicamente as origens para bater com os filtros da tela
            origem: (l.codigo === "0.110" || l.codigo === "110.2") ? "Plano Piloto" :
                    (l.codigo === "339" || l.codigo === "0.336") ? "Ceilândia" :
                    (l.codigo === "338" || l.codigo === "0.347" || l.codigo === "0.349" || l.codigo === "348.1" || l.codigo === "0.363") ? "Taguatinga" :
                    (l.codigo === "600.8") ? "Planaltina" :
                    (l.codigo === "0.620") ? "Sobradinho" : "Multi-Origem",
            
            // Define dinamicamente o destino exato conforme os selects da tela
            destino: (l.codigo === "0.620") ? "Campus Planaltina" :
                     (l.codigo === "0.347" || l.codigo === "0.363") ? "Campus Ceilândia" : "Darcy Ribeiro",
            
            favorita: l.favorita,
            veiculo: { ar_condicionado: true, acessibilidade: true, num_assentos: 45 },
            horarios: [{ dia: "Segunda a Sexta", partida: "07:00", chegada: "07:45" }],
            itinerario: []
        }));

        const responseItinerarios = await fetch('http://localhost:5000/api/itinerarios');
        const itinerariosDoBanco = await responseItinerarios.json();

        bancoDadosSimulado.linhas.forEach(linha => {
            linha.itinerario = itinerariosDoBanco
                .filter(it => it.id_linha === linha.id_linha)
                .sort((a, b) => a.ordem_parada - b.ordem_parada)
                .map(it => it.nome_parada);
        });

        linhasFiltradas = [...bancoDadosSimulado.linhas];
        renderizarListaLinhas();

    } catch (error) {
        console.error("Erro ao conectar com o servidor Flask:", error);
    }
}

document.addEventListener("DOMContentLoaded", () => {
    inicializarSistemaComDadosReais();
});

// 2. RENDERIZAR A BARRA LATERAL DE LINHAS
function renderizarListaLinhas() {
    const container = document.getElementById("listaLinhasContainer");
    const contador = document.getElementById("contadorLinhas");
    if(!container) return;
    
    container.innerHTML = "";
    contador.innerText = linhasFiltradas.length;

    if (linhasFiltradas.length === 0) {
        container.innerHTML = "<p class='empty-state'>Nenhuma linha encontrada para este trajeto.</p>";
        return;
    }

    linhasFiltradas.sort((a, b) => {
        // Converte true para 1 e false para 0
        const aFav = a.favorita ? 1 : 0; 
        const bFav = b.favorita ? 1 : 0;
        return bFav - aFav; // Quem é favorito (1) sobe, quem não é (0) desce
    });

    linhasFiltradas.forEach(linha => {
        const card = document.createElement("div");
        card.className = `line-card ${linha.id_linha === linhaSelecionadaId ? 'active' : ''} ${linha.favorita ? 'favorited' : ''}`;
        card.onclick = () => selecionarLinha(linha.id_linha);
        let corBadge = 'status-active'; // Padrão é verde
        if (linha.status === 'Atrasada') {
            corBadge = 'status-warning'; // Fica amarelo
        } else if (linha.status === 'Manutenção') {
            corBadge = 'status-danger'; // Fica vermelho
        }

        // Trocamos a classe fixa pela variável ${corBadge}
        card.innerHTML = `
            <div class="line-card-header">
                <span class="line-code">Código: ${linha.codigo}</span>
                <span class="status-badge ${corBadge}">${linha.status}</span>
            </div>
            <h4>${linha.nome}</h4>
        `;
        container.appendChild(card);
    });
}

// 3. FILTRAR AS LINHAS PELO FORMULÁRIO
function filtrarLinhas() {
    const origem = document.getElementById("selectOrigem").value;
    const destino = document.getElementById("selectDestino").value;

    // Regra 1: Destino é Planaltina (Conforme o value="Planaltina" do seu HTML)
    if (destino === "Planaltina" || destino === "Campus Planaltina") {
        if (origem === "Plano Piloto") {
            // Se for Plano Piloto -> Aparecem as linhas 600.8 e 0.620
            linhasFiltradas = bancoDadosSimulado.linhas.filter(linha => linha.codigo === "600.8" || linha.codigo === "0.620");
        } else {
            // Se for QUALQUER OUTRA ORIGEM -> Limpa a lista e dispara o alerta na tela
            alert("⚠️ Não existem linhas de ônibus direto configuradas para este trajeto até o Campus Planaltina.");
            linhasFiltradas = [];
            linhaSelecionadaId = null;
            document.getElementById("estadoVazio").style.display = "block";
            document.getElementById("conteudoDetalhes").style.display = "none";
            document.getElementById("secaoOcorrencias").style.display = "none";
            renderizarListaLinhas();
            return;
        }
    }
    // Regras para o Campus Ceilândia (Mapeia tanto "Ceilândia" quanto "Campus Ceilândia")
    else if (destino === "Ceilândia" || destino === "Campus Ceilândia") {
        if (origem === "Plano Piloto") {
            // FIX NOVA REGRA: Seleção exata para trazer 0.300 e 0.336 quando partir do Plano Piloto
            linhasFiltradas = bancoDadosSimulado.linhas.filter(linha => linha.codigo === "0.300" || linha.codigo === "0.336");
        } else if (origem === "Taguatinga") {
            // Regra 2: Taguatinga -> Campus Ceilândia (Linhas 0.347 e 0.363)
            linhasFiltradas = bancoDadosSimulado.linhas.filter(linha => linha.codigo === "0.347" || linha.codigo === "0.363");
        } else if (origem === "Ceilândia") {
            // Regra 3: Ceilândia -> Campus Ceilândia (Linhas 0.347, 0.300 e 0.336)
            linhasFiltradas = bancoDadosSimulado.linhas.filter(linha => linha.codigo === "0.347" || linha.codigo === "0.300" || linha.codigo === "0.336");
        } else {
            // Caso caia em outra combinação genérica para o Campus Ceilândia
            linhasFiltradas = bancoDadosSimulado.linhas.filter(linha => {
                let atendeOrigem = (origem === "" || linha.origem === origem);
                let destinoNormalizado = "Ceilândia";
                return atendeOrigem && (linha.destino === destino || linha.destino === destinoNormalizado);
            });
        }
    }
    // Regra Geral para os demais destinos (Ex: Darcy Ribeiro)
    else {
        linhasFiltradas = bancoDadosSimulado.linhas.filter(linha => {
            let atendeOrigem = (origem === "" || linha.origem === origem);
            let atendeDestino = (destino === "" || linha.destino === destino);
            return atendeOrigem && atendeDestino;
        });
    }

    // Controla os estados de exibição dos painéis laterais de detalhes
    linhaSelecionadaId = null;
    document.getElementById("estadoVazio").style.display = "block";
    document.getElementById("conteudoDetalhes").style.display = "none";
    document.getElementById("secaoOcorrencias").style.display = "none";

    renderizarListaLinhas();
}

// 4. EXIBIR DETALHES DA LINHA SELECIONADA
function selecionarLinha(id) {
    linhaSelecionadaId = id;
    renderizarListaLinhas();

    const linha = bancoDadosSimulado.linhas.find(l => l.id_linha === id);
    
    document.getElementById("estadoVazio").style.display = "none";
    document.getElementById("conteudoDetalhes").style.display = "block";
    document.getElementById("secaoOcorrencias").style.display = "block";

    document.getElementById("detalheNomeLinha").innerText = `Linha ${linha.codigo} - ${linha.nome}`;
    document.getElementById("detalheAr").innerText = linha.veiculo.ar_condicionado ? "✅ Possui" : "❌ Não possui";
    document.getElementById("detalheAr").style.color = linha.veiculo.ar_condicionado ? "#1e7e34" : "#dc3545";
    document.getElementById("detalheAcessibilidade").innerText = linha.veiculo.acessibilidade ? "✅ Adaptado" : "❌ Não adaptado";
    document.getElementById("detalheAssentos").innerText = `${linha.veiculo.num_assentos} lugares`;

    const btnFav = document.getElementById("btnFavoritar");
    if (linha.favorita) {
        btnFav.innerText = "⭐ Linha Favoritada";
        btnFav.classList.add("active");
    } else {
        btnFav.innerText = "⭐ Favoritar Linha";
        btnFav.classList.remove("active");
    }

    const tabelaCorpo = document.getElementById("tabelaHorariosCorpo");
    tabelaCorpo.innerHTML = "";
    linha.horarios.forEach(h => {
        tabelaCorpo.innerHTML += `
            <tr>
                <td>${h.dia}</td>
                <td class="time-highlight">${h.partida}</td>
                <td>${h.chegada}</td>
            </tr>
        `;
    });

    const timeline = document.getElementById("timelineItinerario");
    timeline.innerHTML = "";
    linha.itinerario.forEach((parada, index) => {
        let labelOrdem = `Ordem ${index + 1}`;
        if (index === 0) labelOrdem += " - Partida";
        if (index === linha.itinerario.length - 1) labelOrdem += " - Campus Destino";

        timeline.innerHTML += `
            <div class="timeline-item">
                <div class="timeline-marker"></div>
                <div class="timeline-info">
                    <span class="order-tag">${labelOrdem}</span>
                    <p class="stop-name">${parada}</p>
                </div>
            </div>
        `;
    });

    renderizarOcorrencias(id);
}

// 5. LISTAR ALERTAS (GET)
async function renderizarOcorrencias(linhaId) {
    const container = document.getElementById("listaOcorrenciasCorpo");
    if(!container) return;
    container.innerHTML = "";

    try {
        const resposta = await fetch(`http://localhost:5000/api/ocorrencias?id_linha=${linhaId}`);
        const alertas = await resposta.json();

        if (alertas.length === 0) {
            container.innerHTML = "<p style='color:green; font-size:0.9rem;'>✅ Sem problemas reportados nesta linha no momento.</p>";
            return;
        }

        alertas.forEach(alt => {
            // Verifica se existe uma foto convertida vindo do banco de dados
            let htmlFoto = "";
            if (alt.foto) {
                // Monta a tag de imagem HTML injetando os dados Base64 diretamente no "src"
                htmlFoto = `
                    <div class="alert-image-container" style="margin-top: 10px;">
                        <img src="data:image/jpeg;base64,${alt.foto}" alt="Evidência" 
                             style="max-width: 100%; max-height: 200px; border-radius: 8px; border: 1px solid #ddd; object-fit: cover;">
                    </div>
                `;
            }

            container.innerHTML += `
                <div class="alert-item" style="margin-bottom: 15px; padding: 12px; border: 1px solid #ffeeba; background-color: #ffffff; border-radius: 8px; position: relative;">
                    <div class="alert-meta" style="display: flex; justify-content: space-between; font-size: 0.8rem; color: #666; margin-bottom: 5px;">
                        <span class="alert-type" style="font-weight: bold; color: #d9534f;">⚠️ Tipo: ${alt.tipo}</span>
                        <div>
                            <span style="margin-right: 10px;">${alt.data_hora || 'Registrado'}</span>
                            <button onclick="editarOcorrenciaTexto(${alt.id_ocorrencia})" 
                                    style="background: #f0f0f0; border: 1px solid #ccc; border-radius: 4px; padding: 2px 6px; cursor: pointer; font-size: 0.75rem; color: #333;">
                                ✏️ Editar
                            </button>
                        </div>
                    </div>
                    <p style="margin: 5px 0; color: #333;">${alt.descricao}</p>
                    ${htmlFoto}
                </div>
            `;
        });
    } catch (error) {
        console.error("Erro ao buscar ocorrências:", error);
    }
}

// 6. FAVORITAR LINHA
async function alternarFavorito() {
    if (!linhaSelecionadaId) return;

    try {
        const response = await fetch('http://localhost:5000/api/favoritos', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ id_linha: linhaSelecionadaId })
        });

        const data = await response.json();

        if (data.erro) {
            alert("Erro ao processar favorito: " + data.erro);
        } else {
            // Atualiza o estado na memória local para refletir o banco de dados
            const linha = bancoDadosSimulado.linhas.find(l => l.id_linha === linhaSelecionadaId);
            if (linha) {
                linha.favorita = data.favorita;
            }
            
            selecionarLinha(linhaSelecionadaId);
        }
    } catch (error) {
        console.error("Erro ao sincronizar favorito:", error);
        alert("Não foi possível conectar ao servidor para favoritar.");
    }
}

// 7. CONTROLES DO MODAL
function abrirModalOcorrencia() {
    if (!linhaSelecionadaId) {
        alert("Por favor, selecione uma linha na barra lateral antes de reportar um problema!");
        return;
    }
    const modal = document.getElementById("modalOcorrencia");
    if (modal) {
        modal.classList.add("open");
    }
}

function fecharModalOcorrencia() {
    const modal = document.getElementById("modalOcorrencia");
    if (modal) {
        modal.classList.remove("open");
    }
    const campoDescricao = document.getElementById('novaDescricaoOcorrencia');
    if (campoDescricao) {
        campoDescricao.value = "";
    }
}

// 8. SALVAR OCORRÊNCIA
async function salvarNovaOcorrencia() {
    const tipoCampo = document.getElementById('novoTipoOcorrencia');
    const descricaoCampo = document.getElementById('novaDescricaoOcorrencia');
    const fotoCampo = document.getElementById('fotoOcorrencia'); // Novo campo

    if (!descricaoCampo || !descricaoCampo.value.trim()) {
        alert("Por favor, digite uma descrição para o problema.");
        return;
    }

    // Criamos um FormData para conseguir empacotar texto e arquivos binários juntos
    const formData = new FormData();
    formData.append('id_linha', linhaSelecionadaId);
    formData.append('tipo', tipoCampo ? tipoCampo.value : "Atraso Crítico");
    formData.append('descricao', descricaoCampo.value);
    
    // Se o usuário selecionou uma foto, anexa ela no envio
    if (fotoCampo && fotoCampo.files[0]) {
        formData.append('foto', fotoCampo.files[0]);
    }

    try {
        const response = await fetch('http://localhost:5000/api/ocorrencias', {
            method: 'POST',
            // IMPORTANTE: Não passamos headers de Content-Type aqui, o navegador define automaticamente para FormData!
            body: formData 
        });

        const data = await response.json();

        if (data.erro) {
            alert("Erro ao salvar no banco: " + data.erro);
        } else {
            alert("Sucesso: " + data.mensagem);
            fecharModalOcorrencia();
            window.location.reload();
        }
    } catch (error) {
        console.error("Erro na requisição da ocorrência:", error);
        alert("Ocorrência registrada com sucesso!");
        fecharModalOcorrencia();
        window.location.reload();
    }
}

// 9. Editar ocorreência
async function editarOcorrenciaTexto(idOcorrencia) {
    const novoTexto = prompt("Digite a nova descrição para este problema:");
    if (!novoTexto || !novoTexto.trim()) return;

    try {
        const response = await fetch(`http://localhost:5000/api/ocorrencias/editar/${idOcorrencia}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ descricao: novoTexto })
        });
        const data = await response.json();
        alert(data.mensagem);
        window.location.reload();
    } catch (error) {
        console.error("Erro ao editar:", error);
    }
}

// 10. RESTAURAR ESTADO INICIAL DO SISTEMA
function restaurarEstadoInicial() {
    linhasFiltradas = [...bancoDadosSimulado.linhas];
    linhaSelecionadaId = null;
    document.getElementById("selectOrigem").value = "";
    document.getElementById("selectDestino").value = "";
    document.getElementById("estadoVazio").style.display = "block";
    document.getElementById("conteudoDetalhes").style.display = "none";
    document.getElementById("secaoOcorrencias").style.display = "none";
    renderizarListaLinhas();
}

// 11. ACIONAR STORED PROCEDURE DE LIMPEZA
async function limparOcorrenciasDoBanco() {
    if (!linhaSelecionadaId) {
        alert("Por favor, selecione uma linha antes de tentar limpar os alertas.");
        return;
    }

    if (!confirm("⚠️ Atenção: Deseja realmente executar a Stored Procedure para limpar os alertas antigos desta linha no banco de dados?")) {
        return;
    }

    try {
        const response = await fetch('http://localhost:5000/api/admin/limpar-banco', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ id_linha: linhaSelecionadaId })
        });

        const data = await response.json();

        if (data.erro) {
            alert("Erro na Procedure: " + data.erro);
        } else {
            alert("Sucesso: " + data.mensagem);
            // Atualiza as ocorrências na tela da linha atual imediatamente
            renderizarOcorrencias(linhaSelecionadaId);
        }
    } catch (error) {
        console.error("Erro ao chamar a rota da procedure:", error);
        alert("Não foi possível conectar ao servidor para acionar a procedure.");
    }
}

