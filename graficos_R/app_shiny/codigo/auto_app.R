# =============================================================================
#  app_shiny/codigo/auto_app.R — a janela do MODO AUTOMÁTICO no app (a lógica está em auto.R)
# =============================================================================
#  Fluxo na tela:  botão "Modo automático" → enviar o Excel → o Cinabro propõe um gráfico por aba → o assistente (conversa) e os cartões
#  ajustam o plano → "Gerar relatório" → abrir o dashboard, baixar o pacote (ZIP) ou abrir os gráficos como abas para editar um por um.
#  registrar_auto() é chamada de dentro do servidor (servidor.R) e usa os mesmos objetos dele (rv, capturar, restaurar_aba, rv_dash...).
# =============================================================================

# um cartão por gráfico do plano
.auto_cartao <- function(g, i, mini = NULL, T = identity) {
  tipos <- unique(c(g$tipo, vapply(g$alternativas, function(a) a$tipo, "")))
  rot <- stats::setNames(tipos, vapply(tipos, function(x) T(.AUTO_TIPOS_NOME[[x]] %||% x), ""))
  div(class = paste("auto-cartao", if (!isTRUE(g$incluir)) "fora"),
      div(class = "auto-cab", checkboxInput(paste0("auto_inc_", i), NULL, value = isTRUE(g$incluir), width = "26px"),
          span(class = "auto-num", i), span(class = "auto-aba", g$tabela)),
      textInput(paste0("auto_tit_", i), NULL, value = g$titulo, width = "100%", placeholder = T("Título do gráfico")),
      div(class = "auto-tipo", selectInput(paste0("auto_tipo_", i), NULL, choices = rot, selected = g$tipo, selectize = FALSE, width = "100%")),
      if (!is.null(mini)) tags$img(class = "auto-mini", src = mini, alt = ""),
      div(class = "auto-porque", g$porque))
}
.auto_bolha <- function(m) div(class = paste("auto-bolha", m$de), m$texto)

registrar_auto <- function(input, output, session, rv, idioma, capturar, restaurar_aba, rv_dash, registrar_log, nome_aba) {
  T <- function(x) tr(x, idioma()); TF <- function(molde, ...) trf(molde, ..., idioma = idioma())
  UIx <- function(x) { .i18n$idioma <- idioma(); on.exit(.i18n$idioma <- "pt"); traduzir_html(x, idioma()) }
  ra <- reactiveValues(plano = NULL, tabelas = NULL, msgs = list(), ver = 0L, mini = NULL, resultado = NULL, saida = NULL, gerando = FALSE)
  obs_i <- new.env(); obs_i$n <- 0L
  bumpar <- function() ra$ver <- ra$ver + 1L; falar <- function(de, texto) ra$msgs <- c(ra$msgs, list(list(de = de, texto = texto)))

  abrir <- function() {
    showModal(UIx(modalDialog(title = T("Modo automático"), size = "l", easyClose = TRUE, footer = modalButton(T("Fechar")), class = "auto-modal", uiOutput("auto_corpo"))))
  }
  observeEvent(input$abrir_auto, abrir())

  # ---- ler os arquivos e montar o plano ----------------------------------------------------------------------------------------------------
  novo_plano <- function(caminhos, nomes) {
    ra$resultado <- NULL; ra$mini <- NULL; ra$msgs <- list()
    lido <- tryCatch(withProgress(message = T("Lendo as planilhas..."), value = 0.4, suppressWarnings(auto_ler(caminhos, nomes))), error = function(e) { falar("assistente", paste0(T("Não consegui ler: "), conditionMessage(e))); NULL })
    if (is.null(lido)) { ra$plano <- NULL; return(invisible()) }
    plano <- tryCatch(auto_plano(lido, list(idioma = idioma(), titulo = T("Relatório de gráficos"), subtitulo = TF("gerado em %s", format(Sys.Date(), if (idioma() == "en") "%m/%d/%Y" else "%d/%m/%Y")))),
                      error = function(e) { falar("assistente", conditionMessage(e)); NULL })
    if (is.null(plano)) { ra$plano <- NULL; return(invisible()) }
    ra$tabelas <- lido$tabelas; ra$plano <- plano
    nm <- length(plano$graficos)
    falar("assistente", TF("Li %d tabela(s) e propus %d gráfico(s), um por aba. Para quem é este relatório? Escolha abaixo ou escreva o que quer mudar (digite \"ajuda\" para ver exemplos).", length(lido$tabelas), nm))
    if (length(lido$ignoradas)) falar("assistente", TF("Ignorei (sem tabela): %s.", paste(lido$ignoradas, collapse = ", ")))
    registrar_log("modo automático: ", length(lido$tabelas), " tabela(s), ", nm, " gráfico(s) propostos")
    # um observador por cartão (criados uma vez; leem o plano atual)
    if (nm > obs_i$n) for (i in (obs_i$n + 1L):nm) local({ ii <- i
      observeEvent(input[[paste0("auto_inc_", ii)]], { if (!is.null(ra$plano) && ii <= length(ra$plano$graficos)) ra$plano$graficos[[ii]]$incluir <- isTRUE(input[[paste0("auto_inc_", ii)]]) }, ignoreInit = TRUE)
      observeEvent(input[[paste0("auto_tit_", ii)]], { if (!is.null(ra$plano) && ii <= length(ra$plano$graficos)) ra$plano$graficos[[ii]]$titulo <- input[[paste0("auto_tit_", ii)]] }, ignoreInit = TRUE)
      observeEvent(input[[paste0("auto_tipo_", ii)]], {
        if (is.null(ra$plano) || ii > length(ra$plano$graficos)) return(); tp <- input[[paste0("auto_tipo_", ii)]]
        if (!is.null(tp) && !identical(tp, ra$plano$graficos[[ii]]$tipo)) { r <- auto_trocar_tipo(ra$plano, ii, tp, idioma()); ra$plano <- r$plano; ra$mini <- NULL; bumpar() }
      }, ignoreInit = TRUE) })
    obs_i$n <- max(obs_i$n, nm); bumpar()
  }
  observeEvent(input$auto_arq, { f <- input$auto_arq; if (!is.null(f)) novo_plano(f$datapath, f$name) })
  observeEvent(input$auto_exemplo, { arq <- file.path(raiz, "dados", "exemplo_relatorio_automatico.xlsx"); if (file.exists(arq)) novo_plano(arq, basename(arq)) else showNotification(T("O exemplo não está instalado."), type = "warning") })
  observeEvent(input$auto_reiniciar, { ra$plano <- NULL; ra$resultado <- NULL; ra$msgs <- list(); ra$mini <- NULL; bumpar() })

  # ---- assistente ------------------------------------------------------------------------------------------------------------------------------------
  comandar <- function(txt) {
    if (is.null(ra$plano) || !nzchar(trimws(txt))) return(invisible())
    falar("voce", txt); r <- auto_comando(ra$plano, txt, idioma())
    if (r$mudou) { ra$plano <- r$plano; ra$mini <- NULL; ra$resultado <- NULL }
    falar("assistente", r$resposta); bumpar()
  }
  observeEvent(input$auto_msg_enviar, { comandar(input$auto_msg_enviar$txt %||% ""); updateTextInput(session, "auto_msg", value = "") })          # o texto vem do navegador na hora (sem esperar o campo "assentar")
  observeEvent(input$auto_chip, { comandar(input$auto_chip$cmd) })
  observeEvent(input$auto_titulo, { if (!is.null(ra$plano)) ra$plano$titulo <- input$auto_titulo }, ignoreInit = TRUE)
  observeEvent(input$auto_subtitulo, { if (!is.null(ra$plano)) ra$plano$subtitulo <- input$auto_subtitulo }, ignoreInit = TRUE)
  observeEvent(input$auto_miniaturas, {
    req(ra$plano); sel <- which(vapply(ra$plano$graficos, function(g) isTRUE(g$incluir), NA)); ab <- auto_abas(ra$plano, ra$tabelas); mini <- list()
    withProgress(message = T("Desenhando as miniaturas..."), value = 0, {
      for (k in seq_along(ab)) { incProgress(1 / length(ab), detail = ab[[k]]$nome)
        r <- tryCatch(construir_grafico(ab[[k]]$dados, montar_variaveis(ab[[k]]$valores, CFG0, ab[[k]]$series), CFG0, preview = TRUE, idioma = idioma()), error = function(e) list(erro = 1))
        if (!is.null(r$erro)) next
        p <- tryCatch(desenhar_previa(r$g, r$cfg, dpi = 55), error = function(e) NULL)
        if (!is.null(p)) { mini[[sel[k]]] <- paste0("data:image/png;base64,", jsonlite::base64_enc(readBin(p$arquivo, "raw", file.size(p$arquivo)))); unlink(p$arquivo) } }
    })
    ra$mini <- mini; bumpar()
  })

  # ---- gerar ------------------------------------------------------------------------------------------------------------------------------------------
  observeEvent(input$auto_gerar, {
    req(ra$plano, ra$tabelas)
    if (!any(vapply(ra$plano$graficos, function(g) isTRUE(g$incluir), NA))) return(showNotification(T("Marque pelo menos um gráfico."), type = "warning"))
    ra$plano$idioma <- idioma()
    saida <- file.path(tempdir(), paste0("auto_", format(Sys.time(), "%H%M%S")))
    t0 <- Sys.time()
    r <- tryCatch(withProgress(message = T("Gerando o relatório..."), value = 0, auto_gerar(ra$plano, ra$tabelas, saida, progresso = function(i, n, nome) setProgress(value = (i - 1) / n, detail = nome), pdf = TRUE)),
                  error = function(e) { showNotification(conditionMessage(e), type = "error", duration = 15); NULL })
    if (is.null(r)) return()
    ra$resultado <- r; ra$saida <- saida
    if (!is.null(r$dashboard)) {                                                       # o editor do dashboard também fica pronto (botão "Abrir o dashboard" e o PDF pelo editor)
      unlink(rv_dash$arquivos); rv_dash$id <- r$dashboard$id; rv_dash$graficos <- r$dashboard$graficos
      arq <- file.path(DASH_DIR, paste0("dash_", r$dashboard$id, ".html")); rv_dash$arquivos <- arq
      writeLines(dash_html(r$dashboard$estado, r$dashboard$graficos, "editar"), arq, useBytes = TRUE)
    }
    registrar_log("modo automático: relatório com ", r$graficos_ok, "/", r$graficos_total, " gráficos em ", sprintf("%.1f", as.numeric(difftime(Sys.time(), t0, units = "secs"))), " s")
    bumpar()
  })
  observeEvent(input$auto_dash_abrir, { req(ra$resultado$dashboard); removeModal(); session$sendCustomMessage("dash_abrir", list(url = paste0("painel/dash_", ra$resultado$dashboard$id, ".html"))) })
  observeEvent(input$auto_voltar, { ra$resultado <- NULL; bumpar() })
  output$auto_zip <- downloadHandler(
    filename = function() paste0("Relatorio_Cinabro_", format(Sys.Date(), "%Y%m%d"), ".zip"),
    content = function(file) {
      req(ra$saida); old <- setwd(dirname(ra$saida)); on.exit(setwd(old))
      if (requireNamespace("zip", quietly = TRUE)) zip::zipr(file, basename(ra$saida)) else utils::zip(file, basename(ra$saida), flags = "-r9Xq")
    })
  observeEvent(input$auto_abas, {                                                      # os gráficos do relatório viram abas do Cinabro (cada um editável por inteiro)
    req(ra$plano, ra$tabelas); ab <- auto_abas(ra$plano, ra$tabelas); if (!length(ab)) return()
    cur <- rv$aba; rv$abas[[cur]]$snap <- capturar()
    for (a in ab) rv$abas[[length(rv$abas) + 1]] <- list(nome = a$nome, snap = list(valores = a$valores, series = a$series, dados = a$dados, nome_dados = paste0(a$nome, ".csv"), cong = character(0), img = list()))
    rv$aba <- length(rv$abas) - length(ab) + 1L; restaurar_aba(rv$abas[[rv$aba]]$snap); removeModal()
    showNotification(TF("%d gráfico(s) abriram como abas: edite cada um à vontade e use o botão Dashboard para reunir de novo.", length(ab)), type = "message", duration = 10)
  })

  # ---- a tela ------------------------------------------------------------------------------------------------------------------------------------------
  output$auto_corpo <- renderUI({
    ra$ver; plano <- isolate(ra$plano)
    UIx(if (is.null(plano)) div(class = "auto-inicio",
      tags$p(class = "auto-lead", "Envie um Excel com os seus dados (uma tabela por aba) e o Cinabro propõe os gráficos, monta o relatório numa página e deixa tudo pronto para editar."),
      div(class = "auto-drop", icon_auto("upload"), fileInput("auto_arq", NULL, multiple = TRUE, accept = c(".xlsx", ".xlsm", ".xls", ".csv"), buttonLabel = "Escolher o Excel...", placeholder = "ou arraste o arquivo para cá", width = "100%")),
      div(class = "auto-passos", div(span("1"), "Envie o arquivo"), div(span("2"), "Converse com o assistente (ou aceite a proposta)"), div(span("3"), "Gere o relatório e abra, baixe ou edite")),
      actionLink("auto_exemplo", "Ver com a planilha de exemplo"),
      tags$p(class = "ajuda", "Seus dados ficam neste computador: o assistente roda aqui, sem internet. Cada aba deve ter uma tabela com o cabeçalho na primeira linha da tabela (títulos acima dela são ignorados)."),
      if (length(isolate(ra$msgs))) div(class = "auto-msgs", lapply(isolate(ra$msgs), .auto_bolha)))
    else if (!is.null(isolate(ra$resultado))) {
      r <- isolate(ra$resultado)
      div(class = "auto-pronto",
        tags$h3(TF("Pronto: %d de %d gráfico(s)", r$graficos_ok, r$graficos_total)),
        div(class = "auto-botoes",
            if (!is.null(r$dashboard)) actionButton("auto_dash_abrir", "Abrir o dashboard", class = "btn-verde auto-grande"),
            downloadButton("auto_zip", "Baixar o pacote (ZIP)", class = "btn-default auto-grande", icon = NULL),
            actionButton("auto_abas", "Editar os gráficos um por um", class = "btn-default auto-grande")),
        tags$p(class = "ajuda", "O pacote traz: dashboard (HTML e PDF), uma imagem PNG por gráfico, os projetos .cinabro (abrem aqui com os dados dentro), os dados e o plano.json."),
        if (length(r$erros)) div(class = "auto-aviso", tags$b("Não saíram:"), tags$ul(lapply(r$erros, tags$li))),
        if (length(r$avisos)) div(class = "auto-aviso suave", tags$b("Avisos:"), tags$ul(lapply(utils::head(r$avisos, 8), tags$li))),
        div(class = "auto-rodape", actionLink("auto_voltar", "Voltar e ajustar o plano"), " · ", actionLink("auto_reiniciar", "Começar com outro arquivo")))
    } else {
      pq <- auto_perguntas(idioma())
      div(class = "auto-grade",
        div(class = "auto-esq",
            div(class = "auto-titulos", textInput("auto_titulo", "Título do relatório", value = plano$titulo, width = "100%"), textInput("auto_subtitulo", "Subtítulo", value = plano$subtitulo, width = "100%")),
            div(class = "auto-cartoes", lapply(seq_along(plano$graficos), function(i) .auto_cartao(plano$graficos[[i]], i, isolate(ra$mini)[[i]], T))),
            div(class = "auto-acoes", actionButton("auto_miniaturas", "Ver miniaturas", class = "btn-default"), actionButton("abrir_agente_plano", "\U0001F406 Perguntar à Tarcila", class = "btn-default"), actionLink("auto_reiniciar", "Outro arquivo"))),
        div(class = "auto-dir",
            div(class = "auto-chat", id = "auto-chat", lapply(isolate(ra$msgs), .auto_bolha)),
            div(class = "auto-chips", lapply(pq, function(q) div(class = "auto-grupo-chip", span(q$pergunta), lapply(q$opcoes, function(o)
              tags$button(type = "button", class = "auto-chip", onclick = sprintf("Shiny.setInputValue('auto_chip', {cmd: %s, t: Date.now()}, {priority: 'event'})", jsonlite::toJSON(o$comando, auto_unbox = TRUE)), o$rotulo))))),
            div(class = "auto-entrada", textInput("auto_msg", NULL, placeholder = "Escreva o que quer mudar: só barras, tire a aba 3, paleta viridis...", width = "100%"), tags$button(type = "button", id = "auto_enviar", class = "btn btn-default", onclick = "var c = document.getElementById('auto_msg'); Shiny.setInputValue('auto_msg_enviar', {txt: c.value, t: Date.now()}, {priority: 'event'}); c.value = '';", "Enviar")),
            actionButton("auto_gerar", "Gerar relatório", class = "btn-verde auto-grande")))
    })
  })
  invisible(list(abrir = abrir, plano = function() ra$plano,
                 aplicar = function(txt) { r <- auto_comando(ra$plano, txt, idioma()); if (r$mudou) { ra$plano <- r$plano; ra$mini <- NULL; ra$resultado <- NULL }; falar("assistente", r$resposta); bumpar(); r$resposta }))
}
icon_auto <- function(x) span(class = "auto-ico", switch(x, upload = "\u21E7", x))
