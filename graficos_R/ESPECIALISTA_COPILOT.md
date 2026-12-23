# Tarcila, a especialista do Cinabro (Copilot)

![Tarcila](app_shiny/www/tarcila.png)

**Tarcila** é uma onça-pintada nas cores do cinabro (arte criada no Canva) e é o nome da especialista que **sabe tudo da plataforma** e usa o **Copilot da empresa**, dentro do fluxo do Cinabro. Ela se apresenta como Tarcila na janela e na primeira resposta do Copilot. Botão **🐆 Tarcila** (barra do topo) e, dentro do modo automático, **🐆 Perguntar à Tarcila**.

## Como funciona (hoje, sem chave de API e sem a TI)

1. **Você pergunta** em linguagem natural: *"quero deixar a linha mais grossa e mudar a cor das barras de erro"*, *"qual paleta é boa para daltônicos?"*, *"como deixo o relatório só para a liderança?"*.
2. **O Cinabro prepara a pergunta** para o Copilot: a base da plataforma (o que é, tipos de gráfico, formatos de dados, 32 paletas, análises, limites), os **campos do app ligados à sua pergunta** (id, opções e faixas válidas), o estado atual do gráfico e, conforme você escolher, a **estrutura e o resumo dos dados** (ou as 20 primeiras linhas). Cabe no chat do Copilot (≤ 7.600 caracteres; ele avisa se precisou cortar algo).
3. **Você cola no Copilot** da empresa (Edge, Teams ou aplicativo Microsoft 365) e **traz a resposta de volta**.
4. **O Cinabro lê a resposta e confere cada ação** contra o app: o campo existe? o valor está nas opções e dentro dos limites? a coluna existe? Cada ação aparece com ✔/✖ e o motivo.
5. **Você marca e clica em "Aplicar"**. Nada muda sem o seu OK; **Restaurar tudo** desfaz.

## Privacidade (nível escolhido: o Copilot pode ver os dados do usuário)

- O que vai para o Copilot é **só o que você cola**: a pergunta, a base do Cinabro e, se você deixar marcado, a estrutura/resumo dos dados. O Cinabro **não recebe nada** do Copilot além do texto que você cola de volta, e não envia nada a ninguém.
- Os dados ficam sob o compromisso de privacidade do Copilot com a sua empresa (conta do próprio usuário). Cada usuário usa a **sua** conta; não há chave compartilhada.
- Níveis na janela: *só a pergunta e a base* · *estrutura e resumo: nomes das colunas, mínimo, máximo, média e alguns valores de texto (recomendado)* · *também as 20 primeiras linhas*.

## Segurança das ações

O Copilot **só sugere**; o Cinabro valida e o usuário confirma. Recusa: campos que não existem, valores fora das opções ou dos limites (inclusive limites de bom senso: ex. tamanho de fonte de 999 pt), colunas inexistentes, tipos de ação desconhecidos e respostas com mais de 25 ações. Quem **calcula estatística é sempre o R**; o Copilot só explica e indica o teste.

## Para a TI: base de conhecimento e ligação direta

- **`Base_de_conhecimento_Cinabro.md`** (nesta pasta; também no botão da janela): todos os ~800 campos do app com ajuda, as paletas, o modo automático e a documentação. Pode ser **anexada ao Copilot** ou publicada como **fonte de conhecimento de um agente no Copilot Studio** ("Especialista Cinabro"), o que dispensa mandar a base inteira em cada pergunta. Regenerar: `Rscript ferramentas/gerar_base_conhecimento.R`.
- **Ligação direta (opcional, depois):** em vez de copiar e colar, o Cinabro pode chamar o Copilot por API. Pelo que a documentação da Microsoft indica, o caminho do Microsoft 365 Copilot (Chat API, ainda em *preview*) usa **login do próprio usuário** (permissões delegadas, sem chave) e exige que a **TI registre um aplicativo no Microsoft Entra e dê o consentimento de administrador**, além da licença do Microsoft 365 Copilot por usuário. A alternativa é publicar um agente no Copilot Studio e chamá-lo pelo Microsoft 365 Agents SDK. As funções de preparar a pergunta, ler a resposta e validar as ações **já são as mesmas**; só trocaria o envio do texto. Confirme com a TI qual caminho a empresa aprova antes de construir.
- Código: `app_shiny/codigo/agente.R` (lógica), `agente_app.R` (tela), `app_shiny/agente/conhecimento_compacto.md` (base compacta; edite aqui para mudar o que o Copilot sabe).

## Limites (com franqueza)

- O Copilot pode errar ou não seguir o formato JSON: por isso a leitura é tolerante (aceita texto em volta e aspas curvas) e tudo é validado; se vier texto livre, ele aparece como resposta, sem ações.
- Copiar e colar tem um passo a mais que um chat embutido; a ligação direta (acima) elimina isso, mas depende da aprovação da TI.
- A seleção de campos por assunto é por palavras: perguntas muito vagas trazem poucos campos; o Copilot ainda tem a base compacta e pode pedir mais detalhes.
