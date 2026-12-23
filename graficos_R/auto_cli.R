# =============================================================================
#  auto_cli.R — MODO AUTOMÁTICO pela linha de comando (ou arrastando o arquivo para o automatico.bat)
# =============================================================================
#  Lê um Excel (todas as abas), CSV, uma pasta ou um plano .json e gera o relatório pronto numa pasta:
#  dashboard.html / .pdf, uma imagem PNG por gráfico, os projetos .cinabro, os dados e o plano.json.
#
#  Uso:   Rscript auto_cli.R <arquivo.xlsx | pasta | arquivo.csv ...> [opções]
#         Rscript auto_cli.R plano.json                       (roda de novo um plano que você ajustou)
#  Opções:  --saida PASTA            onde gravar (padrão: uma pasta "Relatorio_Cinabro_..." ao lado do arquivo)
#           --titulo "Texto"         título do relatório
#           --subtitulo "Texto"
#           --idioma pt|en|es
#           --estilo padrao|apresentacao|publicacao
#           --paleta nome            qualquer das 32 paletas (ex.: viridis, brewer_Blues, cinabro)
#           --publico lideranca|tecnico   liderança = só o essencial (até 6 gráficos)
#           --comando "texto"        um pedido ao assistente (pode repetir): "só barras", "tire a aba 3", "paleta magma"...
#           --sem-pdf                não tenta gerar o PDF
#           --so-plano               só grava o plano.json (para você editar antes de gerar)
# =============================================================================
args <- commandArgs(TRUE)
if (!length(args) || any(args %in% c("-h", "--help", "--ajuda"))) {
  cat(paste(readLines(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]), n = 24, warn = FALSE)[2:23], collapse = "\n"), "\n"); quit(status = 0)
}
opt <- list(comando = character(0)); entradas <- character(0); i <- 1L
chaves <- c("--saida", "--titulo", "--subtitulo", "--idioma", "--estilo", "--paleta", "--publico", "--comando")
while (i <= length(args)) {
  a <- args[i]
  if (a %in% chaves && i < length(args)) { k <- sub("^--", "", a); if (k == "comando") opt$comando <- c(opt$comando, args[i + 1]) else opt[[k]] <- args[i + 1]; i <- i + 2L }
  else if (a == "--sem-pdf") { opt$sem_pdf <- TRUE; i <- i + 1L }
  else if (a == "--so-plano") { opt$so_plano <- TRUE; i <- i + 1L }
  else if (grepl("^--", a)) { cat("Opção desconhecida:", a, "\n"); quit(status = 2) }
  else { entradas <- c(entradas, normalizePath(a, winslash = "/", mustWork = FALSE)); i <- i + 1L }
}
entradas <- entradas[file.exists(entradas)]
if (!length(entradas)) { cat("Não achei o arquivo ou a pasta informada.\n"); quit(status = 2) }

aqui <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]), winslash = "/"))
suppressPackageStartupMessages(library(shiny)); options(cinabro.sem_log = TRUE, cinabro.sem_sessao = TRUE)
setwd(aqui); raiz <- aqui
source("01_config.R", encoding = "UTF-8"); suppressMessages(source("02_motor.R", encoding = "UTF-8")); CFG0 <- .completar_cfg(cfg)
setwd("app_shiny"); for (a in c("idiomas.R", "espec.R", "nucleo.R", "ui_blocos.R", "dashboard.R", "servidor.R", "auto.R")) source(file.path("codigo", a), encoding = "UTF-8")
carregar_dicionarios("idiomas")

cat("== Cinabro · modo automático ==\n")
plano <- NULL
if (length(entradas) == 1 && grepl("\\.json$", entradas, ignore.case = TRUE)) {
  plano <- auto_plano_ler(entradas); lido <- auto_tabelas_do_plano(plano, dirname(entradas)); pasta_base <- dirname(entradas)
  cat("Plano lido:", entradas, "\n")
} else {
  lido <- auto_ler(entradas); pasta_base <- if (dir.exists(entradas[1])) entradas[1] else dirname(entradas[1])
  cat(sprintf("Li %d tabela(s)%s.\n", length(lido$tabelas), if (length(lido$ignoradas)) paste0(" (ignorei: ", paste(lido$ignoradas, collapse = ", "), ")") else ""))
  plano <- auto_plano(lido, list(titulo = opt$titulo, subtitulo = opt$subtitulo, idioma = opt$idioma, estilo = opt$estilo, paleta = opt$paleta, publico = opt$publico))
}
if (!is.null(opt$titulo)) plano$titulo <- opt$titulo; if (!is.null(opt$subtitulo)) plano$subtitulo <- opt$subtitulo
if (!is.null(opt$idioma)) plano$idioma <- opt$idioma; if (!is.null(opt$estilo)) plano$estilo <- opt$estilo; if (!is.null(opt$paleta)) plano$paleta <- opt$paleta
for (cm in opt$comando) { r <- auto_comando(plano, cm); plano <- r$plano; cat(sprintf("  > %s\n    %s\n", cm, gsub("\n", "\n    ", r$resposta))) }
cat("\nGráficos propostos:\n", .auto_lista(plano), "\n\n", sep = "")
saida <- opt$saida %||% file.path(pasta_base, paste0("Relatorio_Cinabro_", format(Sys.time(), "%Y%m%d_%H%M")))
if (isTRUE(opt$so_plano)) {
  dir.create(saida, recursive = TRUE, showWarnings = FALSE); writeLines(auto_plano_json(plano), file.path(saida, "plano.json"), useBytes = TRUE)
  cat("Plano gravado em", file.path(saida, "plano.json"), "\n"); quit(status = 0)
}
r <- auto_gerar(plano, lido$tabelas, saida, progresso = function(i, n, nome) cat(sprintf("  [%d/%d] %s\n", i, n, nome)), pdf = !isTRUE(opt$sem_pdf))
cat(sprintf("\nPronto: %d de %d gráfico(s).\n", r$graficos_ok, r$graficos_total))
if (length(r$erros)) cat("Não saíram:\n", paste0(" - ", r$erros, collapse = "\n"), "\n", sep = "")
if (length(r$avisos)) cat("Avisos:\n", paste0(" - ", r$avisos, collapse = "\n"), "\n", sep = "")
cat("Pasta:", normalizePath(saida, winslash = "/"), "\n")
try(writeLines(normalizePath(saida, winslash = "/"), file.path(aqui, "app_shiny", ".ultimo_relatorio"), useBytes = TRUE), silent = TRUE)   # o automatico.bat abre o dashboard sozinho
cat("Abra o dashboard.html (o relatório numa página).\n")
quit(status = if (r$graficos_ok > 0) 0 else 1)
