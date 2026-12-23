# =============================================================================
#  app_shiny/codigo/agente.R — ESPECIALISTA CINABRO (Copilot): a pergunta preparada, a resposta lida e as ações validadas
# =============================================================================
#  Como funciona (sem chave de API e sem a TI):
#    1. agente_prompt()        monta a pergunta para o Copilot: o que é o Cinabro (base compacta), os campos do app que têm a ver com a pergunta,
#                              o estado atual do gráfico e, se o usuário deixar, a estrutura e o resumo dos dados;
#    2. o usuário cola a pergunta no Copilot (o que a empresa já permite) e traz a resposta de volta;
#    3. agente_ler_resposta()  acha o bloco JSON na resposta (com ou sem texto em volta);
#    4. agente_validar()       confere cada ação contra o app (campo existe, valor dentro das opções e dos limites, coluna existe...);
#    5. o app aplica só as ações marcadas pelo usuário (agente_app.R).
#  Nada é aplicado sem validação e sem o "Aplicar" do usuário. Quem calcula estatística é sempre o R; o Copilot só explica e sugere.
#  Mais tarde, uma ligação direta ao Copilot (API) usa as mesmas funções: só troca a forma de enviar e receber o texto.
# =============================================================================

.AGENTE_LIMITE <- 7600        # caracteres: o chat do Copilot aceita cerca de 8.000 de uma vez

.ag_sem_acento <- function(x) tolower(iconv(x, to = "ASCII//TRANSLIT"))
.ag_palavras <- function(x) { p <- unique(strsplit(gsub("[^a-z0-9]+", " ", .ag_sem_acento(x)), " +")[[1]]); p[(nchar(p) >= 3 | p == "3d" | p == "y2") & !p %in% c("como", "para", "uma", "com", "que", "por", "mais", "meu", "minha", "quero", "fazer", "posso", "pode", "sem", "dos", "das", "nos", "nas", "esse", "essa", "este", "esta", "gostaria", "preciso", "the", "and", "how", "can", "you", "para", "del", "los", "las", "grafico", "graficos", "mudar", "muda", "mudo", "boa", "bom", "boas", "bons", "qual", "quais", "onde", "quando", "coloco", "colocar", "deixar", "ligo", "ligar", "usar", "usa", "fica", "ficar", "esta", "estao", "estou", "tenho", "tem", "faco")] }
# palavras que o usuário diz e o app chama de outro jeito
.AG_SINONIMOS <- list(cor = c("cor", "paleta", "gradiente", "esquema"), cores = c("cor", "paleta", "gradiente", "esquema"), colorido = c("cor", "paleta"), eixo = c("eixo", "intervalo", "inicio", "fim"), eixos = c("eixo", "intervalo"),
  legenda = c("legenda"), fonte = c("fonte", "tamanho", "texto"), letra = c("fonte", "tamanho"), tamanho = c("tamanho", "largura", "altura"), titulo = c("titulo"), grade = c("grade"), escala = c("escala", "log", "logaritmica"),
  log = c("escala", "log"), erro = c("erro", "desvio", "barra"), desvio = c("erro", "desvio"), girar = c("azimute", "elevacao", "giro"), rotacao = c("azimute", "elevacao", "giro", "rotacao"), perspectiva = c("perspectiva"),
  linha = c("linha", "espessura", "grossura"), grossa = c("espessura", "grossura"), fina = c("espessura", "grossura"), ponto = c("simbolo", "ponto", "tamanho"), pontos = c("simbolo", "ponto"), numeros = c("numeros", "casas", "decimais"),
  decimais = c("casas", "decimais"), inverter = c("inverter", "inverso"), barras = c("barras", "largura"), mapa = c("mapa", "calor", "barra"), radar = c("radar"), contorno = c("contorno", "borda"), borda = c("borda", "contorno"),
  sombra = c("sombra"), fundo = c("fundo", "cor"), moldura = c("moldura", "caixa"), exportar = c("exportacao", "dpi", "formato"), resolucao = c("dpi", "resolucao"), dpi = c("dpi"), pdf = c("exportacao", "pdf"), ajuste = c("ajuste", "curva"),
  curva = c("ajuste", "curva", "formula"), regressao = c("ajuste", "linear"), idioma = c("idioma"), quebra = c("quebra"), duplo = c("y2", "direito"), segundo = c("y2", "direito"),
  `3d` = c("azimute", "elevacao", "perspectiva", "profundidade", "giro"), tridimensional = c("azimute", "elevacao", "perspectiva"), giro = c("giro", "azimute", "elevacao"), girar = c("giro", "azimute", "elevacao"),
  cobrindo = c("posicao", "fora", "dentro"), cobre = c("posicao", "fora", "dentro"), mover = c("posicao", "canto", "arrastar"), daltonico = c("paleta", "cividis"), daltonicos = c("paleta", "cividis"),
  tracejada = c("tipo", "tracejado"), transparente = c("opacidade", "transparencia"), opacidade = c("opacidade"))

# ---- 1) campos do app relacionados à pergunta ---------------------------------------------------------------------------------------------
.ag_desc_campo <- function(c, valores = NULL, ajuda_max = 110) {
  op <- if (!is.null(c$opcoes)) { o <- unname(unlist(c$opcoes)); paste0(" opções: ", paste(utils::head(o, 9), collapse = "|"), if (length(o) > 9) "|..." else "") } else ""
  lim <- if (c$tipo %in% c("num", "int") && (is.finite(suppressWarnings(as.numeric(c$min))) || is.finite(suppressWarnings(as.numeric(c$max))))) paste0(" faixa: ", if (is.finite(suppressWarnings(as.numeric(c$min)))) c$min else "", "..", if (is.finite(suppressWarnings(as.numeric(c$max)))) c$max else "") else ""
  pad <- if (!is.null(c$padrao) && length(c$padrao) == 1 && !is.na(c$padrao) && nzchar(as.character(c$padrao))) paste0(" padrão: ", c$padrao) else ""
  aj <- if (!is.null(c$ajuda) && !is.na(c$ajuda)) substr(gsub("\\s+", " ", c$ajuda), 1, ajuda_max) else ""
  paste0("- ", c$id, " [", c$tipo, "] ", c$rotulo, op, lim, pad, if (nzchar(aj)) paste0(" — ", aj) else "")
}
# Os n campos mais ligados à pergunta (e ao tipo de gráfico atual). Sai: vetor de ids.
agente_campos_relevantes <- function(pergunta, tipo_atual = NULL, n = 12, campos = ESPEC_CAMPOS) {
  pal <- .ag_palavras(pergunta); if (!length(pal)) return(character(0))
  exp <- unique(unlist(lapply(pal, function(p) c(p, .AG_SINONIMOS[[p]] %||% character(0)))))
  slot <- grepl("^[a-z]{2,3}[0-9]+_", names(campos)); pede_slot <- any(exp %in% c("forma", "formas", "caixa", "figura", "imagem", "ajuste", "curva", "marca", "anotar", "texto", "estatistica", "retangulo", "elipse"))
  esc <- vapply(seq_along(campos), function(k) {
    c <- campos[[k]]; if (c$tipo %in% c("arquivo", "area")) return(0)
    pal_id <- strsplit(.ag_sem_acento(c$id), "_")[[1]]; pal_rot <- .ag_palavras(paste(c$rotulo, collapse = " ")); pal_aj <- .ag_palavras(paste(c$ajuda %||% "", collapse = " "))
    pontua <- function(w, conj, valor) if (w %in% conj) valor else if (nchar(w) >= 5 && any(startsWith(conj, w))) valor * 0.6 else 0
    s <- 0; for (w in exp) { peso <- if (w %in% pal) 1 else 0.6; s <- s + peso * (pontua(w, pal_id, 3) + pontua(w, pal_rot, 3) + 0.5 * pontua(w, pal_aj, 1)) }
    if (s > 0 && isTRUE(c$mais)) s <- s * 0.8
    if (slot[k] && !pede_slot) s <- s * 0.2
    s }, 0)
  names(esc) <- names(campos)
  ord <- order(-esc, names(campos)); ord <- ord[esc[ord] > 0 & esc[ord] >= 0.3 * max(esc)]
  utils::head(names(campos)[ord], n)
}

# ---- 2) contexto: estado do gráfico e dados --------------------------------------------------------------------------------------------------
.ag_resumo_col <- function(v, nome) {
  if (inherits(v, c("Date", "POSIXct"))) return(sprintf("%s (data; %s a %s)", nome, format(min(v, na.rm = TRUE)), format(max(v, na.rm = TRUE))))
  if (is.numeric(v)) { x <- v[is.finite(v)]; if (!length(x)) return(sprintf("%s (número; vazio)", nome)); return(sprintf("%s (número; min %s, máx %s, média %s%s)", nome, format(signif(min(x), 4)), format(signif(max(x), 4)), format(signif(mean(x), 4)), if (anyNA(v)) paste0("; ", sum(is.na(v)), " vazios") else "")) }
  u <- unique(as.character(v[!is.na(v)])); sprintf("%s (texto; %d valores diferentes: %s%s)", nome, length(u), paste(utils::head(u, 5), collapse = ", "), if (length(u) > 5) ", ..." else "")
}
# nivel: "nenhum" | "resumo" | "amostra" (resumo + as 20 primeiras linhas)
agente_contexto_dados <- function(dados, nivel = "resumo", max_cols = 14) {
  if (is.null(dados) || identical(nivel, "nenhum")) return("DADOS: (não enviados)")
  cols <- names(dados); mostrar <- utils::head(cols, max_cols)
  txt <- c(sprintf("DADOS: %d linhas × %d colunas", nrow(dados), ncol(dados)), paste0("- ", vapply(mostrar, function(k) .ag_resumo_col(dados[[k]], k), "")), if (length(cols) > max_cols) sprintf("- (+%d colunas)", length(cols) - max_cols))
  if (identical(nivel, "amostra")) { a <- utils::head(dados[mostrar], 20); a[] <- lapply(a, function(v) if (inherits(v, c("Date", "POSIXct"))) format(v) else v)
    txt <- c(txt, "AMOSTRA (20 primeiras linhas):", utils::capture.output(utils::write.table(a, sep = ";", dec = ",", row.names = FALSE, quote = FALSE, na = ""))) }
  paste(txt, collapse = "\n")
}
# valores que o usuário já mudou (só os que têm valor, sem os vazios)
agente_estado <- function(valores, max = 22) {
  if (!length(valores) || is.null(names(valores))) return("ESTADO ATUAL: (nada ajustado ainda)")
  v <- valores[!vapply(valores, function(x) is.null(x) || !length(x) || (length(x) == 1 && (is.na(x) || identical(x, ""))), NA)]
  v <- v[!startsWith(names(v), ".")]
  if (!length(v)) return("ESTADO ATUAL: (nada ajustado ainda)")
  it <- vapply(utils::head(names(v), max), function(k) paste0(k, "=", paste(utils::head(as.character(unlist(v[[k]])), 4), collapse = ",")), "")
  paste0("ESTADO ATUAL: ", paste(it, collapse="; "), if (length(v) > max) "; ..." else "")
}
# o plano do modo automático em poucas linhas
agente_estado_plano <- function(plano, max = 14) {
  if (is.null(plano)) return("")
  it <- vapply(utils::head(seq_along(plano$graficos), max), function(i) { g <- plano$graficos[[i]]
    sprintf("%d. %s — %s%s%s", i, g$tabela, g$tipo, if (!isTRUE(g$incluir)) " (fora)" else "", if (length(g$alternativas)) paste0(" [alternativas: ", paste(vapply(g$alternativas, function(a) a$tipo, ""), collapse = "/"), "]") else "") }, "")
  paste0("RELATÓRIO AUTOMÁTICO (", length(plano$graficos), " gráficos; título: ", plano$titulo, "; idioma: ", plano$idioma, "; estilo: ", plano$estilo, "; paleta: ", plano$paleta %||% "padrão", "):\n", paste(it, collapse = "\n"))
}

# ---- 3) a pergunta para o Copilot ------------------------------------------------------------------------------------------------------------------
.ag_protocolo <- function(contexto) {
  base <- c("FORMATO DA RESPOSTA: responda com 1 bloco ```json {\"resposta\": \"texto curto para o usuário\", \"acoes\": [ ... ]} ```. Ações possíveis:",
            "  {\"tipo\":\"campo\",\"id\":\"<id de CAMPOS>\",\"valor\":<valor>}  (num: número; chk: true/false; sel: uma das opções; cor: #RRGGBB; txt: texto; vec: lista de textos; colunas: nomes exatos de DADOS)",
            "  {\"tipo\":\"tipo_grafico\",\"valor\":\"barras\"}   {\"tipo\":\"paleta\",\"valor\":\"viridis\"}")
  if (identical(contexto, "plano")) base <- c(base, "  {\"tipo\":\"comando\",\"texto\":\"só barras\"}  (pedidos do assistente do relatório: título: ..., tire a aba N, inclua a aba N, a aba N como pizza, paleta X, resumo para a liderança, completo, em inglês, estilo apresentação, retrato)")
  c(base, "Use só ids de CAMPOS e colunas de DADOS. Se não precisar mudar nada, use \"acoes\": []. Se faltar informação, pergunte em \"resposta\".")
}
# Entra: pergunta, idioma, contexto ("grafico" | "plano"), dados (data.frame ou NULL), valores atuais, tipo atual, plano (ou NULL), nivel de envio dos dados.
# Sai: list(texto, n_caracteres, campos = ids usados, cortado).
agente_prompt <- function(pergunta, idioma = "pt", contexto = "grafico", dados = NULL, valores = list(), tipo_atual = NULL, plano = NULL, nivel = "resumo", limite = .AGENTE_LIMITE) {
  arq <- file.path("agente", "conhecimento_compacto.md"); conhecimento <- if (file.exists(arq)) paste(readLines(arq, warn = FALSE, encoding = "UTF-8"), collapse = "\n") else ""
  idm <- c(pt = "português", en = "inglês (English)", es = "espanhol (español)")[[idioma]] %||% "português"
  n_campos <- 12; ajuda_max <- 110; max_cols <- 14; cortado <- character(0)
  pergunta <- trimws(as.character(pergunta)[1]); if (is.na(pergunta)) pergunta <- ""
  if (nchar(pergunta) > 1500) { pergunta <- paste0(substr(pergunta, 1, 1500), " [...]"); cortado <- c(cortado, "pergunta (só 1.500 caracteres)") }   # uma pergunta gigante comeria o espaço de tudo o resto
  montar <- function() {
    ids <- agente_campos_relevantes(pergunta, tipo_atual, n_campos)
    campos <- if (length(ids)) paste(c("CAMPOS do app relacionados à pergunta (id [tipo] rótulo opções faixa padrão — ajuda):", vapply(ids, function(i) .ag_desc_campo(ESPEC_CAMPOS[[i]], valores, ajuda_max), "")), collapse = "\n") else "CAMPOS: (nenhum campo específico achado; responda com a base acima)"
    partes <- c(paste0("Você é a Tarcila, a onça-pintada simpática e especialista do Cinabro, uma plataforma de gráficos. Se esta for a primeira mensagem, apresente-se em uma frase curta (\"Oi, eu sou a Tarcila...\") no início de \"resposta\". Use SOMENTE a base abaixo. Idioma da resposta: ", idm, "."), conhecimento, paste(.ag_protocolo(contexto), collapse = "\n"), campos,
                if (identical(contexto, "plano")) agente_estado_plano(plano) else NULL, paste0("TIPO DE GRÁFICO ATUAL: ", tipo_atual %||% "(nenhum)"), agente_estado(valores), agente_contexto_dados(dados, nivel, max_cols),
                paste0("PERGUNTA DO USUÁRIO: ", trimws(pergunta)))
    list(texto = paste(partes[nzchar(partes)], collapse = "\n\n"), ids = ids)
  }
  r <- montar()
  while (nchar(r$texto) > limite) {                       # corta aos poucos: a amostra, a ajuda dos campos, os campos, as colunas
    if (identical(nivel, "amostra")) { nivel <- "resumo"; cortado <- c(cortado, "amostra") }
    else if (ajuda_max > 50) { ajuda_max <- ajuda_max - 30; cortado <- c(cortado, "ajuda dos campos") }
    else if (n_campos > 5) { n_campos <- n_campos - 2; cortado <- c(cortado, "campos") }
    else if (max_cols > 6) { max_cols <- max_cols - 4; cortado <- c(cortado, "colunas dos dados") }
    else break
    r <- montar()
  }
  list(texto = r$texto, n_caracteres = nchar(r$texto), campos = r$ids, cortado = unique(cortado), nivel = nivel)
}

# ---- 4) ler a resposta do Copilot --------------------------------------------------------------------------------------------------------------------
# Acha o JSON na resposta (dentro de ```json ... ```, ou o 1º { ... } balanceado). Sai: list(ok, resposta, acoes, texto_livre, erro).
agente_ler_resposta <- function(texto) {
  t <- gsub("\u201c|\u201d", "\"", gsub("\u2018|\u2019", "'", as.character(texto)))             # aspas "curvas" que o Word/Copilot pode trocar
  # 1º { ... } balanceado a partir de 'ini', ignorando chaves dentro de textos entre aspas (o JSON do Copilot costuma vir em várias linhas)
  balanceado <- function(s, ini) { ch <- strsplit(substr(s, ini, nchar(s)), "")[[1]]; prof <- 0L; em_txt <- FALSE; esc <- FALSE
    for (i in seq_along(ch)) { c1 <- ch[i]
      if (em_txt) { if (esc) esc <- FALSE else if (c1 == "\\") esc <- TRUE else if (c1 == "\"") em_txt <- FALSE; next }
      if (c1 == "\"") em_txt <- TRUE else if (c1 == "{") prof <- prof + 1L else if (c1 == "}") { prof <- prof - 1L; if (prof == 0L) return(paste(ch[seq_len(i)], collapse = "")) } }
    NULL }
  js <- NULL; livre <- trimws(t)
  cerca <- regexpr("(?s)```(?:json|JSON)?\\s*\\{", t, perl = TRUE)                          # com cercado: começa na chave logo depois do ```
  if (cerca > 0) { ini <- cerca + attr(cerca, "match.length") - 1L; js <- balanceado(t, ini)
    if (!is.null(js)) livre <- trimws(sub("(?s)```(?:json|JSON)?\\s*\\{.*?\\}\\s*```", "", t, perl = TRUE)) }
  if (is.null(js)) { ini <- regexpr("\\{", t); if (ini > 0) js <- balanceado(t, ini) }               # sem cercado: o 1º objeto { ... }
  if (is.null(js)) return(list(ok = FALSE, resposta = trimws(t), acoes = list(), texto_livre = trimws(t), erro = "Não achei o bloco JSON na resposta; o texto foi mostrado como resposta, sem ações."))
  p <- tryCatch(jsonlite::fromJSON(js, simplifyVector = FALSE), error = function(e) NULL)
  if (is.null(p) || !is.list(p)) return(list(ok = FALSE, resposta = trimws(t), acoes = list(), texto_livre = livre, erro = "O JSON da resposta está mal formado; peça ao Copilot para repetir só o bloco JSON."))
  acoes <- if (is.null(p$acoes)) list() else if (is.list(p$acoes) && !is.null(names(p$acoes))) list(p$acoes) else p$acoes
  list(ok = TRUE, resposta = trimws(as.character(p$resposta %||% livre)[1]), acoes = acoes, texto_livre = livre, erro = NULL)
}

# ---- 5) validar as ações contra o app --------------------------------------------------------------------------------------------------------------
.ag_num <- function(x) suppressWarnings(as.numeric(x))
# limites de bom senso para os campos numéricos que o app não limita (o Copilot pode errar uma casa decimal): pt, cm, dpi, opacidade, ângulos
.ag_limites <- function(campo) {
  mn <- .ag_num(campo$min); mx <- .ag_num(campo$max); id <- campo$id
  if (!is.finite(mx)) { if (grepl("opacidade|opacity|alpha", id)) mx <- 1 else if (grepl("_pt$|_cm$|_mm$", id)) mx <- 100 else if (grepl("dpi", id)) mx <- 1200 else if (grepl("rotacao|angulo|azimute|elevacao", id)) mx <- 360 else if (grepl("_pct$", id)) mx <- 1000 }
  if (!is.finite(mn)) { if (grepl("opacidade|opacity|alpha|_pt$|_cm$|_mm$|dpi|_pct$", id)) mn <- 0 else if (grepl("rotacao|angulo|azimute|elevacao", id)) mn <- -360 }
  c(mn, mx)
}
# Valida UM valor para um campo. Sai: list(ok, valor, motivo).
agente_valida_valor <- function(campo, valor, colunas = NULL) {
  F <- function(m) list(ok = FALSE, valor = NULL, motivo = m); V <- function(v) list(ok = TRUE, valor = v, motivo = "")
  tp <- campo$tipo; v1 <- if (is.list(valor)) unlist(valor, use.names = FALSE) else valor
  if (tp %in% c("arquivo", "area", "chkgrupo")) return(F("este campo não pode ser mudado pelo assistente"))
  if (tp %in% c("num", "int")) { x <- .ag_num(if (length(v1) == 1) gsub(",", ".", as.character(v1)) else NA); if (length(x) != 1 || !is.finite(x)) return(F("precisa ser um número"))
    if (tp == "int") x <- round(x); lim <- .ag_limites(campo); mn <- lim[1]; mx <- lim[2]
    if (is.finite(mn) && x < mn) return(F(sprintf("abaixo do mínimo (%s)", format(mn)))); if (is.finite(mx) && x > mx) return(F(sprintf("acima do máximo (%s)", format(mx)))); return(V(x)) }
  if (tp == "chk") { s <- tolower(as.character(v1)); if (length(s) == 1 && s %in% c("true", "sim", "yes", "1", "ligado")) return(V(TRUE)); if (length(s) == 1 && s %in% c("false", "nao", "não", "no", "0", "desligado")) return(V(FALSE)); return(F("precisa ser verdadeiro ou falso")) }
  if (tp %in% c("sel", "selbusca", "tri")) { o <- unname(unlist(campo$opcoes)); rot <- names(unlist(campo$opcoes)); s <- as.character(v1)
    if (length(s) == 1 && s %in% o) return(V(s)); k <- which(.ag_sem_acento(rot %||% "") == .ag_sem_acento(s)); if (length(s) == 1 && length(k)) return(V(o[k[1]]))
    return(F(sprintf("valor fora das opções (%s)", paste(utils::head(o, 8), collapse = ", ")))) }
  if (tp == "selmulti") { o <- unname(unlist(campo$opcoes)); s <- as.character(v1); if (length(s) && all(s %in% o)) return(V(s)); return(F("valores fora das opções")) }
  if (tp == "cor") { s <- trimws(as.character(v1)); if (length(s) != 1) return(F("uma cor só")); if (grepl("^#[0-9A-Fa-f]{6}$", s)) return(V(toupper(s)))
    ok <- tryCatch({ grDevices::col2rgb(s); TRUE }, error = function(e) FALSE); if (ok) return(V(s)); return(F("cor inválida (use #RRGGBB)")) }
  if (tp == "txt") { s <- as.character(v1); if (length(s) != 1) return(F("um texto só")); if (nchar(s) > 200) return(F("texto longo demais")); return(V(s)) }
  if (tp == "vec") { s <- trimws(as.character(v1)); if (!length(s) || length(s) > 30) return(F("lista vazia ou longa demais")); return(V(s)) }
  if (tp %in% c("colx", "colsy", "colsy2")) { s <- as.character(v1); if (is.null(colunas)) return(F("carregue os dados antes")); if (tp == "colx" && length(s) != 1) return(F("uma coluna só")); bad <- setdiff(s, colunas)
    if (length(bad)) return(F(sprintf("coluna não existe: %s", paste(bad, collapse = ", ")))); return(V(s)) }
  F("tipo de campo não suportado")
}
# Valida as ações. Sai: lista de list(tipo, id, valor, rotulo, ok, motivo, descricao) na mesma ordem. max_acoes protege contra respostas gigantes.
agente_validar <- function(acoes, colunas = NULL, campos = ESPEC_CAMPOS, max_acoes = 25) {
  out <- list(); acoes <- utils::head(acoes, max_acoes)
  for (a in acoes) {
    tp <- as.character(a$tipo %||% ""); it <- list(tipo = tp, id = NA_character_, valor = NULL, ok = FALSE, motivo = "", descricao = "")
    if (tp == "campo") { id <- as.character(a$id %||% ""); c1 <- campos[[id]]
      if (is.null(c1)) { it$motivo <- sprintf("campo \"%s\" não existe", id); it$descricao <- id }
      else { r <- agente_valida_valor(c1, a$valor, colunas); it$id <- id; it$ok <- r$ok; it$valor <- r$valor; it$motivo <- r$motivo; it$descricao <- sprintf("%s = %s", c1$rotulo, if (r$ok) paste(r$valor, collapse = ", ") else paste(unlist(a$valor), collapse = ", ")) } }
    else if (tp == "tipo_grafico") { r <- agente_valida_valor(campos[["tipo_grafico"]], a$valor); it$id <- "tipo_grafico"; it$ok <- r$ok; it$valor <- r$valor; it$motivo <- r$motivo; it$descricao <- sprintf("Tipo de gráfico = %s", as.character(a$valor)) }
    else if (tp == "paleta") { nm <- as.character(a$valor %||% ""); cat <- unlist(.PALETAS_GRUPOS, use.names = FALSE)
      if (length(nm) == 1 && nm %in% c(cat, names(.ESQUEMAS_Z_ANTIGOS))) { it$ok <- TRUE; it$valor <- if (nm %in% names(.ESQUEMAS_Z_ANTIGOS)) .ESQUEMAS_Z_ANTIGOS[[nm]] else nm } else it$motivo <- "paleta desconhecida"; it$descricao <- paste("Paleta =", nm) }
    else if (tp == "comando") { tx <- as.character(a$texto %||% ""); it$ok <- length(tx) == 1 && nzchar(trimws(tx)) && nchar(tx) <= 200; it$valor <- tx; it$motivo <- if (it$ok) "" else "comando vazio ou longo demais"; it$descricao <- paste("Pedido ao relatório:", tx) }
    else { it$motivo <- sprintf("ação \"%s\" não existe", tp); it$descricao <- tp }
    out[[length(out) + 1]] <- it
  }
  out
}

# ---- 6) a base de conhecimento completa (para a TI colocar no Copilot Studio / OneDrive, ou o usuário anexar ao Copilot) -----------------
agente_base_completa <- function(raiz_proj = NULL) {
  raiz_proj <- raiz_proj %||% (if (exists("raiz")) raiz else normalizePath(".."))
  comp <- paste(readLines(file.path("agente", "conhecimento_compacto.md"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  ler <- function(f) if (file.exists(f)) paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n") else ""
  blocos <- vapply(ESPEC, function(b) b$titulo, ""); cs <- c()
  for (b in ESPEC) { ids <- c(vapply(b$campos, function(c) c$id, ""), unlist(lapply(b$grupos, function(g) vapply(g$campos, function(c) c$id, ""))))
    cs <- c(cs, paste0("\n### Bloco: ", b$titulo, "\n", b$resumo %||% ""), vapply(ids[ids %in% names(ESPEC_CAMPOS)], function(i) .ag_desc_campo(ESPEC_CAMPOS[[i]], NULL, 400), "")) }
  pal <- vapply(names(.PALETAS_GRUPOS), function(g) paste0("- ", g, ": ", paste(unname(.PALETAS_GRUPOS[[g]]), collapse = ", ")), "")
  paste(c("# Base de conhecimento do Cinabro (para o Copilot)", "", "Uso: anexe este arquivo ao Copilot (ou a TI o publica como fonte de conhecimento de um agente no Copilot Studio) e pergunte sobre o Cinabro. Respostas devem usar só o que está aqui.", "",
          "## 1. Visão geral e regras", comp, "", "## 2. Modo automático (Excel com várias abas → relatório)", ler(file.path(raiz_proj, "AUTOMATICO.md")), "", "## 3. Todos os campos do app (id [tipo] rótulo opções faixa padrão — ajuda)", cs, "",
          "## 4. Paletas de cores (nomes aceitos)", pal, "", "## 5. Documentação geral (LEIAME)", ler(file.path(raiz_proj, "LEIAME.md"))), collapse = "\n")
}
