# =============================================================================
#  app_shiny/codigo/auto.R — MODO AUTOMÁTICO: do Excel (várias abas) a um relatório de gráficos pronto
# =============================================================================
#  Fluxo:  auto_ler()  →  auto_plano()  →  [auto_comando(): o assistente ajusta o plano]  →  auto_gerar()
#    auto_ler      lê Excel (todas as abas), CSV ou uma pasta, achando sozinho onde começa a tabela
#    auto_sugerir  olha a forma de cada aba (série no tempo, categorias, matriz X-Y-Z, notas por item, estados...) e propõe gráficos
#    auto_plano    junta tudo num plano (lista simples, grava e lê como JSON: um agente externo também pode escrevê-lo)
#    auto_comando  o assistente local: entende pedidos em texto ("só barras", "tire a aba Vendas", "paleta viridis", "em inglês")
#    auto_gerar    desenha tudo: imagens PNG, projetos .cinabro (para editar depois), dashboard HTML/PDF e o plano
#  Nada sai do computador: o assistente é local (regras), sem internet e sem enviar os dados a ninguém.
#  Usa funções do app (nucleo.R, dashboard.R) e do motor; é carregado por app.R e por auto_cli.R.
# =============================================================================

.AUTO_UFS <- c("AC", "AL", "AP", "AM", "BA", "CE", "DF", "ES", "GO", "MA", "MT", "MS", "MG", "PA", "PB", "PR", "PE", "PI", "RJ", "RN", "RS", "RO", "RR", "SC", "SP", "SE", "TO")
.AUTO_RE_ERRO <- "(desvio|desv\\.?|\\bdp\\b|\\bsd\\b|\\bstd\\b|\\berro\\b|incerteza|\\bse\\b|\\bic ?95\\b|\u00b1)"
.AUTO_TIPOS_NOME <- c(barras = "barras", pizza = "pizza", linha = "linha", linha_pontos = "linha com pontos", pontos = "pontos", boxplot = "boxplot",
                      histograma = "histograma", mapa_calor = "mapa de calor", mapa_cor = "mapa de cor", superficie_3d = "superfície 3D", barras_3d = "barras 3D",
                      linhas_3d = "linhas 3D (cascata)", radar = "radar", mapa_brasil = "mapa do Brasil", mapa_mundo = "mapa-múndi", area = "área")
.at <- function(x, idioma = NULL) if (exists("tr", mode = "function")) tr(x, idioma %||% getOption("cinabro.idioma") %||% "pt") else x
.atf <- function(molde, ..., idioma = NULL) sprintf(.at(molde, idioma), ...)

# ---- 1) leitura ------------------------------------------------------------------------------------------------------------------------------------
# texto → número, com vírgula decimal, ponto de milhar, %, R$ ... NA quando não for número
.auto_num <- function(x) {
  x <- trimws(as.character(x)); x <- gsub("^R\\$\\s*|\\s*%$|\\s", "", x)
  out <- rep(NA_real_, length(x))
  br <- grepl("^-?[0-9]{1,3}(\\.[0-9]{3})+(,[0-9]+)?$", x); out[br] <- as.numeric(sub(",", ".", gsub("\\.", "", x[br])))
  vg <- !br & grepl("^-?[0-9]+,[0-9]+$", x); out[vg] <- as.numeric(sub(",", ".", x[vg]))
  pt <- !br & !vg & grepl("^-?([0-9]+\\.?[0-9]*|\\.[0-9]+)([eE][-+]?[0-9]+)?$", x); out[pt] <- as.numeric(x[pt])
  out
}
.auto_data_txt <- function(x) {                                 # "01/03/2024" ou "2024-03-01" → Date; NA se não der
  x <- trimws(as.character(x)); out <- as.Date(rep(NA_character_, length(x)))
  a <- grepl("^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$", x); out[a] <- as.Date(x[a], format = "%d/%m/%Y")
  b <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", x); out[b] <- as.Date(x[b], format = "%Y-%m-%d")
  out
}
# vetor de células (cada uma um valor simples ou NA) → coluna tipada
.auto_coluna <- function(cel) {
  vazio <- vapply(cel, function(x) length(x) == 0 || (length(x) == 1 && is.na(x)), NA)
  v <- cel[!vazio]
  if (!length(v)) return(rep(NA_real_, length(cel)))
  eh_data <- vapply(v, function(x) inherits(x, c("POSIXct", "Date")), NA); eh_num <- vapply(v, is.numeric, NA); eh_lgl <- vapply(v, is.logical, NA)
  res <- NULL
  if (all(eh_data)) {
    z <- do.call(c, lapply(cel, function(x) if (length(x) == 0 || (length(x) == 1 && is.na(x))) as.POSIXct(NA) else as.POSIXct(x)))
    meio <- as.numeric(z[!is.na(z)]) %% 86400
    res <- if (all(abs(meio) < 1e-6)) as.Date(z) else z
  } else if (all(eh_num)) res <- vapply(cel, function(x) if (length(x) == 0 || is.na(x[1])) NA_real_ else as.numeric(x[[1]]), 0)
  else {
    txt <- vapply(cel, function(x) if (length(x) == 0 || (length(x) == 1 && is.na(x))) NA_character_ else if (is.numeric(x)) format(x[[1]], trim = TRUE, digits = 15) else as.character(x[[1]]), "")
    num <- .auto_num(txt); ok <- !is.na(txt)
    dt <- .auto_data_txt(txt)
    if (sum(!is.na(dt)) >= 0.9 * sum(ok)) res <- dt
    else if (sum(!is.na(num)) >= 0.9 * sum(ok) && !all(eh_lgl)) res <- num
    else res <- txt
  }
  res
}
# uma aba lida como células soltas → data.frame limpo (acha sozinho a linha do cabeçalho; ignora títulos, notas e linhas vazias)
.auto_aba_excel <- function(arq, aba) {
  raw <- suppressMessages(suppressWarnings(readxl::read_excel(arq, sheet = aba, col_names = FALSE, col_types = "list", .name_repair = "minimal")))
  if (!nrow(raw) || !ncol(raw)) return(NULL)
  cel <- lapply(raw, function(col) lapply(col, function(x) if (is.null(x) || length(x) == 0 || (length(x) == 1 && is.na(x)) || (is.character(x) && !nzchar(trimws(x)))) NA else x))
  nr <- nrow(raw); nc <- ncol(raw)
  pre <- matrix(FALSE, nr, nc); for (j in seq_len(nc)) pre[, j] <- vapply(cel[[j]], function(x) !(length(x) == 1 && is.na(x)), NA)
  larg <- rowSums(pre); if (!any(larg > 0)) return(NULL)
  topo <- larg[seq_len(min(nr, 40))]; mx <- max(topo); lim <- max(2, ceiling(0.6 * mx))
  cab <- NA_integer_
  for (i in seq_len(max(nr - 1, 1))) if (larg[i] >= lim && (i == nr || larg[i + 1] >= lim)) { cab <- i; break }
  if (is.na(cab)) { cab <- which(larg >= 2)[1]; if (is.na(cab)) return(NULL) }
  fim <- nr; vz <- which(larg[(cab + 1):nr] == 0)
  if (cab < nr && length(vz)) fim <- cab + vz[1] - 1
  if (fim <= cab) return(NULL)
  linhas <- (cab + 1):fim; linhas <- linhas[larg[linhas] >= max(1, floor(0.3 * mx))]
  if (length(linhas) < 1) return(NULL)
  cols_ok <- which(vapply(seq_len(nc), function(j) pre[cab, j] || any(pre[linhas, j]), NA))
  if (length(cols_ok) < 1) return(NULL)
  nm <- vapply(cols_ok, function(j) { x <- cel[[j]][[cab]]; if (length(x) == 1 && is.na(x)) "" else if (is.numeric(x)) format(signif(x[[1]], 12), trim = TRUE, digits = 15) else if (inherits(x, c("POSIXct", "Date"))) format(as.Date(x)) else trimws(as.character(x[[1]])) }, "")
  nm[!nzchar(nm)] <- paste("Coluna", cols_ok[!nzchar(nm)])
  d <- as.data.frame(stats::setNames(lapply(cols_ok, function(j) .auto_coluna(cel[[j]][linhas])), make.unique(nm)), check.names = FALSE, stringsAsFactors = FALSE)
  d[, !vapply(d, function(v) all(is.na(v)), NA), drop = FALSE]
}
# Entra: caminhos (arquivos .xlsx/.xls/.csv ou pastas) e, opcionalmente, os nomes originais (no app o arquivo temporário tem outro nome).
# Sai: list(tabelas = lista nomeada de list(nome, arquivo, aba, dados), ignoradas = texto de cada aba/arquivo que ficou de fora).
auto_ler <- function(caminhos, nomes = NULL, opcoes = NULL) {
  nomes <- nomes %||% basename(caminhos)
  ex <- unlist(lapply(seq_along(caminhos), function(i) if (dir.exists(caminhos[i])) {
    f <- list.files(caminhos[i], pattern = "\\.(xlsx|xlsm|xls|csv)$", ignore.case = TRUE, full.names = TRUE, recursive = FALSE)
    stats::setNames(f, basename(f))
  } else stats::setNames(caminhos[i], nomes[i])))
  if (!length(ex)) .erro("Não achei nenhum arquivo Excel ou CSV para ler.")
  op_csv <- function() utils::modifyList(opcoes %||% (if (exists("CFG0")) CFG0$dados else .cfg_ref$dados), list(relatorio = FALSE))
  tabelas <- list(); ign <- character(0); varios <- length(ex) > 1
  guardar <- function(nome, arq, aba, d, caminho = NA_character_) {
    if (is.null(d) || nrow(d) < 2 || ncol(d) < 2) { ign <<- c(ign, nome); return(invisible()) }
    base <- nome; k <- 2L; while (!is.null(tabelas[[nome]])) { nome <- paste0(base, " (", k, ")"); k <- k + 1L }
    tabelas[[nome]] <<- list(nome = nome, arquivo = arq, aba = aba, dados = d, caminho = caminho)
  }
  for (i in seq_along(ex)) {
    arq <- ex[[i]]; nm <- names(ex)[i]; ext <- tolower(tools::file_ext(nm)); base <- tools::file_path_sans_ext(nm)
    if (ext %in% c("xlsx", "xlsm", "xls")) {
      if (!requireNamespace("readxl", quietly = TRUE)) .erro("Para ler Excel o Cinabro precisa do pacote 'readxl' (install.packages(\"readxl\")). CSV funciona sem ele.")
      abas <- readxl::excel_sheets(arq)
      for (ab in abas) { d <- tryCatch(.auto_aba_excel(arq, ab), error = function(e) NULL); guardar(if (varios) paste0(base, " \u203a ", ab) else ab, nm, ab, d, arq) }
    } else if (ext == "csv") {
      d <- tryCatch(ler_csv(arq, op_csv()), error = function(e) NULL); guardar(base, nm, NA_character_, d, arq)
    }
  }
  if (!length(tabelas)) .erro("Nenhuma aba tinha uma tabela com pelo menos 2 linhas e 2 colunas.")
  list(tabelas = tabelas, ignoradas = ign)
}

# ---- 2) perfil e sugestões ---------------------------------------------------------------------------------------------------------------------
.auto_tipo_col <- function(v) {
  if (inherits(v, c("Date", "POSIXct"))) return("data")
  x <- v[!is.na(v)]; u <- unique(x)
  if (length(u) <= 1) return("constante")
  if (is.numeric(v)) { if (all(x == round(x)) && length(u) <= 8 && length(x) >= 3 * length(u)) "grupo_num" else "numero" }
  else if (length(u) == length(x)) "rotulo" else "categoria"
}
.auto_mono <- function(v) { x <- v[!is.na(v)]; length(x) >= 3 && (all(diff(as.numeric(x)) > 0) || all(diff(as.numeric(x)) < 0)) }
auto_perfil <- function(d) {
  tp <- vapply(d, .auto_tipo_col, ""); list(n = nrow(d), nc = ncol(d), tipos = tp, nomes = names(d))
}
# pareia colunas de erro (desvio, DP...) com a série a que pertencem; devolve list(principais, erros, series = data.frame no formato do app ou NULL)
.auto_erros <- function(nums) {
  eh_err <- grepl(.AUTO_RE_ERRO, nums, ignore.case = TRUE, perl = TRUE); err <- nums[eh_err]; prin <- nums[!eh_err]
  if (!length(err) || !length(prin)) return(list(principais = nums, erros = character(0), series = NULL))
  par <- rep("", length(prin))
  for (e in err) {
    nucleo <- tolower(trimws(gsub("[^[:alnum:] ]", " ", gsub(.AUTO_RE_ERRO, "", e, ignore.case = TRUE, perl = TRUE))))
    k <- if (nzchar(nucleo)) which(vapply(tolower(prin), function(p) grepl(nucleo, p, fixed = TRUE) || grepl(tolower(p), nucleo, fixed = TRUE), NA) & par == "") else integer(0)
    if (!length(k) && length(err) == 1 && length(prin) == 1) k <- 1L
    if (!length(k) && length(err) == length(prin)) k <- which(par == "")[1]
    if (length(k) && !is.na(k[1])) par[k[1]] <- e
  }
  list(principais = prin, erros = err[err %in% par], series = if (any(nzchar(par))) data.frame(nome = prin, cor = "", forma = "", tamanho = NA_real_, linha = NA_real_, borda = NA_real_, legenda = prin, erro = par, stringsAsFactors = FALSE))
}
.auto_titulo <- function(nome, x1 = NULL, ys = NULL) {
  t <- trimws(gsub("[_]+", " ", sub("^.*\u203a\\s*", "", nome)))
  if (grepl("^(plan|sheet|folha|tabela|dados|aba)\\s*[0-9]*$", tolower(t)) && length(ys)) t <- paste0(paste(utils::head(ys, 3), collapse = ", "), if (!is.null(x1)) paste0(" \u00d7 ", x1) else "")
  paste0(toupper(substr(t, 1, 1)), substr(t, 2, nchar(t)))
}
# acabamento automático: legenda fora do gráfico (não cobre as linhas), nomes dos eixos úteis e rótulos que não se encavalam
.auto_unidade <- function(ys) { u <- regmatches(ys, regexpr("\\([^)]{1,12}\\)", ys)); if (length(u) == length(ys) && length(unique(u)) == 1) paste0("Valor ", u[1]) else if (length(ys) == 1) ys else "Valor" }
# colunas de ordens de grandeza muito diferentes (R$ mil × %, por exemplo) não cabem no mesmo eixo: ficam as da mesma escala da 1ª; as outras vão para 'fora'
.auto_mesma_escala <- function(d, cols) {
  if (length(cols) < 2) return(list(ficam = cols, fora = character(0)))
  med <- vapply(d[cols], function(v) { m <- stats::median(abs(v), na.rm = TRUE); if (!is.finite(m) || m == 0) mean(abs(v), na.rm = TRUE) else m }, 0)
  ref <- med[1]; if (!is.finite(ref) || ref == 0) return(list(ficam = cols, fora = character(0)))
  ok <- is.finite(med) & med / ref <= 20 & med / ref >= 1 / 20
  list(ficam = cols[ok], fora = cols[!ok])
}
# em quantas linhas dividir a legenda para ela caber na largura do gráfico (NULL = uma linha só)
.auto_leg_linhas <- function(nomes) { k <- ceiling((sum(nchar(as.character(nomes))) + 5 * length(nomes)) / 48); if (k <= 1) NULL else min(k, 4L) }
.auto_rotulos_longos <- function(rotulos) { r <- as.character(rotulos); length(r) >= 4 && max(nchar(r)) * length(r) > 55 }
# Propõe gráficos para UMA tabela. Sai: lista (da mais à menos indicada) de list(tipo, score, porque, valores, series, ordenar).
auto_sugerir <- function(d, nome = "Dados", idioma = "pt") {
  p <- auto_perfil(d); n <- p$n; nc <- p$nc; nomes <- p$nomes; tp <- p$tipos; x1 <- nomes[1]
  sug <- list(); titulo <- .auto_titulo(nome)
  Q <- function(x) .at(x, idioma)
  add <- function(tipo, score, porque, valores = list(), series = NULL, ordenar = NULL, titulo_extra = NULL)
    sug[[length(sug) + 1]] <<- list(tipo = tipo, score = score, porque = if (is.null(attr(porque, "traduzido"))) Q(porque) else as.vector(porque), valores = c(list(tipo_grafico = tipo, titulo_grafico = titulo_extra %||% titulo), valores), series = series, ordenar = ordenar)
  eh_num <- function(k) tp[k] %in% c("numero", "grupo_num")
  nums <- nomes[eh_num(nomes)]
  cab_num <- suppressWarnings(.auto_num(nomes[-1]))
  # matriz X, Y, Z: 1ª coluna numérica e cabeçalhos numéricos
  if (nc >= 4 && eh_num(x1) && n >= 3 && !anyNA(cab_num) && all(eh_num(nomes[-1]))) {
    if (n >= 15 && nc - 1 >= 4) {
      add("linhas_3d", 0.88, "tabela com a 1ª coluna e os cabeçalhos numéricos e muitas linhas (como espectros ou perfis): uma linha por coluna, em cascata", list())
      add("superficie_3d", 0.72, "a mesma tabela vista como superfície (eixo Z em altura e cor)", list())
      add("mapa_cor", 0.5, "a mesma tabela vista de cima, só em cores", list())
    } else {
      add("superficie_3d", 0.92, "1ª coluna e cabeçalhos numéricos: uma grandeza Z que depende de X e Y", list())
      add("mapa_cor", 0.62, "a mesma grade vista de cima, em cores", list())
      if (n * (nc - 1) <= 100) add("barras_3d", 0.4, "uma barra por célula da grade", list())
    }
    return(.auto_fim(sug))
  }
  rot <- tp[1] == "rotulo"                                          # itens únicos, um por linha (uma coluna de grupos que se repete NÃO é isso)
  # estados brasileiros
  if (rot && n >= 5 && mean(toupper(trimws(as.character(d[[1]]))) %in% .AUTO_UFS) >= 0.7 && length(nums) >= 1)
    add("mapa_brasil", 0.95, "a 1ª coluna traz siglas de estados: valor por estado no mapa", list(coluna_x = x1, colunas_y = nums[1]))
  # itens (texto) × muitas colunas numéricas: radar ou mapa de calor
  er <- .auto_erros(nums); esc <- .auto_mesma_escala(d, er$principais); fora_escala <- esc$fora
  if (rot && length(esc$ficam) >= 1) er$principais <- esc$ficam
  if (rot && length(er$principais) >= 3) {
    escala_ok <- all(vapply(d[er$principais], function(v) { r <- range(v, na.rm = TRUE); r[1] >= 0 && r[2] <= 100 }, NA)) && { m <- vapply(d[er$principais], max, 0, na.rm = TRUE); max(m) / max(min(m), 1e-9) <= 10 }
    if (n >= 2 && n <= 8 && length(er$principais) <= 12 && escala_ok) add("radar", if (n <= 5) 0.84 else 0.5, "poucos itens avaliados em várias dimensões na mesma escala: o radar mostra o perfil de cada um", list(coluna_x = x1, colunas_y = er$principais, radar_legenda_posicao = "base", radar_min = 0, legenda_n_linhas = .auto_leg_linhas(d[[1]])))
    if (n >= 3) add("mapa_calor", if (n > 5 || length(er$principais) > 12 || !escala_ok) 0.82 else 0.56, "muitos itens × muitas variáveis: o mapa de calor mostra onde cada valor é alto ou baixo", c(list(coluna_x = x1, calor_valores = n * length(er$principais) <= 80, calor_casas = 1), if (.auto_rotulos_longos(er$principais)) list(x_rotacao_numeros = 30)))
  }
  # itens (texto) × 1 a 3 colunas numéricas: barras (com barras de erro, se houver DP)
  if (rot && length(er$principais) >= 1 && length(er$principais) <= 3 && n >= 2) {
    v <- list(coluna_x = x1, colunas_y = er$principais)
    if (length(er$principais) == 1) v$legenda_mostrar <- "nao" else { v$legenda_posicao <- "base"; v$legenda_n_linhas <- .auto_leg_linhas(er$principais) }
    if (.auto_rotulos_longos(d[[1]])) v$x_rotacao_numeros <- 30
    if (length(er$erros)) v$colunas_erro <- er$erros
    ord <- if (length(er$principais) == 1 && n >= 4) "desc" else NULL
    pq <- structure(paste0(Q("itens (texto) com "), if (length(er$principais) == 1) Q("um valor") else Q("poucos valores"), Q(" cada: barras"), if (length(er$erros)) Q(", com as barras de erro dos desvios") else "", if (!is.null(ord)) Q(", do maior para o menor") else "", if (length(fora_escala)) paste0(" (", Q("ficaram de fora, por terem outra escala: "), paste(fora_escala, collapse = ", "), ")") else ""), traduzido = TRUE)
    add("barras", 0.86, pq, v, er$series, ord)
    if (length(er$principais) == 1 && n >= 2 && n <= 8 && all(d[[er$principais]] > 0, na.rm = TRUE) && !length(er$erros)) add("pizza", 0.45, "poucas partes positivas de um todo", list(coluna_x = x1, colunas_y = er$principais), NULL)
  }
  # grupos em formato longo: uma coluna de categorias que se repete + valores
  cats <- nomes[tp == "categoria"]
  if (length(cats) >= 1 && length(nums) >= 1 && !rot) {
    ys <- setdiff(nums, cats)
    if (length(ys)) add("boxplot", 0.76, "uma coluna de grupos que se repete, com os valores de cada um: caixas comparam os grupos", list(coluna_grupo = cats[1], colunas_y = ys[1]))
  } else if (length(cats) >= 1 && length(nums) >= 1 && rot && length(er$principais) == 0) NULL
  # série no tempo / X numérico crescente
  xdata <- tp[1] == "data"; xmono <- eh_num(x1) && .auto_mono(d[[1]])
  if ((xdata || xmono) && length(nums) >= 1) {
    ys <- setdiff(nomes[eh_num(nomes)], x1); er2 <- .auto_erros(ys); esc2 <- .auto_mesma_escala(d, er2$principais)
    if (length(esc2$ficam) >= 1) er2$principais <- esc2$ficam
    if (length(er2$principais)) {
      v <- list(coluna_x = x1, colunas_y = er2$principais, y_titulo = .auto_unidade(er2$principais)); if (length(er2$erros)) v$colunas_erro <- er2$erros
      if (length(er2$principais) >= 2) { v$legenda_posicao <- "base"; v$legenda_n_linhas <- .auto_leg_linhas(er2$principais) } else v$legenda_mostrar <- "nao"
      tipo <- if (n <= 30 && !xdata) "linha_pontos" else "linha"
      if (xdata) v$x_folga_pct <- 4
      pq <- structure(paste0(if (xdata) Q("uma coluna de datas: a evolução ao longo do tempo") else Q("a 1ª coluna cresce (tempo, dose, temperatura...): como as colunas mudam ao longo dela"), if (length(esc2$fora)) paste0(" (", Q("ficaram de fora, por terem outra escala: "), paste(esc2$fora, collapse = ", "), ")") else ""), traduzido = TRUE)
      add(tipo, if (xdata) 0.9 else 0.84, pq, v, er2$series)
      if (length(er2$principais) == 1 && n >= 10) add("histograma", 0.3, "a distribuição dos valores", list(colunas_y = er2$principais))
    }
  }
  # réplicas lado a lado: todas as colunas numéricas, 1ª coluna sem ordem
  if (length(sug) == 0 && length(nums) == nc && nc >= 2 && n >= 5 && !xmono) add("boxplot", 0.62, "colunas numéricas sem ordem entre as linhas: cada coluna é um grupo de réplicas", list(colunas_y = nums))
  # uma só coluna numérica com muitas linhas
  if (length(sug) == 0 && length(nums) >= 1 && n >= 15) add("histograma", 0.6, "uma coluna numérica com muitos valores: a distribuição", list(colunas_y = nums[1]))
  # último recurso: 1ª coluna qualquer como eixo X
  if (length(sug) == 0 && length(nums) >= 1 && !eh_num(x1) && n >= 2) add("barras", 0.4, "tabela de itens × valores", list(coluna_x = x1, colunas_y = nums[seq_len(min(3, length(nums)))]))
  if (length(sug) == 0 && length(nums) >= 2) add("linha_pontos", 0.35, "colunas numéricas: a 1ª no eixo X", list(coluna_x = nums[1], colunas_y = nums[-1]))
  .auto_fim(sug)
}
.auto_fim <- function(sug) { if (!length(sug)) return(sug); sug[order(-vapply(sug, function(s) s$score, 0))] }

# ---- 3) plano ------------------------------------------------------------------------------------------------------------------------------------
# Entra: o resultado de auto_ler() e opções (titulo, subtitulo, idioma, estilo, paleta, formato, publico = "lideranca"|"tecnico").
auto_plano <- function(lido, opcoes = list()) {
  tabs <- lido$tabelas; gs <- list(); k <- 0L
  for (nm in names(tabs)) {
    t <- tabs[[nm]]; sug <- tryCatch(auto_sugerir(t$dados, nm, opcoes$idioma %||% "pt"), error = function(e) list())
    if (!length(sug)) next
    k <- k + 1L; s <- sug[[1]]
    gs[[length(gs) + 1]] <- list(id = paste0("g", k), tabela = nm, arquivo = t$arquivo, origem = if (!is.null(t$caminho) && !is.na(t$caminho) && file.exists(t$caminho)) normalizePath(t$caminho, winslash = "/") else NULL, aba = t$aba, incluir = TRUE, tipo = s$tipo, titulo = s$valores$titulo_grafico,
                                 valores = s$valores[setdiff(names(s$valores), c("tipo_grafico", "titulo_grafico"))], series = s$series, ordenar = s$ordenar, porque = s$porque, score = s$score,
                                 alternativas = lapply(sug[-1], function(a) list(tipo = a$tipo, score = a$score, porque = a$porque, valores = a$valores[setdiff(names(a$valores), c("tipo_grafico", "titulo_grafico"))], series = a$series, ordenar = a$ordenar)))
  }
  if (!length(gs)) .erro("O Cinabro não conseguiu propor gráficos para estas tabelas. Veja se há colunas numéricas.")
  plano <- list(versao = 1, titulo = opcoes$titulo %||% "Relatório de gráficos", subtitulo = opcoes$subtitulo %||% sprintf("gerado em %s", format(Sys.Date(), "%d/%m/%Y")),
                idioma = opcoes$idioma %||% "pt", estilo = opcoes$estilo %||% "padrao", paleta = opcoes$paleta, formato = opcoes$formato %||% "a4h", destaques = !isFALSE(opcoes$destaques),
                publico = opcoes$publico %||% "tecnico", ignoradas = as.list(lido$ignoradas), graficos = gs)
  if (identical(plano$publico, "lideranca")) plano <- auto_resumo_executivo(plano)
  plano
}
# liderança: só o essencial (os gráficos mais indicados, no máximo 6, um por aba, sem as alternativas fracas)
auto_resumo_executivo <- function(plano, max = 6) {
  sc <- vapply(plano$graficos, function(g) g$score, 0); ord <- order(-sc); manter <- ord[seq_len(min(max, length(ord)))]
  for (i in seq_along(plano$graficos)) plano$graficos[[i]]$incluir <- i %in% manter
  plano$publico <- "lideranca"; plano
}
auto_plano_json <- function(plano) as.character(jsonlite::toJSON(plano, auto_unbox = TRUE, null = "null", na = "null", pretty = TRUE, digits = NA))
auto_plano_ler <- function(arquivo_ou_texto) {
  txt <- if (file.exists(arquivo_ou_texto)) paste(readLines(arquivo_ou_texto, warn = FALSE, encoding = "UTF-8"), collapse = "\n") else arquivo_ou_texto
  p <- tryCatch(jsonlite::fromJSON(txt, simplifyVector = FALSE), error = function(e) .erro("O plano não é um JSON válido: ", conditionMessage(e)))
  if (is.null(p$graficos)) .erro("O plano não tem a lista 'graficos'.")
  for (i in seq_along(p$graficos)) {
    g <- p$graficos[[i]]; g$incluir <- !isFALSE(g$incluir); g$valores <- g$valores %||% list()
    g$valores <- lapply(g$valores, function(v) if (is.list(v)) unlist(v, use.names = FALSE) else v)
    if (!is.null(g$series) && length(g$series)) {
      s <- if (is.data.frame(g$series)) g$series else do.call(rbind, lapply(g$series, function(r) as.data.frame(lapply(r, function(x) if (is.null(x)) NA else x), stringsAsFactors = FALSE)))
      pad <- list(cor = "", forma = "", tamanho = NA_real_, linha = NA_real_, borda = NA_real_, legenda = s$nome, erro = "")       # um plano escrito à mão pode trazer só "nome" e "erro"
      for (k in names(pad)) if (is.null(s[[k]])) s[[k]] <- pad[[k]]
      for (k in c("cor", "forma", "legenda", "erro")) s[[k]][is.na(s[[k]])] <- ""
      g$series <- s[, c("nome", "cor", "forma", "tamanho", "linha", "borda", "legenda", "erro"), drop = FALSE]
    } else g$series <- NULL
    p$graficos[[i]] <- g
  }
  p
}
# lê de novo as tabelas citadas por um plano (arquivos na mesma pasta do plano ou em 'pasta')
auto_tabelas_do_plano <- function(plano, pasta) {
  arqs <- unique(unlist(lapply(plano$graficos, function(g) g$arquivo))); arqs <- arqs[!is.na(arqs)]
  orig <- vapply(arqs, function(a) { o <- unlist(lapply(plano$graficos, function(g) if (identical(g$arquivo, a)) g$origem)); if (length(o)) o[1] else NA_character_ }, "")
  caminhos <- vapply(seq_along(arqs), function(k) { for (c1 in c(file.path(pasta, arqs[k]), orig[k], arqs[k])) if (!is.na(c1) && file.exists(c1)) return(c1); NA_character_ }, "")
  if (anyNA(caminhos)) .erro("Não achei o(s) arquivo(s) do plano: ", paste(arqs[is.na(caminhos)], collapse = ", "))
  auto_ler(unname(caminhos), arqs)
}

# ---- 4) do plano às abas / ao disco ----------------------------------------------------------------------------------------------------
.auto_estilo_valores <- function(plano) {
  v <- list(largura_cm = 18, altura_cm = 11)
  est <- plano$estilo %||% "padrao"
  if (est != "padrao" && exists("PRESETS") && !is.null(PRESETS[[est]])) v <- utils::modifyList(v, PRESETS[[est]])
  if (identical(est, "apresentacao")) v$tamanho_texto_pt <- NULL                     # no dashboard o texto já é redimensionado; só a proporção da página vale
  if (!is.null(plano$paleta) && nzchar(plano$paleta)) { v$cores_paleta <- plano$paleta; v$calor_esquema <- if (plano$paleta == "cinabro") "cinabro_degrade" else plano$paleta }
  v
}
.auto_dados_prep <- function(d, g) {
  if (!is.null(g$ordenar) && length(g$valores$colunas_y) >= 1 && g$valores$colunas_y[1] %in% names(d)) d <- d[order(d[[g$valores$colunas_y[1]]], decreasing = identical(g$ordenar, "desc")), , drop = FALSE]
  d
}
auto_abas <- function(plano, tabelas) {
  base <- .auto_estilo_valores(plano); out <- list(); k <- 0L
  for (g in plano$graficos) {
    if (!isTRUE(g$incluir)) next
    t <- tabelas[[g$tabela]]; if (is.null(t)) next
    k <- k + 1L
    v <- utils::modifyList(base, c(list(tipo_grafico = g$tipo, titulo_grafico = g$titulo), g$valores))
    out[[length(out) + 1]] <- list(nome = paste0(k, ". ", .auto_titulo(g$tabela)), dados = .auto_dados_prep(t$dados, g), valores = v, series = g$series, grafico = g)
  }
  out
}
.auto_arquivo_seguro <- function(x) { x <- gsub("[^A-Za-z0-9_.-]+", "_", iconv(x, to = "ASCII//TRANSLIT")); x <- gsub("^_+|_+$", "", x); if (!nzchar(x)) "grafico" else substr(x, 1, 50) }
# dados em CSV (; e vírgula decimal, datas dd/mm/aaaa): é o que vai dentro do projeto .cinabro
.auto_csv <- function(d, arq) {
  d2 <- d; for (j in seq_along(d2)) if (inherits(d2[[j]], c("Date", "POSIXct"))) d2[[j]] <- format(d2[[j]], "%d/%m/%Y")
  utils::write.table(d2, arq, sep = ";", dec = ",", row.names = FALSE, na = "", fileEncoding = "UTF-8"); invisible(arq)
}
# Gera tudo numa pasta. Sai: list(pasta, arquivos, graficos_ok, erros, avisos, dashboard = lista com estado/graficos).
auto_gerar <- function(plano, tabelas, saida, cfg0 = NULL, progresso = function(i, n, nome) NULL, pdf = TRUE, dpi = 200) {
  cfg0 <- cfg0 %||% CFG0; idm <- plano$idioma %||% "pt"
  dir.create(saida, recursive = TRUE, showWarnings = FALSE)
  for (s in c("graficos", "projetos", "dados")) dir.create(file.path(saida, s), showWarnings = FALSE)
  abas <- auto_abas(plano, tabelas); n <- length(abas)
  if (!n) .erro("Nenhum gráfico está marcado para entrar no relatório.")
  ok <- 0L; erros <- character(0); avisos <- character(0); arqs <- character(0); abas_ok <- list()
  for (i in seq_along(abas)) {
    a <- abas[[i]]; progresso(i, n, a$nome); id <- sprintf("%02d_%s", i, .auto_arquivo_seguro(.auto_titulo(a$grafico$tabela)))
    r <- tryCatch(construir_grafico(a$dados, montar_variaveis(a$valores, cfg0, a$series), cfg0, preview = FALSE, idioma = idm), error = function(e) list(erro = conditionMessage(e)))
    if (!is.null(r$erro)) { erros <- c(erros, sprintf("%s: %s", a$nome, substr(r$erro, 1, 200))); next }
    if (length(r$avisos)) avisos <- c(avisos, paste0(a$nome, ": ", substr(paste(r$avisos, collapse = " | "), 1, 200)))
    cf <- r$cfg; cf$exportacao$pasta <- file.path(saida, "graficos"); cf$exportacao$formatos <- "png"; cf$exportacao$dpi <- dpi
    png <- tryCatch(suppressMessages(salvar(r$g, cf, nome = id)), error = function(e) { erros <<- c(erros, sprintf("%s: não consegui gravar a imagem (%s)", a$nome, substr(conditionMessage(e), 1, 120))); NULL })
    csv <- file.path(saida, "dados", paste0(id, ".csv")); .auto_csv(a$dados, csv)
    pj <- montar_projeto(list(versao = 2, dados = basename(csv), valores = a$valores, series = a$series, congelados = character(0), salvo_em = format(Sys.time(), "%d/%m/%Y %H:%M"), arquivo_dados = basename(csv)), csv)
    arq_pj <- file.path(saida, "projetos", paste0(id, ".cinabro")); writeLines(projeto_json(pj), arq_pj, useBytes = TRUE)
    arqs <- c(arqs, png, arq_pj); ok <- ok + 1L; abas_ok[[length(abas_ok) + 1]] <- a
  }
  dash <- NULL
  if (length(abas_ok)) {
    dr <- tryCatch(dash_construir(abas_ok, list(idioma = idm, formato = plano$formato %||% "a4h", destaques = !isFALSE(plano$destaques), titulo = plano$titulo, subtitulo = plano$subtitulo)), error = function(e) list(graficos = list(), avisos = conditionMessage(e)))
    avisos <- c(avisos, dr$avisos)
    if (length(dr$graficos)) {
      json <- .dash_json(dr$graficos)
      f1 <- file.path(saida, "dashboard.html"); f2 <- file.path(saida, "dashboard_editavel.html")
      writeLines(dash_html(dr$estado, json, "ver"), f1, useBytes = TRUE); writeLines(dash_html(dr$estado, json, "editar"), f2, useBytes = TRUE); arqs <- c(arqs, f1, f2)
      if (isTRUE(pdf)) { tmp <- file.path(saida, "_pdf.html"); writeLines(dash_html(dr$estado, json, "pdf"), tmp, useBytes = TRUE)
        fp <- file.path(saida, "dashboard.pdf"); okp <- tryCatch(dash_gerar_pdf(tmp, fp), error = function(e) FALSE); unlink(tmp)
        if (isTRUE(okp) && file.exists(fp)) arqs <- c(arqs, fp) else avisos <- c(avisos, .at("O PDF não foi gerado (não achei o Edge ou o Chrome); o dashboard.html abre em qualquer navegador e imprime em PDF.", idm)) }
      dash <- list(estado = dr$estado, graficos = json, id = dr$estado$id)
    }
  }
  pl <- file.path(saida, "plano.json"); writeLines(auto_plano_json(plano), pl, useBytes = TRUE); arqs <- c(arqs, pl)
  resumo <- c(sprintf("Relatório gerado pelo Cinabro em %s", format(Sys.time(), "%d/%m/%Y %H:%M")), sprintf("Gráficos: %d de %d", ok, n),
              if (length(erros)) c("", "Não saíram:", paste0(" - ", erros)), if (length(avisos)) c("", "Avisos:", paste0(" - ", avisos)), if (length(plano$ignoradas)) c("", "Abas que ficaram de fora (sem tabela):", paste0(" - ", unlist(plano$ignoradas))),
              "", "dashboard.html: o relatório numa página (abre em qualquer navegador; dashboard_editavel.html permite arrumar os blocos).", "graficos/: uma imagem PNG por gráfico (200 dpi).",
              "projetos/: arquivos .cinabro; abra no Cinabro (Abrir projeto) para editar um gráfico com os dados dentro.", "dados/: a tabela usada em cada gráfico.", "plano.json: o plano deste relatório; pode ser editado e rodado de novo (auto_cli.R plano.json).")
  writeLines(resumo, file.path(saida, "LEIA-ME.txt"), useBytes = TRUE)
  list(pasta = saida, arquivos = arqs, graficos_ok = ok, graficos_total = n, erros = erros, avisos = avisos, dashboard = dash)
}

# ---- 5) assistente local (regras) -----------------------------------------------------------------------------------------------------------
.auto_sem_acento <- function(x) tolower(iconv(x, to = "ASCII//TRANSLIT"))
.AUTO_TIPOS_PALAVRAS <- list(barras = c("barra", "barras", "coluna", "colunas"), pizza = c("pizza", "rosca"), linha = c("linha", "linhas"), pontos = c("ponto", "pontos", "dispersao"),
                             boxplot = c("boxplot", "caixa", "caixas"), histograma = c("histograma", "distribuicao"), mapa_calor = c("mapa de calor", "calor", "heatmap"),
                             mapa_cor = c("mapa de cor"), superficie_3d = c("superficie", "3d"), linhas_3d = c("cascata", "waterfall"), radar = c("radar", "teia", "aranha"),
                             mapa_brasil = c("mapa do brasil", "brasil", "estados"), barras_3d = c("barras 3d"))
.auto_classe_tipo <- function(tipo) switch(tipo, barras = , barras_3d = "barras", linha = , linha_pontos = , pontos = , area = "linhas", mapa_brasil = , mapa_mundo = "mapas", superficie_3d = , linhas_3d = , mapa_cor = , barras_3d = "3d", tipo)
.auto_achar_graficos <- function(plano, alvo) {              # números ("2", "aba 3", "1 e 4") ou pedaço do nome da aba/título
  a <- trimws(.auto_sem_acento(alvo)); a <- trimws(gsub("^(a|o|as|os|da|de|do|na|no|la|las|el|los|the)\\s+", "", a)); if (!nzchar(a)) return(integer(0))
  if (grepl("^(aba|abas|grafico|graficos|numero|n|#)?\\s*[0-9][0-9 ,e]*$", a)) {
    nums <- as.integer(regmatches(a, gregexpr("[0-9]+", a))[[1]]); return(nums[nums >= 1 & nums <= length(plano$graficos)])
  }
  a <- trimws(gsub("^(aba|abas|grafico|graficos)\\s+(de |da |do |dos |das )?", "", a))
  which(vapply(plano$graficos, function(g) grepl(a, .auto_sem_acento(paste(g$tabela, g$titulo)), fixed = TRUE), NA))
}
.auto_lista <- function(plano, idioma = NULL) paste0(vapply(seq_along(plano$graficos), function(i) { g <- plano$graficos[[i]]
  sprintf("%s%d. %s \u2014 %s", if (isTRUE(g$incluir)) "" else "(fora) ", i, g$tabela, .at(.AUTO_TIPOS_NOME[[g$tipo]] %||% g$tipo, idioma)) }, ""), collapse = "\n")
# Troca o tipo do gráfico i por outro que combine com a tabela (uma das alternativas). Sai: list(plano, resposta, mudou).
auto_trocar_tipo <- function(plano, i, tipo, idioma = NULL) {
  idioma <- idioma %||% plano$idioma %||% "pt"; g <- plano$graficos[[i]]; nome <- function(x) .at(.AUTO_TIPOS_NOME[[x]] %||% x, idioma)
  N <- function(msg) list(plano = plano, resposta = msg, mudou = FALSE)
  if (g$tipo == tipo) return(N(.atf("A aba %d já é %s.", i, nome(tipo), idioma = idioma)))
  if (tipo == "linha" && g$tipo == "linha_pontos") { plano$graficos[[i]]$tipo <- "linha"; return(list(plano = plano, resposta = .atf("Aba %d: agora só linha.", i, idioma = idioma), mudou = TRUE)) }
  alts <- g$alternativas; k <- which(vapply(alts, function(a) a$tipo == tipo || (tipo == "linha" && a$tipo == "linha_pontos"), NA))
  if (!length(k)) { ops <- unique(c(g$tipo, vapply(alts, function(a) a$tipo, ""))); return(N(.atf("Essa aba não combina com %s. Para ela posso: %s.", nome(tipo), paste(vapply(ops, nome, ""), collapse = ", "), idioma = idioma))) }
  a <- alts[[k[1]]]; alts[[k[1]]] <- list(tipo = g$tipo, score = g$score, porque = g$porque, valores = g$valores, series = g$series, ordenar = g$ordenar)
  g$tipo <- a$tipo; g$score <- a$score; g$porque <- a$porque; g$valores <- a$valores[setdiff(names(a$valores), c("tipo_grafico", "titulo_grafico"))]; g$series <- a$series; g$ordenar <- a$ordenar; g$alternativas <- alts
  plano$graficos[[i]] <- g
  list(plano = plano, resposta = .atf("Aba %d (%s) agora é %s.", i, g$tabela, nome(g$tipo), idioma = idioma), mudou = TRUE)
}
# Palavras de pedidos em inglês e espanhol viram as do português (o assistente entende os três idiomas)
.AUTO_SINONIMOS <- c("only" = "so", "solo" = "so", "just" = "so", "remove" = "tire", "delete" = "tire", "drop" = "tire", "without" = "sem", "sin" = "sem", "quita" = "tire", "quitar" = "tire", "elimina" = "tire", "eliminar" = "tire",
  "include" = "inclua", "add" = "inclua", "incluye" = "inclua", "incluir" = "inclua", "agrega" = "inclua", "all" = "todos", "everything" = "todos", "todo" = "todos", "title" = "titulo", "subtitle" = "subtitulo", "subtitulo" = "subtitulo",
  "palette" = "paleta", "colors" = "paleta", "colours" = "paleta", "tab" = "aba", "sheet" = "aba", "hoja" = "aba", "pestana" = "aba", "chart" = "grafico", "charts" = "graficos", "graph" = "grafico", "grafico" = "grafico",
  "bars" = "barras", "bar" = "barras", "lines" = "linhas", "line" = "linha", "lineas" = "linhas", "linea" = "linha", "points" = "pontos", "pie" = "pizza", "pastel" = "pizza", "heatmap" = "mapa de calor",
  "complete" = "completo", "full" = "completo", "detailed" = "completo", "summary" = "resumo", "executive" = "executiv", "leadership" = "lideranca", "resumen" = "resumo", "portrait" = "retrato", "vertical" = "retrato",
  "landscape" = "paisagem", "horizontal" = "paisagem", "presentation" = "apresentacao", "presentacion" = "apresentacao", "publication" = "publicacao", "publicacion" = "publicacao",
  "style" = "estilo", "list" = "lista", "help" = "ajuda", "ayuda" = "ajuda", "as" = "como", "into" = "como", "to" = "para")
.auto_palavras_pt <- function(t) {
  w <- strsplit(t, "(?<=\\s)|(?=\\s)", perl = TRUE)[[1]]
  k <- tolower(w) %in% names(.AUTO_SINONIMOS); w[k] <- .AUTO_SINONIMOS[tolower(w[k])]; paste(w, collapse = "")
}
# Entra: o plano e um texto do usuário. Sai: list(plano, resposta, mudou).
auto_comando <- function(plano, texto, idioma = NULL) {
  idioma <- idioma %||% plano$idioma %||% "pt"; txt0 <- trimws(texto); t <- .auto_palavras_pt(.auto_sem_acento(txt0)); R <- function(p, msg) list(plano = p, resposta = msg, mudou = TRUE)
  N <- function(msg) list(plano = plano, resposta = msg, mudou = FALSE)
  if (!nzchar(t)) return(N(.at("Escreva o que você quer mudar. Por exemplo: \"só barras\", \"tire a aba 3\", \"título: Resultados do trimestre\" ou \"paleta viridis\".", idioma)))
  if (grepl("^(ajuda|help|o que|como|exemplos?)", t) || grepl("o que (eu )?posso", t))
    return(N(.at("Posso: mudar o título (\"título: ...\"), o idioma (\"em inglês\"), a paleta (\"paleta viridis\"), tirar ou incluir gráficos (\"tire a aba 3\", \"inclua a aba Vendas\"), filtrar por tipo (\"só barras\", \"todos\"), trocar o tipo (\"a aba 2 como pizza\"), resumir (\"resumo para a liderança\" ou \"completo\"), o estilo (\"estilo apresentação\") e a página (\"retrato\"). \"lista\" mostra os gráficos.", idioma)))
  if (grepl("^(lista|listar|mostre|mostrar|quais)", t)) return(N(.atf("Gráficos do relatório:\n%s", .auto_lista(plano, idioma), idioma = idioma)))
  # título / subtítulo
  m <- regmatches(txt0, regexec("^\\s*(subt[i\u00ed]tulo|subtitle)\\s*[:=-]\\s*(.+)$", txt0, ignore.case = TRUE))[[1]]
  if (length(m)) { plano$subtitulo <- trimws(m[3]); return(R(plano, .atf("Subtítulo: \"%s\".", plano$subtitulo, idioma = idioma))) }
  m <- regmatches(txt0, regexec("^\\s*(t[i\u00ed]tulo|title|chame de|nome)(\\s+(do|of the|del) (relat[o\u00f3]rio|report|informe|dashboard|painel))?\\s*[:=-]?\\s*(.+)$", txt0, ignore.case = TRUE))[[1]]
  if (length(m) && nzchar(trimws(m[6]))) { plano$titulo <- trimws(gsub("^\"|\"$", "", m[6])); return(R(plano, .atf("Título: \"%s\".", plano$titulo, idioma = idioma))) }
  # idioma
  if (grepl("ingles|english", t)) { plano$idioma <- "en"; return(R(plano, "The report will be generated in English.")) }
  if (grepl("espanhol|espanol|spanish", t)) { plano$idioma <- "es"; return(R(plano, "El informe se generar\u00e1 en espa\u00f1ol.")) }
  if (grepl("portugues|portuguese", t)) { plano$idioma <- "pt"; return(R(plano, "O relatório será gerado em português.")) }
  # página / destaques / estilo
  if (grepl("retrato", t)) { plano$formato <- "a4v"; return(R(plano, .at("Página em retrato (A4 em pé).", idioma))) }
  if (grepl("paisagem", t)) { plano$formato <- "a4h"; return(R(plano, .at("Página em paisagem (A4 deitada).", idioma))) }
  if (grepl("sem destaques|sem frases|sem texto", t)) { plano$destaques <- FALSE; return(R(plano, .at("Sem os destaques escritos automaticamente.", idioma))) }
  if (grepl("com destaques|com frases", t)) { plano$destaques <- TRUE; return(R(plano, .at("Com destaques escritos a partir dos números.", idioma))) }
  if (grepl("estilo|modo", t) && grepl("apresenta", t)) { plano$estilo <- "apresentacao"; return(R(plano, .at("Estilo de apresentação: texto e linhas maiores.", idioma))) }
  if (grepl("estilo|modo", t) && grepl("publica|artigo", t)) { plano$estilo <- "publicacao"; return(R(plano, .at("Estilo de publicação: sobrio, para artigos.", idioma))) }
  if (grepl("estilo.*(padrao|normal)", t)) { plano$estilo <- "padrao"; return(R(plano, .at("Estilo padrão do Cinabro.", idioma))) }
  # liderança / completo
  if (grepl("lideranca|executiv|diretoria|resumo|resumido|poucos|simples", t)) { plano <- auto_resumo_executivo(plano); return(R(plano, .atf("Resumo para a liderança: ficaram os %d gráficos mais indicados.", sum(vapply(plano$graficos, function(g) isTRUE(g$incluir), NA)), idioma = idioma))) }
  if (grepl("completo|tudo|todos os graficos|detalhado|tecnico", t) && !grepl("so |somente|apenas", t)) { for (i in seq_along(plano$graficos)) plano$graficos[[i]]$incluir <- TRUE; plano$publico <- "tecnico"; return(R(plano, .at("Todos os gráficos voltaram ao relatório.", idioma))) }
  # paleta
  if (grepl("paleta|cores|cor ", t) && !grepl("inverta|inverter", t)) {
    cat <- unlist(.PALETAS_GRUPOS); rot <- .auto_sem_acento(names(cat)); val <- as.character(cat); q <- trimws(gsub("^.*(paleta|cores?)( do| da| de)?\\s*", "", t))
    k <- which(.auto_sem_acento(val) == q | vapply(rot, function(r) nzchar(q) && grepl(q, r, fixed = TRUE), NA) | vapply(.auto_sem_acento(val), function(v) nzchar(q) && grepl(q, v, fixed = TRUE), NA))
    if (length(k)) { plano$paleta <- val[k[1]]; return(R(plano, .atf("Paleta: %s.", sub("^.*\\.", "", names(cat)[k[1]]), idioma = idioma))) }
    return(N(.atf("Não achei essa paleta. Exemplos: cinabro, viridis, magma, plasma, azuis, verdes, vermelhos, espectro. (\"%s\")", q, idioma = idioma)))
  }
  # só <tipo> / apenas <tipo>
  if (grepl("^(so|somente|apenas)\\b", t)) {
    pal <- sub("^(so|somente|apenas)\\s+(os |as |o |a )?(graficos? de |graficos? )?", "", t)
    tipo <- NULL; for (nm in names(.AUTO_TIPOS_PALAVRAS)) if (any(vapply(.AUTO_TIPOS_PALAVRAS[[nm]], function(w) grepl(paste0("(^| )", w, "( |$)"), pal), NA))) { tipo <- nm; break }
    if (!is.null(tipo)) {
      cl <- .auto_classe_tipo(tipo); n_ok <- 0L
      for (i in seq_along(plano$graficos)) { g <- plano$graficos[[i]]; g$incluir <- .auto_classe_tipo(g$tipo) == cl || g$tipo == tipo; n_ok <- n_ok + g$incluir; plano$graficos[[i]] <- g }
      if (n_ok == 0) return(N(.atf("Nenhum gráfico do plano é de %s. Digite \"lista\" para ver os tipos.", .AUTO_TIPOS_NOME[[tipo]] %||% tipo, idioma = idioma)))
      return(R(plano, .atf("Ficaram só os gráficos de %s (%d). Digite \"todos\" para trazer os outros de volta.", .AUTO_TIPOS_NOME[[tipo]] %||% tipo, n_ok, idioma = idioma)))
    }
  }
  if (grepl("^(todos|tudo|volte|restaure|reset)", t)) { for (i in seq_along(plano$graficos)) plano$graficos[[i]]$incluir <- TRUE; return(R(plano, .at("Todos os gráficos voltaram ao relatório.", idioma))) }
  # tirar / incluir
  m <- regmatches(t, regexec("^(tire|tira|retire|remova|exclua|apague|sem|nao quero|sem a|sem o)\\s+(.+)$", t))[[1]]
  if (length(m)) { k <- .auto_achar_graficos(plano, m[3]); if (!length(k)) return(N(.atf("Não achei \"%s\". Digite \"lista\" para ver os gráficos.", m[3], idioma = idioma)))
    for (i in k) plano$graficos[[i]]$incluir <- FALSE; return(R(plano, .atf("Tirei: %s.", paste(vapply(k, function(i) plano$graficos[[i]]$tabela, ""), collapse = "; "), idioma = idioma))) }
  m <- regmatches(t, regexec("^(inclua|inclui|incluir|adicione|coloque|volte com|traga)\\s+(.+)$", t))[[1]]
  if (length(m)) { k <- .auto_achar_graficos(plano, m[3]); if (!length(k)) return(N(.atf("Não achei \"%s\". Digite \"lista\" para ver os gráficos.", m[3], idioma = idioma)))
    for (i in k) plano$graficos[[i]]$incluir <- TRUE; return(R(plano, .atf("Incluí: %s.", paste(vapply(k, function(i) plano$graficos[[i]]$tabela, ""), collapse = "; "), idioma = idioma))) }
  # trocar o tipo: "a aba 2 como pizza" / "troque a aba Eficácia por mapa de calor"
  m <- regmatches(t, regexec("^(troque|mude|transforme|faca|use)?\\s*(.+?)\\s+(como|em|por|para|vira|virar)\\s+(.+)$", t))[[1]]
  if (length(m)) {
    alvo <- .auto_achar_graficos(plano, m[3]); pal <- m[5]; tipo <- NULL
    for (nm in names(.AUTO_TIPOS_PALAVRAS)) if (any(vapply(.AUTO_TIPOS_PALAVRAS[[nm]], function(w) grepl(paste0("(^| )", w, "( |$)"), pal), NA))) { tipo <- nm; break }
    if (length(alvo) && !is.null(tipo)) return(auto_trocar_tipo(plano, alvo[1], tipo, idioma))
  }
  N(.at("Não entendi. Digite \"ajuda\" para ver o que posso fazer, ou \"lista\" para ver os gráficos.", idioma))
}
# perguntas guiadas do assistente (atalhos; cada resposta é um comando de texto)
auto_perguntas <- function(idioma = "pt") list(
  list(id = "publico", pergunta = .at("Para quem é este relatório?", idioma), opcoes = list(list(rotulo = .at("Liderança (só o essencial)", idioma), comando = "resumo para a liderança"), list(rotulo = .at("Equipe técnica (tudo)", idioma), comando = "completo"))),
  list(id = "idioma", pergunta = .at("Em que idioma?", idioma), opcoes = list(list(rotulo = "Português", comando = "em português"), list(rotulo = "English", comando = "in english"), list(rotulo = "Español", comando = "en espa\u00f1ol"))),
  list(id = "estilo", pergunta = .at("Qual o estilo?", idioma), opcoes = list(list(rotulo = .at("Padrão", idioma), comando = "estilo padrão"), list(rotulo = .at("Apresentação (texto maior)", idioma), comando = "estilo apresentação"), list(rotulo = .at("Publicação (sóbrio)", idioma), comando = "estilo publicação"))))
