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
