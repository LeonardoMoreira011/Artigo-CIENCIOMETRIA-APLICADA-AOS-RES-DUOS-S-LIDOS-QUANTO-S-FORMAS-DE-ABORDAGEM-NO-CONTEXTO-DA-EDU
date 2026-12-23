# Gera Base_de_conhecimento_Cinabro.md (para a TI colocar no Copilot Studio, ou para anexar ao Copilot). Uso: Rscript ferramentas/gerar_base_conhecimento.R
aqui <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]), winslash = "/")); raiz <- normalizePath(file.path(aqui, ".."), winslash = "/")
suppressPackageStartupMessages(library(shiny)); options(cinabro.sem_log = TRUE, cinabro.sem_sessao = TRUE)
setwd(raiz); source("01_config.R", encoding = "UTF-8"); suppressMessages(source("02_motor.R", encoding = "UTF-8")); CFG0 <- .completar_cfg(cfg)
setwd("app_shiny"); for (a in c("idiomas.R", "espec.R", "nucleo.R", "ui_blocos.R", "dashboard.R", "servidor.R", "auto.R", "auto_app.R", "agente.R")) source(file.path("codigo", a), encoding = "UTF-8")
saida <- file.path(raiz, "Base_de_conhecimento_Cinabro.md"); writeLines(agente_base_completa(raiz), saida, useBytes = TRUE); cat("gravado:", saida, round(file.size(saida) / 1024), "KB\n")
