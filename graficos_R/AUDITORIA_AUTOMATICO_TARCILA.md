# Auditoria: modo automático e Tarcila (especialista Copilot)

Escopo: `auto.R`, `auto_app.R`, `auto_cli.R`, `agente.R`, `agente_app.R`, instalador, documentação. Método: leitura do código, casos difíceis (planilhas "sujas", respostas do Copilot em formatos variados), testes automáticos e no navegador.

## Erros encontrados e corrigidos

| # | Onde | Problema | Correção |
|---|------|----------|----------|
| 1 | Instalador (`instalar_pacotes.R`) | `readxl` e `zip` não eram instalados: o modo automático falhava no CI do Windows (instalador) e no computador de quem instala pelo `.exe`. | Incluídos na lista de pacotes. |
| 2 | `agente.R` (ler a resposta) | O bloco ```json em **várias linhas** (como o Copilot escreve) não casava com a expressão regular (o ponto não passa de linha); o plano B pegava a 1ª chave do texto, mesmo antes do bloco, e se perdia com `{` ou `}` dentro de um texto. | Leitor novo: acha a chave depois do cercado (maiúsculo ou minúsculo) e percorre o JSON respeitando textos entre aspas; sem cercado, o 1º objeto balanceado. |
| 3 | `agente.R` (pergunta) | Uma pergunta gigante estourava o limite do chat (~8.000) sem aviso. | Pergunta cortada em 1.500 caracteres, com aviso na janela. |
| 4 | `agente_app.R` | O botão do topo abria no contexto do **relatório** sempre que houvesse um relatório aberto antes, mesmo estando em outro gráfico. | O topo abre no contexto do gráfico; o relatório tem o seu próprio botão (e uma caixa para alternar). |
| 5 | `agente_app.R` / `auto_app.R` | Depois de aplicar um pedido ao relatório, o usuário ficava sem tela e não via o efeito. | Ao aplicar, a janela do relatório reabre já com o pedido feito. |
| 6 | Janela da Tarcila | O rótulo "estrutura e resumo dos dados" não dizia que **valores de texto** (ex.: nomes de amostras) vão junto. | Rótulo explícito (e traduzido): nomes das colunas, mínimo, máximo, média e alguns valores de texto. |
| 7 | `auto.R` (LEIA-ME.txt) | As abas ignoradas (vazias, sem tabela) só apareciam no chat, não no relatório entregue. | LEIA-ME lista "Abas que ficaram de fora". |
| 8 | Git | `.ultimo_relatorio` (arquivo de execução) estava versionado e sujava o repositório. | Fora do git (`.gitignore`). |
| 9 | `NOTICE.md` | Faltavam `readxl` e `zip` e a origem da imagem da Tarcila. | Acrescentados (e um aviso para conferir os termos do Canva antes de usar a imagem como marca). |
| 10 | Testes | Um erro na leitura do Excel derrubava o arquivo de testes inteiro. | `seguro()` isola o erro; cada teste seguinte acusa a sua falha. |

## Casos difíceis que passaram sem erro

- Planilha com nomes de aba com travessões, acentos, emoji, nomes colidindo depois de limpos, nomes reservados do Windows (`CON`), ponto no fim: arquivos únicos (prefixo `01_`, `02_`...).
- Aba com 30.000 linhas: leitura em 0,9 s; relatório completo (8 gráficos) em 10 s.
- Abas vazias, com 1 coluna, só texto, título mesclado acima do cabeçalho, `#N/A` e `#DIV/0!`: ignoradas ou lidas com células vazias, sem travar.
- Resposta do Copilot com ação solta (objeto em vez de lista), aspas curvas, texto livre sem JSON, JSON quebrado, 40 ações (limite de 25), valor absurdo (fonte de 999 pt), campo inventado, coluna inexistente: nada aplicado sem validação.

## Limites que continuam (e estão documentados)

- A ligação direta ao Copilot por API depende da TI (aplicativo no Microsoft Entra, consentimento de administrador e licença); hoje o fluxo é copiar e colar.
- O Copilot pode não seguir o formato: nesse caso o texto aparece como resposta, sem ações.
- Nomes de campos e rótulos que o Copilot cita vêm em português; só a janela e os avisos são traduzidos.
- A imagem da Tarcila tem 200×200 px (serve de avatar); versão grande está no Canva.
