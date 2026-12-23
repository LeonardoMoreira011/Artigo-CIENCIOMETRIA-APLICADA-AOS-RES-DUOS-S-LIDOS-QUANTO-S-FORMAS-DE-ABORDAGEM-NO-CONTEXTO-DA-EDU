# =============================================================================
#  app_shiny/testes_app.R — testes do app (sem abrir o navegador).  Rode:  Rscript app_shiny/testes_app.R
# =============================================================================
ok <- 0; falhas <- 0
teste <- function(nome, expr) {
  r <- tryCatch(suppressWarnings(isTRUE(expr)), error = function(e) { message("   erro: ", conditionMessage(e)); FALSE })
  if (r) ok <<- ok + 1 else falhas <<- falhas + 1
  cat(if (r) "[PASSOU] " else "[FALHOU] ", nome, "\n", sep = "")
}
aqui <- normalizePath(if (file.exists("app.R")) "." else if (file.exists("app_shiny/app.R")) "app_shiny" else stop("rode a partir de graficos_R"), winslash = "/")
setwd(aqui)
suppressPackageStartupMessages(library(shiny))
options(cinabro.sem_log = TRUE, cinabro.sem_sessao = TRUE)   # os testes não escrevem no registro de uso nem no salvamento automático
raiz <- normalizePath("..", winslash = "/")
source(file.path(raiz, "01_config.R"), encoding = "UTF-8"); suppressMessages(source(file.path(raiz, "02_motor.R"), encoding = "UTF-8"))
CFG0 <- .completar_cfg(cfg)
for (a in c("idiomas.R", "espec.R", "nucleo.R", "ui_blocos.R", "dashboard.R", "servidor.R", "auto.R", "auto_app.R", "agente.R", "agente_app.R")) source(file.path("codigo", a), encoding = "UTF-8")
carregar_dicionarios("idiomas")

# ---- projeto (.cinabro): configuração + dados num arquivo só ---------------------------------------------------------------
csv_t <- tempfile(fileext = ".csv"); writeBin(charToRaw("T;Valor\n1;2,5\n2;3,1\n3;ç\n"), csv_t)           # decimal com vírgula e acento: tem de voltar byte a byte
pj <- montar_projeto(list(versao = 2, dados = "meu.csv", valores = list(tipo_grafico = "pontos")), csv_t)
arq_pj <- tempfile(fileext = ".cinabro"); writeLines(projeto_json(pj), arq_pj, useBytes = TRUE)
pj2 <- jsonlite::fromJSON(arq_pj, simplifyVector = TRUE); volta <- extrair_dados_projeto(pj2, tempfile(fileext = ".csv"))
teste("projeto: os dados vão dentro do arquivo e voltam idênticos (byte a byte), junto com a configuração",
      identical(pj2$tipo_arquivo, "cinabro-projeto") && identical(pj2$valores$tipo_grafico, "pontos") && identical(readBin(volta, "raw", 200), readBin(csv_t, "raw", 200)))
teste("projeto: sem dados dentro (só configuração) não dá erro", is.null(extrair_dados_projeto(list(valores = list()), tempfile())))

bat_txt <- paste(readLines(file.path(raiz, "abrir_app.bat"), warn = FALSE), collapse = "\n")
teste("abrir_app.bat cria sozinho o atalho da área de trabalho (criar_atalho.vbs) na 1ª vez e se a pasta mudar, sem blocos que quebram com parênteses no caminho",
      grepl("criar_atalho.vbs", bat_txt, fixed = TRUE) && grepl("app_shiny\\.atalho", bat_txt, fixed = TRUE) && grepl("goto :atalho_ok", bat_txt, fixed = TRUE) &&
      file.exists(file.path(raiz, "criar_atalho.vbs")) && grepl("icone.ico", paste(readLines(file.path(raiz, "criar_atalho.vbs"), warn = FALSE), collapse = " "), fixed = TRUE))

# ---- pacotes: o que o código usa está na lista que o abrir_app.bat instala sozinho ------------------------------------------
source("pacotes.R", encoding = "UTF-8")
fontes_r <- c(list.files(file.path(raiz, "R"), "\\.R$", full.names = TRUE), list.files("codigo", "\\.R$", full.names = TRUE),
              file.path(raiz, c("01_config.R", "02_motor.R", "04_catalogo.R")), "app.R", "iniciar.R")
texto_r <- unlist(lapply(fontes_r[file.exists(fontes_r)], readLines, encoding = "UTF-8", warn = FALSE))
texto_r <- texto_r[!grepl("^\\s*#", texto_r)]                                                # sem os comentários
usados <- unique(c(unlist(regmatches(texto_r, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", texto_r, perl = TRUE))),
                   unlist(regmatches(texto_r, gregexpr("(?<=requireNamespace\\(\")[A-Za-z0-9.]+", texto_r, perl = TRUE))),
                   unlist(regmatches(texto_r, gregexpr("(?<=library\\()[A-Za-z0-9.]+(?=\\))", texto_r, perl = TRUE)))))
base_r <- c("base", "stats", "grid", "grDevices", "graphics", "utils", "tools", "methods", "parallel", "tcltk", "compiler", "datasets", "splines", "stats4")
teste("pacotes: todo pacote que o código usa está na lista do pacotes.R (instalada sozinha na 1ª abertura)",
      length(setdiff(usados, c(base_r, names(.PACOTES_OBRIGATORIOS), names(.PACOTES_OPCIONAIS)))) == 0)
if (length(setdiff(usados, c(base_r, names(.PACOTES_OBRIGATORIOS), names(.PACOTES_OPCIONAIS))))) print(setdiff(usados, c(base_r, names(.PACOTES_OBRIGATORIOS), names(.PACOTES_OPCIONAIS))))
teste("pacotes: garantir_pacotes(instalar = FALSE) só confere (TRUE quando os obrigatórios estão aqui) e não instala nada", isTRUE(garantir_pacotes(instalar = FALSE)))

# ---- cobertura: tudo o que o painel tem, o app tem -------------------------------------------------------------------
L <- readLines(file.path(raiz, "painel_de_ajustes.R"), encoding = "UTF-8")
L <- L[(grep("PAINEL DE AJUSTES DO GRÁFICO", L)[1]):(grep("EXECUÇÃO \\(não precisa editar\\)", L)[1])]
vars_painel <- sub(" *<- .*", "", grep("^[a-z_A-Z0-9]+ +<- ", L, value = TRUE))
vars_painel <- setdiff(vars_painel, "ARQUIVO_CSV")
tratadas_a_parte <- c("fonte_pasta",                                    # arquivo da fonte: o app já traz a Barlow
                      "cores_personalizadas", "cores_por_serie", "legenda_nomes", "linha_espessura_por_serie",
                      "simbolo_tamanho_por_serie", "simbolo_borda_por_serie", "simbolo_forma_por_serie", "erro_por_serie",   # tabela de séries (o erro vem do campo colunas_erro)
                      "simbolo_variar", "legenda_sombra_deslocamento_pt", "legenda_ancora",
                      "pasta_saida", "idioma")                                  # a pasta: o navegador é que baixa o arquivo
teste("o app tem um campo para cada variável do painel_de_ajustes.R (as exceções estão listadas e são tratadas à parte)",
      length(setdiff(vars_painel, c(names(ESPEC_CAMPOS), tratadas_a_parte, names(SLOTS)))) == 0)
if (length(setdiff(vars_painel, c(names(ESPEC_CAMPOS), tratadas_a_parte, names(SLOTS))))) print(setdiff(vars_painel, c(names(ESPEC_CAMPOS), tratadas_a_parte, names(SLOTS))))
teste("todo campo do app vira uma variável do painel (ou é um dos auxiliares conhecidos)",
      all(names(ESPEC_CAMPOS) %in% c(vars_painel, "simbolo_modo", "legenda_sombra_dx", "legenda_sombra_dy", "colunas_erro", IDS_SLOT)))
teste("cada bloco do app tem número, título, resumo e pelo menos um campo", all(vapply(ESPEC, function(b)
  nzchar(b$titulo) && nzchar(b$resumo) && (length(b$campos) + length(b$grupos)) > 0, NA)) && length(ESPEC) == 14)

# ---- tela -> variáveis ------------------------------------------------------------------------------------------------
v0 <- lapply(ESPEC_CAMPOS, valor_inicial, cfg0 = CFG0)
teste("com a tela no estado inicial nenhuma variável é enviada (vale o padrão do template)", length(montar_variaveis(v0, CFG0)) == 0)
v1 <- v0; v1$x_intervalo <- "1"; v1$y_dividir_por <- 1000; v1$grade_tipo <- "dotted"; v1$grade_opacidade <- 0.3; v1$grade_x <- TRUE
v1$quebra_ativar <- TRUE; v1$legenda_canto <- "sup_dir"; v1$legenda_distancia_pt <- 8; v1$painel_largura_cm <- 9; v1$simbolo_modo <- "igual"
v1$simbolo_forma <- "quadrado"; v1$cores_paleta <- "brewer_Spectral"; v1$esfera_luz <- "0.35,0.45"; v1$x_ticks_manuais <- "2015, 2020; 2026"
v1$legenda_sombra_dx <- 5; v1$legenda_sombra_dy <- 2; v1$legenda_mostrar <- "nao"; v1$y_titulo <- "Receita (US$ ×10^{3})"
vv <- montar_variaveis(v1, CFG0)
teste("valores alterados viram as variáveis certas, com o tipo certo", identical(vv$x_intervalo, 1) && vv$y_dividir_por == 1000 &&
      identical(vv$grade_tipo, "dotted") && vv$grade_opacidade == 0.3 && isTRUE(vv$grade_x) && isTRUE(vv$quebra_ativar) &&
      vv$legenda_canto == "sup_dir" && vv$painel_largura_cm == 9 && vv$simbolo_forma == "quadrado" &&
      identical(vv$cores_paleta, "brewer_Spectral") && is.null(vv$cores_personalizadas) && identical(vv$esfera_luz, c(0.35, 0.45)) &&
      identical(vv$x_ticks_manuais, c(2015, 2020, 2026)) && identical(vv$legenda_sombra_deslocamento_pt, c(5, 2)) &&
      identical(vv$legenda_mostrar, FALSE) && vv$y_titulo == "Receita (US$ ×10^{3})")
v2 <- v0; v2$simbolo_modo <- "variar"; v2$simbolo_forma <- "estrela"
teste("forma só vale com 'todas iguais'", is.null(montar_variaveis(v2, CFG0)$simbolo_forma))
sr <- data.frame(nome = c("A", "B"), cor = c("#112233", ""), forma = c("esfera", ""), tamanho = c(NA, 9), linha = c(3, NA), borda = c(NA, NA),
                 legenda = c("Série A", "B"), stringsAsFactors = FALSE)
vs <- montar_variaveis(v0, CFG0, sr)
teste("tabela de séries vira variáveis por série (e nome igual ao da coluna não é enviado)",
      identical(vs$cores_por_serie, c(A = "#112233")) && identical(vs$simbolo_forma_por_serie, c(A = "esfera")) &&
      identical(vs$simbolo_tamanho_por_serie, c(B = 9)) && identical(vs$linha_espessura_por_serie, c(A = 3)) &&
      identical(vs$legenda_nomes, c(A = "Série A")) && is.null(vs$simbolo_borda_por_serie))

sr2 <- cbind(sr, erro = c("DP", ""), stringsAsFactors = FALSE)
v_er <- v0; v_er$colunas_y <- c("A", "B", "DP"); v_er$colunas_erro <- "DP"
ve <- montar_variaveis(v_er, CFG0, sr2)
teste("colunas de erro viram erro_por_serie (pela ordem das séries) e saem da lista de colunas Y",
      identical(ve$erro_por_serie, c(A = "DP")) && identical(ve$colunas_y, c("A", "B")) && is.null(ve$colunas_erro))
v_er$colunas_y <- "DP"; teste("se só sobra a coluna de erro em Y, Y volta a 'todas as outras' (vazio)", is.null(montar_variaveis(v_er, CFG0, sr2)$colunas_y))
teste("sem coluna de erro nada muda: não há erro_por_serie", is.null(vs$erro_por_serie))

# ---- segunda rodada: paletas, formatos, campos novos ----------------------------------------------------------------------
teste("ler_cores_texto entende #RRGGBB, #RGB, RRGGBB, nomes do R, vírgulas, espaços e linhas (e ignora o que não é cor)",
      identical(ler_cores_texto("#1b3a8c, 0E9F4B\n#f80 red xyz"), c("#1B3A8C", "#0E9F4B", "#FF8800", "#FF0000")) && length(ler_cores_texto("nada aqui")) == 0)
vp <- v0; vp$cores_paleta <- "propria"; vp$.paleta_propria <- "#112233, #445566"
vpp <- montar_variaveis(vp, CFG0)
vs2 <- v0; vs2$cores_paleta <- "salva:Minha"; vs2$.paletas_salvas <- list(Minha = c("#AA0000", "#00AA00"))
vss <- montar_variaveis(vs2, CFG0)
teste("paleta própria (do editor ou guardada) vira cores_personalizadas; paleta pronta vira cores_paleta",
      identical(vpp$cores_personalizadas, c("#112233", "#445566")) && is.null(vpp$cores_paleta) &&
      identical(vss$cores_personalizadas, c("#AA0000", "#00AA00")) &&
      identical({ vq <- v0; vq$cores_paleta <- "brewer_Purples"; montar_variaveis(vq, CFG0)$cores_paleta }, "brewer_Purples"))
teste("a lista de paletas da tela tem todos os grupos do motor + 'Minhas paletas' (com as guardadas)", {
  o <- opcoes_paletas("Minha"); all(names(.PALETAS_GRUPOS) %in% names(o)) && identical(unname(o[["Minhas paletas"]][2]), "salva:Minha") })
vf <- v0; vf$formatos <- c("tiff", "svg"); vf$fundo_transparente <- TRUE
vff <- montar_variaveis(vf, CFG0)
teste("tipo de arquivo (marcados) e fundo transparente viram formatos e fundo_transparente; o padrão não é enviado",
      identical(vff$formatos, c("tiff", "svg")) && isTRUE(vff$fundo_transparente) && is.null(montar_variaveis(v0, CFG0)$formatos))
teste("os 'tipos de arquivo' do app são os que o salvar() grava", all(c("png", "tiff", "jpeg", "svg", "pdf") %in% .FORMATOS))
# cada campo do app, alterado sozinho, vira variável e o painel aplica (sem desenhar: rápido). O desenho de cada um foi
# conferido à parte (389 casos, nenhum erro inesperado).
alt_campo <- function(c, d) switch(c$tipo,
  num = , int = { v <- if (!is.na(c$min) && !is.na(c$max)) (c$min + c$max) / 2 else if (!is.na(c$min)) c$min + 2 else 3
                  if (isTRUE(all.equal(v, d))) v + 1 else v },
  txt = "2", vec = "2016, 2020", sel = , tri = , selbusca = { o <- unname(unlist(c$opcoes)); o[o != "" & o != d][1] },
  chkgrupo = c("svg"), chk = !isTRUE(d), cor = "#FF0000", selmulti = c("quadrado", "triangulo"),
  colx = "Ano", colsy = "Brasil (RSP)", colsy2 = "Brasil (RSP)", NULL)
erros_campos <- character(0)
for (id in names(ESPEC_CAMPOS)) {
  vc <- v0; vc[[id]] <- alt_campo(ESPEC_CAMPOS[[id]], v0[[id]])
  r <- tryCatch({ vars <- montar_variaveis(vc, CFG0); suppressMessages(suppressWarnings(aplicar_painel(CFG0, list2env(vars, parent = emptyenv()), dados = NULL))); "" },
                error = function(e) paste0(id, ": ", conditionMessage(e)))
  if (nzchar(r)) erros_campos <- c(erros_campos, r)
}
if (length(erros_campos)) print(erros_campos)
teste("todos os campos do app, alterados um a um, viram variáveis e o painel aplica sem erro", length(erros_campos) == 0)

# ---- idiomas: português (BR), inglês e espanhol -------------------------------------------------------------------------------
teste("os dicionários de inglês e espanhol carregam (mais de 650 textos cada)", all(c("en", "es") %in% names(.i18n$dic)) &&
      all(vapply(.i18n$dic, length, 1L) > 650))
textos_espec <- local({
  out <- character(0); add <- function(x) { x <- unlist(x, use.names = FALSE); out <<- c(out, x[!is.na(x) & nzchar(x)]) }
  nomes_rec <- function(x) { if (is.list(x)) { add(names(x)); for (e in x) nomes_rec(e) } else if (!is.null(names(x))) add(names(x)) }
  for (b in ESPEC) { add(c(b$titulo, b$resumo, b$dica)); for (g in b$grupos) add(g$titulo)
    for (c in c(b$campos, unlist(lapply(b$grupos, function(g) g$campos), recursive = FALSE))) { add(c(c$rotulo, c$ajuda)); if (!is.null(c$opcoes)) nomes_rec(c$opcoes) } }
  nomes_rec(.PALETAS_GRUPOS); unique(out) })
textos_codigo <- local({            # textos entre aspas dentro de T(), TF(), tr() e trf() nos arquivos do app
  out <- character(0)
  for (arq in c("codigo/servidor.R", "codigo/ui_blocos.R")) {
    walk <- function(e) if (is.call(e)) {
      if (is.symbol(e[[1]]) && as.character(e[[1]]) %in% c("T", "TF", "tr", "trf") && length(e) > 1 && is.character(e[[2]])) out <<- c(out, e[[2]])
      for (i in seq_along(e)) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]]) }
    for (e in parse(arq, keep.source = FALSE, encoding = "UTF-8")) walk(e) }
  unique(out) })
for (lg in c("en", "es"))
  teste(paste0("todo texto do app tem tradução em ", lg, " (", length(textos_espec) + length(textos_codigo), " textos conferidos)"),
        { f <- setdiff(c(textos_espec, textos_codigo), c(names(.i18n$dic[[lg]]), tryCatch(.familias_fontes(), error = function(e) character(0)))); if (length(f)) message("erro: sem tradução (", lg, "): ", paste(head(f, 12), collapse = " | ")); length(f) == 0 })   # (nomes de fontes do computador não se traduzem)
teste("tr(), tr_nomes() e trf() traduzem; texto sem tradução volta igual; em português nada muda",
      identical(tr("Mais opções", "en"), "More options") && identical(tr("Mais opções", "pt"), "Mais opções") && identical(tr("texto que não existe", "es"), "texto que não existe") &&
      identical(names(tr_nomes(c("Limpar" = "a", "Sem chave" = "b"), "en")), c("Clear", "Sem chave")) && identical(trf("Maior vazio: de %s a %s.", 1, 2, idioma = "es"), "Mayor vacío: de 1 a 2."))
tg <- tags$div(class = "x", tags$label("Limpar"), tags$input(placeholder = "Nenhum arquivo", value = "Limpar"), HTML("Limpar"))
th <- as.character(traduzir_html(tg, "en"))
teste("traduzir_html troca o texto e o placeholder, mas não o value nem o HTML cru", grepl(">Clear<", th, fixed = TRUE) && grepl('placeholder="No file"', th, fixed = TRUE) &&
      grepl('value="Limpar"', th, fixed = TRUE) && grepl("Limpar\n</div>", th, fixed = TRUE))
teste("a tela inteira monta em inglês e em espanhol, sem restos do texto-chave em português nos títulos dos blocos", {
  tudo_ok <- TRUE
  for (lg in c("en", "es")) { .i18n$idioma <- lg; h <- paste(as.character(traduzir_html(ui_bloco(ESPEC[[2]], 2, CFG0, aberto = TRUE), lg)), collapse = "")
    tudo_ok <- tudo_ok && !grepl("Intervalos dos eixos", h, fixed = TRUE) && grepl(tr("Intervalos dos eixos", lg), h, fixed = TRUE) }
  .i18n$idioma <- "pt"; tudo_ok })
teste("o idioma vem do endereço (?idioma=en | es); valor estranho vira português", identical(idioma_do_pedido(list(QUERY_STRING = "?idioma=en")), "en") &&
      identical(idioma_do_pedido(list(QUERY_STRING = "?idioma=es")), "es") && identical(idioma_do_pedido(list(QUERY_STRING = "?idioma=xx")), "pt") && identical(idioma_do_pedido(list(QUERY_STRING = "")), "pt"))
teste("o cookie do seletor define o idioma (o endereço manda mais que o cookie; cookie estranho vira português)",
      identical(idioma_do_pedido(list(QUERY_STRING = "", HTTP_COOKIE = "a=1; cinabro_idioma=es; b=2")), "es") && identical(idioma_do_pedido(list(QUERY_STRING = "?idioma=en", HTTP_COOKIE = "cinabro_idioma=es")), "en") &&
      identical(idioma_do_pedido(list(QUERY_STRING = "", HTTP_COOKIE = "cinabro_idioma=zz")), "pt"))
re_en <- construir_grafico(d <- ler_csv(file.path(raiz, "dados", "exemplo_dois_eixos_e_quebra.csv"), utils::modifyList(CFG0$dados, list(relatorio = FALSE))),
                           list(quebra_ativar = TRUE, quebra_de = 10, quebra_ate = 5), CFG0, idioma = "en")
re_es <- construir_grafico(d, list(quebra_ativar = TRUE, quebra_de = 10, quebra_ate = 5), CFG0, idioma = "es")
re_pt <- construir_grafico(d, list(quebra_ativar = TRUE, quebra_de = 10, quebra_ate = 5), CFG0)
teste("as mensagens do motor chegam ao app no idioma da tela (e o idioma do motor volta ao português depois)",
      grepl("set de < ate", re_en$erro, fixed = TRUE) && grepl("define de < ate", re_es$erro, fixed = TRUE) && grepl("defina", re_pt$erro) && identical(getOption("cinabro.idioma", "pt"), "pt"))
vi <- montar_variaveis(v0, CFG0); vi$idioma <- "en"
teste("o idioma entra no código equivalente (idioma <- \"en\") e a variável idioma é aceita pelo painel", grepl('idioma +<- "en"', gerar_codigo(vi)) &&
      { r <- construir_grafico(d, vi, CFG0, idioma = "en"); is.null(r$erro) })

# ---- gráfico de verdade -----------------------------------------------------------------------------------------------
d <- ler_csv(file.path(raiz, "dados", "exemplo_dois_eixos_e_quebra.csv"), utils::modifyList(CFG0$dados, list(relatorio = FALSE)))
v3 <- v0; v3$colunas_y <- names(d)[2:5]; v3$y2_series <- names(d)[5]; v3$quebra_ativar <- TRUE; v3$quebra_estilo <- "continuo"
v3$legenda_canto <- "sup_esq"; v3$painel_largura_cm <- 9; v3$painel_altura_cm <- 6; v3$simbolo_modo <- "variar"; v3$y_dividir_por <- 1000
v3$y2_titulo <- "Pop. (milhões)"; v3$y2_igual_y1 <- TRUE
r <- construir_grafico(d, montar_variaveis(v3, CFG0, NULL), CFG0)
teste("construir_grafico monta quebra + Y2 + caixa fixa sem erro", is.null(r$erro) && !is.null(r$g) && "quebra_ativar" %in% r$aplicado)
p <- desenhar_previa(r$g, r$cfg, dpi = 60)
teste("a prévia é um PNG com o tamanho da página calculado", file.exists(p$arquivo) && p$larg_px > 100 && p$alt_px > 100)
r2 <- construir_grafico(d, list(tipo_grafico = "linha_pontos", y2_intervalo = 3), CFG0)
teste("variável de Y2 sem Y2 ativo gera aviso (não some em silêncio)", any(grepl("não está ativo", r2$avisos)))
r3 <- construir_grafico(d, list(quebra_ativar = TRUE, quebra_de = 10, quebra_ate = 5), CFG0)
teste("erro de configuração vira mensagem (não derruba o app)", !is.null(r3$erro) && nzchar(r3$erro))
cod <- gerar_codigo(montar_variaveis(v3, CFG0, NULL), arquivo_csv = "dados.csv", script_completo = TRUE)
teste("código gerado é um script R válido que usa as mesmas variáveis",
      !inherits(try(parse(text = cod), silent = TRUE), "try-error") && grepl("quebra_ativar +<- TRUE", cod) && grepl("ARQUIVO_CSV", cod))
cod2 <- gerar_codigo(montar_variaveis(v1, CFG0, NULL))
env <- new.env(); eval(parse(text = cod2), envir = env)
teste("rodar o código gerado reproduz as mesmas variáveis", identical(as.list(env)[sort(names(as.list(env)))], montar_variaveis(v1, CFG0, NULL)[sort(names(montar_variaveis(v1, CFG0, NULL)))]))
tmp <- tempfile(); dir.create(tmp); cfgx <- r$cfg; cfgx$exportacao$pasta <- tmp; cfgx$exportacao$formatos <- c("png", "svg", "tiff", "jpeg"); cfgx$exportacao$dpi <- 80
arqs <- suppressMessages(suppressWarnings(salvar(r$g, cfgx)))
teste("salvar grava PNG, SVG, TIFF e JPEG a partir do que o app monta", length(arqs) == 4 && all(file.size(arqs) > 800))

# ---- fonte oficial ---------------------------------------------------------------------------------------------------
teste("a lista de fontes do app traz a Barlow, as genéricas e as instaladas (systemfonts)",
      { o <- unlist(.FONTES); all(c("Barlow", "sans", "serif") %in% o) && length(o) > 6 &&
        "Instaladas no computador (systemfonts)" %in% names(.FONTES) })
teste("a Barlow é a fonte padrão e está registrada", identical(CFG0$texto$fonte, "Barlow") && "Barlow" %in% .familias_fontes() &&
      all(file.exists(file.path(raiz, "fontes", "Barlow", c("Barlow-Regular.ttf", "Barlow-Bold.ttf", "Barlow-Italic.ttf", "Barlow-BoldItalic.ttf", "OFL.txt")))))

# ---- lançadores e ícone -------------------------------------------------------------------------------------------------
ico <- readBin(file.path("www", "icone.ico"), "raw", 6)
teste("o ícone é um .ico válido e os lançadores (bat, vbs, ps1, iniciar.R) existem",
      identical(ico[1:4], as.raw(c(0, 0, 1, 0))) && ico[5] >= as.raw(4) &&
      all(file.exists(file.path(raiz, c("abrir_app.bat", "iniciar_gerador_oculto.vbs", "criar_atalho.ps1", "criar_atalho.vbs", "Criar_atalho_na_area_de_trabalho.bat", "abrir_app.R"))),
          file.exists("iniciar.R")))
teste("iniciar_gerador() existe e usa o endereço simples 127.0.0.1 (sem cinabro.localhost, que podia falhar com proxy ou IPv6)", { source("iniciar.R"); is.function(iniciar_gerador) &&
      grepl('nome = "127.0.0.1"', paste(deparse(iniciar_gerador), collapse = ""), fixed = TRUE) && !grepl("cinabro.localhost", paste(deparse(iniciar_gerador), collapse = "")) })
teste("o .vbs e os .bat têm quebras de linha do Windows (CRLF)",
      all(vapply(file.path(raiz, c("abrir_app.bat", "iniciar_gerador_oculto.vbs", "criar_atalho.vbs", "Criar_atalho_na_area_de_trabalho.bat")),
                 function(f) { b <- readBin(f, "raw", file.size(f)); any(b[-length(b)] == as.raw(13) & b[-1] == as.raw(10)) }, NA)))
bat <- paste(readLines(file.path(raiz, "abrir_app.bat"), warn = FALSE), collapse = "\n")
teste("abrir_app.bat: a janela fecha sozinha quando o R termina bem (só pede tecla se o R deu erro)",
      grepl("iniciar_gerador\\(encerrar_ao_fechar = TRUE\\)\"\nif errorlevel 1 \\(", bat) && grepl("exit /b 0\n\n:registro", bat))
vbsa <- paste(readLines(file.path(raiz, "criar_atalho.vbs"), warn = FALSE), collapse = "\n")
teste("criar_atalho.vbs cria o atalho na área de trabalho e no menu Iniciar, com o ícone, sem PowerShell",
      grepl("SpecialFolders(\"Desktop\")", vbsa, fixed = TRUE) && grepl("SpecialFolders(\"Programs\")", vbsa, fixed = TRUE) && grepl("icone.ico", vbsa, fixed = TRUE) &&
      grepl("CreateShortcut", vbsa, fixed = TRUE) && !any(grepl("[^ -~]", readLines(file.path(raiz, "criar_atalho.vbs"), warn = FALSE))))

# ---- negrito, rotação, grossura, break pelo app --------------------------------------------------------------------
vn <- v0; vn$negrito_geral <- TRUE; vn$y_rotacao_titulo <- 0; vn$quebra_marca_largura_pt <- 4; vn$painel_fixo <- FALSE; vn$moldura_espessura_pt <- 2
vn$grade_menor_x <- TRUE; vn$legenda_negrito <- TRUE
vnn <- montar_variaveis(vn, CFG0)
teste("negrito geral, rotação do título, marca da quebra, caixa fixa desligada, moldura e grade menor viram as variáveis do painel",
      isTRUE(vnn$negrito_geral) && vnn$y_rotacao_titulo == 0 && vnn$quebra_marca_largura_pt == 4 && identical(vnn$painel_fixo, FALSE) &&
      vnn$moldura_espessura_pt == 2 && isTRUE(vnn$grade_menor_x) && isTRUE(vnn$legenda_negrito))
rn <- construir_grafico(d, vnn, CFG0)
teste("o gráfico com esses ajustes monta sem erro", is.null(rn$erro) && !is.null(rn$g))

# ---- blocos 13 e 14: os cartões viram listas do painel ----------------------------------------------------------------------------
vs <- lapply(ESPEC_CAMPOS, valor_inicial, cfg0 = CFG0)
teste("cartões desligados não geram nada; ligados geram só o que difere do padrão (e a lista certa)", {
  length(montar_variaveis(vs, CFG0)[names(SLOTS)]) == length(SLOTS) && all(vapply(montar_variaveis(vs, CFG0)[names(SLOTS)], is.null, NA)) && {
    v1 <- vs; v1$aj1_ativo <- TRUE; v1$aj1_tipo <- "formula"; v1$aj1_formula <- "a*exp(-b*x)+c"; v1$aj1_inicio <- "a=5, b=0.1, c=0"; v1$fm1_ativo <- TRUE; v1$fm1_sem_fundo <- TRUE; v1$fm1_tipo <- "elipse"
    r <- montar_variaveis(v1, CFG0)
    identical(r$ajustes[[1]], list(tipo = "formula", formula = "a*exp(-b*x)+c", inicio = c(a = 5, b = 0.1, c = 0), cartao = 1L)) && identical(r$formas[[1]], list(tipo = "elipse", fundo = NA, cartao = 1L)) } })
teste("cada item de cartão leva o número do cartão (para ligar a caixa móvel ao cartão), mas o código equivalente não mostra esse número", {
  v2 <- vs; v2$aj2_ativo <- TRUE; v2$aj1_ativo <- FALSE; v2$aj2_tipo <- "externa"; v2$aj2_formula <- "a*x+b"; v2$aj2_parametros <- "a=2, b=1"; v2$aj2_pontos <- "0 1\n5 11"
  r2 <- montar_variaveis(v2, CFG0); cod <- paste(gerar_codigo(r2), collapse = "")
  identical(r2$ajustes[[1]]$cartao, 2L) && identical(r2$ajustes[[1]]$parametros, c(a = 2, b = 1)) && identical(r2$ajustes[[1]]$pontos, "0 1\n5 11") && !grepl("cartao", cod, fixed = TRUE) && grepl("externa", cod, fixed = TRUE) })
teste("curva externa: campos de fórmula, valores e pontos (caixa de texto grande) existem e só aparecem com o tipo 'Curva externa'; 'Curva externa' está no menu rápido", {
  cp <- ESPEC_CAMPOS$aj1_pontos; identical(cp$tipo, "area") && grepl("externa", cp$se, fixed = TRUE) && grepl("externa", ESPEC_CAMPOS$aj1_parametros$se, fixed = TRUE) && "externa" %in% .AJUSTES_OPC &&
    grepl("externa", paste(as.character(ui_faixa()), collapse = ""), fixed = TRUE) && grepl("<textarea", paste(as.character(ui_campo(cp, CFG0)), collapse = ""), fixed = TRUE) })
erros_slot <- character(0)
for (id in IDS_SLOT[!grepl("_ativo$", IDS_SLOT)]) {                  # cada campo de cada cartão, com o cartão ligado
  vc <- vs; for (a in grep("_ativo$", IDS_SLOT, value = TRUE)) vc[[a]] <- TRUE
  vc[[id]] <- alt_campo(ESPEC_CAMPOS[[id]], vs[[id]])
  r <- tryCatch({ vars <- montar_variaveis(vc, CFG0); suppressMessages(suppressWarnings(aplicar_painel(CFG0, list2env(vars, parent = emptyenv()), dados = NULL))); "" },
                error = function(e) paste0(id, ": ", conditionMessage(e)))
  if (nzchar(r)) erros_slot <- c(erros_slot, r)
}
if (length(erros_slot)) print(erros_slot)
teste("todos os campos dos cartões (com todos os cartões ligados), alterados um a um, viram variáveis e o painel aplica sem erro", length(erros_slot) == 0)
teste("limites: o servidor aplica o mínimo e o máximo de cada campo (ticks menores 10 milhões vira 20, letra negativa vira 4) e avisa; sem máximo: 500 pt, 300 cm", {
  vl <- vs; vl$x_ticks_menores <- 1e7; vl$y_titulo_tamanho_pt <- -5; vl$legenda_n_colunas <- 5000; vl$x_titulo_tamanho_pt <- 1e6; vl$largura_cm <- 1e5
  r <- montar_variaveis(vl, CFG0); lim <- attr(r, "limitados")
  r$x_ticks_menores == 20L && r$y_titulo_tamanho_pt == 4 && r$legenda_n_colunas == 12L && r$x_titulo_tamanho_pt == 500 && r$largura_cm == 300 && length(lim) == 5 &&
    all(grepl("ficou em", unlist(lim))) && is.null(attr(montar_variaveis(vs, CFG0), "limitados")) })
teste("limites: campos dos cartões também (largura de forma 1e12 vira 1e9) e o aviso chega à lista de avisos do gráfico", {
  vl <- vs; vl$fm1_ativo <- TRUE; vl$fm1_largura <- 1e12; vl$fm1_tipo <- "retangulo"; r <- montar_variaveis(vl, CFG0)
  rr <- construir_grafico(ler_csv(file.path(raiz, "dados", "ensaio_temperatura.csv"), utils::modifyList(CFG0$dados, list(relatorio = FALSE))), { w <- vs; w$x_ticks_menores <- 1e7; montar_variaveis(w, CFG0) }, CFG0)
  r$formas[[1]]$largura == 1e9 && any(grepl("ficou em 20", rr$avisos)) && is.null(rr$erro) })
teste("prévia reduzida: acima de 5 mil linhas só uma amostra com os picos e vales; arquivos baixados e estatísticas usam tudo; não reduz com ajuste, fora de linha/pontos ou abaixo do limite", {
  set.seed(7); n <- 20000; dg <- data.frame(t = seq_len(n), A = cumsum(rnorm(n)), B = rnorm(n)); dg$A[777] <- 500; dg$B[12345] <- -50
  cg <- CFG0; cg$grafico$tipo <- "linha"; cg$grafico$coluna_x <- "t"
  rd <- reduzir_previa(dg, cg); ca <- cg; ca$ajustes <- list(list(tipo = "linear")); cb <- cg; cb$grafico$tipo <- "boxplot"; cp <- cg; cp$grafico$tipo <- "pontos"
  rp <- reduzir_previa(dg, cp); v0g <- montar_variaveis(vs, CFG0)
  !is.null(rd) && rd$para < 3500 && rd$de == n && 777 %in% rd$dados$t && 12345 %in% rd$dados$t && 1 %in% rd$dados$t && n %in% rd$dados$t && !is.unsorted(rd$dados$t) &&
    is.null(reduzir_previa(dg, ca)) && is.null(reduzir_previa(dg, cb)) && is.null(reduzir_previa(dg[1:4000, ], cg)) && !is.null(rp) && rp$para < 3500 && 777 %in% rp$dados$t &&
    { v1 <- v0g; v1$coluna_x <- "t"; v1$tipo_grafico <- "linha"
      rpv <- construir_grafico(dg, montar_variaveis(v1, CFG0), CFG0); rfull <- construir_grafico(dg, montar_variaveis(v1, CFG0), CFG0, preview = FALSE)
      !is.null(rpv$decimado) && is.null(rfull$decimado) && is.null(rpv$erro) && is.null(rfull$erro) } })
teste("tela montada uma vez por idioma (.UI_IDIOMA), botão Sair, espera de 10 minutos para o R fechar e o aquecimento ao abrir", {
  ap <- paste(readLines("app.R", encoding = "UTF-8"), collapse = "\n")
  grepl("traduzir_html(construir_ui(lg), lg)", ap, fixed = TRUE) && grepl(".UI_IDIOMA[[lg]]", ap, fixed = TRUE) && grepl("idioma_sel", ap, fixed = TRUE) &&
    grepl('actionButton("sair"', ap, fixed = TRUE) && grepl("Aquecimento", ap, fixed = TRUE) && identical(.GRACA_ENCERRAR, 600) &&
    grepl("observeEvent(input$sair", paste(readLines("codigo/servidor.R", encoding = "UTF-8"), collapse = "\n"), fixed = TRUE) })
teste("os 4 cartões de ajuste, 3 de traços, 3 de caixas, 6 de formas e 3 de figuras existem (19), sem depender uns dos outros", {
  g <- c(ESPEC[[13]]$grupos, ESPEC[[14]]$grupos); cart <- Filter(function(x) !is.null(x$ativo), g)
  length(cart) == 19 && all(vapply(cart, function(x) is.null(x$se), NA)) })
teste("7 painéis juntam os 14 blocos (nenhum fica de fora nem repetido); Y2 e quebra são seções recolhidas; cada seção tem o seu 'Congelar'", {
  todos <- unlist(.PAINEIS, use.names = FALSE); ids <- vapply(ESPEC, function(b) b$id, "")
  ex <- function(b) list(extra = NULL, antes = NULL); h <- paste(as.character(ui_painel("eixos", 2, CFG0, extras = ex)), collapse = "")
  setequal(todos, ids) && !anyDuplicated(todos) && grepl('id="bloco-y2"', h, fixed = TRUE) && grepl('id="bloco-quebra"', h, fixed = TRUE) &&
    !grepl('<details class="secao" id="bloco-quebra" data-bloco="quebra" open', h, fixed = TRUE) && grepl('id="bloco-intervalos" data-bloco="intervalos" open', h, fixed = TRUE) &&
    all(vapply(.PAINEIS$eixos, function(b) grepl(paste0('id="cong_', b, '"'), h, fixed = TRUE), NA)) })
teste("cartões sob demanda: a tela sai sem nenhum campo de cartão (só os contêineres 'slot-...'); ui_cartao() monta um cartão com os campos dele", {
  ex <- function(b) list(extra = NULL, antes = NULL); h <- paste(as.character(ui_painel("analise", 6, CFG0, extras = ex)), collapse = "")
  hc <- paste(as.character(ui_cartao("ajustes", 2, CFG0)), collapse = "")
  all(vapply(names(SLOTS), function(sl) grepl(paste0('id="slot-', sl, '"'), h, fixed = TRUE), NA)) && !grepl("aj1_ativo|cx1_ativo|fm1_ativo|im1_ativo", h) &&
    grepl('id="aj2_ativo"', hc, fixed = TRUE) && grepl('id="aj2_tipo"', hc, fixed = TRUE) && grepl('id="aj2_pontos"', hc, fixed = TRUE) })
teste("o JS do app: cada addCustomMessageHandler recebe uma função com UM parâmetro (com zero o Shiny dá erro e o resto do script não roda) e o arquivo não tem erro de sintaxe", {
  js <- paste(readLines("www/app.js", encoding = "UTF-8"), collapse = "\n")
  m <- regmatches(js, gregexpr("addCustomMessageHandler\\('[a-z_]+', *function *\\(([^)]*)\\)", js))[[1]]
  length(m) >= 5 && all(grepl("function *\\([A-Za-z_]+\\)$", m)) &&
    (!nzchar(Sys.which("node")) || system2("node", c("-e", shQuote("new Function(require('fs').readFileSync('www/app.js','utf8'))")), stdout = FALSE, stderr = FALSE) == 0) })
teste("cada bloco tem o tic 'Congelar' no cabeçalho", all(vapply(seq_along(ESPEC), function(i) grepl(paste0("cong_", ESPEC[[i]]$id), paste(as.character(ui_bloco(ESPEC[[i]], i, CFG0)), collapse = ""), fixed = TRUE), NA)))
re_slot <- construir_grafico(ler_csv(file.path(raiz, "dados", "ensaio_temperatura.csv"), utils::modifyList(CFG0$dados, list(relatorio = FALSE))),
  list(tipo_grafico = "pontos", ajustes = list(list(tipo = "linear", banda = TRUE)), caixas_estatisticas = list(list(itens = c("media", "r2"))), formas = list(list(tipo = "texto", texto = "oi"))), CFG0)
teste("o gráfico monta com os ajustes, a caixa e a forma vindos dos cartões", is.null(re_slot$erro) && !is.null(re_slot$g))
teste("o trilho tem um ícone por painel (7) e a faixa de ferramentas tem os 8 tipos de ajuste, as formas, média ± DP, caixa, texto e figura", {
  tr_html <- paste(as.character(ui_trilho()), collapse = ""); fx <- gsub("&quot;", "\"", paste(as.character(ui_faixa()), collapse = ""), fixed = TRUE)
  length(.PAINEIS) == 7 && all(vapply(names(.PAINEIS), function(p) grepl(paste0('data-painel="', p, '"'), tr_html, fixed = TRUE), NA)) &&
    all(vapply(unname(.AJUSTES_OPC), function(t) grepl(paste0('"tipo":"', t, '"'), fx, fixed = TRUE), NA)) &&
    all(vapply(c("marca", "caixa", "texto", "figura", "forma"), function(a) grepl(paste0('"acao":"', a, '"'), fx, fixed = TRUE), NA)) })
teste("desenhar_previa ajusta a resolução à largura do palco (entre 96 e 300 dpi) e devolve o dpi usado; .geometria_zonas funciona no gráfico do app", {
  rz <- construir_grafico(ler_csv(file.path(raiz, "dados", "ensaio_temperatura.csv"), utils::modifyList(CFG0$dados, list(relatorio = FALSE))), list(titulo_grafico = "T"), CFG0)
  p1 <- desenhar_previa(rz$g, rz$cfg, alvo_px = 700); p2 <- desenhar_previa(rz$g, rz$cfg, alvo_px = 1400)
  z <- .geometria_zonas(rz$g, rz$cfg)
  p1$dpi >= 96 && p2$dpi <= 300 && p2$dpi > p1$dpi && p2$larg_px > p1$larg_px && all(c("titulo", "xlab", "ylab") %in% names(z)) })
teste("o campo de figura (PNG/JPEG) existe nos 3 cartões, como campo de arquivo, e vira 'arquivo' na lista imagens", {
  vi <- vs; vi$im1_ativo <- TRUE; vi$im1_arquivo <- "/tmp/x.png"; vi$im1_ancora <- "sup_dir"; vi$im1_largura <- 0.3
  length(IDS_ARQUIVO) == 3 && all(vapply(ESPEC_CAMPOS[IDS_ARQUIVO], function(c) c$tipo == "arquivo", NA)) &&
    identical(montar_variaveis(vi, CFG0)$imagens, list(list(arquivo = "/tmp/x.png", largura = 0.3, ancora = "sup_dir", cartao = 1L))) &&
    grepl("fileInput|im1_arquivo", paste(as.character(ui_campo(ESPEC_CAMPOS$im1_arquivo, CFG0)), collapse = ""))
})

teste("o registro de uso grava linhas de texto com horário, respeita a opção que o desliga e gira o arquivo quando passa de 2 MB", {
  antigo <- .log_arq; tmp_log <- tempfile(fileext = ".log"); assign(".log_arq", tmp_log, envir = globalenv()); on.exit(assign(".log_arq", antigo, envir = globalenv()), add = TRUE)
  options(cinabro.sem_log = FALSE); registrar_log("linha de teste"); l1 <- readLines(tmp_log)
  options(cinabro.sem_log = TRUE); registrar_log("não deve aparecer"); l2 <- readLines(tmp_log); options(cinabro.sem_log = FALSE)
  cat(strrep("x", 2.1e6), file = tmp_log); registrar_log("depois de girar"); girou <- file.exists(paste0(tmp_log, ".antigo")) && file.size(tmp_log) < 1000
  options(cinabro.sem_log = TRUE)
  grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9:]{8} linha de teste$", l1) && length(l2) == 1 && girou })
teste("32 paletas no app: o gradiente do eixo Z oferece todas (menos a qualitativa das séries), com busca e amostra, e a paleta das séries oferece as 32",
      { og <- unlist(opcoes_gradientes(), use.names = FALSE); os <- unlist(.PALETAS_GRUPOS, use.names = FALSE)
        length(os) == 32 && length(og) == 31 && !"cinabro" %in% og && "viridis" %in% og && "brewer_RdBu" %in% og && "cinabro_degrade" %in% og &&
          all(og %in% names(paletas_js())) && all(vapply(paletas_js()[og], length, 0L) >= 6) &&
          ESPEC_CAMPOS$calor_esquema$tipo == "selbusca" })
# ---- modo automático (Excel com várias abas → relatório pronto) ------------------------------------------------------------------------
cat("\n--- Modo automático ---\n")
xl1 <- file.path(raiz, "dados", "exemplo_relatorio_automatico.xlsx"); xl2 <- file.path(raiz, "dados", "exemplo_automatico_dificil.xlsx")
teste("modo automático: números em texto (vírgula, milhar, %, R$) e datas em texto viram número e data", {
  a <- .auto_num(c("1.250,5", "12,5", "3.4", "45%", "R$ 10,00", "abc", "-3,3", "1e3")); d <- .auto_data_txt(c("01/03/2024", "2024-03-01", "xx"))
  isTRUE(all.equal(a, c(1250.5, 12.5, 3.4, 45, 10, NA, -3.3, 1000))) && identical(d[1:2], as.Date(c("2024-03-01", "2024-03-01"))) && is.na(d[3]) })
seguro <- function(expr) tryCatch(expr, error = function(e) { message("   erro: ", conditionMessage(e)); NULL })       # um erro aqui não derruba o resto dos testes (cada teste seguinte acusa a sua falha)
lido1 <- seguro(auto_ler(xl1))
teste("modo automático: o Excel de exemplo (10 abas com tabela + 1 só de texto) é lido: a aba de texto é ignorada, as datas do Excel viram Date", {
  length(lido1$tabelas) == 10 && identical(lido1$ignoradas, "Leia-me") && inherits(lido1$tabelas[["Interesse de busca"]]$dados[[1]], "Date") &&
    nrow(lido1$tabelas[["Interesse de busca"]]$dados) == 20 && all(c("Ativo", "Redução de rugas (%)", "Desvio padrão") %in% names(lido1$tabelas[["Eficácia clínica"]]$dados)) })    # título acima do cabeçalho foi ignorado
lido2 <- seguro(auto_ler(xl2))
teste("modo automático: planilha 'difícil' (notas no topo, números em texto, coluna vazia, comentário embaixo, datas em texto, aba vazia)", {
  v <- lido2$tabelas[["Vendas 2025"]]$dados; d <- lido2$tabelas[["Datas em texto"]]$dados
  length(lido2$tabelas) == 3 && identical(lido2$ignoradas, "Vazia") && identical(names(v), c("Região", "Vendas", "Meta", "Variação (%)")) && nrow(v) == 5 && isTRUE(all.equal(v$Vendas[1], 1250.5)) &&
    isTRUE(all.equal(v[["Variação (%)"]][2], -3.3)) && inherits(d[[1]], "Date") && nrow(d) == 6 })
sug1 <- vapply(lido1$tabelas, function(t) auto_sugerir(t$dados, t$nome)[[1]]$tipo, "")
teste("modo automático: o tipo proposto combina com a forma de cada aba (tempo, barras, matriz 3D, cascata, radar, mapa de calor, estados, grupos)",
      identical(unname(sug1), c("linha", "barras", "linha_pontos", "linha_pontos", "superficie_3d", "linhas_3d", "radar", "mapa_calor", "mapa_brasil", "boxplot")))
teste("modo automático: a coluna de desvio vira barra de erro da série certa (barras e linhas) e a coluna de outra escala fica de fora", {
  b <- auto_sugerir(lido1$tabelas[["Eficácia clínica"]]$dados, "x")[[1]]; l <- auto_sugerir(lido2$tabelas[["Ensaio"]]$dados, "Ensaio")[[1]]; v <- auto_sugerir(lido2$tabelas[["Vendas 2025"]]$dados, "Vendas")[[1]]
  identical(b$valores$colunas_erro, "Desvio padrão") && identical(b$series$erro, "Desvio padrão") && identical(b$ordenar, "desc") && identical(l$valores$colunas_erro, c("Desvio A", "Desvio B")) &&
    identical(l$series$erro, c("Desvio A", "Desvio B")) && identical(v$valores$colunas_y, c("Vendas", "Meta")) && grepl("Variação", v$porque) })
pl <- seguro(auto_plano(lido1, list(titulo = "Teste")))
teste("modo automático: o plano tem um gráfico por aba, vai e volta como JSON e continua igual", {
  p2 <- auto_plano_ler(auto_plano_json(pl)); length(pl$graficos) == 10 && length(p2$graficos) == 10 && identical(p2$titulo, "Teste") && identical(p2$graficos[[2]]$tipo, "barras") &&
    identical(p2$graficos[[2]]$series$erro, "Desvio padrão") && identical(p2$graficos[[1]]$valores$colunas_y, pl$graficos[[1]]$valores$colunas_y) && isTRUE(p2$graficos[[3]]$incluir) })
cm <- function(p, txt) auto_comando(p, txt)
teste("assistente: título, subtítulo, idioma, estilo, página e destaques", {
  r1 <- cm(pl, "título: Resultados do trimestre"); r2 <- cm(r1$plano, "em inglês"); r3 <- cm(r2$plano, "estilo apresentação"); r4 <- cm(r3$plano, "retrato"); r5 <- cm(r4$plano, "sem destaques"); r6 <- cm(r5$plano, "subtítulo: abril")
  identical(r1$plano$titulo, "Resultados do trimestre") && r2$plano$idioma == "en" && r3$plano$estilo == "apresentacao" && r4$plano$formato == "a4v" && isFALSE(r5$plano$destaques) && identical(r6$plano$subtitulo, "abril") && all(c(r1$mudou, r6$mudou)) })
teste("assistente: tirar e incluir por número ou por nome, só <tipo>, todos, e resumo para a liderança (no máximo 6)", {
  a <- cm(pl, "tire a aba 3"); b <- cm(a$plano, "inclua a aba 3"); c1 <- cm(pl, "só barras"); d <- cm(c1$plano, "todos"); e <- cm(pl, "sem Estabilidade"); f <- cm(pl, "resumo para a liderança"); g <- cm(f$plano, "completo")
  inc <- function(p) vapply(p$graficos, function(x) isTRUE(x$incluir), NA)
  !inc(a$plano)[3] && inc(b$plano)[3] && sum(inc(c1$plano)) == 1 && all(inc(d$plano)) && !inc(e$plano)[4] && sum(inc(f$plano)) == 6 && all(inc(g$plano)) })
teste("assistente: paleta (nome ou palavra), trocar o tipo por uma alternativa que combina, recusar o que não combina e entender pedido solto", {
  a <- cm(pl, "paleta viridis"); b <- cm(pl, "cores azuis"); c1 <- cm(pl, "Potencial por UF como barras"); d <- cm(pl, "a aba 2 como pizza"); e <- cm(pl, "blablabla"); f <- cm(pl, "ajuda"); g <- cm(pl, "lista")
  a$plano$paleta == "viridis" && b$plano$paleta == "brewer_Blues" && c1$mudou && c1$plano$graficos[[9]]$tipo == "barras" && any(vapply(c1$plano$graficos[[9]]$alternativas, function(x) x$tipo, "") == "mapa_brasil") &&
    !d$mudou && grepl("não combina", d$resposta) && !e$mudou && grepl("Não entendi", e$resposta) && grepl("Posso", f$resposta) && grepl("1\\. Interesse de busca", g$resposta) })
teste("assistente em inglês: as respostas saem no idioma pedido", { r <- auto_comando(pl, "tire a aba 3", idioma = "en"); grepl("Removed|Took out|Dropped", r$resposta) })
fora <- file.path(tempdir(), "rel_auto"); res <- seguro(suppressWarnings(auto_gerar(pl, lido1$tabelas, fora, pdf = FALSE)))
teste("modo automático: gera o relatório inteiro (10 imagens, 10 projetos .cinabro, dados, dashboard HTML, plano.json e LEIA-ME), sem erro", {
  res$graficos_ok == 10 && !length(res$erros) && length(list.files(file.path(fora, "graficos"), "\\.png$")) == 10 && length(list.files(file.path(fora, "projetos"), "\\.cinabro$")) == 10 &&
    length(list.files(file.path(fora, "dados"), "\\.csv$")) == 10 && all(file.exists(file.path(fora, c("dashboard.html", "dashboard_editavel.html", "plano.json", "LEIA-ME.txt")))) && !is.null(res$dashboard) && file.size(file.path(fora, "dashboard.html")) > 200000 })
teste("modo automático: o projeto .cinabro gerado abre com os dados dentro e a mesma configuração (e o plano gravado roda de novo)", {
  pj <- jsonlite::fromJSON(list.files(file.path(fora, "projetos"), "02_", full.names = TRUE)[1], simplifyVector = TRUE); csv <- extrair_dados_projeto(pj, tempfile(fileext = ".csv")); dd <- ler_csv(csv, utils::modifyList(CFG0$dados, list(relatorio = FALSE)))
  p3 <- auto_plano_ler(file.path(fora, "plano.json")); t3 <- auto_tabelas_do_plano(p3, dirname(xl1))
  identical(pj$valores$tipo_grafico, "barras") && nrow(dd) == 8 && length(t3$tabelas) == 10 && length(auto_abas(p3, t3$tabelas)) == 10 })
fora2 <- file.path(tempdir(), "rel_auto2"); res2 <- seguro(suppressWarnings(auto_gerar(cm(cm(pl, "resumo para a liderança")$plano, "paleta magma")$plano, lido1$tabelas, fora2, pdf = FALSE)))
teste("modo automático: o resumo para a liderança gera só os 6 gráficos mais indicados e a paleta pedida vale para todos", {
  res2$graficos_ok == 6 && length(list.files(file.path(fora2, "graficos"), "\\.png$")) == 6 && all(vapply(auto_abas(cm(pl, "paleta magma")$plano, lido1$tabelas), function(a) identical(a$valores$cores_paleta, "magma") && identical(a$valores$calor_esquema, "magma"), NA)) })
teste("modo automático: linha de comando (auto_cli.R) lê o Excel, aplica o --comando e grava o relatório; um plano .json roda de novo", {
  rs <- file.path(R.home("bin"), "Rscript"); out <- file.path(tempdir(), "rel_cli")
  l1 <- suppressWarnings(system2(rs, c(shQuote(file.path(raiz, "auto_cli.R")), shQuote(xl2), "--saida", shQuote(out), "--sem-pdf", "--comando", shQuote("só barras"), "--titulo", shQuote("CLI")), stdout = TRUE, stderr = TRUE))
  ok1 <- file.exists(file.path(out, "dashboard.html")) && length(list.files(file.path(out, "graficos"), "\\.png$")) == 1 && any(grepl("Pronto: 1 de 1", l1))
  out2 <- file.path(tempdir(), "rel_cli2"); l2 <- suppressWarnings(system2(rs, c(shQuote(file.path(raiz, "auto_cli.R")), shQuote(file.path(out, "plano.json")), "--saida", shQuote(out2), "--sem-pdf"), stdout = TRUE, stderr = TRUE))
  ok1 && file.exists(file.path(out2, "dashboard.html")) })
# ---- especialista Cinabro (Copilot): pergunta preparada, resposta lida, ações validadas ----------------------------------------------------
cat("\n--- Especialista (Copilot) ---\n")
dag <- ler_csv(file.path(raiz, "dados", "ensaio_temperatura.csv"), utils::modifyList(CFG0$dados, list(relatorio = FALSE)))
teste("especialista: os campos escolhidos têm a ver com a pergunta (cor da barra de erro, giro 3D, paleta, legenda, escala log) e as palavras soltas não puxam campo à toa", {
  a <- agente_campos_relevantes("quero mudar a cor das barras de erro", "linha_pontos"); b <- agente_campos_relevantes("como giro o gráfico 3D e ligo a perspectiva?"); c1 <- agente_campos_relevantes("qual paleta é boa para daltônicos?")
  d <- agente_campos_relevantes("a legenda cobre os pontos, como mover para fora"); e <- agente_campos_relevantes("como coloco escala logarítmica no eixo Y")
  "erro_cor" %in% a && all(c("tri_perspectiva", "tri_azimute") %in% b) && identical(c1, "cores_paleta") && all(c("legenda_posicao", "legenda_canto") %in% d) && "y_escala" %in% e && !any(grepl("^(fm|cx|im)[0-9]+_", a)) && length(agente_campos_relevantes("blablabla xyzw")) == 0 })
teste("especialista: a pergunta cabe no chat do Copilot (≤ 7.600 caracteres) em qualquer nível, mesmo com muitas colunas, e traz base, protocolo, campos, estado e a pergunta", {
  larga <- as.data.frame(stats::setNames(lapply(1:40, function(i) round(stats::rnorm(30), 2)), paste0("Coluna comprida numero ", 1:40)))
  p1 <- agente_prompt("quero mudar a cor das barras de erro", "pt", "grafico", dag, list(tipo_grafico = "linha_pontos", titulo_grafico = "Teste"), "linha_pontos", nivel = "resumo")
  p2 <- agente_prompt("como giro o 3D?", "pt", "grafico", larga, list(), "superficie_3d", nivel = "amostra"); p3 <- agente_prompt("oi", "pt", "grafico", NULL, list(), NULL, nivel = "nenhum"); p4 <- agente_prompt("tire a aba 3", "en", "plano", NULL, list(), NULL, nivel = "nenhum", plano = pl)
  all(c(p1$n_caracteres, p2$n_caracteres, p3$n_caracteres, p4$n_caracteres) <= 7600) && grepl("CINABRO:", p1$texto, fixed = TRUE) && grepl("FORMATO DA RESPOSTA", p1$texto, fixed = TRUE) && grepl("erro_cor", p1$texto, fixed = TRUE) &&
    grepl("PERGUNTA DO USUÁRIO: quero mudar", p1$texto, fixed = TRUE) && grepl("Amostra A (número", p1$texto, fixed = TRUE) && !grepl("AMOSTRA (20", p1$texto, fixed = TRUE) && grepl("(não enviados)", p3$texto, fixed = TRUE) &&
    grepl("RELATÓRIO AUTOMÁTICO", p4$texto, fixed = TRUE) && grepl("comando", p4$texto, fixed = TRUE) && grepl("inglês", p4$texto, fixed = TRUE) })
teste("especialista: com poucos dados o nível 'amostra' traz as 20 primeiras linhas; o nível 'nenhum' não manda dado nenhum", {
  a <- agente_prompt("x", "pt", "grafico", dag, list(), "linha_pontos", nivel = "amostra"); n <- agente_prompt("x", "pt", "grafico", dag, list(), "linha_pontos", nivel = "nenhum")
  grepl("AMOSTRA (20", a$texto, fixed = TRUE) && grepl("22,06", a$texto, fixed = TRUE) && !grepl("22,06", n$texto, fixed = TRUE) && !grepl("Amostra A (número", n$texto, fixed = TRUE) })
teste("especialista: lê a resposta do Copilot com ou sem cercado ```json, com texto em volta, aspas curvas e ação solta; JSON ruim ou texto livre não derrubam nada", {
  j <- '{"resposta": "Feito.", "acoes": [{"tipo":"campo","id":"linha_espessura_pt","valor":2.5}]}'
  a <- agente_ler_resposta(paste0("Claro! Veja:\n```json\n", j, "\n```\nQualquer dúvida, pergunte.")); b <- agente_ler_resposta(paste0("Segue o ajuste: ", j, " Espero ter ajudado.")); c1 <- agente_ler_resposta(gsub('"', "\u201c", j, fixed = TRUE))
  d <- agente_ler_resposta('{"resposta": "ok", "acoes": {"tipo":"paleta","valor":"viridis"}}'); e <- agente_ler_resposta('```json\n{"resposta": "x", "acoes": [ }\n```'); f <- agente_ler_resposta("Use a paleta cividis, que é boa para daltonismo.")
  a$ok && length(a$acoes) == 1 && a$resposta == "Feito." && b$ok && length(b$acoes) == 1 && c1$ok && length(c1$acoes) == 1 && d$ok && length(d$acoes) == 1 && !e$ok && grepl("mal formado", e$erro) && !f$ok && grepl("cividis", f$resposta) && length(f$acoes) == 0 })
teste("especialista: lê o JSON do Copilot em várias linhas (como ele costuma escrever), com chaves dentro do texto, prosa com { } antes do bloco e cercado em maiúsculas", {
  multi <- "Claro!\\n```json\\n{\n  \"resposta\": \"Use {chaves} e \\\"aspas\\\" à vontade.\",\n  \"acoes\": [\n    {\"tipo\": \"campo\", \"id\": \"linha_espessura_pt\", \"valor\": 2},\n    {\"tipo\": \"paleta\", \"valor\": \"viridis\"}\n  ]\n}\n```\nFim."
  a <- agente_ler_resposta(multi); b <- agente_ler_resposta(paste0("Dica: o formato é {assim}. Agora o JSON:\n```JSON\n{\"resposta\":\"ok\",\"acoes\":[]}\n```")); c1 <- agente_ler_resposta('{"resposta": "x", "acoes": [{"tipo":"paleta","valor":"magma"}]} e mais texto { solto')
  a$ok && length(a$acoes) == 2 && grepl("{chaves}", a$resposta, fixed = TRUE) && grepl("aspas", a$resposta, fixed = TRUE) && b$ok && length(b$acoes) == 0 && b$resposta == "ok" && c1$ok && length(c1$acoes) == 1 })
teste("especialista: uma pergunta gigante é cortada em 1.500 caracteres e a pergunta preparada ainda cabe no chat", {
  p <- agente_prompt(paste(rep("legenda cor linha ", 1000), collapse = ""), "pt", "grafico", dag, list(), "linha_pontos", nivel = "amostra")
  p$n_caracteres <= 7600 && any(grepl("pergunta", p$cortado)) })
teste("especialista: valida cada ação contra o app (campo que existe, número na faixa, opção, rótulo da opção, sim/não, cor, coluna, paleta) e recusa o resto com o motivo", {
  v <- function(...) agente_validar(list(list(...)), colunas = names(dag))[[1]]
  a <- v(tipo = "campo", id = "linha_espessura_pt", valor = 2.5); b <- v(tipo = "campo", id = "tri_perspectiva", valor = 9); c1 <- v(tipo = "campo", id = "campo_que_nao_existe", valor = 1); d <- v(tipo = "campo", id = "legenda_posicao", valor = "Fora, à direita")
  e <- v(tipo = "campo", id = "legenda_posicao", valor = "no meio do nada"); f <- v(tipo = "campo", id = "grade_y", valor = "sim"); g <- v(tipo = "campo", id = "erro_cor", valor = "#b3262e"); h <- v(tipo = "campo", id = "erro_cor", valor = "vermelhão"); i <- v(tipo = "campo", id = "coluna_x", valor = "Tempo (min)")
  j <- v(tipo = "campo", id = "coluna_x", valor = "Coluna fantasma"); k <- v(tipo = "paleta", valor = "viridis"); l <- v(tipo = "paleta", valor = "arco-iris"); m <- v(tipo = "tipo_grafico", valor = "barras"); n <- v(tipo = "tipo_grafico", valor = "pizza3000"); o <- v(tipo = "comando", texto = "só barras"); p1 <- v(tipo = "hackear")
  q <- v(tipo = "campo", id = "figura_arquivo_inexistente", valor = 1); r <- agente_validar(rep(list(list(tipo = "paleta", valor = "viridis")), 40))
  a$ok && a$valor == 2.5 && !b$ok && grepl("máximo", b$motivo) && !c1$ok && grepl("não existe", c1$motivo) && d$ok && d$valor == "direita" && !e$ok && f$ok && isTRUE(f$valor) && g$ok && g$valor == "#B3262E" && !h$ok && i$ok && !j$ok && grepl("não existe", j$motivo) &&
    k$ok && !l$ok && m$ok && m$valor == "barras" && !n$ok && o$ok && !p1$ok && grepl("não existe", p1$motivo) && !q$ok && length(r) == 25 && !v(tipo = "campo", id = "simbolo_tamanho_pt", valor = 999)$ok && v(tipo = "campo", id = "simbolo_tamanho_pt", valor = 8)$ok && !v(tipo = "campo", id = "grade_opacidade", valor = 30)$ok && v(tipo = "campo", id = "x_inicio", valor = -50)$ok })
teste("especialista: a base de conhecimento completa (para a TI/Copilot Studio) traz os campos do app, as paletas, o modo automático e a documentação", {
  b <- agente_base_completa(raiz); length(grep("^- [a-z_0-9]+ \\[", strsplit(b, "\n")[[1]])) >= 750 && grepl("tri_azimute", b, fixed = TRUE) && grepl("brewer_RdBu", b, fixed = TRUE) && grepl("Modo automático", b, fixed = TRUE) && grepl("CINABRO:", b, fixed = TRUE) && nchar(b) > 100000 })
# ---- servidor (testServer) -------------------------------------------------------------------------------------------
options(gerador_sem_guia = TRUE)
testServer(servidor, {
  session$setInputs(exemplo = "exemplo_dois_eixos_e_quebra.csv")
  teste("servidor: escolher um exemplo carrega os dados", !is.null(rv$dados) && nrow(rv$dados) == 12)
  session$setInputs(auto = FALSE, atualizar = 1)
  teste("servidor: 'Atualizar agora' monta a prévia", !is.null(rv$previa) && is.null(rv$erro))
  teste("servidor: a prévia calcula onde está a legenda (caixa que se arrasta) dentro do painel",
        !is.null(rv$geo) && all(rv$geo$legenda[1:2] >= rv$geo$painel[1:2] - 1e-6) && rv$geo$legenda[3] < rv$geo$painel[3])
  session$setInputs(exemplo = "superficie_rendimento.csv", tipo_grafico = "superficie_3d", auto = FALSE, atualizar = 2)
  teste("servidor: giro 3D — o gráfico gira com o ângulo vindo do navegador (prévia leve) e, ao soltar, a prévia completa e o valor guardado", {
    session$setInputs(orbita_3d = list(az = 75, el = 40, fim = FALSE, t = 1)); p1 <- rv$previa; ok1 <- is.null(rv$erro) && !is.null(p1) && is.null(getOption("cinabro.rapido"))
    session$setInputs(orbita_3d = list(az = 75, el = 40, fim = TRUE, t = 2)); ok2 <- is.null(rv$erro) && identical(rv$vars_render$tri_azimute, 75) && identical(rv$vars_render$tri_elevacao, 40) && attr(rv$res$g, "cfg")$tridimensional$azimute == 75
    session$setInputs(orbita_3d = list(az = 999, el = 500, fim = TRUE, t = 3)); ok3 <- is.null(rv$erro) && rv$vars_render$tri_elevacao == 90
    ok1 && ok2 && ok3 })
  session$setInputs(tipo_grafico = "linha_pontos"); session$setInputs(orbita_3d = list(az = 10, el = 10, fim = TRUE, t = 4))
  teste("servidor: o giro num gráfico que não é 3D é ignorado sem erro", is.null(rv$erro))
  session$setInputs(exemplo = "exemplo_dois_eixos_e_quebra.csv", auto = FALSE, atualizar = 3)
  session$setInputs(legenda_arrastada = list(esq = 0.25, base = 0.5, t = 1), legenda_redimensionada = list(largura = 0.3, t = 1))
  teste("servidor: arrastar e redimensionar a legenda na prévia roda sem erro", is.null(rv$erro))
  session$setInputs(idioma_pagina = "en")
  teste("servidor: com idioma_pagina = en, a tela do servidor (avisos e resumo dos dados) sai em inglês", {
    session$setInputs(quebra_ativar = TRUE, quebra_de = 450000, quebra_ate = 100000, atualizar = 20)
    h <- paste(as.character(output$avisos$html), collapse = ""); grepl("Something needs adjusting", h, fixed = TRUE) && !grepl("Algo precisa", h, fixed = TRUE) })
  session$setInputs(quebra_ativar = FALSE, idioma_pagina = "pt")
  session$setInputs(paleta_propria = "#112233, #445566, #778899", paleta_nome = "Teste", paleta_salvar = 1)
  teste("servidor: guardar a paleta própria cria 'salva:Teste' na lista e fica nos valores", identical(names(rv$paletas), "Teste") &&
        identical(rv$paletas$Teste, c("#112233", "#445566", "#778899")))
  session$setInputs(cores_paleta = "salva:Teste", atualizar = 11)
  teste("servidor: usar a paleta guardada monta o gráfico com as cores dela", is.null(rv$erro) && identical(rv$res$cfg$cores$personalizada, c("#112233", "#445566", "#778899")))
  session$setInputs(paleta_excluir = 1)
  teste("servidor: excluir a paleta guardada selecionada", length(rv$paletas) == 0)
  session$setInputs(cores_paleta = "cinabro", quebra_ativar = TRUE, quebra_sugerir = 1)
  teste("servidor: 'Achar o maior vazio' funciona sem erro (o resultado vai para os campos de/até)", is.null(rv$erro))
  session$setInputs(quebra_ativar = TRUE, quebra_de = 100000, quebra_ate = 450000, quebra_estilo = "continuo", atualizar = 2)
  teste("servidor: ligar a quebra muda o gráfico e aparece em 'o que você mudou'", "quebra_ativar" %in% rv$res$aplicado && is.null(rv$erro))
  session$setInputs(quebra_de = 450000, quebra_ate = 100000, atualizar = 3)
  teste("servidor: configuração impossível mostra o erro em português sem derrubar o app", !is.null(rv$erro) && grepl("de < ate", rv$erro))

  # ---- blocos 13 e 14, congelar, modelo e abas ----------------------------------------------------------------------------------
  session$setInputs(quebra_ativar = FALSE, exemplo = "ensaio_temperatura.csv"); session$setInputs(tipo_grafico = "pontos", colunas_y = c("Amostra A", "Amostra B"))
  session$setInputs(aj1_ativo = TRUE, aj1_serie = "Amostra A", aj1_tipo = "polinomial", aj1_grau = 3, aj1_banda = TRUE,
                    mk1_ativo = TRUE, mk1_serie = "Amostra B", mk1_preencher = TRUE,
                    cx1_ativo = TRUE, cx1_itens = c("media", "dp", "equacao", "r2", "anova"), cx1_sombra = TRUE,
                    fm1_ativo = TRUE, fm1_tipo = "poligono", fm1_vertices = "0.6,0.1; 0.9,0.1; 0.75,0.3", fm2_ativo = TRUE, fm2_texto = "m^{2}", atualizar = 30)
  teste("servidor: ajuste, traços, caixa de estatística e formas ligados na tela chegam ao gráfico sem erro", is.null(rv$erro) && length(rv$res$cfg$ajustes) == 1 &&
        length(rv$res$cfg$marcas_estatisticas) == 1 && length(rv$res$cfg$caixas_estatisticas) == 1 && length(rv$res$cfg$formas) == 2 && "formas" %in% rv$res$aplicado)
  session$setInputs(estat_testes = c("shapiro", "pearson"), estat_calcular = 1)
  teste("servidor: a tabela de resultados traz o resumo, o ajuste, os parâmetros e os testes", {
    r <- tabelas_estat(); nrow(r$descritiva) == 2 && nrow(r$ajustes) == 1 && nrow(r$parametros) == 4 && nrow(r$testes) == 4 })
  teste("servidor: a tabela de resultados é desenhada na tela", { h <- paste(as.character(output$estat_tabelas$html), collapse = ""); grepl("<table", h, fixed = TRUE) && grepl("Amostra A", h, fixed = TRUE) })
  session$setInputs(cong_cores = TRUE, cores_paleta = "brewer_YlOrRd", cong_legenda = FALSE)
  teste("servidor: o tic 'Congelar' vale para os campos do bloco (e só dele)", "cores_paleta" %in% ids_congelados() && !"tipo_grafico" %in% ids_congelados() && identical(congelados(), "cores"))
  txt <- modelo_json(); j <- ler_modelo(txt)
  teste("servidor: o modelo copiado é um JSON com valores, séries, paletas e blocos congelados, e dá para ler de volta", !is.null(j) && identical(j$valores$aj1_tipo, "polinomial") &&
        identical(j$congelados, "cores") && !is.null(j$series) && is.null(ler_modelo("isto não é um modelo")))
  teste("servidor: aplicar_config devolve quantos blocos congelados manteve e não falha", aplicar_config(j, respeitar = TRUE) == 1)
  if (requireNamespace("png", quietly = TRUE)) {
    f_fig <- tempfile(fileext = ".png"); png::writePNG(array(runif(30 * 60 * 4), c(30, 60, 4)), f_fig)
    rv$img[["im1_arquivo"]] <- list(nome = "logo.png", caminho = f_fig)
    session$setInputs(quebra_ativar = FALSE, im1_ativo = TRUE, im1_largura = 0.3, atualizar = 40)
    teste("servidor: a figura anexada aparece no gráfico (cfg$imagens) e o código equivalente usa o nome do arquivo enviado", is.null(rv$erro) && length(rv$res$cfg$imagens) == 1 &&
          grepl('arquivo = "logo.png"', paste(gerar_codigo(vars_codigo()), collapse = ""), fixed = TRUE) && !"im1_arquivo" %in% names(modelo_lista()$valores))
    gcx <- .geometria_caixas(rv$res$g, rv$res$cfg)
    teste("servidor: a figura anexada vira uma caixa móvel 'im1' (id = cartão) com posição e tamanho medidos no gráfico", !is.null(gcx) && { ids <- vapply(gcx$itens, function(i) i$id, ""); k <- which(ids == "im1"); length(k) == 1 &&
          all(gcx$itens[[k]]$rect > 0) && gcx$itens[[k]]$tipo == "figura" && isTRUE(gcx$itens[[k]]$auto) } )
  }
  ant <- rv$previa$arquivo; session$setInputs(atualizar = 39)
  teste("servidor: a prévia anterior é apagada quando a nova é desenhada", !is.null(ant) && !identical(ant, rv$previa$arquivo) && !file.exists(ant) && file.exists(rv$previa$arquivo))
  session$setInputs(rapido = list(acao = "ajuste", tipo = "exponencial", t = 1), palco_larg = 1000, atualizar = 41)
  session$setInputs(rapido = list(acao = "marca", t = 2), atualizar = 42); session$setInputs(rapido = list(acao = "ajuste", tipo = "externa", t = 3), atualizar = 43)
  teste("servidor: a faixa de ferramentas (clique rápido) e a largura do palco rodam sem erro", is.null(rv$erro) && identical(rv$palco_larg, 1000))
  session$setInputs(aba_nova = 1)
  teste("servidor: aba nova começa sem dados e mantém só o que estava congelado", length(rv$abas) == 2 && rv$aba == 2 && is.null(rv$dados) && is.null(rv$abas[[2]]$snap$valores$aj1_ativo) &&
        identical(rv$abas[[2]]$snap$valores$cores_paleta, "brewer_YlOrRd") && identical(rv$abas[[2]]$snap$cong, "cores"))
  session$setInputs(aba_ir = 1)
  teste("servidor: a figura anexada não passa para a aba nova (bloco não congelado) e volta com a aba 1", length(rv$abas[[2]]$snap$img) == 0 &&
        length(rv$img) == if (requireNamespace("png", quietly = TRUE)) 1 else 0)
  teste("servidor: voltar à aba 1 devolve os dados e a configuração dela", rv$aba == 1 && !is.null(rv$dados) && nrow(rv$dados) == 13 && identical(rv$abas[[2]]$snap$cong, "cores"))
  session$setInputs(aba_duplicar = 1)
  teste("servidor: duplicar a aba copia dados e configuração, com o nome '(cópia)'", length(rv$abas) == 3 && rv$aba == 3 && grepl("cópia", nome_aba(3)) && nrow(rv$dados) == 13)
  session$setInputs(aba_fechar = 3)
  teste("servidor: fechar a aba ativa volta para a anterior", length(rv$abas) == 2 && rv$aba == 2)
  session$setInputs(aba_nome_novo = "Meu gráfico", aba_nome_ok = 1)
  teste("servidor: renomear a aba", identical(nome_aba(rv$aba), "Meu gráfico"))
  session$setInputs(abrir_dashboard = 1)
  session$setInputs(dash_abas = c("1", "2"), dash_formato = "a4h", dash_qualidade = "leve", dash_destaques = TRUE, dash_titulo = "Teste", dash_subtitulo = "", dash_montar = 1)
  teste("servidor: Dashboard monta a página com as abas que têm dados e guarda os gráficos", !is.null(rv_dash$id) && file.exists(file.path(DASH_DIR, paste0("dash_", rv_dash$id, ".html"))) &&
        length(jsonlite::fromJSON(rv_dash$graficos, simplifyVector = FALSE)) >= 1)
  if (!is.na(.dash_navegador())) {
    est <- as.character(jsonlite::toJSON(list(versao = 1, id = rv_dash$id, titulo = "Teste do PDF", formato = "a4h", paginas = list(), identidade = list(modo = "cinabro")), auto_unbox = TRUE))
    session$setInputs(dash_pdf = list(id = rv_dash$id, estado = est, nome = "Teste do PDF", t = 1))
    teste("servidor: o editor pede o PDF e o servidor devolve um arquivo PDF", file.exists(file.path(DASH_DIR, "Teste_do_PDF.pdf")) && identical(readBin(file.path(DASH_DIR, "Teste_do_PDF.pdf"), "raw", 4), charToRaw("%PDF")))
  }
})
# ---- modelos de planilha (modelos_csv/): todos abrem e os de ordenação e mapas montam o gráfico ---------------------------------------
arqs_m <- list.files(file.path(raiz, "modelos_csv"), "^modelo_[0-9]+[b-z]?_.*\\.csv$", full.names = TRUE); arqs_m <- arqs_m[!grepl("ANTES", arqs_m)]
teste("modelos_csv: 20 modelos de planilha (19 gráficos + o 'depois' da tabela cruzada)", length(arqs_m) == 20)
lidos_m <- lapply(arqs_m, function(a) tryCatch(suppressMessages(ler_csv(a, utils::modifyList(CFG0$dados, list(relatorio = FALSE)))), error = function(e) NULL))
teste("modelos_csv: todos abrem no Cinabro, com várias colunas e linhas", all(vapply(lidos_m, function(d) !is.null(d) && ncol(d) >= 2 && nrow(d) >= 4, NA)))
tp_m <- c(modelo_11_pca.csv = "pca", modelo_12_cca.csv = "cca", modelo_13_mapa_mundo.csv = "mapa_mundo", modelo_14_mapa_brasil.csv = "mapa_brasil", modelo_09_mapa_calor.csv = "mapa_calor", modelo_15b_DEPOIS_pca.csv = "pca")
for (n in names(tp_m)) {
  d <- lidos_m[[which(basename(arqs_m) == n)]]; num <- names(d)[vapply(d, is.numeric, NA)]
  v <- list(tipo_grafico = tp_m[[n]]); if (tp_m[[n]] %in% c("pca", "cca")) { v$coluna_grupo <- names(d)[2]; v$multi_variaveis <- setdiff(num, c("pH", "Temperatura (°C)", "Umidade (%)", "Salinidade (g/L)"))
    if (identical(tp_m[[n]], "cca")) v$multi_ambientais <- c("pH", "Temperatura (°C)", "Salinidade (g/L)") }
  r <- suppressWarnings(construir_grafico(d, montar_variaveis(v, CFG0, NULL), CFG0, preview = FALSE))
  teste(paste0("modelos_csv: ", n, " monta o gráfico (", tp_m[[n]], ") sem erro"), is.null(r$erro) && !is.null(r$g))
}
tp3 <- list(modelo_16_superficie_matriz.csv = list("superficie_3d", "matriz"), modelo_17_barras_3d.csv = list("barras_3d", "matriz"), modelo_18_dispersao_3d_longo.csv = list("dispersao_3d", "longo"), modelo_19_linhas_3d.csv = list("linhas_3d", "matriz"), modelo_20_radar.csv = list("radar", "matriz"))
for (n in names(tp3)) {
  d <- lidos_m[[which(basename(arqs_m) == n)]]
  r <- suppressWarnings(construir_grafico(d, montar_variaveis(list(tipo_grafico = tp3[[n]][[1]], calor_formato = tp3[[n]][[2]]), CFG0, NULL), CFG0, preview = FALSE))
  r2 <- if (tp3[[n]][[1]] == "superficie_3d") suppressWarnings(construir_grafico(d, montar_variaveis(list(tipo_grafico = "mapa_cor"), CFG0, NULL), CFG0, preview = FALSE)) else r
  teste(paste0("modelos_csv: ", n, " monta o gráfico (", tp3[[n]][[1]], if (tp3[[n]][[1]] == "superficie_3d") " e mapa_cor", ") sem erro"), is.null(r$erro) && !is.null(r$g) && is.null(r2$erro) && !is.null(r2$g))
}

# ---- Dashboard: números-chave, destaques, imagens, página HTML e PDF ---------------------------------------------------------------
L <- function(f) suppressMessages(suppressWarnings(ler_csv(file.path(raiz, "dados", f), utils::modifyList(CFG0$dados, list(relatorio = FALSE)))))
teste("dashboard: números em português (vírgula decimal, ponto de milhar, p < 0,001)", identical(.dash_num(1234.5, 1), "1.234,5") && identical(.dash_p(0.0004), "p < 0,001") && identical(.dash_p(0.0312), "p = 0,031") && identical(.dash_pct(0.704), "70,4%"))
teste("dashboard: nome do PDF sem acento, espaço nem símbolo, e nunca vazio", identical(nome_de_arquivo("Relatório de Gestão: 2ª etapa/çñ"), "Relatorio_de_Gestao_2_etapa_cn") && identical(nome_de_arquivo("///"), "dashboard") && identical(nome_de_arquivo(NA), "dashboard") && nchar(nome_de_arquivo(strrep("a", 300))) == 80)
gr_d <- data.frame(x = 1:40000, y = rnorm(40000), z = rnorm(40000)); cf_d <- CFG0; cf_d$grafico$tipo <- "pontos"; cf_l <- cf_d; cf_l$grafico$tipo <- "linha"
teste("dashboard: milhares de pontos vão como imagem leve (SVG só até 30 mil pontos em dispersão e 150 mil em linhas)", .dash_pesado(gr_d, cf_d) && !.dash_pesado(gr_d, cf_l) && !.dash_pesado(data.frame(x = 1:100, y = 1:100), cf_d))
teste("dashboard: textos dos dados são escapados (nada de HTML vindo da planilha)", identical(.dash_b("<i>x</i> & y"), "<b>&lt;i&gt;x&lt;/i&gt; &amp; y</b>"))
svg1 <- "<svg viewBox='0 0 1 1'><defs><clipPath id='cpAB='><rect/></clipPath></defs><g clip-path='url(#cpAB=)'/></svg>"
a1 <- .dash_svg_limpo(svg1, 1); a2 <- .dash_svg_limpo(svg1, 2)
teste("dashboard: dois SVG na mesma página não repetem ids (cada gráfico tem o seu prefixo)", grepl("id='c1-cpAB='", a1, fixed = TRUE) && grepl("url(#c1-cpAB=)", a1, fixed = TRUE) && grepl("id='c2-cpAB='", a2, fixed = TRUE) && !grepl("width=", a1))
abas_d <- list(
  list(nome = "PCA", dados = L("ordenacao_amostras_variaveis_ambientais.csv"), valores = list(tipo_grafico = "pca", coluna_grupo = "Local", multi_variaveis = c("Aquila", "Boreus", "Caelum", "Draco", "Eridanus"), multi_ambientais = c("pH", "Salinidade")), series = NULL),
  list(nome = "Barras", dados = L("resistencia_materiais.csv"), valores = list(tipo_grafico = "barras"), series = NULL),
  list(nome = "Linhas", dados = L("ensaio_temperatura.csv"), valores = list(tipo_grafico = "linha_pontos", colunas_y = c("Amostra A", "Amostra B")), series = NULL),
  list(nome = "Sem dados", dados = NULL, valores = list(), series = NULL),
  list(nome = "Com erro", dados = L("ordenacao_amostras_variaveis_ambientais.csv"), valores = list(tipo_grafico = "cca", coluna_grupo = "Local", multi_variaveis = c("Aquila", "Boreus", "Caelum")), series = NULL))
dd <- suppressWarnings(dash_construir(abas_d, list(qualidade = "vetorial", titulo = "Meu <painel>")))
teste("dashboard: monta os gráficos das abas com dados e deixa de fora (com aviso) a aba sem dados e a que dá erro", length(dd$graficos) == 3 && length(dd$avisos) == 2 &&
      any(grepl("Sem dados", dd$avisos)) && any(grepl("Com erro", dd$avisos)) && identical(vapply(dd$graficos, function(g) g$id, ""), c("g1", "g2", "g3")))
teste("dashboard: gráficos vetoriais (SVG) com proporção, tipo e nome", all(vapply(dd$graficos, function(g) g$formato, "") == "svg") && all(vapply(dd$graficos, function(g) g$ar > 0.3 && g$ar < 5, NA)) &&
      identical(vapply(dd$graficos, function(g) g$tipo, ""), c("pca", "barras", "linha_pontos")) && grepl("^<svg", dd$graficos[[1]]$conteudo))
teste("dashboard: PCA entrega % explicada como número-chave, destaques e as linhas do resumo", identical(dd$graficos[[1]]$kpi$rotulo, "PC1 + PC2") && grepl("%$", dd$graficos[[1]]$kpi$valor) &&
      any(grepl("explicam", unlist(dd$graficos[[1]]$frases))) && length(dd$graficos[[1]]$resumo) >= 3)
teste("dashboard: barras e linhas entregam maior valor / variação, com vírgula decimal", any(grepl("maior valor", unlist(dd$graficos[[2]]$frases))) && any(grepl("subiu <b>[0-9]+,[0-9]%</b>", unlist(dd$graficos[[3]]$frases))) &&
      grepl("variação", dd$graficos[[3]]$kpi$rotulo))
d_leve <- suppressWarnings(dash_construir(abas_d[2], list(qualidade = "leve", destaques = FALSE)))
teste("dashboard: qualidade leve vai em PNG e 'destaques desligados' não escreve frases nem número-chave", d_leve$graficos[[1]]$formato == "png" && grepl("^data:image/png;base64,[A-Za-z0-9+/=]+$", d_leve$graficos[[1]]$conteudo) &&
      length(d_leve$graficos[[1]]$frases) == 0 && is.null(d_leve$graficos[[1]]$kpi))
for (tp in list(c("boxplot", "replicatas.csv"), c("mapa_calor", "mapa_de_calor.csv"), c("pizza", "composicao_liga.csv"), c("mapa_mundo", "mapa_mundo_vendas.csv"), c("mapa_brasil", "mapa_brasil_estados.csv"), c("histograma", "replicatas.csv"),
                c("superficie_3d", "superficie_rendimento.csv"), c("mapa_cor", "superficie_rendimento.csv"), c("barras_3d", "barras_3d_residuos.csv"), c("linhas_3d", "espectros_cascata.csv"), c("radar", "radar_materiais.csv"))) {
  r1 <- suppressWarnings(dash_construir(list(list(nome = tp[1], dados = L(tp[2]), valores = list(tipo_grafico = tp[1]), series = NULL)), list(qualidade = "vetorial")))
  teste(paste0("dashboard: ", tp[1], " entra no dashboard com destaque e número-chave"), length(r1$graficos) == 1 && length(r1$graficos[[1]]$frases) >= 1 && !is.null(r1$graficos[[1]]$kpi))
}
h <- dash_html(dd$estado, dd$graficos, "editar")
teste("dashboard: a página HTML não deixa marcadores sem preencher e o título é escapado", !grepl("@@[A-Z]+@@", h) && grepl('data-modo="editar"', h, fixed = TRUE) && grepl("<title>Meu &lt;painel&gt;</title>", h, fixed = TRUE))
mi <- regmatches(h, regexec('<script id="estado" type="application/json">(.*?)</script>', h))[[1]][2]; mg <- regmatches(h, regexec('<script id="graficos" type="application/json">(.*?)</script>', h))[[1]][2]
js_e <- jsonlite::fromJSON(mi, simplifyVector = FALSE); js_g <- jsonlite::fromJSON(mg, simplifyVector = FALSE)
teste("dashboard: o estado e os gráficos vão dentro da página como JSON que volta igual", identical(js_e$titulo, "Meu <painel>") && identical(js_e$formato, "a4h") && length(js_g) == 3 && identical(js_g[[1]]$kpi$rotulo, "PC1 + PC2") && is.list(js_g[[1]]$frases))
h2 <- dash_html(list(titulo = "x</script><b>"), "[]", "pdf")
teste("dashboard: '</script>' vindo de um texto não fecha a página antes da hora", !grepl("x</script><b>", h2, fixed = TRUE) && grepl('data-modo="pdf"', h2, fixed = TRUE))
teste("dashboard: a Barlow vai dentro da página (4 estilos, base64 de uma linha só)", length(gregexpr("@font-face", h, fixed = TRUE)[[1]]) == 4 && !grepl("base64,[A-Za-z0-9+/=]+[\r\n]+[A-Za-z0-9+/=]", .dash_fontes_css()) && !grepl("\n", .dash_b64(file.path(raiz, "fontes", "Barlow", "Barlow-Regular.ttf")), fixed = TRUE))
js_src <- paste(readLines(file.path(.DASH_WWW, "editor.js"), encoding = "UTF-8", warn = FALSE), collapse = "\n")
teste("dashboard: editor.js não usa os marcadores do modelo nem fecha o <script>", !grepl("@@", js_src, fixed = TRUE) && !grepl("</script", js_src, fixed = TRUE) && file.exists(file.path(.DASH_WWW, "editor.css")) && file.exists(file.path(.DASH_WWW, "modelo.html")))
if (nzchar(Sys.which("node"))) teste("dashboard: editor.js tem sintaxe válida (node --check)", system2(Sys.which("node"), c("--check", shQuote(file.path(.DASH_WWW, "editor.js"))), stdout = FALSE, stderr = FALSE) == 0)
teste("dashboard: o botão Dashboard está na faixa de ferramentas", grepl("abrir_dashboard", as.character(ui_faixa()), fixed = TRUE))
if (!is.na(.dash_navegador())) {
  arq_h <- file.path(DASH_DIR, "teste_pdf.html"); arq_p <- file.path(DASH_DIR, "teste_pdf.pdf"); writeLines(dash_html(dd$estado, dd$graficos, "pdf"), arq_h, useBytes = TRUE)
  teste("dashboard: o PDF sai pelo navegador do computador, com uma página por folha da página", dash_gerar_pdf(arq_h, arq_p) && identical(readBin(arq_p, "raw", 4), charToRaw("%PDF")) && file.size(arq_p) > 5000)
} else cat("[PULOU ] dashboard: PDF (nenhum Edge/Chrome achado neste computador)\n")

# ---- Dashboard e gráficos 3D em inglês e espanhol ---------------------------------------------------------------------------
abas_i <- list(list(nome = "Linhas", dados = L("ensaio_temperatura.csv"), valores = list(tipo_grafico = "linha_pontos", colunas_y = c("Amostra A")), series = NULL),
               list(nome = "Superfície", dados = L("superficie_rendimento.csv"), valores = list(tipo_grafico = "superficie_3d"), series = NULL))
d_en <- suppressWarnings(dash_construir(abas_i, list(idioma = "en"))); d_es <- suppressWarnings(dash_construir(abas_i, list(idioma = "es"))); d_pt <- suppressWarnings(dash_construir(abas_i, list(idioma = "pt")))
teste("dashboard em inglês: destaques, rótulos e números no idioma (ponto decimal), título e subtítulo padrão traduzidos; o idioma do motor volta ao português", {
  fr <- unlist(lapply(d_en$graficos, function(g) g$frases))
  any(grepl("rose <b>[0-9]+\\.[0-9]%</b> between", fr)) && any(grepl("The highest value is at", fr)) && grepl("change", d_en$graficos[[1]]$kpi$rotulo) && identical(d_en$estado$titulo, "Monitoring dashboard") &&
    grepl("^updated on [0-9]{2}/[0-9]{2}/[0-9]{4}$", d_en$estado$subtitulo) && identical(d_en$estado$idioma, "en") && identical(getOption("cinabro.idioma", "pt"), "pt") })
teste("dashboard em espanhol: frases, rótulos e título no idioma (vírgula decimal)", {
  fr <- unlist(lapply(d_es$graficos, function(g) g$frases))
  any(grepl("subió <b>[0-9]+,[0-9]%</b> entre", fr)) && any(grepl("El mayor valor está en", fr)) && identical(d_es$estado$titulo, "Panel de seguimiento") && identical(d_es$estado$idioma, "es") })
teste("dashboard em português continua igual (subiu, maior valor, vírgula decimal)", any(grepl("subiu <b>[0-9]+,[0-9]%</b> entre", unlist(lapply(d_pt$graficos, function(g) g$frases)))) && identical(d_pt$estado$titulo, "Painel de acompanhamento"))
teste("dashboard: a página leva o idioma (lang) e o editor traz o dicionário de inglês e espanhol com os mesmos textos", {
  h_en <- dash_html(d_en$estado, d_en$graficos, "editar"); h_es <- dash_html(d_es$estado, d_es$graficos, "editar"); js <- paste(readLines(file.path(.DASH_WWW, "editor.js"), encoding = "UTF-8"), collapse = "\n")
  m <- regmatches(js, regexec("I18N = (\\{.*?\\});\\n", js))[[1]]; di <- if (length(m) == 2) jsonlite::fromJSON(m[2]) else NULL
  grepl('lang="en"', h_en, fixed = TRUE) && grepl('lang="es"', h_es, fixed = TRUE) && !is.null(di) && setequal(names(di$en), names(di$es)) && length(di$en) > 100 && all(nzchar(unlist(di$en))) && identical(di$en[["Exportar PDF"]], "Export PDF") })
teste("3D no app: os campos tri_* e a escolha do tipo chegam ao cfg e o gráfico monta; os quatro tipos estão na lista do app", {
  r3 <- construir_grafico(L("barras_3d_residuos.csv"), list(tipo_grafico = "barras_3d", tri_azimute = 120, tri_elevacao = 40, tri_barras_largura = 0.5, tri_z_titulo = "Resíduos (t)", tri_caixa = "base", calor_esquema = "viridis"), CFG0)
  is.null(r3$erro) && !is.null(r3$g) && r3$cfg$tridimensional$azimute == 120 && r3$cfg$tridimensional$barras_largura == 0.5 && identical(r3$cfg$tridimensional$caixa, "base") && identical(r3$cfg$mapa_calor$esquema_cor, "viridis") &&
    all(c("mapa_cor", "superficie_3d", "barras_3d", "dispersao_3d") %in% unname(.TIPOS)) && all(c("tri_azimute", "tri_elevacao", "tri_z_titulo", "tri_hastes") %in% names(ESPEC_CAMPOS)) })
teste("3D no app: o formato longo e a dispersão com hastes montam; ângulo fora do possível vira aviso claro na tela (não derruba o app)", {
  r4 <- construir_grafico(L("dispersao_3d_doses.csv"), list(tipo_grafico = "dispersao_3d", calor_formato = "longo", tri_hastes = TRUE, tri_ponto_tamanho_pt = 8), CFG0)
  r5 <- construir_grafico(L("superficie_rendimento.csv"), list(tipo_grafico = "superficie_3d", tri_elevacao = 120), CFG0)
  is.null(r4$erro) && !is.null(r4$g) && isTRUE(r4$cfg$tridimensional$hastes) && !is.null(r5$erro) && grepl("elevacao", r5$erro) })
teste("3D no app: mensagens de erro do motor chegam em inglês e em espanhol", {
  e_en <- construir_grafico(L("superficie_rendimento.csv"), list(tipo_grafico = "superficie_3d", tri_elevacao = 120), CFG0, idioma = "en")$erro
  e_es <- construir_grafico(L("barras_3d_residuos.csv"), list(tipo_grafico = "mapa_cor"), CFG0, idioma = "es")$erro
  grepl("must be between 0 and 90 degrees", e_en, fixed = TRUE) && grepl("necesita números en los dos ejes", e_es, fixed = TRUE) && identical(.idioma(), "pt") })
teste("cores suaves, faixas de cor, linhas 3D e radar no app: os campos novos chegam ao cfg e o gráfico monta", {
  r6 <- construir_grafico(L("superficie_rendimento.csv"), list(tipo_grafico = "mapa_cor", calor_niveis_cor = 8, calor_barra_intervalo = 10, calor_barra_casas = 0, tri_suavizar = 4, tri_niveis = 6, tri_niveis_espessura_pt = 0.8), CFG0)
  r7 <- construir_grafico(L("espectros_cascata.csv"), list(tipo_grafico = "linhas_3d", calor_esquema = "azul", tri_linhas_preencher = "branco", tri_linhas_faixas = 5, tri_linhas_cor = "navy", tri_linhas_espessura_pt = 0.6), CFG0)
  r8 <- construir_grafico(L("radar_materiais.csv"), list(tipo_grafico = "radar", radar_aneis = 4, radar_normalizar = TRUE, radar_formato_grade = "circulo", radar_opacidade = 0.4, radar_pontos = FALSE, radar_rotulos_aneis = FALSE, radar_legenda_posicao = "base"), CFG0)
  is.null(r6$erro) && is.null(r7$erro) && is.null(r8$erro) && r6$cfg$mapa_calor$niveis_cor == 8 && r6$cfg$mapa_calor$barra_intervalo == 10 && r6$cfg$tridimensional$suavizar == 4 && r6$cfg$tridimensional$niveis_espessura_pt == 0.8 &&
    identical(r7$cfg$tridimensional$linhas_preencher, "branco") && r7$cfg$tridimensional$linhas_faixas == 5 && isTRUE(r8$cfg$radar$normalizar) && identical(r8$cfg$radar$formato_grade, "circulo") && identical(r8$cfg$radar$legenda_posicao, "base") && identical(attr(r8$g, "cfg")$legenda$posicao, "base") &&
    all(c("linhas_3d", "radar") %in% unname(.TIPOS)) && all(c("calor_niveis_cor", "tri_linhas_preencher", "radar_aneis", "radar_legenda_posicao") %in% names(ESPEC_CAMPOS)) })
teste("radar e linhas 3D no app: erro do motor chega claro, em inglês e espanhol", {
  e_en <- construir_grafico(L("radar_materiais.csv")[, 1:3], list(tipo_grafico = "radar"), CFG0, idioma = "en")$erro
  e_es <- construir_grafico(L("espectros_cascata.csv")[, 1:2], list(tipo_grafico = "linhas_3d"), CFG0, idioma = "es")$erro
  grepl("at least 3 numeric columns", e_en, fixed = TRUE) && grepl("al menos 2 columnas de serie", e_es, fixed = TRUE) })

cat(sprintf("\n==== %d PASSOU / %d FALHOU ====\n", ok, falhas))
if (falhas) quit(status = 1)
