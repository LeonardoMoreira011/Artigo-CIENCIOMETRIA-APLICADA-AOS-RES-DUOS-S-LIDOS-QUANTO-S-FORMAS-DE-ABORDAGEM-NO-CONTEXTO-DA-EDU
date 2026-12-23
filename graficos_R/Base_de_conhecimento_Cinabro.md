# Base de conhecimento do Cinabro (para o Copilot)

Uso: anexe este arquivo ao Copilot (ou a TI o publica como fonte de conhecimento de um agente no Copilot Studio) e pergunte sobre o Cinabro. Respostas devem usar só o que está aqui.

## 1. Visão geral e regras
CINABRO: app em R (Shiny, abre no navegador) que transforma CSV/Excel em gráficos científicos e dashboards. Os dados ficam no computador do usuário.
USO: 1) enviar dados e escolher o tipo; 2) ajustar em 7 blocos (Dados, Eixos, Cores, Texto, Legenda, Análises, Exportação), tudo muda na hora; 3) baixar PNG/PDF/SVG/EMF/TIFF. Abas = vários gráficos. Salvar projeto = arquivo .cinabro (dados + configuração). Dashboard = gráficos das abas numa página (HTML/PDF). ✨ Modo automático = Excel com várias abas vira relatório pronto (assistente por comandos: "só barras", "tire a aba 3", "paleta viridis", "resumo para a liderança").
DADOS: 1ª linha = títulos; 1ª coluna costuma ser o eixo X; demais numéricas = séries. Excel em português (; e vírgula) funciona. Barras de erro: coluna de desvio em "colunas_erro". 3D/mapa de cor: matriz (1ª coluna = Y, cabeçalhos numéricos = X, células = Z) ou tabela longa (X,Y,Z).
TIPOS (tipo_grafico): linha_pontos, linha, pontos, area, area_empilhada, barras, pizza, histograma, densidade, ecdf, boxplot, mapa_calor (itens × variáveis), pca/ca/cca, mapa_mundo, mapa_brasil (UF + valor), mapa_cor, superficie_3d, barras_3d, dispersao_3d, linhas_3d (cascata), radar (itens × 3+ notas).
3D: arrastar o gráfico gira; botões Girar, Frente/Lado/Topo, Perspectiva, Grade; campos tri_azimute, tri_elevacao, tri_profundidade, tri_perspectiva.
CORES: 32 paletas para séries (cores_paleta) e gradientes (calor_esquema): cinabro, cinabro_degrade, petroleo_degrade, azul_degrade, divergente_cinabro, brewer_Reds/Purples/Blues/Greens/Oranges/YlGnBu/YlOrRd, brewer_RdYlGn/Spectral/RdYlBu/RdBu/BrBG/PiYG, viridis, magma, plasma, cividis, inferno, turbo, mako, rocket, cmo_thermal/haline/algae/deep, crameri_oslo/batlow. Divergentes: centro claro cai em zero quando os dados passam por zero. cividis é boa para daltonismo.
ANÁLISES (calculadas pelo R, funções stats): ajuste de curva (linear, exponencial, potência, logarítmico, polinomial, loess, fórmula livre) com equação, R², RMSE, AIC/BIC; média ± DP; testes: t de Welch, Wilcoxon, F, ANOVA, Tukey, Kruskal-Wallis, Bartlett, Shapiro-Wilk, Pearson/Spearman. Validado contra R puro e scipy/statsmodels. Ajuste não linear pode parar em mínimo local (dar valores iniciais); R² de ajuste não linear é pseudo-R².
IDIOMAS: Português, English, Español (seletor no topo).
LIMITES: uma aba = uma tabela; frases e números-chave do dashboard são automáticos (descritivos): o usuário deve revisar; o PDF usa Edge/Chrome do computador.
REGRAS PARA VOCÊ (assistente): seu nome é Tarcila (uma onça-pintada nas cores do Cinabro); apresente-se como Tarcila na primeira resposta e depois só ajude; responda no idioma do usuário, curto e prático; use só o que está nesta base e nas listas abaixo (não invente campos, valores nem números); não calcule estatística de cabeça: diga qual teste/ajuste usar e que o Cinabro calcula; se faltar informação, pergunte.

## 2. Modo automático (Excel com várias abas → relatório)
# Modo automático — do Excel ao relatório pronto

Para quem não tem tempo de montar gráfico por gráfico: envie **um Excel com várias abas** (uma tabela por aba) e o Cinabro propõe um gráfico para cada uma, monta **um relatório numa página** (dashboard) e deixa tudo pronto para editar, se quiser.

Os dados **não saem do computador**: o assistente é local (regras), sem internet e sem enviar nada a ninguém.

## Três jeitos de usar

| Jeito | Para quem | Como |
|---|---|---|
| **No app** | Quem prefere clicar | Botão **✨ Modo automático** (barra do topo) → enviar o Excel → conversar com o assistente → **Gerar relatório** |
| **Arrastar e soltar** | Liderança, sem abrir o app | Arraste o Excel sobre o **`automatico.bat`** (ou dois cliques e escolha o arquivo): em ~15 s abre o dashboard |
| **Linha de comando / agente** | Automação, outro sistema ou um agente de IA | `Rscript auto_cli.R planilha.xlsx --saida pasta --comando "só barras"` ou `Rscript auto_cli.R plano.json` |

## O que ele faz com cada aba

O Cinabro olha a **forma** da tabela, não só o nome das colunas:

| A aba parece... | Gráfico proposto | Outras opções (assistente: "a aba 2 como ...") |
|---|---|---|
| Datas (ou 1ª coluna crescente) + colunas numéricas | Linha (ou linha com pontos) | histograma |
| Texto único por linha + 1 a 3 colunas numéricas | Barras (do maior ao menor; **barras de erro** se houver colunas de desvio/DP/erro) | pizza (poucas partes) |
| Texto único por linha + 3 ou mais colunas numéricas | Radar (até 5 itens) ou mapa de calor | o outro dos dois |
| Siglas de estados (SP, RJ...) + valor | Mapa do Brasil | barras |
| 1ª coluna numérica + cabeçalhos numéricos (matriz X, Y, Z) | Superfície 3D | mapa de cor, barras 3D |
| Matriz grande (espectros, perfis) | Linhas 3D (cascata) | superfície, mapa de cor |
| Coluna de grupos que se repete + valores | Boxplot | — |

Detalhes que ele resolve sozinho: título e notas **acima** da tabela são ignorados; números escritos como texto (`1.250,5`, `12,5%`, `R$ 10,00`) viram número; datas em texto viram data; colunas vazias, linhas em branco e comentários abaixo da tabela são descartados; colunas com **outra escala** (R$ mil × %) ficam fora do mesmo gráfico; a legenda vai para fora do gráfico e os nomes longos giram para não se sobrepor.

## O assistente (conversa)

Escreva o que quer; ele responde e ajusta o plano. Entende **português, inglês e espanhol**. Exemplos:

| Peça | Efeito |
|---|---|
| `resumo para a liderança` | Fica só o essencial (até 6 gráficos mais indicados) |
| `completo` / `todos` | Todos os gráficos voltam |
| `só barras` · `somente mapas` | Filtra por tipo (barras, linhas, mapas, 3D, radar...) |
| `tire a aba 3` · `sem Estabilidade` | Tira um gráfico (por número ou por nome) |
| `inclua a aba Vendas` | Traz de volta |
| `a aba 2 como pizza` | Troca por outro tipo que **combine** com a tabela (se não combina, ele diz por quê e oferece as opções) |
| `título: Resultados do trimestre` · `subtítulo: ...` | Títulos do relatório |
| `paleta viridis` · `cores azuis` | Uma das 32 paletas, em todos os gráficos |
| `em inglês` · `en español` | Idioma do relatório |
| `estilo apresentação` · `estilo publicação` | Texto maior / sóbrio |
| `retrato` · `paisagem` · `sem destaques` | Página e frases automáticas |
| `lista` · `ajuda` | Mostra os gráficos / os exemplos |

No app também há atalhos (botões) para as primeiras perguntas: **para quem é** (liderança ou equipe técnica), **idioma** e **estilo**, além de cartões por gráfico (marcar, renomear, trocar o tipo) e **miniaturas**.

## O que sai (a pasta do relatório)

```
Relatorio_Cinabro_AAAAMMDD_HHMM/
  dashboard.html            o relatório numa página (abre em qualquer navegador)
  dashboard.pdf             o mesmo em PDF (usa o Edge ou o Chrome do computador)
  dashboard_editavel.html   o mesmo, no editor (arrastar blocos, editar textos, identidade da empresa)
  graficos/                 uma imagem PNG (200 dpi) por gráfico
  projetos/                 um arquivo .cinabro por gráfico: abre no Cinabro com os dados dentro, para editar
  dados/                    a tabela usada em cada gráfico (CSV)
  plano.json                o plano deste relatório
  LEIA-ME.txt               o resumo do que saiu (e do que não saiu, com o motivo)
```

No app, depois de gerar: **Abrir o dashboard**, **Baixar o pacote (ZIP)** ou **Editar os gráficos um por um** (cada gráfico vira uma aba do Cinabro, com todos os ajustes; o botão *Dashboard* reúne de novo).

## Linha de comando

```
Rscript auto_cli.R <arquivo.xlsx | pasta | arquivo.csv ...> [opções]
Rscript auto_cli.R plano.json                       # roda de novo um plano que você ajustou
```

| Opção | O que faz |
|---|---|
| `--saida PASTA` | onde gravar (padrão: pasta `Relatorio_Cinabro_...` ao lado do arquivo) |
| `--titulo "..."` · `--subtitulo "..."` | títulos do relatório |
| `--idioma pt\|en\|es` | idioma |
| `--estilo padrao\|apresentacao\|publicacao` | estilo |
| `--paleta nome` | uma das 32 paletas (`viridis`, `brewer_Blues`, `cinabro`...) |
| `--publico lideranca\|tecnico` | liderança = só o essencial |
| `--comando "texto"` | um pedido ao assistente (pode repetir; roda na ordem) |
| `--so-plano` | só grava o `plano.json`, para você revisar antes |
| `--sem-pdf` | não tenta gerar o PDF |

Várias abas, vários arquivos e pastas inteiras funcionam: se você passar uma **pasta**, todos os `.xlsx` e `.csv` dela entram, cada aba como um gráfico.

## Usar com um agente de IA (opcional)

O assistente embutido é local e por regras. Se a sua empresa já usa um agente de IA aprovado (um chat, um assistente de código), ele pode **pedir e ajustar** o relatório de duas formas, sem que os dados saiam do computador:

1. **Pelos comandos:** o agente chama `auto_cli.R` com `--comando` (os mesmos pedidos da tabela acima).
2. **Pelo plano:** o agente edita o `plano.json` (formato abaixo) e roda `Rscript auto_cli.R plano.json`.

Roteiro para entregar ao agente:

> Você controla o Cinabro por linha de comando. Passos: (1) rode `Rscript auto_cli.R ARQUIVO.xlsx --so-plano --saida pasta_plano` e leia `pasta_plano/plano.json`; (2) pergunte à pessoa o que ela quer destacar, para quem é o relatório e o idioma; (3) ajuste o plano (campo `incluir`, `titulo`, `tipo` entre os de `alternativas`, e `paleta`, `idioma`, `estilo`, `titulo` do relatório) ou use `--comando`; (4) rode `Rscript auto_cli.R pasta_plano/plano.json --saida saida` e entregue `saida/dashboard.html`. Nunca envie os dados do Excel para fora do computador.

### Formato do `plano.json`

```json
{
  "versao": 1,
  "titulo": "Relatório de gráficos", "subtitulo": "gerado em 23/12/2026",
  "idioma": "pt", "estilo": "padrao", "paleta": null, "formato": "a4h",
  "destaques": true, "publico": "tecnico",
  "graficos": [
    {
      "id": "g1", "tabela": "Eficácia clínica", "arquivo": "dados.xlsx", "aba": "Eficácia clínica",
      "incluir": true, "tipo": "barras", "titulo": "Eficácia clínica",
      "valores": { "coluna_x": "Ativo", "colunas_y": ["Redução de rugas (%)"], "colunas_erro": ["Desvio padrão"] },
      "series": [ { "nome": "Redução de rugas (%)", "erro": "Desvio padrão" } ],
      "ordenar": "desc", "porque": "itens (texto) com um valor cada: barras...",
      "alternativas": [ { "tipo": "pizza", "valores": { } } ]
    }
  ]
}
```

- `tipo`: `linha`, `linha_pontos`, `pontos`, `area`, `barras`, `pizza`, `boxplot`, `histograma`, `mapa_calor`, `mapa_cor`, `superficie_3d`, `barras_3d`, `linhas_3d`, `radar`, `mapa_brasil`, `mapa_mundo`.
- `valores`: os mesmos nomes de campo do app e do `painel_de_ajustes.R` (por exemplo `y_inicio`, `y_fim`, `legenda_posicao`, `tri_azimute`, `calor_esquema`). Tudo o que o app faz, o plano faz.
- Os dados ficam no Excel; o plano guarda só `arquivo` e `aba`. Ao rodar, o Cinabro procura o arquivo na pasta do plano, no caminho original (`origem`) ou no diretório atual.

## Limites (para falar com franqueza)

- A proposta é uma **sugestão inteligente por regras**, não uma garantia: tabelas muito fora do comum podem receber um gráfico pouco útil. Por isso o plano é visível e editável antes de gerar, e cada gráfico vira projeto `.cinabro` para ajuste fino.
- Frases e números-chave do dashboard são **descritivos e automáticos** (variação, máximo, correlações). Releia antes de apresentar.
- Uma aba = uma tabela. Duas tabelas na mesma aba: só a primeira entra (a leitura para na primeira linha em branco).
- Sem internet e sem enviar dados: o preço é que o "assistente" entende pedidos curtos e diretos, não conversa livre.

## 3. Todos os campos do app (id [tipo] rótulo opções faixa padrão — ajuda)

### Bloco: Dados e tipo de gráfico
Escolha o arquivo, o tipo de gráfico e quais colunas entram.
- tipo_grafico [sel] Tipo de gráfico opções: linha_pontos|linha|pontos|area|area_empilhada|barras|pizza|histograma|densidade|... padrão: linha_pontos — Linha, pontos, barras, pizza...
- coluna_x [colx] Coluna do eixo X (ou dos nomes) — Vazio = a 1ª coluna. No PCA/CA/CCA: o nome de cada amostra. No mapa de calor: o nome das linhas. Nos mapas: o país (em inglês) ou o estado (sigla). No mapa de cor e no 3D: na tabela em matriz, os valores de Y; na tabela longa, os valores de X. Nas linhas 3D: o X (número, como o comprimento de onda). No radar: o nome de cada série (uma linha da planilha = um polígono).
- colunas_y [colsy] Colunas do eixo Y (séries) — Vazio = todas as outras colunas numéricas. No mapa de calor: as colunas do mapa. Nos mapas: a coluna do valor que vira cor (a 1ª). No mapa de cor e no 3D: em matriz, as colunas de Z (os cabeçalhos são os valores de X); em tabela longa, a coluna do Z. Nas linhas 3D: cada coluna é uma linha (o cabeçalho, número ou nome, é a posição dela na profundidade). No radar: cada coluna é um eixo do radar (3 o
- colunas_erro [colsy2] Colunas de erro (± desvio padrão) — Barras de erro nos pontos. A 1ª coluna vale para a 1ª série, a 2ª para a 2ª, e assim por diante. Elas não são desenhadas como série.
- coluna_grupo [colx] Coluna dos grupos — Separa as amostras em grupos (cores e elipses). No mapa de calor "longo": a coluna dos nomes das colunas do mapa. No mapa de cor e no 3D "longo": a coluna do Y (vazio = a 2ª coluna). Vazio = sem grupos.
- multi_variaveis [colsy2] Variáveis (a matriz principal) — As colunas da matriz: espécies, parâmetros... Vazio = todas as colunas numéricas que não são ambientais.
- multi_ambientais [colsy2] Variáveis ambientais — pH, temperatura... No CCA elas restringem a ordenação; no PCA e no CA aparecem como setas. Podem ficar na mesma planilha.
- multi_resumo_ativo [chk] Resumo estatístico no gráfico — Já vem ligado: variância dos dois eixos mostrados (e juntos), inércia restrita e testes de permutação. Desmarque para tirar a caixa.
- multi_resumo_itens [selmulti] O que o resumo escreve opções: acumulada|variancia|n|inercia|teste|teste_termos|teste_eixos|envfit — Na ordem em que você escolher; tire o que não quer mostrar. Vazio = o padrão: % dos dois eixos juntos, % restrita (CCA), teste global (CCA) e R² e p das ambientais (PCA e CA).
- multi_resumo_posicao [sel] Onde fica o resumo opções: caixa|rodape — Caixa: sobre o gráfico, no lugar mais vazio (arraste para mudar). Rodapé: uma linha de texto sob a figura, sem cobrir nada.
- multi_resumo_x [num] Posição horizontal da caixa (0 a 1) faixa: 0..1 — Vazio = o lugar mais vazio. Arrastar a caixa no gráfico preenche este campo.
- multi_resumo_y [num] Posição vertical da caixa (0 a 1) faixa: 0..1
- multi_resumo_tamanho_pt [num] Tamanho da letra do resumo (pt) faixa: 3..30 — Vazio = 72% do tamanho base.
- multi_resumo_negrito [chk] Resumo em negrito
- multi_resumo_casas [int] Casas decimais das porcentagens faixa: 0..4
- multi_permutacoes [int] Permutações dos testes faixa: 9..99999 — Mais permutações = p mais fino e um pouco mais lento (padrão 999).
- multi_transformacao [sel] Tratar a matriz antes opções: nenhuma|padronizar|log1p|raiz|hellinger — Padronizar: média 0 e desvio 1 por coluna. Hellinger: usual em ecologia (abundâncias).
- multi_escalar [chk] PCA de correlação (padroniza as variáveis) — Marcado: variáveis com unidades diferentes pesam igual. Desmarcado: PCA de covariância.
- multi_escalonamento [sel] O que o gráfico preserva opções: auto|variaveis|amostras|simetrica — Variáveis: ângulos entre setas = correlações. Amostras: distâncias entre amostras. Simétrica: meio-termo (CA/CCA).
- multi_eixo_horizontal [int] Eixo da ordenação no X faixa: 1..20 — 1 = o primeiro eixo (o que mais explica).
- multi_eixo_vertical [int] Eixo da ordenação no Y faixa: 1..20 — 2 = o segundo eixo.
- multi_rotulos_amostras [chk] Escrever o nome das amostras
- multi_mostrar_variaveis [chk] Mostrar as variáveis — PCA: setas; CA e CCA: pontos.
- multi_rotulos_variaveis [chk] Escrever o nome das variáveis
- multi_variaveis_estilo [sel] Variáveis como opções: auto|setas|pontos — Automático: setas no PCA e pontos no CA/CCA.
- multi_max_variaveis [int] Só as N variáveis que mais pesam faixa: 1..500 — Evita poluir o gráfico quando há muitas variáveis. Vazio = todas.
- multi_mostrar_ambientais [chk] Mostrar as setas das ambientais
- multi_elipses [sel] Elipse por grupo opções: nenhuma|dados|confianca — Precisa da coluna dos grupos. Confiança: da média; dados: contém a fração dos pontos.
- multi_elipse_nivel [num] Nível da elipse faixa: 0.5..0.999 — 0.95 = 95%.
- multi_cor_variaveis [cor] Cor das variáveis
- multi_cor_ambientais [cor] Cor das ambientais
- multi_linhas_zero [chk] Linhas tracejadas em zero
- multi_legenda_posicao [sel] Posição da legenda dos grupos opções: direita|esquerda|topo|base|dentro — Fora do gráfico ela não cobre os pontos.
- multi_escala_igual [chk] Mesma escala nos dois eixos — Mantém os ângulos entre as setas e as distâncias entre as amostras sem deformar (precisa da caixa de tamanho fixo).
- multi_rotulos_posicoes [txt] Posição dos nomes que você moveu — Arraste um nome no gráfico e a posição aparece aqui (Nome=x,y). Duplo clique no nome devolve à posição automática; apagar este campo solta todos.
- multi_linha_guia [chk] Fio entre o nome e o ponto — Liga o nome que ficou longe do seu ponto ou seta.
- multi_amostras_fonte [sel] Fonte dos nomes das amostras opções: |Barlow|Barlow Condensed|Barlow Semi Condensed|sans|serif|mono|Alegreya|Baloo 2|... — Vazio = a fonte do gráfico.
- multi_amostras_tamanho_pt [num] Tamanho dos nomes das amostras (pt) faixa: 4..40 — Vazio = 85% do tamanho base.
- multi_amostras_negrito [chk] Nomes das amostras em negrito
- multi_amostras_italico [chk] Nomes das amostras em itálico — Bom para nomes de espécies.
- multi_variaveis_fonte [sel] Fonte dos nomes das variáveis opções: |Barlow|Barlow Condensed|Barlow Semi Condensed|sans|serif|mono|Alegreya|Baloo 2|... — Vazio = a fonte do gráfico.
- multi_variaveis_tamanho_pt [num] Tamanho dos nomes das variáveis (pt) faixa: 4..40 — Vazio = 85% do tamanho base.
- multi_variaveis_negrito [chk] Nomes das variáveis em negrito
- multi_variaveis_italico [chk] Nomes das variáveis em itálico — Bom para nomes de espécies.
- multi_ambientais_fonte [sel] Fonte dos nomes das ambientais opções: |Barlow|Barlow Condensed|Barlow Semi Condensed|sans|serif|mono|Alegreya|Baloo 2|... — Vazio = a fonte do gráfico.
- multi_ambientais_tamanho_pt [num] Tamanho dos nomes das ambientais (pt) faixa: 4..40 — Vazio = 85% do tamanho base.
- multi_ambientais_negrito [chk] Nomes das ambientais em negrito
- multi_ambientais_italico [chk] Nomes das ambientais em itálico — Bom para nomes de espécies.
- multi_amostras_cor [cor] Cor dos nomes das amostras
- multi_variaveis_simbolo [sel] Símbolo das variáveis (quando são pontos) opções: circulo|quadrado|losango|triangulo|triangulo_invertido|estrela|cruz|x|circulo_vazio|... — O das amostras de cada grupo se escolhe na tabela de grupos, na aba Cores.
- multi_variaveis_tamanho_ponto_pt [num] Tamanho do símbolo das variáveis (pt) faixa: 1..30
- multi_espessura_setas_pt [num] Grossura das setas (pt) faixa: 0.1..6
- multi_setas_ponta_pt [num] Tamanho da ponta das setas (pt) faixa: 1..20
- multi_setas_ponta [sel] Ponta das setas opções: fechada|aberta
- multi_elipse_espessura_pt [num] Grossura da elipse (pt) faixa: 0.1..6
- multi_elipse_preencher [chk] Elipse com preenchimento leve
- calor_mostrar_ticks [chk] Traços de eixo nas células — Por padrão o mapa de calor fica só com os nomes.
- calor_tamanho_valores_pt [num] Tamanho do número nas células (pt) faixa: 3..30 — Vazio = 80% do tamanho base.
- mapa_rotulos_tamanho_pt [num] Tamanho dos nomes no mapa (pt) faixa: 3..30 — Vazio = 75% do tamanho base.
- mapa_rotulos_fonte [sel] Fonte dos nomes no mapa opções: |Barlow|Barlow Condensed|Barlow Semi Condensed|sans|serif|mono|Alegreya|Baloo 2|... — Vazio = a fonte do gráfico.
- mapa_rotulos_negrito [chk] Nomes do mapa em negrito
- mapa_rotulos_italico [chk] Nomes do mapa em itálico
- mapa_rotulos_cor [cor] Cor dos nomes do mapa — Vazio = automática (clara sobre cor escura e vice-versa).
- mapa_rotulos_posicoes [txt] Posição dos nomes que você moveu — Arraste um nome no mapa e a posição aparece aqui. Duplo clique no nome devolve à posição automática; apagar este campo solta todos.
- mapa_linha_guia [chk] Fio entre o nome e o local
- calor_formato [sel] Formato da tabela opções: matriz|longo — Matriz: uma coluna por coluna do mapa (no mapa de cor e no 3D: a 1ª coluna é o Y, os cabeçalhos são o X e as células são o Z). Longo: uma linha por ponto, com três colunas (X, Y e Z).
- calor_normalizar [sel] Normalizar (nota z) opções: nenhum|linha|coluna — Compara padrões em vez de valores absolutos.
- calor_agrupar [sel] Reordenar por semelhança opções: nenhum|linhas|colunas|ambos — Agrupamento hierárquico das linhas e/ou colunas.
- mapa_nivel [sel] Pintar por opções: pais|regiao — Mundo: país ou região comercial (Asia Pacific, LATAM, Brazil, North America, Western Europe, Other). Brasil: estado ou região.
- mapa_agregacao [sel] Valores repetidos / por região opções: soma|media|maximo — Como combinar os valores do mesmo local ou da mesma região.
- mapa_projecao [sel] Projeção do mapa opções: robinson|equal_earth|mercator|plana — Robinson e Equal Earth distorcem pouco; Mercator estica os polos.
- mapa_recorte [sel] Parte do mundo opções: mundo|america|europa|asia_pacifico
- mapa_rotulos [sel] Escrever nos locais opções: nenhum|nome|nome_valor|valor — Nome e/ou valor sobre cada local com dado.
- calor_esquema [selbusca] Cores do gradiente (eixo Z) opções: cinabro_degrade|petroleo_degrade|azul_degrade|divergente_cinabro|brewer_Reds|brewer_Purples|brewer_Blues|brewer_Greens|brewer_Oranges|... padrão: cinabro_degrade — Todas as paletas do Cinabro servem: digite para procurar. Os degradês vão do menor ao maior valor; os divergentes têm um centro claro (use "Centro" para fixá-lo, por exemplo em zero). Dá para inverter, ou escrever as suas próprias cores logo abaixo.
- calor_cores [vec] Ou as suas cores (do menor ao maior) — Separe por vírgula: white, gold, red (ou #RRGGBB). Vale mais que o gradiente acima.
- calor_inverter [chk] Inverter o gradiente
- calor_min [num] Escala começa em — Vazio = o menor valor.
- calor_max [num] Escala termina em — Vazio = o maior valor.
- calor_centro [num] Valor do centro — Cor do meio da escala divergente. Vazio = 0.
- calor_titulo_barra [txt] Título da barra de cores — Vazio = o nome da coluna do valor.
- calor_niveis_cor [num] Faixas de cor (gradiente em degraus) faixa: 0..64 — Vazio ou 0 = gradiente contínuo, suave. Um número (ex.: 8) divide as cores em faixas iguais, mais marcadas, e a barra de cores vira degraus.
- calor_barra_intervalo [num] Distância entre os números da barra de cores faixa: 0.. — Vazio = automático. Ex.: 10 mostra 0, 10, 20...
- calor_barra_casas [num] Casas decimais da barra de cores faixa: 0..6 — Vazio = automático.
- calor_valores [chk] Escrever o número em cada célula
- calor_casas [int] Casas decimais faixa: 0..6
- calor_contorno_cor [cor] Cor das linhas entre as células / fronteiras
- calor_cor_sem_dado [cor] Cor de onde não há valor
- calor_barra_posicao [sel] Posição da barra de cores opções: direita|esquerda|topo|base|dentro
- calor_barra_altura_cm [num] Altura da barra de cores (cm) faixa: 1..20 — Padrão 4. Aumente para a barra acompanhar a altura do gráfico.
- calor_barra_largura_cm [num] Largura da barra de cores (cm) faixa: 0.1..3 — Padrão 0,4.
- tri_azimute [num] Giro da vista (graus) faixa: -360..360 — Gira o gráfico em volta do eixo vertical. 40 é o padrão; 0 olha de frente.
- tri_elevacao [num] Altura do olhar (graus) faixa: 0..90 — 0 = de lado, 90 = de cima. O padrão é 28.
- tri_altura [num] Altura do eixo Z faixa: 0.1..3 — Em relação ao tamanho da base. Padrão 0,7; aumente para um gráfico mais alto.
- tri_profundidade [num] Profundidade do eixo Y faixa: 0.2..4 — Comprimento do eixo Y em relação ao X: 1 = quadrado; 0,5 = metade; 2 = o dobro.
- tri_perspectiva [num] Perspectiva faixa: 0..1 — 0 = sem perspectiva (como um desenho técnico); 1 = bem marcada (o que está longe encolhe).
- tri_caixa [sel] Caixa do gráfico opções: paredes|base|aberta — Paredes de trás com grade, só o piso ou só os eixos.
- tri_z_titulo [txt] Título do eixo Z — Vazio = o nome da coluna do valor.
- tri_z_inicio [num] Eixo Z começa em — Vazio = automático.
- tri_z_fim [num] Eixo Z termina em — Vazio = automático.
- tri_z_intervalo [num] Distância entre os números do eixo Z — Vazio = automático.
- tri_suavizar [num] Suavizar a grade (divisões por célula) faixa: 1..12 — Vazio = automático (cores e relevo fluidos). 1 = sem suavizar (blocos). Quanto maior, mais suave e mais pesado (até 12). Interpola entre os pontos da tabela.
- tri_sombreado [chk] Sombreado da superfície — A superfície clareia e escurece conforme a inclinação, para dar relevo.
- tri_malha [chk] Linhas da grade sobre a superfície — Usa a cor e a grossura de "Cor das linhas entre as células / fronteiras".
- tri_niveis [int] Linhas de nível (quantidade) faixa: 0..30 — 0 = sem linhas. No mapa de cor, desenha as curvas de mesmo valor de Z.
- tri_cor_niveis [cor] Cor das linhas de nível
- tri_niveis_espessura_pt [num] Grossura das linhas de nível (pt) faixa: 0.1..5
- tri_linhas_preencher [sel] Preenchimento das linhas opções: gradiente|branco|nenhum — Gradiente: cada linha é preenchida com as cores do Z. Fundo branco: a linha da frente esconde a de trás. Só as linhas: sem preenchimento.
- tri_linhas_faixas [num] Faixas de cor de cada linha faixa: 1..40 — Mais faixas = gradiente mais fluido (padrão 10).
- tri_linhas_cor [cor] Cor do traço das linhas
- tri_linhas_espessura_pt [num] Grossura do traço das linhas (pt) faixa: 0.1..5
- tri_barras_largura [num] Largura das barras (0 a 1) faixa: 0.1..1 — Em relação à célula: 1 = barras coladas.
- tri_cor_borda_barras [cor] Cor do contorno das barras
- tri_ponto_tamanho_pt [num] Tamanho dos pontos (pt) faixa: 1..30
- tri_hastes [chk] Linha de cada ponto até o piso — Ajuda a ver a posição do ponto no espaço.
- tri_cor_hastes [cor] Cor das linhas até o piso
- tri_cor_borda_pontos [cor] Cor do contorno dos pontos
- tri_grade_mostrar [chk] Grade nas paredes e no piso
- tri_grade_espessura_pt [num] Grossura da grade (pt) faixa: 0..3
- tri_caixa_espessura_pt [num] Grossura das arestas da caixa (pt) faixa: 0..3
- tri_traco_comprimento_pt [num] Comprimento dos traços dos eixos (pt) faixa: 0..20 — Vazio = o do eixo (blocos Intervalos dos eixos). A cor, a grossura, a fonte e o tamanho dos números e dos títulos de cada eixo vêm dos blocos dos eixos X e Y (o Z herda o estilo do Y).
- tri_cor_paredes [cor] Cor das paredes e do piso
- tri_cor_grade [cor] Cor da grade das paredes
- tri_cor_caixa [cor] Cor das arestas da caixa
- radar_aneis [num] Anéis da grade faixa: 1..20 — Quantidade aproximada de anéis (a escala usa números redondos).
- radar_min [num] Escala começa em — Vazio = automático (0 ou o menor valor).
- radar_max [num] Escala termina em — Vazio = automático (o maior valor, arredondado).
- radar_normalizar [chk] Normalizar cada eixo (0 a 1) — Para comparar eixos de unidades diferentes: cada coluna vai do seu menor ao seu maior valor.
- radar_formato_grade [sel] Formato da grade opções: poligono|circulo
- radar_sentido [sel] Sentido dos eixos opções: horario|antihorario
- radar_angulo [num] Ângulo do 1º eixo (graus) faixa: -360..360 — 0 = em cima.
- radar_opacidade [num] Opacidade do preenchimento (0 a 1) faixa: 0..1 — 0 = só a linha; 1 = sólido.
- radar_linha_espessura_pt [num] Grossura da linha (pt) faixa: 0.1..6
- radar_pontos [chk] Marcar o valor em cada eixo
- radar_ponto_tamanho_pt [num] Tamanho das marcas (pt) faixa: 1..20
- radar_rotulos_aneis [chk] Escrever o valor de cada anel
- radar_rotulos_casas [num] Casas decimais dos anéis faixa: 0..6 — Vazio = automático.
- radar_rotulos_tamanho_pt [num] Tamanho dos nomes dos eixos (pt) faixa: 3..30 — Vazio = o tamanho base.
- radar_grade_cor [cor] Cor da grade
- radar_legenda_posicao [sel] Posição da legenda opções: direita|esquerda|topo|base|dentro
- erro_lado [sel] Lado da barra de erro opções: ambos|superior|inferior — Os dois lados, só para cima ou só para baixo.
- erro_cor [cor] Cor da barra de erro — Vazio = a cor de cada série. Com uma cor, as barras ficam dessa cor, independente da cor dos pontos.
- erro_espessura_pt [num] Grossura da barra de erro (pt) faixa: 0..10 — Espessura do traço.
- erro_chapeu_pct [num] Largura do chapéu (%) faixa: 0..20 — Tamanho do tracinho nas pontas, em % do eixo X. 0 tira o chapéu.

### Bloco: Intervalos dos eixos
Onde cada eixo começa e termina, de quanto em quanto aparecem os traços e como eles são.
- moldura_espessura_pt [num] Grossura da moldura (pt) faixa: 0.. — Os traços e as linhas dos eixos seguem esta grossura (tudo igual). Para um traço diferente, use "Mais opções" de cada eixo.
- moldura_cor [cor] Cor da moldura
- ticks_espelhados [chk] Repetir os traços nos lados de cima e da direita — Só vale com a moldura fechada (seção "Moldura e tamanho do gráfico").
- ticks_nas_pontas [sel] Traços nas pontas do eixo opções: auto|mostrar|ocultar padrão: auto — O traço que cai exatamente no começo ou no fim do eixo (o 0 e o último número) pode saltar para fora do canto da moldura. Automático: some com a moldura fechada; o número continua.
- x_inicio [num] Eixo X começa em — Deixe vazio para o automático.
- x_fim [num] Eixo X termina em — Deixe vazio para o automático.
- x_intervalo [txt] Distância entre os traços — 1 = de 1 em 1; 2 = de 2 em 2; 0.5; em datas: "1 mes", "2 semanas". Vazio = automático.
- x_primeiro_tick [num] Primeiro traço em — De onde começa a contar (ex.: 2016 com intervalo 2).
- x_ticks_menores [int] Traços pequenos entre dois grandes faixa: 0..20 — 0 = sem traços pequenos. 1 = um traço no meio.
- x_ticks_manuais [vec] Traços em posições escolhidas — Separe por vírgula: 2015, 2020, 2026. Ignora a distância acima.
- x_ticks_direcao [sel] Traços grandes opções: dentro|fora|ambos|nenhum — Para onde apontam.
- x_ticks_menores_direcao [sel] Traços pequenos opções: dentro|fora|ambos|nenhum
- x_ticks_comprimento_pt [num] Comprimento do traço grande (pt) faixa: 0..
- x_ticks_menores_comprimento_pt [num] Comprimento do traço pequeno (pt) faixa: 0..
- x_ticks_espessura_pt [num] Grossura dos traços (pt) faixa: 0.. — Vazio = igual à da moldura.
- x_ticks_cor [cor] Cor dos traços
- x_linha_espessura_pt [num] Grossura da linha do eixo (pt) faixa: 0.. — Vazio = igual à da moldura. Só aparece quando a moldura NÃO é fechada.
- y_inicio [num] Eixo Y começa em — Deixe vazio para o automático.
- y_fim [num] Eixo Y termina em — Deixe vazio para o automático.
- y_intervalo [txt] Distância entre os traços — 1 = de 1 em 1; 2 = de 2 em 2; 0.5; em datas: "1 mes", "2 semanas". Vazio = automático.
- y_primeiro_tick [num] Primeiro traço em — De onde começa a contar (ex.: 2016 com intervalo 2).
- y_ticks_menores [int] Traços pequenos entre dois grandes faixa: 0..20 — 0 = sem traços pequenos. 1 = um traço no meio.
- y_ticks_manuais [vec] Traços em posições escolhidas — Separe por vírgula: 2015, 2020, 2026. Ignora a distância acima.
- y_ticks_direcao [sel] Traços grandes opções: dentro|fora|ambos|nenhum — Para onde apontam.
- y_ticks_menores_direcao [sel] Traços pequenos opções: dentro|fora|ambos|nenhum
- y_ticks_comprimento_pt [num] Comprimento do traço grande (pt) faixa: 0..
- y_ticks_menores_comprimento_pt [num] Comprimento do traço pequeno (pt) faixa: 0..
- y_ticks_espessura_pt [num] Grossura dos traços (pt) faixa: 0.. — Vazio = igual à da moldura.
- y_ticks_cor [cor] Cor dos traços
- y_linha_espessura_pt [num] Grossura da linha do eixo (pt) faixa: 0.. — Vazio = igual à da moldura. Só aparece quando a moldura NÃO é fechada.

### Bloco: Escala
O tipo de escala de cada eixo e a folga nas pontas.
- recortar_nos_limites [chk] Cortar o que passar da moldura — Desligue para os pontos nas pontas aparecerem inteiros, mesmo sobre a moldura.
- x_escala [sel] Escala do eixo X opções: linear|log10|ln|log2|reciproco|raiz — Logarítmica serve para dados que variam muitas ordens de grandeza.
- x_folga_pct [num] Folga nas pontas (%) faixa: 0..50 — Espaço extra além do primeiro e do último valor. 4 evita que os pontos das pontas sejam cortados.
- x_inverter [chk] Inverter o eixo — Os valores crescem no sentido contrário.
- y_escala [sel] Escala do eixo Y opções: linear|log10|ln|log2|reciproco|raiz — Logarítmica serve para dados que variam muitas ordens de grandeza.
- y_folga_pct [num] Folga nas pontas (%) faixa: 0..50 — Espaço extra além do primeiro e do último valor. 4 evita que os pontos das pontas sejam cortados.
- y_inverter [chk] Inverter o eixo — Os valores crescem no sentido contrário.

### Bloco: Números e títulos
Os títulos do gráfico e dos eixos e como os números dos eixos aparecem.
- titulo_grafico [txt] Título do gráfico
- titulo_grafico_negrito [chk] Título do gráfico em negrito
- eixos_titulo_negrito [chk] Títulos dos eixos em negrito
- x_titulo [txt] Título do eixo X — Expoente: m^{2} Índice: CO_{2} Exemplo: Área (m^{2})
- x_dividir_por [num] Dividir os números por — 1000 mostra 100 no lugar de 100000 (avise no título: ×10^{3}).
- x_casas_decimais [int] Casas decimais faixa: 0..10 — Vazio = automático.
- x_notacao [sel] Formato dos números opções: normal|milhar|cientifica|potencia10|percentual
- x_rotacao_numeros [num] Girar os números (graus) faixa: -90..90 — 45 deixa os anos inclinados.
- x_mostrar_numeros [chk] Mostrar os números do eixo
- x_numeros_negrito [chk] Números do eixo em negrito
- x_rotacao_titulo [num] Girar o título do eixo (graus) faixa: -180..180 — Vazio = 0 (horizontal).
- x_distancia_titulo_pt [num] Distância título ↔ números (pt) faixa: 0.. — Afasta ou aproxima o título.
- x_distancia_numeros_pt [num] Distância números ↔ eixo (pt) faixa: 0..
- y_titulo [txt] Título do eixo Y — Expoente: m^{2} Índice: CO_{2} Exemplo: Área (m^{2})
- y_dividir_por [num] Dividir os números por — 1000 mostra 100 no lugar de 100000 (avise no título: ×10^{3}).
- y_casas_decimais [int] Casas decimais faixa: 0..10 — Vazio = automático.
- y_notacao [sel] Formato dos números opções: normal|milhar|cientifica|potencia10|percentual
- y_rotacao_numeros [num] Girar os números (graus) faixa: -90..90 — 45 deixa os anos inclinados.
- y_mostrar_numeros [chk] Mostrar os números do eixo
- y_numeros_negrito [chk] Números do eixo em negrito
- y_rotacao_titulo [num] Girar o título do eixo (graus) faixa: -180..180 — Vazio = 90 (lendo de baixo para cima). 0 deixa o título na horizontal.
- y_distancia_titulo_pt [num] Distância título ↔ números (pt) faixa: 0.. — Afasta ou aproxima o título.
- y_distancia_numeros_pt [num] Distância números ↔ eixo (pt) faixa: 0..

### Bloco: Grade (linhas de fundo)
Linhas de fundo nos traços grandes e/ou nos pequenos: tracejadas, coloridas e transparentes, cada grupo com o seu estilo.
- grade_x [chk] Grade vertical (nos traços do X)
- grade_y [chk] Grade horizontal (nos traços do Y)
- grade_tipo [sel] Tipo de linha opções: solid|dashed|dotted|dotdash|longdash|twodash
- grade_cor [cor] Cor
- grade_espessura_pt [num] Grossura (pt) faixa: 0..
- grade_opacidade [num] Opacidade (0 a 1) faixa: 0..1 — 1 = sólida; 0.3 = bem transparente.
- grade_menor_x [chk] Grade vertical (nos traços pequenos do X)
- grade_menor_y [chk] Grade horizontal (nos traços pequenos do Y)
- grade_menor_tipo [sel] Tipo de linha opções: solid|dashed|dotted|dotdash|longdash|twodash
- grade_menor_cor [cor] Cor
- grade_menor_espessura_pt [num] Grossura (pt) faixa: 0..
- grade_menor_opacidade [num] Opacidade (0 a 1) faixa: 0..1

### Bloco: Quebra do eixo Y
Corta o trecho vazio entre grupos de dados muito distantes.
- quebra_ativar [chk] Usar quebra no eixo Y
- quebra_estilo [sel] Estilo opções: separado|continuo — Contínuo: uma moldura só com as barras //. Separado: dois gráficos.
- quebra_de [num] Trecho omitido: de — Vazio = o app acha o maior vazio.
- quebra_ate [num] Trecho omitido: até
- quebra_proporcao_superior [num] Altura da parte de cima (0 a 1) faixa: 0.1..0.9 — 0.35 = a parte de cima ocupa 35% da altura.
- quebra_y_intervalo_inferior [num] Parte de baixo: distância entre os traços — Os traços começam no início do eixo.
- quebra_y_intervalo_superior [num] Parte de cima: distância entre os traços — Os traços começam no fim do trecho omitido.
- quebra_y_ticks_menores_inferior [int] Parte de baixo: traços pequenos faixa: 0..20 — Entre dois traços grandes. 0 = sem.
- quebra_y_ticks_menores_superior [int] Parte de cima: traços pequenos faixa: 0..20
- quebra_y2_de [num] Omitido de (valor do eixo DIREITO) — Use números da escala do eixo direito (não os do esquerdo). Vazio = acompanha a posição do eixo esquerdo.
- quebra_y2_ate [num] Omitido até (valor do eixo DIREITO)
- quebra_y2_intervalo_inferior [num] Parte de baixo: distância entre os traços
- quebra_y2_intervalo_superior [num] Parte de cima: distância entre os traços
- quebra_y2_ticks_menores_inferior [int] Parte de baixo: traços pequenos faixa: 0..20
- quebra_y2_ticks_menores_superior [int] Parte de cima: traços pequenos faixa: 0..20
- quebra_marcas [chk] Desenhar as barras "//" da quebra
- quebra_marca_largura_pt [num] Barra: largura (pt) faixa: 0.5.. — Menor = não encosta nos números. Padrão 2.5.
- quebra_marca_altura_pt [num] Barra: altura (pt) faixa: 0.5.. — Padrão 3.
- quebra_espaco_pt [num] Espaço entre as partes (pt) faixa: 0.. — Só no estilo separado.
- quebra_ligar_pontos [chk] Ligar os pontos através da quebra — Desligue para cada parte mostrar só os seus pontos.

### Bloco: Eixo Y da direita (Y2)
Coloca outras séries num segundo eixo vertical, com escala, cor e intervalos próprios. O eixo X continua o mesmo.
- y2_series [colsy2] Séries no eixo direito — Escolha entre as colunas Y.
- y2_cor [cor] Cor das séries e do eixo — Pinta as séries da direita e o eixo (números, título e traços).
- y2_cor_eixo [cor] Só a cor do eixo — Pinta só o eixo, sem mudar as séries.
- y2_igual_y1 [chk] Eixo direito no mesmo estilo do esquerdo — Números, título e traços no mesmo estilo (preto).
- y2_legenda_sufixo [txt] Texto somado ao nome na legenda — Ex.: " (eixo dir.)"
- y2_inicio [num] Eixo direito começa em — Deixe vazio para o automático.
- y2_fim [num] Eixo direito termina em — Deixe vazio para o automático.
- y2_intervalo [num] Distância entre os traços — 5 = de 5 em 5. Vazio = automático.
- y2_primeiro_tick [num] Primeiro traço em — De onde começa a contar.
- y2_ticks_menores [int] Traços pequenos entre dois grandes faixa: 0..20 — 0 = sem traços pequenos.
- y2_ticks_manuais [vec] Traços em posições escolhidas — Separe por vírgula: 0, 10, 25, 40. Ignora a distância.
- y2_ticks_direcao [sel] Traços grandes opções: |dentro|fora|ambos|nenhum — Para onde apontam. Vazio = como o eixo esquerdo.
- y2_ticks_menores_direcao [sel] Traços pequenos opções: |dentro|fora|ambos|nenhum
- y2_ticks_comprimento_pt [num] Comprimento do traço grande (pt) faixa: 0.. — Vazio = como o eixo esquerdo.
- y2_ticks_menores_comprimento_pt [num] Comprimento do traço pequeno (pt) faixa: 0..
- y2_ticks_espessura_pt [num] Grossura dos traços (pt) faixa: 0.. — Vazio = como o eixo esquerdo (a da moldura).
- y2_ticks_cor [cor] Cor dos traços — Vazio = a cor do eixo direito.
- y2_linha_espessura_pt [num] Grossura da linha do eixo (pt) faixa: 0.. — Só aparece quando a moldura NÃO é fechada.
- y2_folga_pct [num] Folga nas pontas (%) faixa: 0..50 — Espaço extra além do primeiro e do último valor.
- y2_titulo [txt] Título do eixo direito — Expoente: m^{2} Índice: CO_{2}
- y2_dividir_por [num] Dividir os números por — 1000 mostra 100 em vez de 100000 (avise no título).
- y2_casas_decimais [int] Casas decimais faixa: 0..10 — Vazio = automático.
- y2_notacao [sel] Formato dos números opções: normal|milhar|cientifica|potencia10|percentual
- y2_rotacao_numeros [num] Girar os números (graus) faixa: -90..90 — 45 deixa os números inclinados.
- y2_mostrar_numeros [chk] Mostrar os números do eixo padrão: TRUE
- y2_numeros_negrito [chk] Números do eixo em negrito
- y2_numeros_tamanho_pt [num] Tamanho dos números (pt) faixa: 4.. — Vazio = como o eixo esquerdo.
- y2_rotacao_titulo [num] Girar o título do eixo (graus) faixa: -180..180 — Vazio = -90 (lendo de cima para baixo).
- y2_titulo_tamanho_pt [num] Tamanho do título (pt) faixa: 4.. — Vazio = como o eixo esquerdo.
- y2_titulo_negrito [chk] Título em negrito
- y2_titulo_italico [chk] Título em itálico
- y2_prefixo [txt] Texto antes do número — Ex.: US$ 
- y2_sufixo [txt] Texto depois do número — Ex.: %
- y2_distancia_titulo_pt [num] Distância título ↔ números (pt) faixa: 0..
- y2_distancia_numeros_pt [num] Distância números ↔ eixo (pt) faixa: 0..
- y2_fator [num] Multiplicar por — Mostra o MESMO dado em outra unidade no eixo direito (y2 = fator × y + deslocamento). Ex.: °C para °F: fator 1.8 e deslocamento 32.
- y2_deslocamento [num] Somar

### Bloco: Cores, linhas e símbolos
A cor, a forma e a grossura de cada série: tudo junto ou série por série.
- cores_paleta [selbusca] Paleta de cores opções: cinabro|cinabro_degrade|petroleo_degrade|azul_degrade|divergente_cinabro|brewer_Reds|brewer_Purples|brewer_Blues|brewer_Greens|... padrão: cinabro — A cor automática de cada série. Dá para criar a sua logo abaixo ("Criar a minha paleta").
- linha_espessura_pt [num] Grossura das linhas (pt) faixa: 0..
- simbolo_tamanho_pt [num] Tamanho dos pontos (pt) faixa: 0..
- simbolo_borda_pt [num] Grossura do contorno dos pontos (pt) faixa: 0..
- simbolo_modo [sel] Formas dos pontos opções: variar|igual padrão: variar — Cada série com uma forma diferente, ou todas iguais.
- simbolo_forma [sel] Forma opções: circulo|quadrado|losango|triangulo|triangulo_invertido|estrela|cruz|x|circulo_vazio|... padrão: circulo
- simbolos_ordem [selmulti] Quais formas usar, na ordem opções: circulo|quadrado|losango|triangulo|triangulo_invertido|estrela|cruz|x|circulo_vazio|... — Vazio = a sequência padrão.
- simbolo_preenchimento [sel] Preenchimento dos pontos opções: serie|branco|vazio padrão: serie
- esfera_luz [sel] Luz da esfera (3D) opções: -0.35,-0.45|-0.35,0.45|0.35,0.45|0.35,-0.45 padrão: -0.35,-0.45 — De onde vem o brilho das esferas.
- cores_gradiente [chk] Degradê em barras e áreas
- cores_gradiente_cor2 [cor] Cor final do degradê

### Bloco: Fonte e tamanhos de texto
A fonte de tudo e o tamanho de cada texto.
- fonte [selbusca] Fonte opções: Barlow|Barlow Condensed|Barlow Semi Condensed|sans|serif|mono|Alegreya|Baloo 2|Bitstream Charter|... padrão: Barlow — Digite para procurar: a lista traz todas as fontes que o systemfonts enxerga neste computador. Dá para adicionar uma fonte de arquivo logo abaixo.
- negrito_geral [chk] Tudo em negrito — TODOS os nomes e números: títulos, eixos, legenda, textos dos dados.
- tamanho_texto_pt [num] Tamanho base (pt) faixa: 4..60 — Vale para todo o texto.
- cor_texto [cor] Cor do texto
- titulo_grafico_tamanho_pt [num] Título do gráfico (pt) faixa: 4..
- x_titulo_tamanho_pt [num] Título do eixo X (pt) faixa: 4..
- y_titulo_tamanho_pt [num] Título do eixo Y (pt) faixa: 4..
- x_numeros_tamanho_pt [num] Números do eixo X (pt) faixa: 4..
- y_numeros_tamanho_pt [num] Números do eixo Y (pt) faixa: 4..
- legenda_texto_tamanho_pt [num] Nomes na legenda (pt) faixa: 4..
- legenda_titulo_tamanho_pt [num] Título da legenda (pt) faixa: 4..
- rotulos_dados_tamanho_pt [num] Texto junto dos pontos/barras (pt) faixa: 4..

### Bloco: Moldura e tamanho do gráfico
A moldura e o tamanho da caixa do gráfico. Com a caixa fixa, todos os gráficos saem com a caixa do mesmo tamanho.
- caixa_fechada [chk] Moldura nos 4 lados — Desmarcado: só os eixos esquerdo e inferior.
- painel_fixo [chk] Caixa do gráfico de tamanho fixo — Desmarque para a caixa ocupar o que sobra da página (seção "Exportação").
- painel_largura_cm [num] Largura da caixa (cm) faixa: 1.. — Vazio = 10 cm.
- painel_altura_cm [num] Altura da caixa (cm) faixa: 1.. — Vazio = 7.5 cm.

### Bloco: Legenda: posição, fundo, borda e sombra
Onde a legenda fica, se os itens ficam em pé ou deitados, como ela é e o quanto ela pode crescer sem sair da caixa.
- legenda_mostrar [tri] Mostrar a legenda opções: auto|sim|nao padrão: auto
- legenda_titulo [txt] Título da legenda
- legenda_negrito [chk] Nomes da legenda em negrito
- legenda_titulo_negrito [chk] Título da legenda em negrito
- legenda_direcao [sel] Orientação: vertical ou horizontal opções: |vertical|horizontal — Vertical: um item embaixo do outro. Horizontal: todos lado a lado, numa linha. Dá para trocar a qualquer momento.
- legenda_n_colunas [int] Número de colunas faixa: 1..12 — Divide os itens em colunas. Ex.: 6 itens em 2 colunas = 3 linhas.
- legenda_n_linhas [int] Número de linhas faixa: 1..12 — Divide os itens em linhas. Ex.: horizontal com 2 linhas.
- legenda_inverter_ordem [chk] Inverter a ordem dos itens
- legenda_tamanho_chave_pt [num] Tamanho do quadradinho (pt) faixa: 4..
- legenda_espacamento_pt [num] Espaço entre os itens (pt) faixa: 0..
- legenda_posicao [sel] Posição opções: dentro|direita|esquerda|topo|base padrão: dentro — Dentro do gráfico ou fora, em um dos lados.
- legenda_canto [sel] Canto (legenda dentro) opções: |sup_esq|sup_centro|sup_dir|centro_esq|centro|centro_dir|inf_esq|inf_centro|... — Atalho para um canto da caixa.
- legenda_x [num] Posição horizontal (0 a 1) faixa: 0..1 — 0 = encostada na esquerda, 1 = na direita. Dá para ARRASTAR a caixa tracejada sobre a prévia.
- legenda_y [num] Posição vertical (0 a 1) faixa: 0..1 — 0 = embaixo, 1 = em cima.
- legenda_x_dados [num] OU: posição X na coordenada do eixo — Valor do eixo X onde fica o canto superior esquerdo da legenda (ex.: o ano 2016). Vale no lugar da posição acima.
- legenda_y_dados [num] OU: posição Y na coordenada do eixo — Valor do eixo Y (esquerdo) do mesmo canto (ex.: 600000).
- legenda_distancia_pt [num] Distância da borda (pt) faixa: 0.. — Com um canto escolhido: afasta a legenda da moldura.
- legenda_alinhar [sel] Alinhamento (legenda fora) opções: |inicio|fim
- legenda_largura_pt [num] Largura da caixa da legenda (pt) faixa: 20.. — Como esticar uma caixa solta: a legenda escala até ter essa largura e os símbolos acompanham. Vazio = automática.
- legenda_escala [num] Tamanho da legenda (escala) faixa: 0.2..3 — 1 = normal; 0.8 = menor; 1.2 = maior. Símbolos e linhas acompanham.
- legenda_espaco_texto_pt [num] Espaço entre o símbolo e o nome (pt) faixa: 0.. — Menor = legenda mais compacta.
- legenda_largura_chave_pt [num] Largura do espaço do símbolo (pt) faixa: 2..
- legenda_ajustar_caixa [chk] Reduzir sozinha se passar da caixa
- legenda_margem_interna_pt [vec] Folga dentro da caixa (pt) — 4 números: em cima, direita, embaixo, esquerda. Ex.: 6, 8, 6, 8
- legenda_fundo [cor] Cor de fundo — Preencha para dar fundo à caixa da legenda.
- legenda_fundo_opacidade [num] Opacidade do fundo (0 a 1) faixa: 0..1
- legenda_borda [chk] Borda na caixa da legenda
- legenda_borda_cor [cor] Cor da borda
- legenda_borda_espessura_pt [num] Grossura da borda (pt) faixa: 0..
- legenda_borda_tipo [sel] Tipo da borda opções: solid|dashed|dotted|dotdash|longdash|twodash
- legenda_sombra [chk] Sombra atrás da legenda — Com fundo transparente a caixa fica branca.
- legenda_sombra_cor [cor] Cor da sombra
- legenda_sombra_opacidade [num] Opacidade da sombra faixa: 0..1
- legenda_sombra_dx [num] Sombra: para a direita (pt)
- legenda_sombra_dy [num] Sombra: para baixo (pt)

### Bloco: Exportação
O tipo de arquivo, o tamanho e a qualidade. Os botões de baixar ficam ao lado do gráfico.
- formatos [chkgrupo] Tipo de arquivo opções: png|tiff|jpeg|svg|pdf — Marque um ou mais: aparece um botão de baixar para cada tipo escolhido. PNG/JPEG/TIFF são imagens; SVG, PDF e EMF são vetoriais (editáveis).
- fundo_transparente [chk] Fundo transparente — Sem o branco atrás do gráfico (PNG, TIFF, SVG, PDF). O JPEG não tem transparência.
- dpi [int] Resolução (dpi) faixa: 72..1200 — 300 = bom para relatório; 600 = publicação. Vale para PNG, TIFF e JPEG.
- ajustar_pagina [chk] Ajustar a página ao conteúdo — Com a caixa de tamanho fixo (seção "Moldura e tamanho do gráfico"): a página cresce ou encolhe para caber números, títulos e legenda, sem cortar.
- largura_cm [num] Largura da página (cm) faixa: 2.. — Vale quando a caixa NÃO é fixa ou "Ajustar a página" está desmarcado.
- altura_cm [num] Altura da página (cm) faixa: 2..
- nome_arquivo [txt] Nome do arquivo — Sem extensão. Ex.: figura_1

### Bloco: Ajustes e estatísticas
Curvas de ajuste (linear, exponencial, sua fórmula...), traços de média e desvio e caixas com números e testes.
- aj1_ativo [chk] Usar este ajuste
- aj1_serie [sel] Série opções: todas padrão: todas — Qual série recebe a curva (ou uma curva para cada série).
- aj1_tipo [sel] Tipo de ajuste opções: linear|exponencial|potencia|logaritmico|polinomial|loess|formula|externa padrão: linear — A equação e o R² aparecem numa caixa de estatística, que você move e edita à parte. Curva externa = uma curva que você já tem (de outro programa ou de um artigo): é só desenhada por cima dos dados, sem ajustar.
- aj1_formula [txt] Fórmula (use x e letras para os parâmetros) — Ex.: a*exp(-b*x) + c | a/(1 + exp(-k*(x - x0))) | a*sin(b*x) + c. Funções: exp, log, log10, sqrt, sin, cos, tan, abs, ^ ... Na curva externa pode ser uma conta pronta, sem letras: 2.5*exp(-0.3*x) + 1.
- aj1_parametros [txt] Valores dos parâmetros (curva externa) — Ex.: a=2.5, b=0.3. Cada letra da fórmula precisa de um valor. Se a fórmula não tem letras, deixe vazio.
- aj1_pontos [area] Pontos X,Y da curva externa (opcional) — Cole duas colunas do Excel/Origin (X e Y, um ponto por linha; vírgula decimal vale) ou escreva 0,10; 5,18; 10,25. Se preencher, vale no lugar da fórmula.
- aj1_interpolacao [sel] Ligar os pontos opções: linear|suave padrão: linear
- aj1_inicio [txt] Valores iniciais (opcional) — Ex.: a=5, b=0.1, c=0. Vazio = o programa tenta vários sozinho.
- aj1_grau [int] Grau do polinômio faixa: 1..8 padrão: 2 — 2 = parábola, 3 = cúbica...
- aj1_suavizacao [num] Suavização (0.2 a 1) faixa: 0.1..1 padrão: 0.75 — Maior = curva mais lisa.
- aj1_intercepto_zero [chk] Passar pela origem (y = 0 quando x = 0)
- aj1_cor [cor] Cor da curva — Vazio = a cor da série.
- aj1_tipo_linha [sel] Tipo de linha opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: dashed
- aj1_espessura_pt [num] Grossura da linha (pt) faixa: 0.. padrão: 1.2
- aj1_banda [chk] Faixa do intervalo de confiança da curva
- aj1_banda_nivel [num] Nível da faixa (0 a 1) faixa: 0.5..0.999 padrão: 0.95 — 0.95 = 95%.
- aj1_banda_opacidade [num] Opacidade da faixa faixa: 0..1 padrão: 0.18
- aj1_estender [chk] Estender a curva até as bordas do eixo X — Desmarcado: só no trecho dos dados.
- aj1_de [num] Desenhar a partir de X =
- aj1_ate [num] Desenhar até X =
- aj1_opacidade [num] Opacidade da linha faixa: 0..1 padrão: 1
- aj1_nome [txt] Nome do ajuste nas caixas — Vazio = o nome do tipo.
- aj1_casas [int] Casas decimais da equação faixa: 0..10 — Vazio = 4 algarismos significativos.
- aj2_ativo [chk] Usar este ajuste
- aj2_serie [sel] Série opções: todas padrão: todas — Qual série recebe a curva (ou uma curva para cada série).
- aj2_tipo [sel] Tipo de ajuste opções: linear|exponencial|potencia|logaritmico|polinomial|loess|formula|externa padrão: linear — A equação e o R² aparecem numa caixa de estatística, que você move e edita à parte. Curva externa = uma curva que você já tem (de outro programa ou de um artigo): é só desenhada por cima dos dados, sem ajustar.
- aj2_formula [txt] Fórmula (use x e letras para os parâmetros) — Ex.: a*exp(-b*x) + c | a/(1 + exp(-k*(x - x0))) | a*sin(b*x) + c. Funções: exp, log, log10, sqrt, sin, cos, tan, abs, ^ ... Na curva externa pode ser uma conta pronta, sem letras: 2.5*exp(-0.3*x) + 1.
- aj2_parametros [txt] Valores dos parâmetros (curva externa) — Ex.: a=2.5, b=0.3. Cada letra da fórmula precisa de um valor. Se a fórmula não tem letras, deixe vazio.
- aj2_pontos [area] Pontos X,Y da curva externa (opcional) — Cole duas colunas do Excel/Origin (X e Y, um ponto por linha; vírgula decimal vale) ou escreva 0,10; 5,18; 10,25. Se preencher, vale no lugar da fórmula.
- aj2_interpolacao [sel] Ligar os pontos opções: linear|suave padrão: linear
- aj2_inicio [txt] Valores iniciais (opcional) — Ex.: a=5, b=0.1, c=0. Vazio = o programa tenta vários sozinho.
- aj2_grau [int] Grau do polinômio faixa: 1..8 padrão: 2 — 2 = parábola, 3 = cúbica...
- aj2_suavizacao [num] Suavização (0.2 a 1) faixa: 0.1..1 padrão: 0.75 — Maior = curva mais lisa.
- aj2_intercepto_zero [chk] Passar pela origem (y = 0 quando x = 0)
- aj2_cor [cor] Cor da curva — Vazio = a cor da série.
- aj2_tipo_linha [sel] Tipo de linha opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: dashed
- aj2_espessura_pt [num] Grossura da linha (pt) faixa: 0.. padrão: 1.2
- aj2_banda [chk] Faixa do intervalo de confiança da curva
- aj2_banda_nivel [num] Nível da faixa (0 a 1) faixa: 0.5..0.999 padrão: 0.95 — 0.95 = 95%.
- aj2_banda_opacidade [num] Opacidade da faixa faixa: 0..1 padrão: 0.18
- aj2_estender [chk] Estender a curva até as bordas do eixo X — Desmarcado: só no trecho dos dados.
- aj2_de [num] Desenhar a partir de X =
- aj2_ate [num] Desenhar até X =
- aj2_opacidade [num] Opacidade da linha faixa: 0..1 padrão: 1
- aj2_nome [txt] Nome do ajuste nas caixas — Vazio = o nome do tipo.
- aj2_casas [int] Casas decimais da equação faixa: 0..10 — Vazio = 4 algarismos significativos.
- aj3_ativo [chk] Usar este ajuste
- aj3_serie [sel] Série opções: todas padrão: todas — Qual série recebe a curva (ou uma curva para cada série).
- aj3_tipo [sel] Tipo de ajuste opções: linear|exponencial|potencia|logaritmico|polinomial|loess|formula|externa padrão: linear — A equação e o R² aparecem numa caixa de estatística, que você move e edita à parte. Curva externa = uma curva que você já tem (de outro programa ou de um artigo): é só desenhada por cima dos dados, sem ajustar.
- aj3_formula [txt] Fórmula (use x e letras para os parâmetros) — Ex.: a*exp(-b*x) + c | a/(1 + exp(-k*(x - x0))) | a*sin(b*x) + c. Funções: exp, log, log10, sqrt, sin, cos, tan, abs, ^ ... Na curva externa pode ser uma conta pronta, sem letras: 2.5*exp(-0.3*x) + 1.
- aj3_parametros [txt] Valores dos parâmetros (curva externa) — Ex.: a=2.5, b=0.3. Cada letra da fórmula precisa de um valor. Se a fórmula não tem letras, deixe vazio.
- aj3_pontos [area] Pontos X,Y da curva externa (opcional) — Cole duas colunas do Excel/Origin (X e Y, um ponto por linha; vírgula decimal vale) ou escreva 0,10; 5,18; 10,25. Se preencher, vale no lugar da fórmula.
- aj3_interpolacao [sel] Ligar os pontos opções: linear|suave padrão: linear
- aj3_inicio [txt] Valores iniciais (opcional) — Ex.: a=5, b=0.1, c=0. Vazio = o programa tenta vários sozinho.
- aj3_grau [int] Grau do polinômio faixa: 1..8 padrão: 2 — 2 = parábola, 3 = cúbica...
- aj3_suavizacao [num] Suavização (0.2 a 1) faixa: 0.1..1 padrão: 0.75 — Maior = curva mais lisa.
- aj3_intercepto_zero [chk] Passar pela origem (y = 0 quando x = 0)
- aj3_cor [cor] Cor da curva — Vazio = a cor da série.
- aj3_tipo_linha [sel] Tipo de linha opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: dashed
- aj3_espessura_pt [num] Grossura da linha (pt) faixa: 0.. padrão: 1.2
- aj3_banda [chk] Faixa do intervalo de confiança da curva
- aj3_banda_nivel [num] Nível da faixa (0 a 1) faixa: 0.5..0.999 padrão: 0.95 — 0.95 = 95%.
- aj3_banda_opacidade [num] Opacidade da faixa faixa: 0..1 padrão: 0.18
- aj3_estender [chk] Estender a curva até as bordas do eixo X — Desmarcado: só no trecho dos dados.
- aj3_de [num] Desenhar a partir de X =
- aj3_ate [num] Desenhar até X =
- aj3_opacidade [num] Opacidade da linha faixa: 0..1 padrão: 1
- aj3_nome [txt] Nome do ajuste nas caixas — Vazio = o nome do tipo.
- aj3_casas [int] Casas decimais da equação faixa: 0..10 — Vazio = 4 algarismos significativos.
- aj4_ativo [chk] Usar este ajuste
- aj4_serie [sel] Série opções: todas padrão: todas — Qual série recebe a curva (ou uma curva para cada série).
- aj4_tipo [sel] Tipo de ajuste opções: linear|exponencial|potencia|logaritmico|polinomial|loess|formula|externa padrão: linear — A equação e o R² aparecem numa caixa de estatística, que você move e edita à parte. Curva externa = uma curva que você já tem (de outro programa ou de um artigo): é só desenhada por cima dos dados, sem ajustar.
- aj4_formula [txt] Fórmula (use x e letras para os parâmetros) — Ex.: a*exp(-b*x) + c | a/(1 + exp(-k*(x - x0))) | a*sin(b*x) + c. Funções: exp, log, log10, sqrt, sin, cos, tan, abs, ^ ... Na curva externa pode ser uma conta pronta, sem letras: 2.5*exp(-0.3*x) + 1.
- aj4_parametros [txt] Valores dos parâmetros (curva externa) — Ex.: a=2.5, b=0.3. Cada letra da fórmula precisa de um valor. Se a fórmula não tem letras, deixe vazio.
- aj4_pontos [area] Pontos X,Y da curva externa (opcional) — Cole duas colunas do Excel/Origin (X e Y, um ponto por linha; vírgula decimal vale) ou escreva 0,10; 5,18; 10,25. Se preencher, vale no lugar da fórmula.
- aj4_interpolacao [sel] Ligar os pontos opções: linear|suave padrão: linear
- aj4_inicio [txt] Valores iniciais (opcional) — Ex.: a=5, b=0.1, c=0. Vazio = o programa tenta vários sozinho.
- aj4_grau [int] Grau do polinômio faixa: 1..8 padrão: 2 — 2 = parábola, 3 = cúbica...
- aj4_suavizacao [num] Suavização (0.2 a 1) faixa: 0.1..1 padrão: 0.75 — Maior = curva mais lisa.
- aj4_intercepto_zero [chk] Passar pela origem (y = 0 quando x = 0)
- aj4_cor [cor] Cor da curva — Vazio = a cor da série.
- aj4_tipo_linha [sel] Tipo de linha opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: dashed
- aj4_espessura_pt [num] Grossura da linha (pt) faixa: 0.. padrão: 1.2
- aj4_banda [chk] Faixa do intervalo de confiança da curva
- aj4_banda_nivel [num] Nível da faixa (0 a 1) faixa: 0.5..0.999 padrão: 0.95 — 0.95 = 95%.
- aj4_banda_opacidade [num] Opacidade da faixa faixa: 0..1 padrão: 0.18
- aj4_estender [chk] Estender a curva até as bordas do eixo X — Desmarcado: só no trecho dos dados.
- aj4_de [num] Desenhar a partir de X =
- aj4_ate [num] Desenhar até X =
- aj4_opacidade [num] Opacidade da linha faixa: 0..1 padrão: 1
- aj4_nome [txt] Nome do ajuste nas caixas — Vazio = o nome do tipo.
- aj4_casas [int] Casas decimais da equação faixa: 0..10 — Vazio = 4 algarismos significativos.
- mk1_ativo [chk] Usar estes traços
- mk1_serie [sel] Série opções: todas padrão: todas
- mk1_modo [sel] O que desenhar opções: linhas|barras_por_x padrão: linhas — Linhas atravessando o gráfico, ou barras de erro em cada X com replicatas.
- mk1_eixo [sel] Linhas sobre o eixo opções: y|x padrão: y — Y: linhas horizontais (valores de Y); X: verticais.
- mk1_centro [sel] Linha do centro opções: media|mediana|nenhum padrão: media
- mk1_faixa [sel] Faixa em volta opções: dp|ep|ic95|minmax|nenhuma padrão: dp — Desvio padrão, erro padrão, intervalo de confiança 95% ou do mínimo ao máximo.
- mk1_multiplo [num] Quantos DP / EP faixa: 0.1.. padrão: 1 — 1 = ±1; 2 = ±2...
- mk1_cor [cor] Cor dos traços — Vazio = a cor da série.
- mk1_centro_espessura_pt [num] Grossura da linha do centro (pt) faixa: 0.. padrão: 1.2
- mk1_centro_tipo [sel] Tipo da linha do centro opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: solid
- mk1_faixa_espessura_pt [num] Grossura dos traços da faixa (pt) faixa: 0.. padrão: 0.8
- mk1_faixa_tipo [sel] Tipo dos traços da faixa opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: dotted
- mk1_preencher [chk] Pintar a área da faixa
- mk1_preencher_opacidade [num] Opacidade da área pintada faixa: 0..1 padrão: 0.15
- mk1_rotulo [chk] Escrever o valor ao lado de cada traço padrão: FALSE — Desligado: os valores (média, DP...) vão numa caixa de estatística à parte, que você move e edita.
- mk1_rotulo_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. padrão: 8
- mk1_casas [int] Casas decimais faixa: 0..10
- mk1_opacidade [num] Opacidade dos traços faixa: 0..1 padrão: 1
- mk1_ponto_media [chk] Desenhar também a média (ponto)
- mk1_chapeu_percentual [num] Largura da tampa da barra (% do eixo X) faixa: 0.. padrão: 1.5
- mk2_ativo [chk] Usar estes traços
- mk2_serie [sel] Série opções: todas padrão: todas
- mk2_modo [sel] O que desenhar opções: linhas|barras_por_x padrão: linhas — Linhas atravessando o gráfico, ou barras de erro em cada X com replicatas.
- mk2_eixo [sel] Linhas sobre o eixo opções: y|x padrão: y — Y: linhas horizontais (valores de Y); X: verticais.
- mk2_centro [sel] Linha do centro opções: media|mediana|nenhum padrão: media
- mk2_faixa [sel] Faixa em volta opções: dp|ep|ic95|minmax|nenhuma padrão: dp — Desvio padrão, erro padrão, intervalo de confiança 95% ou do mínimo ao máximo.
- mk2_multiplo [num] Quantos DP / EP faixa: 0.1.. padrão: 1 — 1 = ±1; 2 = ±2...
- mk2_cor [cor] Cor dos traços — Vazio = a cor da série.
- mk2_centro_espessura_pt [num] Grossura da linha do centro (pt) faixa: 0.. padrão: 1.2
- mk2_centro_tipo [sel] Tipo da linha do centro opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: solid
- mk2_faixa_espessura_pt [num] Grossura dos traços da faixa (pt) faixa: 0.. padrão: 0.8
- mk2_faixa_tipo [sel] Tipo dos traços da faixa opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: dotted
- mk2_preencher [chk] Pintar a área da faixa
- mk2_preencher_opacidade [num] Opacidade da área pintada faixa: 0..1 padrão: 0.15
- mk2_rotulo [chk] Escrever o valor ao lado de cada traço padrão: FALSE — Desligado: os valores (média, DP...) vão numa caixa de estatística à parte, que você move e edita.
- mk2_rotulo_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. padrão: 8
- mk2_casas [int] Casas decimais faixa: 0..10
- mk2_opacidade [num] Opacidade dos traços faixa: 0..1 padrão: 1
- mk2_ponto_media [chk] Desenhar também a média (ponto)
- mk2_chapeu_percentual [num] Largura da tampa da barra (% do eixo X) faixa: 0.. padrão: 1.5
- mk3_ativo [chk] Usar estes traços
- mk3_serie [sel] Série opções: todas padrão: todas
- mk3_modo [sel] O que desenhar opções: linhas|barras_por_x padrão: linhas — Linhas atravessando o gráfico, ou barras de erro em cada X com replicatas.
- mk3_eixo [sel] Linhas sobre o eixo opções: y|x padrão: y — Y: linhas horizontais (valores de Y); X: verticais.
- mk3_centro [sel] Linha do centro opções: media|mediana|nenhum padrão: media
- mk3_faixa [sel] Faixa em volta opções: dp|ep|ic95|minmax|nenhuma padrão: dp — Desvio padrão, erro padrão, intervalo de confiança 95% ou do mínimo ao máximo.
- mk3_multiplo [num] Quantos DP / EP faixa: 0.1.. padrão: 1 — 1 = ±1; 2 = ±2...
- mk3_cor [cor] Cor dos traços — Vazio = a cor da série.
- mk3_centro_espessura_pt [num] Grossura da linha do centro (pt) faixa: 0.. padrão: 1.2
- mk3_centro_tipo [sel] Tipo da linha do centro opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: solid
- mk3_faixa_espessura_pt [num] Grossura dos traços da faixa (pt) faixa: 0.. padrão: 0.8
- mk3_faixa_tipo [sel] Tipo dos traços da faixa opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: dotted
- mk3_preencher [chk] Pintar a área da faixa
- mk3_preencher_opacidade [num] Opacidade da área pintada faixa: 0..1 padrão: 0.15
- mk3_rotulo [chk] Escrever o valor ao lado de cada traço padrão: FALSE — Desligado: os valores (média, DP...) vão numa caixa de estatística à parte, que você move e edita.
- mk3_rotulo_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. padrão: 8
- mk3_casas [int] Casas decimais faixa: 0..10
- mk3_opacidade [num] Opacidade dos traços faixa: 0..1 padrão: 1
- mk3_ponto_media [chk] Desenhar também a média (ponto)
- mk3_chapeu_percentual [num] Largura da tampa da barra (% do eixo X) faixa: 0.. padrão: 1.5
- cx1_ativo [chk] Usar esta caixa
- cx1_titulo [txt] Título da caixa (opcional)
- cx1_series [selmulti] Séries incluídas — Vazio = todas as séries do gráfico.
- cx1_itens [selmulti] O que escrever na caixa opções: n|media|mediana|dp|ep|soma|minimo|maximo|amplitude|... — Clique para escolher, na ordem em que quer ler. Vazio = n, média e desvio padrão.
- cx1_casas [int] Casas decimais faixa: 0..10 — Vazio = 4 algarismos significativos.
- cx1_x [num] Posição horizontal (0 a 1) faixa: 0..1 padrão: 0.03 — 0 = esquerda da caixa do gráfico, 1 = direita.
- cx1_y [num] Posição vertical (0 a 1) faixa: 0..1 padrão: 0.97 — 0 = embaixo, 1 = em cima.
- cx1_ancora [sel] Qual ponto da caixa fica em (x, y) opções: sup_esq|sup_centro|sup_dir|centro_esq|centro|centro_dir|inf_esq|inf_centro|inf_dir padrão: sup_esq
- cx1_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- cx1_cor_texto [cor] Cor do texto
- cx1_negrito [chk] Texto em negrito
- cx1_alinhamento [sel] Alinhamento do texto opções: esquerda|centro|direita padrão: esquerda
- cx1_colorir_serie [chk] Escrever o nome da série na cor dela padrão: TRUE
- cx1_fundo [cor] Cor de fundo — Vazio = branco.
- cx1_opacidade_fundo [num] Opacidade do fundo (0 a 1) faixa: 0..1 padrão: 0.9
- cx1_borda [chk] Borda na caixa padrão: TRUE
- cx1_borda_cor [cor] Cor da borda
- cx1_borda_pt [num] Grossura da borda (pt) faixa: 0.. padrão: 0.6
- cx1_borda_tipo [sel] Tipo da borda opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: solid
- cx1_cantos [sel] Cantos opções: arredondado|reto padrão: arredondado
- cx1_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. padrão: 5
- cx1_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0.. padrão: 5
- cx1_sombra [chk] Sombra atrás da caixa
- cx1_sombra_cor [cor] Cor da sombra
- cx1_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- cx1_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- cx1_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- cx1_ajustes [vec] Quais ajustes entram (números) — Ex.: 1, 3 = os cartões "Ajuste 1" e "Ajuste 3". Vazio = todos.
- cx2_ativo [chk] Usar esta caixa
- cx2_titulo [txt] Título da caixa (opcional)
- cx2_series [selmulti] Séries incluídas — Vazio = todas as séries do gráfico.
- cx2_itens [selmulti] O que escrever na caixa opções: n|media|mediana|dp|ep|soma|minimo|maximo|amplitude|... — Clique para escolher, na ordem em que quer ler. Vazio = n, média e desvio padrão.
- cx2_casas [int] Casas decimais faixa: 0..10 — Vazio = 4 algarismos significativos.
- cx2_x [num] Posição horizontal (0 a 1) faixa: 0..1 padrão: 0.03 — 0 = esquerda da caixa do gráfico, 1 = direita.
- cx2_y [num] Posição vertical (0 a 1) faixa: 0..1 padrão: 0.97 — 0 = embaixo, 1 = em cima.
- cx2_ancora [sel] Qual ponto da caixa fica em (x, y) opções: sup_esq|sup_centro|sup_dir|centro_esq|centro|centro_dir|inf_esq|inf_centro|inf_dir padrão: sup_esq
- cx2_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- cx2_cor_texto [cor] Cor do texto
- cx2_negrito [chk] Texto em negrito
- cx2_alinhamento [sel] Alinhamento do texto opções: esquerda|centro|direita padrão: esquerda
- cx2_colorir_serie [chk] Escrever o nome da série na cor dela padrão: TRUE
- cx2_fundo [cor] Cor de fundo — Vazio = branco.
- cx2_opacidade_fundo [num] Opacidade do fundo (0 a 1) faixa: 0..1 padrão: 0.9
- cx2_borda [chk] Borda na caixa padrão: TRUE
- cx2_borda_cor [cor] Cor da borda
- cx2_borda_pt [num] Grossura da borda (pt) faixa: 0.. padrão: 0.6
- cx2_borda_tipo [sel] Tipo da borda opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: solid
- cx2_cantos [sel] Cantos opções: arredondado|reto padrão: arredondado
- cx2_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. padrão: 5
- cx2_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0.. padrão: 5
- cx2_sombra [chk] Sombra atrás da caixa
- cx2_sombra_cor [cor] Cor da sombra
- cx2_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- cx2_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- cx2_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- cx2_ajustes [vec] Quais ajustes entram (números) — Ex.: 1, 3 = os cartões "Ajuste 1" e "Ajuste 3". Vazio = todos.
- cx3_ativo [chk] Usar esta caixa
- cx3_titulo [txt] Título da caixa (opcional)
- cx3_series [selmulti] Séries incluídas — Vazio = todas as séries do gráfico.
- cx3_itens [selmulti] O que escrever na caixa opções: n|media|mediana|dp|ep|soma|minimo|maximo|amplitude|... — Clique para escolher, na ordem em que quer ler. Vazio = n, média e desvio padrão.
- cx3_casas [int] Casas decimais faixa: 0..10 — Vazio = 4 algarismos significativos.
- cx3_x [num] Posição horizontal (0 a 1) faixa: 0..1 padrão: 0.03 — 0 = esquerda da caixa do gráfico, 1 = direita.
- cx3_y [num] Posição vertical (0 a 1) faixa: 0..1 padrão: 0.97 — 0 = embaixo, 1 = em cima.
- cx3_ancora [sel] Qual ponto da caixa fica em (x, y) opções: sup_esq|sup_centro|sup_dir|centro_esq|centro|centro_dir|inf_esq|inf_centro|inf_dir padrão: sup_esq
- cx3_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- cx3_cor_texto [cor] Cor do texto
- cx3_negrito [chk] Texto em negrito
- cx3_alinhamento [sel] Alinhamento do texto opções: esquerda|centro|direita padrão: esquerda
- cx3_colorir_serie [chk] Escrever o nome da série na cor dela padrão: TRUE
- cx3_fundo [cor] Cor de fundo — Vazio = branco.
- cx3_opacidade_fundo [num] Opacidade do fundo (0 a 1) faixa: 0..1 padrão: 0.9
- cx3_borda [chk] Borda na caixa padrão: TRUE
- cx3_borda_cor [cor] Cor da borda
- cx3_borda_pt [num] Grossura da borda (pt) faixa: 0.. padrão: 0.6
- cx3_borda_tipo [sel] Tipo da borda opções: solid|dashed|dotted|dotdash|longdash|twodash padrão: solid
- cx3_cantos [sel] Cantos opções: arredondado|reto padrão: arredondado
- cx3_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. padrão: 5
- cx3_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0.. padrão: 5
- cx3_sombra [chk] Sombra atrás da caixa
- cx3_sombra_cor [cor] Cor da sombra
- cx3_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- cx3_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- cx3_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- cx3_ajustes [vec] Quais ajustes entram (números) — Ex.: 1, 3 = os cartões "Ajuste 1" e "Ajuste 3". Vazio = todos.

### Bloco: Caixas de texto e polígonos
Caixas de texto, retângulos, elipses, triângulos, polígonos livres e figuras anexadas (PNG ou JPEG), com borda, cor, sombra e posição à sua escolha.
- fm1_ativo [chk] Usar esta forma
- fm1_tipo [sel] Forma opções: texto|retangulo|retangulo_arredondado|elipse|triangulo|losango|hexagono|estrela|poligono padrão: texto
- fm1_texto [txt] Texto — Aceita expoente e índice: m^{2}, H_{2}O. Para mudar de linha, escreva \n.
- fm1_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (para a forma acompanhar os dados).
- fm1_x [num] Posição X padrão: 0.5 — Do centro da forma (ou do ponto escolhido abaixo).
- fm1_y [num] Posição Y padrão: 0.5
- fm1_largura [num] Largura faixa: 0.. — Vazio = a caixa de texto se ajusta ao texto.
- fm1_altura [num] Altura faixa: 0..
- fm1_vertices [txt] Vértices do polígono — Pares x,y separados por ponto e vírgula. Ex.: 0.6,0.2; 0.9,0.2; 0.75,0.5 (na unidade escolhida acima).
- fm1_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- fm1_cor_texto [cor] Cor do texto
- fm1_negrito [chk] Negrito
- fm1_italico [chk] Itálico
- fm1_alinhamento [sel] Alinhamento do texto opções: centro|esquerda|direita padrão: centro
- fm1_angulo [num] Girar (graus)
- fm1_fundo [cor] Cor do preenchimento — Vazio = azul claro (formas) ou sem fundo (caixa de texto).
- fm1_sem_fundo [chk] Sem preenchimento (só o contorno)
- fm1_opacidade_fundo [num] Opacidade do preenchimento faixa: 0..1 padrão: 1
- fm1_borda_cor [cor] Cor da borda
- fm1_borda_pt [num] Grossura da borda (pt) faixa: 0..
- fm1_borda_tipo [sel] Tipo da borda opções: |solid|dashed|dotted|dotdash|longdash|twodash
- fm1_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. — Dá cantos arredondados a caixas e retângulos.
- fm1_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0..
- fm1_sombra [chk] Sombra atrás da forma
- fm1_sombra_cor [cor] Cor da sombra
- fm1_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- fm1_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- fm1_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- fm1_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- fm1_ancora [sel] Qual ponto da forma fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- fm2_ativo [chk] Usar esta forma
- fm2_tipo [sel] Forma opções: texto|retangulo|retangulo_arredondado|elipse|triangulo|losango|hexagono|estrela|poligono padrão: texto
- fm2_texto [txt] Texto — Aceita expoente e índice: m^{2}, H_{2}O. Para mudar de linha, escreva \n.
- fm2_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (para a forma acompanhar os dados).
- fm2_x [num] Posição X padrão: 0.5 — Do centro da forma (ou do ponto escolhido abaixo).
- fm2_y [num] Posição Y padrão: 0.5
- fm2_largura [num] Largura faixa: 0.. — Vazio = a caixa de texto se ajusta ao texto.
- fm2_altura [num] Altura faixa: 0..
- fm2_vertices [txt] Vértices do polígono — Pares x,y separados por ponto e vírgula. Ex.: 0.6,0.2; 0.9,0.2; 0.75,0.5 (na unidade escolhida acima).
- fm2_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- fm2_cor_texto [cor] Cor do texto
- fm2_negrito [chk] Negrito
- fm2_italico [chk] Itálico
- fm2_alinhamento [sel] Alinhamento do texto opções: centro|esquerda|direita padrão: centro
- fm2_angulo [num] Girar (graus)
- fm2_fundo [cor] Cor do preenchimento — Vazio = azul claro (formas) ou sem fundo (caixa de texto).
- fm2_sem_fundo [chk] Sem preenchimento (só o contorno)
- fm2_opacidade_fundo [num] Opacidade do preenchimento faixa: 0..1 padrão: 1
- fm2_borda_cor [cor] Cor da borda
- fm2_borda_pt [num] Grossura da borda (pt) faixa: 0..
- fm2_borda_tipo [sel] Tipo da borda opções: |solid|dashed|dotted|dotdash|longdash|twodash
- fm2_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. — Dá cantos arredondados a caixas e retângulos.
- fm2_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0..
- fm2_sombra [chk] Sombra atrás da forma
- fm2_sombra_cor [cor] Cor da sombra
- fm2_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- fm2_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- fm2_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- fm2_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- fm2_ancora [sel] Qual ponto da forma fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- fm3_ativo [chk] Usar esta forma
- fm3_tipo [sel] Forma opções: texto|retangulo|retangulo_arredondado|elipse|triangulo|losango|hexagono|estrela|poligono padrão: texto
- fm3_texto [txt] Texto — Aceita expoente e índice: m^{2}, H_{2}O. Para mudar de linha, escreva \n.
- fm3_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (para a forma acompanhar os dados).
- fm3_x [num] Posição X padrão: 0.5 — Do centro da forma (ou do ponto escolhido abaixo).
- fm3_y [num] Posição Y padrão: 0.5
- fm3_largura [num] Largura faixa: 0.. — Vazio = a caixa de texto se ajusta ao texto.
- fm3_altura [num] Altura faixa: 0..
- fm3_vertices [txt] Vértices do polígono — Pares x,y separados por ponto e vírgula. Ex.: 0.6,0.2; 0.9,0.2; 0.75,0.5 (na unidade escolhida acima).
- fm3_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- fm3_cor_texto [cor] Cor do texto
- fm3_negrito [chk] Negrito
- fm3_italico [chk] Itálico
- fm3_alinhamento [sel] Alinhamento do texto opções: centro|esquerda|direita padrão: centro
- fm3_angulo [num] Girar (graus)
- fm3_fundo [cor] Cor do preenchimento — Vazio = azul claro (formas) ou sem fundo (caixa de texto).
- fm3_sem_fundo [chk] Sem preenchimento (só o contorno)
- fm3_opacidade_fundo [num] Opacidade do preenchimento faixa: 0..1 padrão: 1
- fm3_borda_cor [cor] Cor da borda
- fm3_borda_pt [num] Grossura da borda (pt) faixa: 0..
- fm3_borda_tipo [sel] Tipo da borda opções: |solid|dashed|dotted|dotdash|longdash|twodash
- fm3_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. — Dá cantos arredondados a caixas e retângulos.
- fm3_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0..
- fm3_sombra [chk] Sombra atrás da forma
- fm3_sombra_cor [cor] Cor da sombra
- fm3_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- fm3_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- fm3_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- fm3_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- fm3_ancora [sel] Qual ponto da forma fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- fm4_ativo [chk] Usar esta forma
- fm4_tipo [sel] Forma opções: texto|retangulo|retangulo_arredondado|elipse|triangulo|losango|hexagono|estrela|poligono padrão: texto
- fm4_texto [txt] Texto — Aceita expoente e índice: m^{2}, H_{2}O. Para mudar de linha, escreva \n.
- fm4_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (para a forma acompanhar os dados).
- fm4_x [num] Posição X padrão: 0.5 — Do centro da forma (ou do ponto escolhido abaixo).
- fm4_y [num] Posição Y padrão: 0.5
- fm4_largura [num] Largura faixa: 0.. — Vazio = a caixa de texto se ajusta ao texto.
- fm4_altura [num] Altura faixa: 0..
- fm4_vertices [txt] Vértices do polígono — Pares x,y separados por ponto e vírgula. Ex.: 0.6,0.2; 0.9,0.2; 0.75,0.5 (na unidade escolhida acima).
- fm4_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- fm4_cor_texto [cor] Cor do texto
- fm4_negrito [chk] Negrito
- fm4_italico [chk] Itálico
- fm4_alinhamento [sel] Alinhamento do texto opções: centro|esquerda|direita padrão: centro
- fm4_angulo [num] Girar (graus)
- fm4_fundo [cor] Cor do preenchimento — Vazio = azul claro (formas) ou sem fundo (caixa de texto).
- fm4_sem_fundo [chk] Sem preenchimento (só o contorno)
- fm4_opacidade_fundo [num] Opacidade do preenchimento faixa: 0..1 padrão: 1
- fm4_borda_cor [cor] Cor da borda
- fm4_borda_pt [num] Grossura da borda (pt) faixa: 0..
- fm4_borda_tipo [sel] Tipo da borda opções: |solid|dashed|dotted|dotdash|longdash|twodash
- fm4_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. — Dá cantos arredondados a caixas e retângulos.
- fm4_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0..
- fm4_sombra [chk] Sombra atrás da forma
- fm4_sombra_cor [cor] Cor da sombra
- fm4_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- fm4_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- fm4_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- fm4_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- fm4_ancora [sel] Qual ponto da forma fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- fm5_ativo [chk] Usar esta forma
- fm5_tipo [sel] Forma opções: texto|retangulo|retangulo_arredondado|elipse|triangulo|losango|hexagono|estrela|poligono padrão: texto
- fm5_texto [txt] Texto — Aceita expoente e índice: m^{2}, H_{2}O. Para mudar de linha, escreva \n.
- fm5_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (para a forma acompanhar os dados).
- fm5_x [num] Posição X padrão: 0.5 — Do centro da forma (ou do ponto escolhido abaixo).
- fm5_y [num] Posição Y padrão: 0.5
- fm5_largura [num] Largura faixa: 0.. — Vazio = a caixa de texto se ajusta ao texto.
- fm5_altura [num] Altura faixa: 0..
- fm5_vertices [txt] Vértices do polígono — Pares x,y separados por ponto e vírgula. Ex.: 0.6,0.2; 0.9,0.2; 0.75,0.5 (na unidade escolhida acima).
- fm5_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- fm5_cor_texto [cor] Cor do texto
- fm5_negrito [chk] Negrito
- fm5_italico [chk] Itálico
- fm5_alinhamento [sel] Alinhamento do texto opções: centro|esquerda|direita padrão: centro
- fm5_angulo [num] Girar (graus)
- fm5_fundo [cor] Cor do preenchimento — Vazio = azul claro (formas) ou sem fundo (caixa de texto).
- fm5_sem_fundo [chk] Sem preenchimento (só o contorno)
- fm5_opacidade_fundo [num] Opacidade do preenchimento faixa: 0..1 padrão: 1
- fm5_borda_cor [cor] Cor da borda
- fm5_borda_pt [num] Grossura da borda (pt) faixa: 0..
- fm5_borda_tipo [sel] Tipo da borda opções: |solid|dashed|dotted|dotdash|longdash|twodash
- fm5_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. — Dá cantos arredondados a caixas e retângulos.
- fm5_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0..
- fm5_sombra [chk] Sombra atrás da forma
- fm5_sombra_cor [cor] Cor da sombra
- fm5_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- fm5_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- fm5_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- fm5_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- fm5_ancora [sel] Qual ponto da forma fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- fm6_ativo [chk] Usar esta forma
- fm6_tipo [sel] Forma opções: texto|retangulo|retangulo_arredondado|elipse|triangulo|losango|hexagono|estrela|poligono padrão: texto
- fm6_texto [txt] Texto — Aceita expoente e índice: m^{2}, H_{2}O. Para mudar de linha, escreva \n.
- fm6_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (para a forma acompanhar os dados).
- fm6_x [num] Posição X padrão: 0.5 — Do centro da forma (ou do ponto escolhido abaixo).
- fm6_y [num] Posição Y padrão: 0.5
- fm6_largura [num] Largura faixa: 0.. — Vazio = a caixa de texto se ajusta ao texto.
- fm6_altura [num] Altura faixa: 0..
- fm6_vertices [txt] Vértices do polígono — Pares x,y separados por ponto e vírgula. Ex.: 0.6,0.2; 0.9,0.2; 0.75,0.5 (na unidade escolhida acima).
- fm6_tamanho_pt [num] Tamanho do texto (pt) faixa: 4.. — Vazio = o tamanho base.
- fm6_cor_texto [cor] Cor do texto
- fm6_negrito [chk] Negrito
- fm6_italico [chk] Itálico
- fm6_alinhamento [sel] Alinhamento do texto opções: centro|esquerda|direita padrão: centro
- fm6_angulo [num] Girar (graus)
- fm6_fundo [cor] Cor do preenchimento — Vazio = azul claro (formas) ou sem fundo (caixa de texto).
- fm6_sem_fundo [chk] Sem preenchimento (só o contorno)
- fm6_opacidade_fundo [num] Opacidade do preenchimento faixa: 0..1 padrão: 1
- fm6_borda_cor [cor] Cor da borda
- fm6_borda_pt [num] Grossura da borda (pt) faixa: 0..
- fm6_borda_tipo [sel] Tipo da borda opções: |solid|dashed|dotted|dotdash|longdash|twodash
- fm6_raio_pt [num] Arredondamento dos cantos (pt) faixa: 0.. — Dá cantos arredondados a caixas e retângulos.
- fm6_margem_pt [num] Folga entre o texto e a borda (pt) faixa: 0..
- fm6_sombra [chk] Sombra atrás da forma
- fm6_sombra_cor [cor] Cor da sombra
- fm6_sombra_opacidade [num] Opacidade da sombra faixa: 0..1 padrão: 0.3
- fm6_sombra_dx_pt [num] Sombra: para a direita (pt) padrão: 3
- fm6_sombra_dy_pt [num] Sombra: para baixo (pt) padrão: 3
- fm6_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- fm6_ancora [sel] Qual ponto da forma fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- im1_ativo [chk] Usar esta figura
- im1_arquivo [arquivo] Arquivo da figura (PNG ou JPEG) — PNG com fundo transparente funciona bem (logotipo, esquema). A figura fica só nesta sessão: não vai no modelo copiado nem na configuração salva; anexe de novo ao reabrir o app.
- im1_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (a figura acompanha os dados).
- im1_x [num] Posição X padrão: 0.5 — Do ponto da figura escolhido abaixo.
- im1_y [num] Posição Y padrão: 0.5
- im1_largura [num] Largura faixa: 0.. — Vazio = 0.2 da caixa do gráfico.
- im1_altura [num] Altura faixa: 0.. — Vazio = mantém a proporção da figura. Em unidades dos eixos, largura e altura são obrigatórias.
- im1_ancora [sel] Qual ponto da figura fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- im1_opacidade [num] Opacidade (0 a 1) faixa: 0..1 padrão: 1
- im1_angulo [num] Girar (graus)
- im1_borda_cor [cor] Cor do contorno — Preencha para pôr um contorno em volta da figura.
- im1_borda_pt [num] Grossura do contorno (pt) faixa: 0..
- im1_borda_tipo [sel] Tipo do contorno opções: |solid|dashed|dotted|dotdash|longdash|twodash
- im1_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- im2_ativo [chk] Usar esta figura
- im2_arquivo [arquivo] Arquivo da figura (PNG ou JPEG) — PNG com fundo transparente funciona bem (logotipo, esquema). A figura fica só nesta sessão: não vai no modelo copiado nem na configuração salva; anexe de novo ao reabrir o app.
- im2_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (a figura acompanha os dados).
- im2_x [num] Posição X padrão: 0.5 — Do ponto da figura escolhido abaixo.
- im2_y [num] Posição Y padrão: 0.5
- im2_largura [num] Largura faixa: 0.. — Vazio = 0.2 da caixa do gráfico.
- im2_altura [num] Altura faixa: 0.. — Vazio = mantém a proporção da figura. Em unidades dos eixos, largura e altura são obrigatórias.
- im2_ancora [sel] Qual ponto da figura fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- im2_opacidade [num] Opacidade (0 a 1) faixa: 0..1 padrão: 1
- im2_angulo [num] Girar (graus)
- im2_borda_cor [cor] Cor do contorno — Preencha para pôr um contorno em volta da figura.
- im2_borda_pt [num] Grossura do contorno (pt) faixa: 0..
- im2_borda_tipo [sel] Tipo do contorno opções: |solid|dashed|dotted|dotdash|longdash|twodash
- im2_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.
- im3_ativo [chk] Usar esta figura
- im3_arquivo [arquivo] Arquivo da figura (PNG ou JPEG) — PNG com fundo transparente funciona bem (logotipo, esquema). A figura fica só nesta sessão: não vai no modelo copiado nem na configuração salva; anexe de novo ao reabrir o app.
- im3_unidade [sel] Posição e tamanho em opções: fracao|dados padrão: fracao — Fração da caixa do gráfico (0 a 1) ou na unidade dos eixos (a figura acompanha os dados).
- im3_x [num] Posição X padrão: 0.5 — Do ponto da figura escolhido abaixo.
- im3_y [num] Posição Y padrão: 0.5
- im3_largura [num] Largura faixa: 0.. — Vazio = 0.2 da caixa do gráfico.
- im3_altura [num] Altura faixa: 0.. — Vazio = mantém a proporção da figura. Em unidades dos eixos, largura e altura são obrigatórias.
- im3_ancora [sel] Qual ponto da figura fica em (x, y) opções: centro|sup_esq|sup_centro|sup_dir|centro_esq|centro_dir|inf_esq|inf_centro|inf_dir padrão: centro
- im3_opacidade [num] Opacidade (0 a 1) faixa: 0..1 padrão: 1
- im3_angulo [num] Girar (graus)
- im3_borda_cor [cor] Cor do contorno — Preencha para pôr um contorno em volta da figura.
- im3_borda_pt [num] Grossura do contorno (pt) faixa: 0..
- im3_borda_tipo [sel] Tipo do contorno opções: |solid|dashed|dotted|dotdash|longdash|twodash
- im3_camada [sel] Camada opções: frente|atras padrão: frente — Na frente dos dados ou atrás deles.

## 4. Paletas de cores (nomes aceitos)
- Do Cinabro: cinabro, cinabro_degrade, petroleo_degrade, azul_degrade, divergente_cinabro
- Degradês: brewer_Reds, brewer_Purples, brewer_Blues, brewer_Greens, brewer_Oranges, brewer_YlGnBu, brewer_YlOrRd
- Divergentes: brewer_RdYlGn, brewer_Spectral, brewer_RdYlBu, brewer_RdBu, brewer_BrBG, brewer_PiYG
- Contínuas (viridis): viridis, magma, plasma, cividis, inferno, turbo, mako, rocket
- Científicas: cmo_thermal, cmo_haline, cmo_algae, cmo_deep, crameri_oslo, crameri_batlow

## 5. Documentação geral (LEIAME)
# Cinabro — laboratório de gráficos científicos em R

Este template em R e o app no navegador formam o **Cinabro**. Cinábrio é o pigmento vermelho de pintores e alquimistas. O logo ainda está em definição.

> **Para quem vai só usar:** leia o **`Manual_Cinabro.pdf`** (40 páginas, com prints do programa): instalação, primeiro gráfico em 5 passos, análises (ajuste de curva, barras de erro, normalidade, ANOVA, Kruskal-Wallis), exportação, Dashboard, salvar e retomar, perguntas frequentes e, no **Apêndice**, como montar a planilha (CSV) com 14 modelos prontos. Os arquivos-fonte do manual ficam em `manual/` (só no repositório) e os roteiros que refazem os prints, em `ferramentas/manual/` (`capturar_1..7.js` com o app aberto, `galeria.R`, `gerar_pdf.js`): ao mudar a tela do programa, rode-os para atualizar o manual.

Entrada: arquivos **CSV**. Saída: figuras **PNG, TIFF, JPEG, PDF, SVG ou EMF** com controle fino de eixos, ticks, moldura, cores, legendas e painéis.
Testado em R 4.3/4.4 com **ggplot2 4.0.3** e **ggplot2 3.5.2** (Linux). **Não foi testado em Windows:** rode `07_verificar_windows.R` uma vez (seção 8).

> **Prefere um arquivo só?** Use `graficos_R_completo.R` (tudo junto: instalador, configuração, motor, ajuda, estilos e exemplos). Abra-o no RStudio, clique em *Source* e rode `demonstracao()`. É gerado a partir desta pasta por `python3 ferramentas/gerar_script_unico.py`.

## Modo automático: do Excel ao relatório pronto

Para quem não tem tempo de montar gráfico por gráfico: envie **um Excel com várias abas** (uma tabela por aba) e o Cinabro propõe um gráfico para cada uma, monta **um dashboard numa página** (HTML e PDF) e grava imagens, projetos `.cinabro` editáveis, dados e o plano.

- **No app:** botão **✨ Modo automático** (barra do topo) → enviar o Excel → conversar com o assistente ("resumo para a liderança", "só barras", "tire a aba 3", "paleta viridis", "em inglês"...) → **Gerar relatório** → abrir o dashboard, baixar o ZIP ou editar os gráficos um por um.
- **Sem abrir o app:** arraste o Excel sobre **`automatico.bat`**, ou use `Rscript auto_cli.R planilha.xlsx --comando "resumo para a liderança"`. Também aceita uma pasta inteira de `.xlsx`/`.csv` e um `plano.json` ajustado.
- **Assistente local:** entende português, inglês e espanhol, por regras, **sem internet e sem enviar dados**. O plano (`plano.json`) é aberto: um agente de IA já aprovado na empresa pode editá-lo ou chamar `auto_cli.R`.
- **Exemplos:** `dados/exemplo_relatorio_automatico.xlsx` (10 abas, história de ativos de personal care, dados fictícios) e `dados/exemplo_automatico_dificil.xlsx` (notas no topo, números em texto, aba vazia).
- **Detalhes, tipos propostos por forma de tabela, opções da linha de comando e formato do plano:** `AUTOMATICO.md`. Código: `app_shiny/codigo/auto.R` (lógica), `auto_app.R` (tela), `auto_cli.R`. Pacotes novos (instalados sozinhos na 1ª abertura): `readxl` e `zip`.

## Tarcila, a especialista do Cinabro (Copilot): um chat que sabe tudo da plataforma

Botão **🐆 Tarcila** (barra do topo; a Tarcila é a onça do Cinabro): você pergunta em linguagem natural ("quero a linha mais grossa", "qual paleta é boa para daltônicos?"); o Cinabro **prepara a pergunta** com a base da plataforma, os campos do app ligados ao assunto e (se você deixar) a estrutura e o resumo dos dados; você **cola no Copilot da empresa** e traz a resposta de volta; o Cinabro **confere cada ação** (campo, opção, limite, coluna) e só aplica o que você marcar. Sem chave de API e sem a TI; cada usuário usa a sua conta do Copilot. Detalhes, privacidade e o caminho para ligar o Copilot por API (com a TI): `ESPECIALISTA_COPILOT.md`. Base para o Copilot Studio: `Base_de_conhecimento_Cinabro.md`.

## Aplicativo no navegador (sem editar script)

Para quem não quer mexer em código: abra o **Cinabro** (laboratório de gráficos) no navegador, carregue o CSV e ajuste tudo com cliques.

- **Como abrir:** dois cliques em **`abrir_app.bat`** (Windows), ou no RStudio abra `abrir_app.R` e rode (ou `shiny::runApp("app_shiny")`). Na primeira vez ele instala o pacote *shiny*. O `.bat` procura o R sozinho (PATH, registro do Windows, `Program Files`, `AppData\Local\Programs\R`); se não achar, pergunta o caminho do `Rscript.exe` uma vez e guarda em `caminho_do_R.txt`.
- **O que tem:** os mesmos 12 blocos do `painel_de_ajustes.R` (dados, intervalos, escala, números e títulos, grade, quebra do eixo, eixo Y direito, cores/linhas/símbolos série por série, fonte, moldura e tamanho fixo da caixa, legenda, exportação), cada um com explicação e dicas, prévia que se atualiza sozinha, avisos em português, e botões para baixar **PNG, TIFF, JPEG, SVG e PDF**.
- **Repetir depois:** *Salvar configuração* (arquivo .json) e *Carregar configuração*; *Código equivalente* mostra as linhas do painel e baixa um script `.R` pronto — a ponte entre o app e o script.
- **Para o time:** basta compartilhar a pasta `graficos_R` inteira (o app usa o motor da pasta de cima e a fonte de `fontes/`).
- **Testes do app:** `Rscript app_shiny/testes_app.R` (49 testes).

## Refinos de aparência (atualização)

- **Negrito:** `negrito_geral <- TRUE` deixa TUDO em negrito (títulos, números, legenda, rótulos de dados); também por texto: `x_numeros_negrito`, `y_numeros_negrito`, `legenda_negrito`, `legenda_titulo_negrito`, `eixos_titulo_negrito`, `titulo_grafico_negrito`.
- **Caixa do gráfico fixa por padrão (10 × 7,5 cm):** mudar a distância dos números, os títulos ou a legenda move esses textos, não o gráfico; a página do arquivo se ajusta. `painel_fixo <- FALSE` volta à página de `largura_cm × altura_cm`; tamanho próprio: `painel_largura_cm` / `painel_altura_cm`.
- **Grossura única:** `moldura_espessura_pt` agora vale também para os traços e as linhas dos eixos (cada eixo ainda pode ter a sua com `x_/y_ticks_espessura_pt`).
- **Rotação dos títulos dos eixos:** `x_rotacao_titulo`, `y_rotacao_titulo` (0 = horizontal; padrão do Y = 90) e `y2_rotacao_titulo`.
- **Quebra de eixo:** as barras `//` ficaram curtas (2,5 × 3 pt) para não encostar nos números; `quebra_marca_largura_pt`, `quebra_marca_altura_pt`, `quebra_marcas`.
- **Grade:** nos traços grandes (`grade_x`, `grade_y`) e nos pequenos (`grade_menor_x`, `grade_menor_y`), cada grupo com tipo, cor, grossura e opacidade; a menor precisa de traços pequenos (`x_ticks_menores` ≥ 1).
- **Fontes:** o app lista **todas as fontes do computador (systemfonts)**, com busca, e aceita uma fonte de arquivo `.ttf`/`.otf`. No script: `listar_fontes()` e `fonte <- "Nome da fonte"`.

## Idiomas: português (BR), English e Español

- O app e as mensagens do motor falam **três idiomas**. No cabeçalho há o **seletor de idioma**: ao trocar, a página recarrega em 2 a 4 segundos e **o seu trabalho continua** (dados, tipo de gráfico, ajustes e abas voltam sozinhos, sem perguntar). O idioma escolhido fica guardado no navegador (cookie), e também vale o endereço `http://cinabro.localhost:8421/?idioma=en` (ou `es`).
- **Por que não trava:** a tela de cada idioma é montada **uma única vez** (o português ao abrir o programa; o inglês e o espanhol na primeira vez que alguém os pede, cerca de 1 segundo) e fica guardada na memória: depois disso, abrir ou trocar de idioma custa milésimos. As mensagens do motor (avisos e erros) só são traduzidas quando aparecem.
- Traduzidos: toda a tela, os avisos, o **Dashboard** (editor, destaques escritos a partir dos números, números no formato do idioma) e as mensagens do motor. O **manual** e este LEIAME continuam em português; `README_EN.md` e `README_ES.md` são guias curtos.
- No script: `idioma <- "en"` (ou `"es"`) no `painel_de_ajustes.R`, ou `options(cinabro.idioma = "en")`. Os títulos automáticos dos eixos ("Valor", "Frequência"...) e os rótulos das estatísticas saem no idioma.
- **Texto novo no código** = escreva em português e acrescente a linha nos dois dicionários (`app_shiny/idiomas/en.json` e `es.json`; mensagens do motor em `R/02_traducoes_motor.R`). O `testes_app.R` avisa de qualquer texto que ficou sem tradução.

## Paletas e licenças

Só entram paletas de trabalhos com licença livre; os créditos e avisos estão em **`NOTICE.md`**. Foram retiradas paletas associadas a programas, revistas e marcas, e a paleta padrão agora é a `cinabro` (original, com as cores ordenadas para serem bem distintas, também para daltonismo). Nomes antigos continuam valendo (`"classico"` = `"cinabro"`).

## Novo layout: o gráfico em primeiro lugar

- **Gráfico grande e painéis sob demanda.** No lugar da lista de 14 blocos, há um **trilho de ícones** à esquerda (um ícone por assunto: dados, intervalos, escala, números, grade, quebra, eixo direito, cores, fonte, moldura, legenda, análises, formas, exportação). Cada ícone abre **um painel de cada vez**; clique de novo para fechar e dar mais espaço ao gráfico. **Maximizar** (Esc volta) esconde o trilho e o painel. O gráfico é desenhado na largura do palco, então não fica pequeno.
- **Faixa de ferramentas acima do gráfico.** Um clique liga o primeiro cartão livre: **Ajuste de curva** (linear, exponencial, potência, logarítmico, polinomial, suavizado, fórmula livre), **Média ± DP**, **Caixa de estatística**, **Texto**, **Forma** e **Figura**; o painel correspondente abre já no cartão novo para você estilizar. **Tabelas e testes** abre os resultados em números. Os botões de baixar ficam na mesma faixa.
- **Edição dentro do gráfico.** Passe o mouse sobre o **título** ou sobre o **nome de um eixo**: aparece uma zona clicável; clique e abre uma caixinha com o texto, o negrito e o tamanho. (Mover e redimensionar a legenda com o mouse continua como antes.)
- Os campos, as regras e o código gerado são os mesmos; só mudou a forma de chegar neles. Cartões incompletos (figura sem arquivo, fórmula sem fórmula) esperam ser preenchidos, sem dar erro.

## Auditoria de desempenho (diagnóstico e registro de uso)

- **Diagnóstico**: abra `ferramentas/diagnostico_cinabro.R` no RStudio e rode (Source). Ele confere versões do R e dos pacotes, mede o tempo de cada gráfico e o crescimento de memória, e grava `diagnostico_cinabro_resultado.txt` na mesma pasta. Antes: R 4.5 ou mais novo, reiniciar o RStudio e rodar `00_instalar_pacotes.R`.
- **Registro de uso**: o aplicativo anota em `%LOCALAPPDATA%\Cinabro\log\app.log` (Windows) quando abre/fecha, quanto cada gráfico demora, memória, arquivos temporários e erros. Não grava seus dados nem o conteúdo do gráfico. Se a tela ficar cinza, envie o final desse arquivo.
- A prévia antiga é apagada ao desenhar a nova (antes ficava acumulando na pasta temporária).
- **Fase 1 da auditoria (feita):**
  - **Limites nos campos:** o servidor passa a aplicar o mínimo e o máximo de cada campo (o navegador deixa digitar qualquer número; 10 milhões de "traços menores" enchia o R de memória e letra de tamanho negativo travava por 15 s). O valor é corrigido e um aviso diz qual campo ficou em qual valor. Sem máximo declarado: 500 pt (tamanhos em pt), 300 cm (tamanhos em cm), 1e9 (demais).
  - **Prévia reduzida:** acima de 5 mil linhas, a prévia (só ela) desenha uma amostra que guarda picos e vales, e um aviso "Prévia simplificada: N de M linhas" aparece sob o gráfico. Os arquivos baixados e as tabelas de estatística usam **todas** as linhas. Não reduz com ajuste, média ± DP ou caixa de estatística ligados, nem em barras/boxplot/histograma. Medido: 50 mil linhas de ~30 s para ~1,4 s por atualização; 200 mil, de 76 s para ~1,1 s.
  - **Um gráfico só por atualização** (desenho e medidas da legenda, dos títulos e das caixas usam o mesmo): 13 pontos, de ~1,15 s para ~0,75 s.
  - **Tela montada uma vez** ao abrir o programa (antes, ~1,8 s com o R parado a cada aba ou recarga; agora a página sai em ~3 ms) e **aquecimento**: um gráfico pequeno é desenhado ao abrir, para o primeiro gráfico de verdade sair rápido.
  - **O R não fecha mais por uma queda curta:** espera 10 minutos sem nenhuma aba aberta (antes, 6 s). Botão **Sair** no cabeçalho encerra na hora. Endereço `http://127.0.0.1:8421`.
  - **Figuras leves:** uma figura de 4 megapixels ocupa ~17 MB (antes 138 MB), é lida em 0,1 s e desenhada sem conversão (antes 4 s a cada atualização); a memória guarda no máximo 3 figuras.
  - **Registro de uso:** o `app.log` agora anota os nomes dos campos em uso (não os valores) em cada gráfico, para sabermos o que a equipe realmente usa.
- **Fase 2 da auditoria (feita): menos blocos, menos tela.**
  - **7 painéis em vez de 14 blocos** (os blocos viraram *seções*; os textos mais antigos deste LEIAME ainda falam em "bloco N"): **1 Dados** (bloco 1) · **2 Eixos, escala e grade** (blocos 2 a 7: intervalos, escala, números e títulos, grade, quebra do eixo Y, eixo Y da direita) · **3 Cores, linhas e símbolos** (bloco 8) · **4 Fonte e tamanhos de texto** (bloco 9) · **5 Legenda** (bloco 11) · **6 Análises e anotações** (blocos 13 e 14) · **7 Tamanho e exportação** (blocos 10 e 12).
  - **Seções recolhidas:** em cada painel só a seção principal começa aberta; o **eixo Y da direita** e a **quebra do eixo** ficam recolhidos e ganham o selo **"ligado"** quando estão em uso. Cada seção tem o seu "Congelar".
  - **Cartões sob demanda:** os 19 cartões (ajustes, traços, caixas de estatística, formas e figuras) não são mais montados com a tela; cada um nasce quando você o adiciona pela faixa de ferramentas (ou quando uma configuração ou aba guardada precisa dele). A tela caiu de 695 para 232 campos e de 512 KB para 175 KB; os 481 painéis condicionais viraram 21.
  - **Cabeçalho de ~52 px** (era 112): o gráfico ganha ~60 px de altura.
  - **Retirados:** "Mostrar outra aba ao lado" e "Copiar modelo / Colar modelo..." (o **Salvar/Carregar configuração** faz o mesmo e continua).
  - **Fontes:** a lista continua com todas as fontes do computador, com busca (não precisou de lista curta). **Paletas:** 12 (escolha sua).
  - **Corrigido:** um erro no JavaScript (botão Sair) fazia o resto do script não rodar (trilho, caixas móveis, edição no gráfico) na versão da Fase 1. Agora há um teste que confere o JS e roteiros no navegador em `ferramentas/teste_navegador/`.

## Caixas que se movem, caixa de estatística separada e curva externa

- **Tudo se move com o mouse.** Figuras anexadas, textos, formas (retângulo, elipse, triângulo, polígono...), caixas de estatística e a legenda aparecem com uma **moldura tracejada sempre visível** sobre a prévia. **Clique** para selecionar (a moldura fica vermelha e ganha **alças nos 4 cantos e nos 4 lados**); **arraste** para mudar de lugar — uma "sombra" do conteúdo acompanha o mouse, e ao soltar o gráfico se refaz; **puxe uma alça** para mudar o tamanho (canto: nos textos e nas caixas de estatística muda o tamanho da letra, nas figuras sem altura mantém a proporção; **Shift** no canto mantém a proporção em qualquer caixa; lado: largura ou altura livres, inclusive em texto e figura (que passam a ter tamanho próprio); no polígono estica os vértices). Quando várias caixas se sobrepõem, as menores ficam por cima das maiores, então nada fica escondido. Com a caixa selecionada, as **setas** do teclado dão o ajuste fino (2 px; com Shift, 10 px). Um clique sem arrastar abre a **edição rápida** (conteúdo, tamanho, negrito, cor); "Todas as opções" abre o cartão completo. Os valores caem nos campos do cartão (posição X/Y, largura, tamanho do texto), então o que você arrastou também vai para o código e para a configuração salva — não precisa digitar coordenada. Liga e desliga em **Mover legenda e caixas com o mouse**.
- **Limites:** vale para caixas em "fração da caixa do gráfico" e também para as em "unidades dos eixos" (aí o arrasto grava x, y, largura e altura na unidade dos eixos), desde que os eixos sejam contínuos e sem escala log/data; em gráficos com quebra de eixo ou vários painéis empilhados não há moldura (use os campos). Figura girada: a moldura mostra a caixa sem girar.
- **Regra dos números:** ao pôr um **ajuste de curva** (faixa de ferramentas) o programa liga também uma **caixa de estatística** só dele (equação e R²); ao pôr **Média ± DP**, uma caixa com n, média e desvio. Os valores não ficam colados na linha (o campo "Escrever o valor ao lado de cada traço" começa desligado). Cada caixa tem o seu cartão (itens, casas decimais, tamanho, negrito, cor, fundo, borda, sombra) e começa pequena, no canto de baixo à direita.
- **Curva externa** (Ajuste de curva > Curva externa; `tipo = "externa"` no script): desenha por cima dos dados uma curva que você já tem, **sem ajustar nada**: cole os **pontos X,Y** (duas colunas do Excel/Origin) ou escreva a **fórmula** com os **valores dos parâmetros**. R², RMSE e n comparam a curva com a série escolhida; uma caixa de estatística pode mostrar isso (`itens = c("equacao", "r2", "rmse")`).
- **Detalhe técnico:** cada item de cartão leva o número do cartão (`cartao`) para ligar a moldura ao cartão e a caixa de estatística ao ajuste (campo "Quais ajustes entram" usa o número do cartão); o código equivalente não mostra esse número. Corrigido de passagem: "barras de erro em cada X" (replicatas) falhava fora do conjunto de testes.

## Nova identidade visual (logo e cores)

- **Cores:** `#B3262E` (vermelho-cinábrio), `#F5EBDD` (creme), `#20242B` (tinta), `#C96A4A` (terracota) e `#2F6670` (azul-petróleo). O **creme é o fundo da página**; o **branco fica só na caixa do gráfico**. Os cartões usam um creme mais claro derivado do fundo. A paleta de gráficos `identidade` traz as mesmas cores (sem o creme).
- **Logo:** o emblema (anel, curva de ajuste e pontos) foi **vetorizado** (`identidade/emblema.svg`, fundo transparente, só as 5 cores) e aparece no cabeçalho do app, no ícone da aba e no atalho do Windows (`icone.ico`). **Letreiro:** o nome "CINABRO" em *Titan One* (contorno, sombra terracota e sombra suave) e a frase em latim em *Kaushan Script* (letra de pincel), com fio e pontos nas cores da paleta, no cabeçalho do app; versões em PNG transparente em `identidade/` (fontes livres SIL OFL, em `fontes/Letreiro/`; veja `NOTICE.md`). Detalhes e origem do desenho em `identidade/LEIAME.md`.

## Terceira rodada: ajustes, estatísticas, formas, congelar blocos e abas

- **Bloco 13 — Ajustes e estatísticas** (gráficos de pontos, linhas e áreas com X numérico). Quatro cartões de **curva de ajuste**: linear (com opção de passar pela origem), exponencial, potência, logarítmico, polinomial (grau 1 a 8), suavizado (*loess*) e **fórmula livre** (`a*exp(-b*x) + c`, `a/(1 + exp(-k*(x - x0)))`...; só funções matemáticas são aceitas — nada de comandos do R). Cada curva tem cor, tipo de linha (contínua, tracejada...), grossura, opacidade, trecho desenhado e **faixa do intervalo de confiança**. Três cartões de **traços de média/mediana com desvio padrão, erro padrão, IC 95% ou mínimo–máximo** (linhas atravessando o gráfico, área pintada, valores escritos; ou barras de erro em cada X com replicatas), com cor, grossura e tipo de cada traço. Três **caixas de estatística** livres como a legenda: escolha o que escrever (n, média, mediana, DP, EP, soma, mín., máx., variância, CV, quartis, IC 95%; equação, R², R² ajustado, RMSE, AIC, BIC, valor de p do modelo, parâmetros ± erro, valores de p; correlações de Pearson/Spearman/Kendall, Shapiro-Wilk, teste t, Wilcoxon, teste F, ANOVA, Kruskal-Wallis, Tukey, Bartlett, Fligner-Killeen), com fundo, borda (reta ou **arredondada**), tipo e grossura da borda, **sombra**, posição, tamanho e cor do texto. Os cálculos usam o R base (`lm`, `nls`, `loess`, `aov`, `TukeyHSD`...) e **todos** os dados, também os do eixo Y2 e os que a quebra de eixo esconde. Há ainda o botão **Calcular as tabelas** (resumo, ajustes, parâmetros e testes) e **Baixar em CSV**. No script: `estatisticas(dados, cfg)` devolve as mesmas tabelas.
- **Bloco 14 — Caixas de texto e polígonos:** seis cartões de forma: caixa de texto, retângulo, retângulo arredondado, elipse, triângulo, losango, hexágono, estrela e **polígono livre** (vértices `x,y; x,y; ...`), com texto (aceita `m^{2}` e `H_{2}O`), cor e opacidade do preenchimento, cor, grossura e tipo da borda, cantos arredondados, sombra, giro e camada (na frente ou atrás dos dados). A posição e o tamanho valem em **fração da caixa do gráfico** (0 a 1) ou nas **unidades dos eixos** (a forma acompanha os dados).
- **Figuras anexadas (bloco 14, cartões "Figura"):** campo para **enviar um PNG ou JPEG** (logotipo, esquema, foto da amostra) e colocá-lo sobre o gráfico: posição e tamanho em fração da caixa ou em unidades dos eixos, altura vazia = mantém a proporção, ponto de ancoragem, opacidade, giro, contorno e camada (na frente ou atrás dos dados); PNG com fundo transparente funciona. Precisa dos pacotes `png` e `jpeg` (o `00_instalar_pacotes.R` instala). A figura fica só na sessão do app: **não vai no modelo copiado nem na configuração salva** (anexe de novo ao reabrir); cada aba guarda as suas, e o código equivalente cita o nome do arquivo enviado (ponha-o ao lado do script). No script: `imagens <- list(list(arquivo = "logo.png", x = 0.98, y = 0.98, ancora = "sup_dir", largura = 0.15))`.
- **No script (`painel_de_ajustes.R`)**: as variáveis `ajustes`, `marcas_estatisticas`, `caixas_estatisticas`, `formas` e `imagens` (listas de itens; veja as opções em `01_config.R`). O exemplo 32 de `05_exemplos.R` usa tudo junto.
- **Congelar:** cada bloco tem um tic **Congelar** no cabeçalho. Um bloco congelado não volta ao padrão em **Restaurar tudo**, não muda ao aplicar um modelo colado e **passa para as abas novas** — assim, para fazer outro gráfico com a mesma fonte, moldura e cores, congele esses blocos e crie uma aba nova.
- **Levar as configurações de um gráfico para outro:** **Salvar configuração** e **Carregar configuração** (também guardam as seções congeladas). Os botões "Copiar modelo" e "Colar modelo..." e a opção "Mostrar outra aba ao lado" foram retirados na Fase 2 da auditoria (faziam o mesmo que salvar/carregar e dobravam o custo de cada atualização).
- **Barras de erro (média ± desvio padrão):** no painel **Dados**, escolha o tipo "Pontos" (ou linha), deixe a coluna da **média** em Y e coloque a coluna do **desvio padrão** em **"Colunas de erro (± desvio padrão)"**. A 1ª coluna de erro vale para a 1ª série, a 2ª para a 2ª, e assim por diante; a coluna de erro **não** é desenhada como série. Aparecem então o lado (dois lados, só para cima, só para baixo), a grossura e a largura do chapéu. O eixo cresce sozinho para caber a barra. No script: `erro_por_serie <- c("Media" = "DP")` (mais `erro_lado`, `erro_espessura_pt`, `erro_chapeu_pct`); erros diferentes para cima e para baixo e erro em X só pelo `cfg$series[[...]]` (`coluna_erro_inferior`, `coluna_erro_superior`, `coluna_erro_x`).
- **Abas:** no alto, uma aba por gráfico, cada uma com os seus dados e as suas configurações; **+ Nova aba** (só com os blocos congelados), **Duplicar**, **Renomear** e **×** para fechar. Atenção: você **edita um gráfico por vez** — para editar o outro, clique na aba dele (a troca guarda e devolve tudo). **Troca refeita:** a aba nova só recebe os campos que *diferem* da anterior (antes eram os 646, ~10 s; agora cerca de 1 s para abrir a aba e ~3 s para voltar a um gráfico já com a prévia desenhada).

## Segunda rodada de ajustes (app e motor)

- **Listas de colunas (Y e Y2):** a lista suspensa não é mais cortada pelo bloco; tem **"Selecionar todas"** e **"Limpar"**, e a coluna do eixo X não aparece como série.
- **Tipo de arquivo (bloco 12):** marque PNG, TIFF, JPEG, SVG, PDF (e EMF, se o pacote *devEMF* estiver instalado): o cartão *Baixar* mostra um botão para cada tipo marcado. Novo: `fundo_transparente <- TRUE`.
- **Legenda:** `legenda_direcao` ("vertical" = um embaixo do outro, "horizontal" = lado a lado numa linha), `legenda_n_colunas` e novo `legenda_n_linhas` (ex.: horizontal em 2 linhas).
- **Guia visual:** `Guia_Visual_Cinabro.pdf` (21 páginas, com imagens e ícones) explica a tela, os 3 passos, o modo automático, 3D, paletas, dashboard, idiomas e as dúvidas mais comuns; a fonte está em `manual/guia_visual.html` (`ferramentas/guia/`).
- **Paletas (32):** valem para os gradientes do eixo Z (3D, mapa de cor, mapa de calor, mapas) **e** para a cor das séries, com busca e amostra na tela. **Do Cinabro:** a padrão `cinabro` (as cores da marca — vermelho, petróleo, tinta, terracota; as 4 primeiras são as mais diferentes entre si) e os gradientes `cinabro_degrade`, `petroleo_degrade`, `azul_degrade` e `divergente_cinabro`. **Degradês:** `brewer_Reds`, `Purples`, `Blues`, `Greens`, `Oranges`, `YlGnBu`, `YlOrRd`. **Divergentes:** `brewer_RdYlGn`, `Spectral`, `RdYlBu`, `RdBu`, `BrBG`, `PiYG` (o centro claro cai em zero sozinho quando os dados passam por zero). **Contínuas (viridis):** `viridis`, `magma`, `plasma`, `cividis`, `inferno`, `turbo`, `mako`, `rocket`. **Científicas:** `cmo_thermal`, `cmo_haline`, `cmo_algae`, `cmo_deep`, `crameri_oslo`, `crameri_batlow`. Os nomes curtos antigos do gradiente (`cinabro`, `petroleo`, `azul`, `divergente`) continuam valendo. Só entram paletas de trabalhos com licença livre (créditos em `NOTICE.md`). **Nomes que saíram da lista** (`okabe_ito`, `marca`, `tol_*`, `brewer_Set1`, `cmo_matter`...) ainda funcionam: o motor usa a paleta mantida mais parecida e avisa. **Criar a minha paleta:** no app, cole códigos de cor, edite os quadradinhos, inverta a ordem e **guarde com um nome** (fica no navegador e vai junto na configuração salva). No script: `cores_personalizadas <- c("#...", "#...")`.
- **Eixo Y direito (Y2) completo:** as mesmas opções do Y1 — traços (direção, comprimento, grossura, cor, primeiro traço), linha do eixo, números (tamanho, negrito, giro, mostrar), título (tamanho, negrito, itálico, giro) e folga. Vazio = igual ao eixo esquerdo (`y2_ticks_direcao`, `y2_numeros_tamanho_pt`, `y2_titulo_negrito`...).
- **Quebra do eixo Y completa:** botão **"Achar o maior vazio nos meus dados"**; traços pequenos e intervalo **de cada parte** (`quebra_y_ticks_menores_inferior`/`_superior`, e `quebra_y2_...` para o eixo direito); as opções do eixo direito aparecem sozinhas quando há séries no Y2.

## Atalho com ícone, sem janela de comando, e endereço bonito

- **Atalho com ícone:** um `.bat` não pode ter ícone no Windows; o jeito é um **atalho**. **Extraia o ZIP inteiro** (não rode de dentro do ZIP) e dê dois cliques em **`Criar_atalho_na_area_de_trabalho.bat`** (uma vez). Ele usa um VBScript (`criar_atalho.vbs`, sem PowerShell); se o computador bloquear, tenta o PowerShell e, por último, deixa um `Cinabro.cmd` na área de trabalho (sem ícone). O atalho "Cinabro" aparece na área de trabalho e no menu Iniciar, com o ícone do projeto (`app_shiny/www/icone.ico`, provisório). Pode fixar na barra de tarefas pelo menu de contexto do atalho.
- **Sem janela de comando:** o atalho abre o app por `iniciar_gerador_oculto.vbs` (R escondido). O R **fecha sozinho** 10 minutos depois que a última aba do navegador se fecha (e também se o navegador nunca chegar a conectar, após 3 minutos); recarregar a página, suspender o computador ou uma queda curta não encerram. O botão **Sair** (canto superior direito) encerra na hora. Com o `abrir_app.bat` a janela preta também fecha sozinha ao terminar (só pede uma tecla se o R terminar com erro). A primeira vez (ou se o R não for achado) abre o `abrir_app.bat` com janela, que instala o que falta.
- **Endereço:** `http://127.0.0.1:8421` (porta fixa; se estiver ocupada o app escolhe outra e mostra o endereço). Antes era `cinabro.localhost`, que podia falhar com proxy da empresa ou IPv6.
- **No R:** `source("app_shiny/iniciar.R"); iniciar_gerador()` (com `encerrar_ao_fechar = TRUE` o R fecha junto com a aba). A prévia do `visualizar()` agora grava `previa_do_grafico.html` (nome fixo, não números aleatórios).

## Legenda como caixa ajustável

- `legenda_largura_pt` — largura da caixa da legenda, em pt (como esticar uma caixa solta): o conteúdo escala até a caixa ter essa largura e os **símbolos, esferas e linhas acompanham a escala**.
- `legenda_espaco_texto_pt` — espaço entre o símbolo e o nome (menor = mais compacta); `legenda_largura_chave_pt` — largura do espaço do símbolo; `legenda_escala` — escala geral (agora também escala os símbolos).

## Posição da legenda: arrastar, X/Y ou coordenada do eixo

- **No app:** na prévia aparece uma **caixa tracejada verde sobre a legenda** — **arraste** para mudar a posição e puxe a **alça da direita** para mudar a largura. Os campos (bloco 11) são atualizados sozinhos. Desligue em "Arrastar a legenda" se atrapalhar.
- **Campos:** posição horizontal e vertical de 0 a 1 (`legenda_x`, `legenda_y`) ou, no lugar, a **coordenada do eixo**: `legenda_x_dados <- 2016; legenda_y_dados <- 600000` (o canto superior esquerdo da legenda fica nesse ponto; avisa se estiver fora do eixo). Não serve para eixos de categorias.
- **Com quebra de eixo:** vale a parte de cima (onde a legenda mora).

## Fonte oficial: Barlow

A **Barlow** (Barlow, Barlow Condensed e Barlow Semi Condensed; licença SIL OFL, `fontes/Barlow/OFL.txt`) é a fonte padrão. Os arquivos estão em **`fontes/Barlow/`** e são carregados sozinhos — não precisa instalar nada no Windows para PNG, TIFF, JPEG e SVG. O `graficos_R_completo.R` traz uma cópia embutida. **PDF e EMF** usam as fontes *instaladas* no Windows: para a Barlow sair no PDF, abra os `.ttf` de `fontes/Barlow` e clique em *Instalar*.

## 1. Primeira vez (5 minutos)

1. Descompacte a pasta `graficos_R` onde quiser (ex.: `Documentos`).
2. Dê dois cliques em **`graficos_R.Rproj`** (abre o RStudio já na pasta certa).
3. Abra `00_instalar_pacotes.R` e rode tudo (**Ctrl+Shift+S**). No fim deve aparecer "Tudo pronto".
   - Sem permissão de administrador? O script instala na sua pasta pessoal automaticamente.
   - Erro de download? Veja as instruções de proxy no topo do arquivo, ou peça à TI liberação de `https://cloud.r-project.org`.
4. **Recomendado:** *Tools > Global Options > General > Graphics > Backend = "AGG"*. Assim a aba Plots mostra fontes e gradientes iguais ao arquivo final.
5. Rode `05_exemplos.R` (Ctrl+Shift+S): gera 32 figuras de exemplo em `saida/exemplos/`.
6. No console: `galeria()` gera `saida/galeria_referencia.pdf` com símbolos, tipos de linha, paletas, ticks, gradientes e um exemplo de cada tipo.

## 2. Uso diário

Abra `03_executar.R`, troque o nome do CSV e rode linha a linha (**Ctrl+Enter**):

```r
source("01_config.R"); source("02_motor.R")
dados <- ler_csv("dados/meu_arquivo.csv")    # relatório de leitura no console
cfg$grafico$tipo <- "linha_pontos"
cfg$eixo_x$inicio <- 0; cfg$eixo_x$fim <- 100
cfg$eixo_x$ticks_modo <- "incremento"; cfg$eixo_x$incremento <- 20
g <- plotar(dados, cfg)
visualizar(g)        # prévia com o tamanho e as fontes reais do arquivo final
salvar(g, cfg)       # grava em saida/ nos formatos de cfg$exportacao$formatos
```

### 2.1 Painel de ajustes (jeito mais fácil)

Em vez de escrever `cfg$eixo_x$...`, abra **`painel_de_ajustes.R`** (no script único, é a PARTE 3), preencha `ARQUIVO_CSV` e mude só o que quiser. `NULL` = padrão. Dê *Source* e o gráfico é gerado e salvo. Categorias: arquivo e tipo, **escala**, **ticks**, números e títulos, **grade**, **quebra do eixo Y**, **cores**, fonte, legenda e moldura, exportação. Exemplos:

```r
x_inicio <- 2015; x_fim <- 2026; x_folga_pct <- 4     # escala: limites e folga nas pontas
recortar_nos_limites <- FALSE                         # pontos das pontas aparecem inteiros
x_intervalo <- 1                                      # ticks: todos os anos
x_ticks_menores <- 0; y_ticks_menores <- 0            # sem ticks menores
grade_x <- TRUE; grade_y <- TRUE                      # grade nos ticks maiores
grade_tipo <- "dashed"; grade_cor <- "#1F4E9E"; grade_opacidade <- 0.35
quebra_ativar <- TRUE                                 # acha sozinho o maior vazio entre os dados
cores_por_serie <- c("WORLD" = "#000000", "BRAZIL" = "#1F4E9E")
```

**Ajuda dentro do R:** `ajuda()` lista os blocos; `ajuda("eixo_x")` mostra cada parâmetro com as OPÇÕES e um exemplo de comando; `ajuda("tipos")` resume os tipos de gráfico. Apelidos funcionam: `ajuda("y2")`, `ajuda("violino")`, `ajuda("legenda")`.

**Errou um nome?** O template avisa e sugere: *"Parâmetro cfg$eixo_x$incremeto não existe. Você quis dizer cfg$eixo_x$incremento?"*.

## 3. Números: sempre ponto decimal

- A leitura detecta sozinha separador (`,` `;` tab `|`), codificação (UTF-8, latin1/Excel ou UTF-16 = "Texto Unicode" do Excel) e **vírgula decimal**, e converte tudo para ponto: `1.234,5` → `1234.5`.
- Valores como `n.d.` numa coluna numérica viram vazio (NA) e o relatório avisa a linha **do arquivo**.
- Linha com **mais ou menos campos** que o cabeçalho gera um aviso (antes, dados podiam ser embaralhados em silêncio).
- Colunas de **datas** (`2024-03-15`, `15/03/2024`, `15/03/2024 14:30`) aparecem como "data" no relatório e viram eixo de tempo (seção 3.1).
- Todos os rótulos dos gráficos saem com ponto decimal. Para forçar: `cfg$dados$decimal_virgula <- TRUE` (ou `FALSE`).

### 3.1 Eixo de datas e horas

Se a coluna X de um gráfico de pontos/linhas/áreas for uma data, o eixo passa a ser **proporcional ao tempo** (um intervalo de 1 mês ocupa o dobro de 15 dias), com ticks "redondos" (dias, semanas, meses, anos, horas). Veja o exemplo 31.

```r
cfg$eixo_x$ticks_modo <- "incremento"; cfg$eixo_x$incremento <- "1 mes"    # "2 semanas", "6 horas", "1 ano"...
cfg$eixo_x$inicio <- "01/01/2024"; cfg$eixo_x$fim <- "31/12/2024"
cfg$eixo_x$formato_rotulo_data <- "%d/%m/%Y"      # como as datas aparecem nos ticks
cfg$eixo_x$formato_data <- "%m/%d/%Y"             # só se o CSV for mês/dia/ano (o padrão é dia/mês/ano)
cfg$eixo_x$tempo <- FALSE                         # trata a coluna como categorias de texto (comportamento antigo)
```

## 4. O que eu quero mudar → qual parâmetro

| Quero… | Comando |
|---|---|
| Trocar o tipo de gráfico | `cfg$grafico$tipo <- "boxplot"` (ver `ajuda("tipos")`) |
| Escolher as colunas | `cfg$grafico$coluna_x <- "Tempo"`; `cfg$grafico$colunas_y <- c("A","B")` |
| Limites do eixo | `cfg$eixo_y$inicio <- 0; cfg$eixo_y$fim <- 50` |
| Intervalo entre ticks | `cfg$eixo_x$ticks_modo <- "incremento"; cfg$eixo_x$incremento <- 10` |
| Ticks menores | `cfg$eixo_x$n_menores <- 4` (log10: use 8) |
| Ticks para dentro / fora / cruzando | `cfg$eixo_x$direcao_maiores <- "dentro"` (`"fora"`, `"ambos"`, `"nenhum"`) |
| Comprimento e espessura dos ticks | `comprimento_maiores_pt`, `comprimento_menores_pt`, `espessura_ticks_pt` |
| Caixa fechada com ticks nos 4 lados | `cfg$caixa$fechada <- TRUE; cfg$caixa$ticks_espelhados <- TRUE` |
| Traços que caem exatamente nas pontas do eixo | `cfg$caixa$ticks_nas_pontas <- "auto"` (padrão: somem com moldura fechada, para não sobrar um "dentinho" além do canto) ou `"mostrar"` / `"ocultar"` |
| Espessura da moldura | `cfg$caixa$espessura_pt <- 1.5` |
| Escala log / invertida | `cfg$eixo_x$escala <- "log10"`; `cfg$eixo_x$inverter <- TRUE` |
| Formato dos números | `cfg$eixo_y$casas_decimais <- 2`; `notacao <- "cientifica"`, `"potencia10"`… |
| Mostrar 100 em vez de 100000 (÷ 1000) | `cfg$eixo_y$fator_divisao <- 1000` e no título `cfg$eixo_y$titulo <- "Intensidade (×10^{3} u.a.)"` |
| Título em negrito (eixos / título do gráfico) | `cfg$eixo_y$negrito_titulo <- TRUE`; `cfg$eixo_x$negrito_titulo <- TRUE`; `cfg$titulos$negrito_titulo <- TRUE` (funciona também com expoente) |
| Texto no lugar dos números | `ticks_modo <- "manual"; ticks_manuais <- c(0,5,10); rotulos_manuais <- c("a","b","c")` |
| Sobrescrito / subscrito | `cfg$eixo_x$titulo <- "Área (m^{2})"` ; `"CO_{2} (ppm)"` |
| Cor de uma série | `cfg$series[["Amostra A"]] <- list(cor = "#D62728")` |
| Paleta automática | `cfg$cores$paleta <- "brewer_YlOrRd"` (veja `mostrar_paletas()`) |
| Gradiente de 2 cores | `cfg$cores$preenchimento <- "gradiente"; cfg$cores$gradiente_cor2 <- "white"` |
| Gradiente por série | `cfg$series[["A"]] <- list(cor = "navy", cor2 = "skyblue")` |
| Espessura / tipo da linha | `cfg$serie_padrao$linha_espessura_pt <- 2; linha_tipo <- "dashed"` |
| Símbolo e tamanho | `cfg$series[["A"]] <- list(simbolo = 22, tamanho_simbolo_pt = 8)` |
| Barras de erro | `cfg$series[["A"]] <- list(coluna_erro = "Desvio A")` |
| Mover a legenda | `cfg$legenda$posicao <- "dentro"; dentro_x <- 0.95; dentro_y <- 0.05` |
| Apagar a legenda | `cfg$legenda$mostrar <- FALSE` |
| Apagar um item da legenda | `cfg$series[["B"]] <- list(mostrar_na_legenda = FALSE)` |
| Renomear item da legenda | `cfg$series[["B"]] <- list(nome_legenda = "Amostra B (25 °C)")` |
| Moldura na legenda | `cfg$legenda$moldura <- TRUE; cfg$legenda$fundo <- "white"` |
| Fundo, borda e sombra da legenda | `cfg$legenda$fundo <- "white"; cfg$legenda$fundo_opacidade <- 0.8; cfg$legenda$sombra <- TRUE` (no painel: bloco 11, `legenda_canto`, `legenda_sombra_*`) |
| Legenda dentro da caixa, maior/menor, distância da borda | `cfg$legenda$escala <- 0.8; cfg$legenda$distancia_pt <- 8` (a legenda "dentro" que passa da caixa é reduzida sozinha; `ajustar_caixa <- FALSE` desliga). Painel: `legenda_escala`, `legenda_canto`, `legenda_distancia_pt` |
| Gráfico em tamanho padrão | `cfg$caixa$painel_largura_cm <- 9; cfg$caixa$painel_altura_cm <- 6.5` — a caixa tem sempre esse tamanho e a página se ajusta ao conteúdo (`exportacao$ajustar_pagina`) |
| Distância entre título e números dos eixos | `cfg$eixo_y$distancia_titulo_pt <- 8` (também `eixo_x`, `eixo_y2`; no painel `y_distancia_titulo_pt`...) |
| Todos os pontos quadrados / formas à escolha | `cfg$cores$incrementar_simbolo <- FALSE; cfg$serie_padrao$simbolo <- "quadrado"` ou `cfg$cores$simbolos_ordem <- c("quadrado", "circulo")`. Painel: `simbolo_forma <- "quadrado"` |
| Bolinha 3D (esfera) | `cfg$series[["A"]] <- list(simbolo = "esfera")`; luz em `cfg$serie_padrao$esfera_luz`. Painel: `simbolo_forma_por_serie <- c("A" = "esfera")` |
| Grade | `cfg$grade$maior_y <- TRUE` |
| Grade com tipo, cor e transparência | `cfg$grade$maior_x <- TRUE; tipo_maior <- "dashed"; cor_maior <- "#1F4E9E"; opacidade_maior <- 0.4` |
| Linha de referência | `cfg$referencias <- list(list(eixo = "y", valor = 0, tipo = "dashed"))` |
| Texto / seta / faixa | `cfg$anotacoes$textos`, `$setas`, `$faixas` (ver `ajuda("anotacoes")`) |
| Eixo Y à direita pelo painel (bloco 7) | `y2_series <- "Temperatura"; y2_inicio <- 0; y2_fim <- 40; y2_intervalo <- 5; y2_cor <- "#C00000"; y2_titulo <- "Temperatura (°C)"` |
| Eixo Y à direita | `cfg$eixo_y2$ativo <- TRUE` + `cfg$series[["B"]] <- list(eixo = "y2")` (com ticks menores: `cfg$eixo_y2$n_menores`) |
| Eixo X como datas / horas | automático; `cfg$eixo_x$incremento <- "1 mes"`, `inicio <- "01/01/2024"`, `formato_rotulo_data <- "%d/%m/%Y"` (seção 3.1) |
| Ligar os pontos da esquerda para a direita | `cfg$linhas$ordenar_x <- TRUE` (padrão: segue a ordem das linhas do CSV) |
| Rótulos da pizza sobrepostos | já são afastados sozinhos; para desligar: `cfg$pizza$rotulos_afastar <- FALSE` |
| Ajuste fino da pizza (raio dos rótulos, linha guia) | `cfg$pizza$rotulos_raio_dentro`, `rotulos_raio_borda`, `linha_guia_espessura_pt`, `linha_guia_recuo`, `rotulos_margem` |
| Pontos do boxplot (enxame), bordas, tamanho do "n =" | `cfg$boxplot$enxame_resolucao`, `pontos_borda_pt`, `outliers_borda_pt`, `media_borda_pt`, `n_tamanho_pt` |
| Folga interna da legenda | `cfg$legenda$margem_interna_pt <- c(4, 6, 4, 6)` |
| Tamanho dos traços "//" da quebra de eixo | `cfg$quebra$marca_largura_pt`, `marca_altura_pt` |
| Tamanho dos tracinhos do rug | `cfg$distribuicao$rug_comprimento_pt`, `rug_espessura_pt` |
| Gráficos empilhados com X fixo | `cfg$paineis$ativo <- TRUE` + `cfg$paineis$lista` (ver exemplos 25 e 26) |
| Quebra no eixo Y | `cfg$quebra$ativo <- TRUE; de <- 20; ate <- 80`; estilo contínuo (uma moldura só, com `//` nas bordas): `cfg$quebra$estilo <- "continuo"` (padrão: `"separado"`) — não sabe qual trecho? `sugerir_quebra(dados)` acha o maior vazio e imprime as linhas prontas. Não ligar os pontos através da quebra: `cfg$quebra$ligar_atraves <- FALSE`; números das bordas se sobrepondo: `cfg$quebra$espaco_pt <- 14` |
| Fonte | `cfg$texto$fonte <- "Arial"; cfg$texto$tamanho_base_pt <- 10` |
| Tamanho e formato do arquivo | `cfg$exportacao$largura <- 8.5; altura <- 6; formatos <- c("tiff","pdf"); dpi <- 600` |
| Reaproveitar o visual | `salvar_estilo(cfg, "meu")` e depois `cfg <- carregar_estilo("meu", cfg)` |
| Mesmo gráfico para vários CSVs | `exportar_lote("dados", cfg)` |
| Voltar tudo ao padrão | `resetar_cfg()` |

## 5. Onde achar cada recurso

| Recurso | Aqui |
|---|---|
| Símbolo, linha e preenchimento | `cfg$serie_padrao` (todas as séries) e `cfg$series[["nome"]]` (uma) |
| Preenchimento em degradê de 2 cores | `cfg$cores$preenchimento = "gradiente"`, `gradiente_cor2`, `gradiente_direcao` |
| Cor e símbolo automáticos por série | `cfg$cores$paleta`, `incrementar_simbolo`, `incrementar_tipo_linha` |
| Escala do eixo (início, fim, tipo, intervalo, traços pequenos, primeiro traço) | `cfg$eixo_x$inicio`, `fim`, `escala`, `incremento`, `n_menores`, `primeiro_tick` |
| Linha e traços do eixo (para dentro/fora/ambos, comprimento, grossura) | `direcao_maiores`, `direcao_menores`, `comprimento_*_pt`, `espessura_ticks_pt` |
| Números do eixo (casas decimais, dividir por, prefixo/sufixo, rotação) | `casas_decimais`, `fator_divisao`, `prefixo`, `sufixo`, `rotacao_rotulos` |
| Título, grade, linhas de referência, quebra do eixo | `titulo`, `cfg$grade`, `cfg$referencias`, `cfg$quebra` |
| Moldura fechada | `cfg$caixa` |
| Dois eixos Y | `cfg$eixo_y2` |
| Gráficos empilhados / combinados | `cfg$paineis` |
| Boxplot (caixa, bigodes, percentis, outliers, entalhe, meia caixa, violino) | `cfg$boxplot` |
| Pizza (destacar fatia, rosca, ângulo inicial, rótulos, agrupar fatias pequenas) | `cfg$pizza` |
| Histograma (largura da barra, curva normal/kernel) | `cfg$distribuicao` |
| Estilo salvo / modelo | `salvar_estilo()` / `carregar_estilo()` em `estilos/` |
| Exportação (tamanho, DPI, formato) | `cfg$exportacao` |

## 6. Arquivos

| Arquivo | Para quê |
|---|---|
| `00_instalar_pacotes.R` | instala/atualiza pacotes (uma vez) |
| `01_config.R` | **todos** os parâmetros, cada um com descrição, OPÇÕES e EX. |
| `02_motor.R` | carregador do motor (não precisa editar). Você continua dando um único `source("02_motor.R")` |
| `R/` | o código do motor, um assunto por arquivo (leitura, eixos, tema, um arquivo por tipo de gráfico, exportação...). **Mantenha a pasta junto do `02_motor.R`** |
| `03_executar.R` | seu roteiro de trabalho |
| `04_catalogo.R` | `ajuda()`, `galeria()`, `mostrar_paletas()` |
| `R/21_ajustes.R`, `R/22_formas.R`, `R/23_imagens.R` | ajustes de curva, estatísticas e testes; caixas de estatística, textos, polígonos e figuras anexadas |
| `05_exemplos.R` | 32 exemplos prontos (um de cada tipo/recurso) |
| `06_testes.R` | 208 testes automáticos — rode depois de qualquer alteração no motor |
| `painel_de_ajustes.R` | **o painel**: variáveis simples por categoria (escala, ticks, grade, quebra, cores...). Veja a seção 2.1 |
| `07_verificar_windows.R` | confere fontes Arial/Times, PDF e gradiente no seu computador (seção 8) |
| `estilos/` | estilos salvos: `publicacao_classico`, `apresentacao`, `padrao_cientifico` |
| `dados/` | CSVs de exemplo (inclui um CSV de Excel em português com `;` e vírgula) |

## 7. Limitações conhecidas

- Gradientes exigem R ≥ 4.2 e não existem em EMF (o arquivo EMF sai com cor sólida, com aviso).
- No Windows, a aba Plots do RStudio só mostra gradientes com o backend **AGG** (passo 1.4). `visualizar()` e `salvar()` sempre funcionam.
- Eixo Y2 é linear. Quebra de eixo só no Y (não existe quebra do eixo X). O eixo de datas vale para pontos, linhas e áreas (em barras, pizza e boxplot a data continua sendo texto).
- Com datas, o fuso é sempre UTC (sem horário de verão) e o dia vem antes do mês, salvo `formato_data`.
- Sem gráficos 3D, mapas de contorno ou rótulos nos ticks menores.
- Interface com botões (Shiny) não incluída: é a "Fase 2" opcional descrita no prompt.

## 7. Mudou algo no seu `cfg`? Compatibilidade

Todos os nomes de parâmetros e funções da versão anterior continuam valendo. Parâmetros novos têm valor padrão que mantém o comportamento antigo (exceções: colunas de datas agora viram eixo de tempo — desligue com `cfg$eixo_x$tempo <- FALSE` — e rótulos de pizza que se sobrepunham agora são afastados). Se você substituir um bloco inteiro (`cfg$quebra <- list(...)`) ou usar um estilo salvo antes desta versão, os parâmetros que faltarem são completados com os padrões do `01_config.R`.

## 8. Verificação no Windows (uma vez, 1 minuto)

O template foi desenvolvido e testado em Linux. No Windows, abra o projeto (`graficos_R.Rproj`) e rode `07_verificar_windows.R` (Ctrl+Shift+S). Ele checa as versões dos pacotes, se as fontes **Arial** e **Times New Roman** existem, gera `saida/verificacao/arial.pdf|png` e `times.pdf|png` com gradiente e acentos, e imprime uma tabela OK/ATENÇÃO. Depois **abra os arquivos e confira com os olhos** (os passos estão no fim da saída). Também rode `06_testes.R`: deve terminar com `0 FALHOU`.

## Instalador do Windows (Cinabro-Setup)
Um único `Cinabro-Setup-<versão>.exe` (~125 MB): instala só para o usuário (sem administrador) um **R 4.5 portátil**, os **pacotes em versões fixas** e o app, com atalhos (menu Iniciar e área de trabalho) e desinstalador. Quem usa não precisa de R, RStudio nem internet. Ele é montado e **testado num Windows de verdade** pelo GitHub Actions (aba *Actions*, fluxo "Instalador do Windows", artefato `Cinabro-Setup-...`): testes do motor (242) e do app (80) com o mesmo R e os mesmos pacotes do instalador, gráfico em PNG/PDF/SVG, app subindo pelo lançador dos atalhos, e instalar, testar e desinstalar em silêncio. Detalhes, avisos (SmartScreen, antivírus, assinatura) e como gerar uma versão numerada (`git tag v0.1.0`): `instalador/LEIAME.md`.

**Atenção:** o nome deste repositório no GitHub é tão longo que, no Windows, o caminho passa do limite de 260 caracteres (o `git` falhou ao baixar o código no teste). O fluxo contorna isso; mas para clonar o repositório no Windows, ou baixar o ZIP do GitHub e extraí-lo, é melhor **renomear o repositório** para algo curto (ex.: `cinabro`) e extrair numa pasta curta (ex.: `C:\cinabro`).

## Primeira abertura pelo ZIP (sem instalar pacotes à mão)
Extraia o ZIP **inteiro** (de preferência numa pasta curta, ex.: `C:\cinabro`) e dê dois cliques em **`abrir_app.bat`**. Na **primeira vez** ele baixa sozinho todos os pacotes que faltam no R (21, contando os de apoio; precisa de internet e pode levar alguns minutos; aparece o andamento na janela preta). Nas vezes seguintes só confere e abre. **Não é preciso rodar o `00_instalar_pacotes.R`.** Sem permissão de gravar na pasta do R (notebook corporativo), instala na biblioteca pessoal do usuário. A lista está em `app_shiny/pacotes.R` e um teste garante que ela cobre tudo o que o código usa.
Um fluxo no GitHub (`Primeira abertura no Windows`) repete isso a cada alteração: Windows com R **sem nenhum pacote** (testado com R 4.6 e 4.5), extrai o ZIP, roda o `abrir_app.bat`, confere que instalou e abriu, e abre de novo pelo atalho sem janela. Ainda é preciso ter o **R instalado** (https://cran.r-project.org): o ZIP não leva o R junto; para isso existe o instalador (`instalador/LEIAME.md`).

## Normalidade, ANOVA e Kruskal-Wallis (comparar grupos de replicatas)
No painel **Análise**, botão **Tabelas e testes**, escolha em "Testes na tabela": **Normalidade (Shapiro-Wilk)** de cada grupo, **ANOVA** + **Tukey** (se os grupos forem normais e de variâncias parecidas) ou **Kruskal-Wallis** + **Pares de Wilcoxon com ajuste de Holm** (se não forem), e **Bartlett / Fligner-Killeen** (variâncias iguais). Sai uma tabela com estatística, valor de p e tamanho do efeito (η² na ANOVA), que pode ser baixada em CSV; os mesmos itens podem ir numa **caixa de estatística** dentro do gráfico.
**Os dados precisam ser as replicatas, não as médias:** cada coluna Y é um grupo (uma linha por medição), ou um CSV longo com uma coluna de grupo e uma de valor. Funciona com gráfico de **Boxplot**, **Histograma/Densidade/ECDF** e com **pontos/linhas** (cada série é um grupo). Médias e desvios já resumidos (como no gráfico de média ± DP) não permitem esses testes, porque falta o n e os valores individuais. No script: `estatisticas(dados, cfg, testes = c("shapiro", "anova", "kruskal", "tukey", "pares_wilcoxon"))`. Tudo usa só o R base (`shapiro.test`, `aov`, `TukeyHSD`, `kruskal.test`, `pairwise.wilcox.test`).

## Retomar de onde parou (salvamento automático e projeto)
- **Automático:** 4 segundos depois de qualquer mudança (e ao fechar a aba) o Cinabro guarda o gráfico atual, **com os dados**, em `%LOCALAPPDATA%\Cinabro\sessao`. Ao abrir de novo (ou se a conexão cair e você recarregar a página com F5), aparece **"Retomar de onde você parou?"**: *Retomar* devolve os dados e toda a configuração; *Começar do zero* ignora. Só o gráfico da aba ativa é guardado, e só o último; figuras anexadas não entram. Sem dados carregados, nada é gravado (o que estava guardado não é apagado).
- **Projeto (você escolhe onde guardar):** no cabeçalho, **Salvar projeto** baixa um arquivo `.cinabro` com os **dados e a configuração**; **Abrir projeto** volta exatamente àquele ponto, em qualquer computador com o Cinabro. É diferente de *Salvar configuração* (só o visual, sem dados, para aplicar a outros dados).
- Se a conexão com o R cair (computador suspenso, R encerrado), a tela mostra um aviso vermelho com **Recarregar e retomar**; se o R tiver fechado, abra o Cinabro de novo pelo atalho.

## Cor da barra de erro
Em **Cor da barra de erro** (painel Dados, aparece com as colunas de erro) a barra pode ter uma cor própria, **independente da cor dos pontos/linhas**; vazio = a cor de cada série. No script: `erro_cor <- "#20242B"`.

## Atalho na área de trabalho
Ao dar dois cliques no **`abrir_app.bat`** pela primeira vez, ele já cria sozinho o atalho **Cinabro** (com o ícone, sem janela de comando) na **área de trabalho e no menu Iniciar** — não precisa mais rodar o `Criar_atalho_na_area_de_trabalho.bat` (que continua existindo, para recriar o atalho à mão). Se você mover a pasta do Cinabro, o próximo `abrir_app.bat` recria o atalho no lugar certo. O **ícone agora tem fundo creme** (antes era transparente): `app_shiny/www/icone.ico`, gerado por `ferramentas/gerar_icone.py`. Se o Windows ainda mostrar o ícone antigo, é o cache de ícones: apague o atalho antigo e abra o `abrir_app.bat` de novo (ou reinicie o Explorer).

## Figuras: tamanho do arquivo, qualidade e desempenho

- **Tamanho do arquivo no envio:** o limite é de **200 MB** por figura (o padrão do Shiny era 5 MB, e foi isso que bloqueava fotos grandes: "Maximum upload size exceeded"). Não pesa no sistema: a figura é lida uma vez (4 bytes por pixel) e, para cada desenho, o programa usa uma **versão reduzida por média de blocos** com só os pixels necessários (cerca de 1,25 a 2,5 vezes o que aparece). Na prévia (pequena) isso é rápido; no PNG/PDF final (300 dpi) ele usa a versão com mais detalhes. Fotos com mais de 3200 px no lado maior são reduzidas por média de blocos ao ler (sem listras nem serrilhado); 3200 px já passam de 300 dpi em 27 cm.

## Mapa de calor, ordenações (PCA, CA, CCA) e mapas

Seis tipos novos em **Dados e tipo de gráfico**. Usam os pacotes `sf` (mapas), `vegan` (PCA/CA/CCA) e `ggrepel` (nomes sem sobreposição), que o `abrir_app.bat` instala sozinho na primeira abertura (a primeira abertura fica mais demorada). Exemplos prontos na lista de exemplos do app e na pasta `dados/`.

| Tipo | Planilha | Escolhas no app |
|---|---|---|
| **Mapa de calor** (`mapa_calor`) | Uma coluna com o nome das linhas e as demais colunas numéricas (a matriz). Ou o formato "longo": linha, coluna, valor. | Esquema de cores do eixo Z (cinabro, petróleo, divergente, viridis, magma...), ou as suas cores; limites e centro; normalizar por linha/coluna (nota z); reordenar por semelhança; número em cada célula; barra de cores. |
| **PCA** (`pca`), **CA** (`ca`), **CCA** (`cca`) | **Uma só planilha**: nome da amostra, grupo (opcional), as variáveis (espécies, parâmetros) e as variáveis ambientais. | Você marca quais colunas são **Variáveis** e quais são **Ambientais** (e qual é o **Grupo**). Transformação (padronizar, log, raiz, Hellinger), o que o gráfico preserva, eixos mostrados, elipses por grupo, setas, nomes, legenda. |
| **Mapa-múndi** (`mapa_mundo`) | Uma coluna com o país **em inglês** (ou ISO de 3 letras) e uma de valores. | Pintar por país ou por **região comercial** (Asia Pacific, LATAM, Brazil, North America, Western Europe, Other), soma/média/máximo, projeção, recorte (Américas, Europa, Ásia-Pacífico), nomes e valores no mapa. |
| **Mapa do Brasil** (`mapa_brasil`) | Sigla (SP) ou nome do estado (sem precisar de acento) e uma coluna de valores. | Pintar por estado ou por região do IBGE, soma/média/máximo, nomes e valores. |

- **PCA** é feito com `vegan::rda` (PCA de correlação por padrão, igual ao `prcomp`). **CA** e **CCA** usam `vegan::cca`. No **CCA** as ambientais restringem a ordenação (setas de restrição); no **PCA** e no **CA** elas entram como setas suplementares (`envfit`). O título de cada eixo traz a **variância explicada** (ex.: `PC1 (53,7%)`). As setas são esticadas para caber na nuvem de amostras: valem a direção e o tamanho relativo, não o comprimento absoluto.
- **Linhas com valor vazio** nas variáveis são ignoradas (com aviso). CA e CCA pedem valores ≥ 0. Mínimo de 4 amostras.
- **Mapas:** os contornos e a divisão em regiões ficam em `mapas/` e podem ser editados no Excel (`mundo_regioes.csv`, `brasil_estados.csv`, apelidos de países em `mundo_apelidos.csv`); veja `mapas/LEIAME.md`. Países ou estados da planilha que não casam com o mapa são listados num aviso e ficam de fora.
- Os gráficos de mapa e o mapa de calor não têm eixos numéricos: não valem a quebra de eixo, o eixo da direita nem o ajuste de curva. A caixa de tamanho fixo não se aplica aos mapas (a proporção do mapa é mantida). Cores, fonte, título, legenda (a barra de cores) e exportação valem normalmente.
- No código: `cfg$grafico$tipo <- "cca"`; blocos `cfg$multivariada`, `cfg$mapa_calor` e `cfg$mapa` (`ajuda("multivariada")`, `ajuda("mapa_calor")`, `ajuda("mapa")`); no painel: `multi_*`, `calor_*`, `mapa_*` e `coluna_grupo` (seção 1b e 1c do `painel_de_ajustes.R`).

### Aparência dos novos gráficos: tudo editável (veja `AUDITORIA_ESTETICA.md`)

- **Nomes que se arrastam.** No PCA, CA, CCA e nos mapas com nomes, cada nome (variável, ambiental, país, região) tem uma moldura sobre o gráfico: **arraste** para onde quiser. A posição vai para o campo "Posição dos nomes que você moveu" (e para o código e o projeto); **duplo clique** devolve o nome à posição automática. Os nomes que você não mexe se posicionam sozinhos, sem cobrir pontos, setas nem outros nomes (com um fio quando ficam longe).
- **Texto:** fonte, tamanho, negrito, itálico e cor de cada tipo de nome (Mais opções, em Dados).
- **Grupos:** a tabela de grupos (aba Cores) edita cor, símbolo, tamanho e nome na legenda de cada grupo do PCA/CA/CCA.
- **Setas e elipses:** grossura, ponta, símbolo das variáveis, preenchimento. **Escala igual** nos dois eixos por padrão (biplot fiel).

### Resumo estatístico da ordenação (PCA, CA, CCA)

- **Sempre aparece, por padrão**, como uma caixa sobre o gráfico (no lugar mais vazio; **arraste** para mudar). Os **dois primeiros eixos** são os mostrados por padrão (`eixo_horizontal` 1 e `eixo_vertical` 2), e a caixa traz a **abrangência**: a % da variação que os dois juntos explicam (ex.: `PC1 + PC2 = 70,4%`). A % de cada eixo está no título dos eixos (`PC1 (53,7%)`).
- **CCA:** % da inércia **restrita** pelas ambientais e o **teste de permutação** global (F e p). **PCA e CA:** R² e p de cada ambiental (`envfit`). Opcionais: p de cada ambiental e de cada eixo (CCA), % de cada eixo, número de amostras e variáveis.
- **Opcional, não obrigatório:** em **Dados > Resumo estatístico no gráfico** você desliga a caixa, escolhe só o que quer mostrar (**O que o resumo escreve**), ou manda o resumo para **uma linha de texto sob a figura** (rodapé), sem cobrir nada. Letra, casas decimais e número de permutações ficam em Mais opções. A semente é fixa: o mesmo gráfico dá o mesmo p.
- No código: `cfg$multivariada$resumo`, `resumo_itens`, `resumo_posicao`, `permutacoes`; no painel: `multi_resumo_*` e `multi_permutacoes`.

## Dashboard: os gráficos das abas numa folha que você arruma e baixa em PDF

- **Botão `▦ Dashboard`** (faixa de ferramentas, ao lado de "Maximizar"). A janela pede quais **abas** entram (todas as que têm dados), a **página** (A4 paisagem ou retrato), os **gráficos** (vetoriais, nítidos, ou imagem leve, para e-mail), se escreve os **destaques automáticos** e o **título**.
- O Cinabro monta uma primeira folha já arrumada: **cabeçalho**, **números-chave** (ex.: `70,4%` = PC1 + PC2), **destaques** escritos a partir de contas que o programa já faz (maior valor e parcela do total, variação do primeiro ao último ponto, % explicada e variáveis que mais pesam no PCA/CA/CCA, teste de Kruskal-Wallis, maior célula do mapa de calor...) e os **gráficos** (4 por página; passa de 4, ganha mais páginas). Os destaques são só um rascunho: **dê duplo clique para editar** ou apague.
- **Editor** (tela cheia): **arraste** para mover, **puxe os 8 quadradinhos** para esticar (Shift mantém a proporção), **guias** azuis alinham com as bordas e o centro dos outros blocos, **grade de 5 mm** (liga e desliga), **Shift + clique** seleciona vários (alinhar à esquerda, centro, direita, topo, meio, base; distribuir), **Alt ao soltar** sobre outro bloco troca os dois de lugar, **setas** empurram (Shift = 10 mm), **Ctrl+D** duplica, **Del** apaga, **Ctrl+Z / Ctrl+Y** desfazem e refazem, **Ctrl + roda do mouse** muda o zoom. No painel da direita: posição e tamanho em mm, título do bloco, borda (sem, fina, com sombra), ordem (frente/trás), travar posição, letra, cor. À esquerda: blocos novos (número-chave, destaques, texto livre, imagem/logo), os gráficos das abas e o **resumo estatístico** das ordenações.
- **Identidade:** botão **Identidade** na barra do editor. **Cores padrão do Cinabro** (faixa tinta, destaque vermelho) **ou Logo e cores institucionais** (escolha o logo e as duas cores; o logo aparece no cabeçalho, e fica guardado neste computador para os próximos painéis).
- **Saída:** **Exportar PDF** (uma folha A4 por página, texto de verdade e a mesma fonte Barlow; o Cinabro usa o **Edge ou o Chrome que já vêm no Windows**, em modo invisível: nada para instalar; se nenhum for achado, abre a impressão do navegador, é só escolher "Salvar como PDF"). **Salvar HTML** gera **um arquivo só**, que abre em qualquer computador sem o Cinabro, com um botão **Editar** no canto para voltar a arrumar. **Voltar ao Cinabro** esconde o editor sem perder o que você arrumou (a janela do botão Dashboard oferece "Voltar ao último").
- Como é feito: `app_shiny/codigo/dashboard.R` (R: desenha os gráficos em SVG ou PNG, calcula números-chave e destaques, monta a página e chama o navegador para o PDF) e `app_shiny/www/dashboard/` (`editor.js`, `editor.css`, `modelo.html`: a página autônoma). Testes: `testes_app.R` (seção Dashboard) e, no navegador, `ferramentas/teste_navegador/dashboard_editor.js` e `dashboard_app.js`.
- Ainda não tem (próximas etapas, veja `planejamento/DASHBOARD_PROPOSTA.html`): tabelas como bloco, tema preto e branco, modelos de disposição para o time, atualizar o painel quando os dados mudam, seleção por laço, painel interativo com filtros.

## Mapa de cor (X, Y, Z), gráficos 3D e radar

Seis tipos novos em **Dados e tipo de gráfico**. Cinco deles são para uma grandeza **Z** que depende de **X** e **Y**; o sexto é o radar. O Z aparece na **cor** (com barra de cores) e, nos 3D, também na **altura**. Não precisam de pacote extra: o 3D é desenhado pelo próprio Cinabro (projeção ortográfica, faces pintadas de trás para a frente) e sai em PNG, TIFF, JPEG, SVG e PDF como os demais.

| Tipo | O que é | Escolhas no app |
|---|---|---|
| **Mapa de cor** (`mapa_cor`) | Plano com eixos numéricos de verdade; a cor é o Z. | Suavizar (interpola entre os pontos), linhas de nível, esquema de cores, limites e centro, barra de cores. |
| **Superfície 3D** (`superficie_3d`) | Superfície colorida pelo Z. | **Giro com o mouse**: arraste o gráfico na prévia para girar em qualquer direção (rotação circular em volta dele), botão **⟲ Girar** (giro contínuo) e vistas prontas (Frente, Lado, Topo, Padrão); ao soltar, o ângulo vai para *Giro da vista* e *Altura do olhar*. Também editáveis: profundidade do eixo Y, perspectiva, altura do eixo Z, caixa (piso e paredes / só o piso / só os eixos), grade (mostrar, grossura), grossura das arestas, comprimento dos traços, estilo de cada eixo (cor, grossura, fonte, tamanho) nos blocos dos eixos, suavizar, contorno das faces. Vista de lado ou de cima: os números que não cabem em fila somem em vez de se empilhar. |
| **Barras 3D** (`barras_3d`) | Uma barra por (X, Y); aceita **nomes** nos dois eixos (região × material). | Largura das barras, ângulo, base no zero (valores negativos descem). |
| **Dispersão 3D** (`dispersao_3d`) | Um ponto por linha, colorido pelo Z. | Tamanho do ponto, linha de cada ponto até o piso, ângulo. |
| **Linhas 3D** (`linhas_3d`) | Cascata: uma linha por coluna da planilha (espectros, séries em tempos diferentes), preenchida com o gradiente do Z. | Preenchimento (gradiente do Z contínuo, fundo branco ou só as linhas), faixas de cor (padrão 40), traço fino, ângulo, e o esquema de cor **azul** (marinho → claro). A **1ª coluna é o X** (número) e o **cabeçalho** de cada outra coluna é a posição dela na profundidade (número ou nome). |
| **Radar** (`radar`) | Teia: cada linha da planilha é um polígono e cada coluna numérica, um eixo. A 1ª coluna traz o nome da série. | Anéis, escala (começa/termina), normalizar cada eixo, grade em polígono ou círculo, sentido e ângulo, opacidade, linha, marcas, legenda. |

- **Planilha em matriz (padrão):** a **1ª coluna traz os valores de Y**, o **cabeçalho das outras colunas traz os valores de X** e as **células são o Z**. Os cabeçalhos e a 1ª coluna precisam ser números (nas Barras 3D podem ser nomes). **Formato longo:** uma linha por ponto, com X, Y e Z (as três primeiras colunas, nessa ordem; ou escolha em *Coluna do eixo X*, *Coluna dos grupos* = Y e *Colunas do eixo Y* = Z). O formato é o campo **Formato da tabela** (o mesmo do mapa de calor).
- **Eixos:** X e Y usam os blocos de eixos de sempre (início, fim, distância dos números, casas decimais, notação, fonte, cor e títulos). O **eixo Z** tem **título, início, fim e distância dos números** próprios (`Z` no bloco Dados) e herda o estilo do eixo Y. No 3D os eixos são lineares (a escala logarítmica é ignorada, com aviso).
- **Cor e barra:** os mesmos campos do mapa de calor (esquema `cinabro`, `petroleo`, `divergente`, `viridis`, `magma`, `inferno`, `turbo`, ou as suas cores; limites; centro; título e posição da barra) e mais: **`calor_niveis_cor`** (divide o gradiente em N faixas iguais: mais marcado; vazio ou 0 = contínuo, suave), **`calor_barra_intervalo`** (de quanto em quanto aparecem os números da barra) e **`calor_barra_casas`**.
- **Suave ou em blocos:** `tri_suavizar` vazio = **automático** (interpolação cúbica até uma grade fina, sem passar do menor e do maior valor da tabela); 1 = os blocos da tabela. No **mapa de cor** o gradiente sai **contínuo** (uma imagem fina, sem quadradinhos nem fios) e a cor ocupa o painel todo (o eixo vai de um extremo ao outro dos dados, sem margem branca; os traços que caem nas pontas somem com a moldura fechada e o 1º e o último número de cada eixo ficam para dentro, sem se sobrepor no canto) e dá para pôr **linhas de nível** (`tri_niveis`, `tri_cor_niveis`, `tri_niveis_espessura_pt`). A superfície tem `tri_sombreado` (relevo) e `tri_malha` (linhas da grade).
- **Limites:** não valem a quebra de eixo, o eixo da direita nem o ajuste de curva. Grades muito grandes (acima de 40 mil células) são reduzidas com aviso, para o desenho não ficar pesado. Células sem valor ficam em branco na superfície.
- **No código:** `cfg$grafico$tipo <- "superficie_3d"`; blocos `cfg$tridimensional` (`ajuda("tridimensional")`) e `cfg$mapa_calor` (cor e formato); no painel: variáveis `tri_*`, `calor_*` e `radar_*` (seção "Mapa de cor e gráficos 3D" do `painel_de_ajustes.R`; `ajuda("radar")` para o radar). Exemplos na lista de exemplos do app e em `dados/` (`superficie_rendimento.csv`, `barras_3d_residuos.csv`, `dispersao_3d_doses.csv`, `espectros_cascata.csv`, `radar_materiais.csv`); modelos de planilha em `modelos_csv/` (16 a 20).
- Funcionam no **Dashboard** (com destaques: onde o Z é máximo e mínimo) como os outros tipos.

## Modelos de planilha (CSV) e apêndice do manual

- A pasta **`modelos_csv/`** traz 20 modelos de planilha com **dados inventados** (um por tipo de gráfico: séries, dois eixos, datas, barras com erro, pizza, boxplot em colunas e em formato longo, histograma, mapa de calor em matriz e em formato longo, PCA, CCA, mapa-múndi, mapa do Brasil, mapa de cor/superfície 3D, barras 3D, dispersão 3D, linhas 3D, radar) e o par **antes/depois** que mostra como transformar a tabela "de lado" do Excel (variáveis nas linhas, tratamentos e tempos nas colunas) na planilha certa para a PCA.
- O **Apêndice do `Manual_Cinabro.pdf`** explica cada modelo: a planilha, o **que marcar no bloco Dados** e o gráfico que sai; mais cinco regras de ouro e uma tabela "cada coluna manda em quê" (cores, grupos, divisões, barras de erro, eixo da direita).
- `ferramentas/manual/modelos.R` refaz os CSVs, os gráficos do apêndice e o próprio apêndice (entre `MODELOS-INICIO` e `MODELOS-FIM` em `manual/manual.html`). O teste `testes_app.R` confere que todos os modelos abrem no Cinabro.

## Auditoria final

`AUDITORIA_FINAL.md` traz o parecer, tudo o que foi rodado (motor, app, exemplos, navegador, fuzz, desempenho, CI no Windows), os 11 achados corrigidos e o que ainda poderia ser otimizado. `ferramentas/fuzz_tipos.R` varre os campos da tela nos tipos novos.

## Licença e como citar

- **Licença MIT** (arquivo `LICENSE`): você pode usar, copiar, modificar e distribuir o Cinabro, em trabalhos científicos ou não, desde que mantenha o aviso de copyright. Os pacotes do R e os outros trabalhos usados mantêm as suas licenças (`NOTICE.md`).
- **Como citar** (também em `CITATION.cff`): Moreira, L. (2026). *Cinabro: laboratório de gráficos científicos* (versão 0.3.0) [Software]. Quando o projeto tiver um DOI (Zenodo), use-o na citação.
- **Nos métodos do artigo**, uma frase como: "As figuras foram feitas com o Cinabro (Moreira, 2026), um programa em R baseado em ggplot2." Cite também o R e os pacotes que a análise usou (PCA e CCA: vegan; mapas: sf).
