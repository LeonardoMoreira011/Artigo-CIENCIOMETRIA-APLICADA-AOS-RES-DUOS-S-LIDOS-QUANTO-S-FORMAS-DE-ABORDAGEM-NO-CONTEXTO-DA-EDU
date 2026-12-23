# =============================================================================
#  app_shiny/codigo/agente_app.R — a janela do ESPECIALISTA (Copilot) no app (a lógica está em agente.R)
# =============================================================================
#  Fluxo na tela:  botão "Copilot" → escrever a pergunta → "Preparar a pergunta" → copiar e colar no Copilot da empresa →
#  colar a resposta de volta → "Ler a resposta" → conferir as ações (cada uma validada) → "Aplicar as marcadas".
#  registrar_agente() é chamada de dentro do servidor (servidor.R). ctx_plano vem de registrar_auto (o relatório automático).
# =============================================================================

registrar_agente <- function(input, output, session, rv, idioma, valores, ctx_plano = NULL) {
  T <- function(x) tr(x, idioma()); TF <- function(molde, ...) trf(molde, ..., idioma = idioma())
  UIx <- function(x) { .i18n$idioma <- idioma(); on.exit(.i18n$idioma <- "pt"); traduzir_html(x, idioma()) }
  ag <- reactiveValues(prompt = NULL, leitura = NULL, ver = 0L, ctx = "grafico", pergunta = "")

  abrir <- function(ctx) {
    ag$ctx <- ctx; ag$prompt <- NULL; ag$leitura <- NULL; ag$ver <- ag$ver + 1L
    showModal(UIx(modalDialog(title = T("Tarcila, a especialista do Cinabro (Copilot)"), size = "l", easyClose = TRUE, footer = modalButton(T("Fechar")), uiOutput("ag_corpo"))))
  }
  observeEvent(input$abrir_agente, abrir("grafico"))
  observeEvent(input$abrir_agente_plano, abrir("plano"))

  observeEvent(input$ag_preparar, {
    p <- trimws(input$ag_pergunta %||% ""); if (!nzchar(p)) return(showNotification(T("Escreva a pergunta primeiro."), type = "warning"))
    ctx <- ag$ctx; plano <- if (identical(ctx, "plano") && !is.null(ctx_plano)) ctx_plano$plano() else NULL; if (is.null(plano)) ctx <- "grafico"
    dados <- if (identical(ctx, "plano") && !is.null(plano)) NULL else rv$dados
    r <- agente_prompt(p, idioma(), ctx, dados, tryCatch(isolate(valores()), error = function(e) list()), tryCatch(isolate(valores())$tipo_grafico, error = function(e) NULL), plano, input$ag_nivel %||% "resumo")
    ag$prompt <- r; ag$leitura <- NULL; ag$pergunta <- p; ag$ver <- ag$ver + 1L
    registrar_log("especialista: pergunta preparada (", r$n_caracteres, " caracteres; nível ", r$nivel, ")")
  })
  observeEvent(input$ag_ler, {
    txt <- input$ag_resposta %||% ""; if (!nzchar(trimws(txt))) return(showNotification(T("Cole a resposta do Copilot primeiro."), type = "warning"))
    l <- agente_ler_resposta(txt); cols <- if (!is.null(rv$dados)) names(rv$dados) else NULL
    l$validas <- agente_validar(l$acoes, cols)
    ag$leitura <- l; ag$ver <- ag$ver + 1L
  })
  observeEvent(input$ag_aplicar, {
    l <- ag$leitura; req(l); n_ok <- 0L; n_falha <- 0L; cols <- if (!is.null(rv$dados)) names(rv$dados) else NULL
    for (i in seq_along(l$validas)) {
      a <- l$validas[[i]]; if (!isTRUE(a$ok) || !isTRUE(input[[paste0("ag_ok_", i)]])) next
      feito <- tryCatch({
        if (a$tipo %in% c("campo", "tipo_grafico")) atualizar_campo(session, ESPEC_CAMPOS[[a$id]], a$valor, CFG0, cols)
        else if (a$tipo == "paleta") { atualizar_campo(session, ESPEC_CAMPOS[["cores_paleta"]], if (a$valor %in% unlist(.PALETAS_GRUPOS)) a$valor else "cinabro", CFG0); atualizar_campo(session, ESPEC_CAMPOS[["calor_esquema"]], a$valor, CFG0) }
        else if (a$tipo == "comando" && !is.null(ctx_plano) && !is.null(ctx_plano$plano())) ctx_plano$aplicar(a$valor)
        else stop("sem relatório automático aberto")
        TRUE }, error = function(e) FALSE)
      if (feito) n_ok <- n_ok + 1L else n_falha <- n_falha + 1L
    }
    registrar_log("especialista: ", n_ok, " ação(ões) aplicada(s), ", n_falha, " falha(s)")
    showNotification(if (n_ok) TF("%d ajuste(s) aplicado(s). Se não gostou, o botão Restaurar tudo (topo) volta ao padrão.", n_ok) else T("Nada foi aplicado."), type = if (n_ok) "message" else "warning", duration = 8)
    if (n_ok) { removeModal(); if (identical(ag$ctx, "plano") && !is.null(ctx_plano)) ctx_plano$abrir() }    # volta para o relatório, já com o pedido aplicado
  })
  output$ag_base <- downloadHandler(filename = function() "Base_de_conhecimento_Cinabro.md", content = function(file) writeLines(agente_base_completa(), file, useBytes = TRUE))

  output$ag_corpo <- renderUI({
    ag$ver; ctx <- isolate(ag$ctx); pr <- isolate(ag$prompt); le <- isolate(ag$leitura)
    tem_plano <- !is.null(ctx_plano) && !is.null(ctx_plano$plano())
    UIx(div(class = "ag-corpo",
      div(class = "ag-apresenta", tags$img(src = "tarcila.png", alt = "Tarcila, a onça do Cinabro", class = "ag-avatar"),
      tags$p(class = "ag-lead", "Oi, eu sou a Tarcila, a especialista do Cinabro! Eu preparo a pergunta com tudo o que sei da plataforma; você cola no Copilot da sua empresa e traz a resposta de volta. Eu confiro cada sugestão antes de aplicar, e nada muda sem o seu OK.")),
      div(class = "ag-passo", span("1"), "Pergunte"),
      textAreaInput("ag_pergunta", NULL, value = isolate(ag$pergunta), rows = 3, width = "100%", placeholder = "Ex.: quero mudar a cor das barras de erro e deixar a linha mais grossa  ·  qual paleta é boa para daltônicos?  ·  como deixo o relatório só para a liderança?"),
      div(class = "ag-opcoes",
          radioButtons("ag_nivel", "O que enviar junto", choices = c("Só a pergunta e a base do Cinabro" = "nenhum", "Também a estrutura e o resumo dos dados: nomes das colunas, mínimo, máximo, média e alguns valores de texto (recomendado)" = "resumo", "Também as 20 primeiras linhas" = "amostra"), selected = isolate(input$ag_nivel) %||% "resumo"),
          if (tem_plano) div(class = "ag-ctx", checkboxInput("ag_plano_chk", "Falar do relatório automático aberto", value = identical(ctx, "plano")))),
      actionButton("ag_preparar", "Preparar a pergunta", class = "btn-verde"),
      if (!is.null(pr)) div(class = "ag-pronta",
        div(class = "ag-passo", span("2"), "Copie e cole no Copilot"),
        tags$textarea(id = "ag_texto_pronto", class = "form-control", rows = 6, readonly = NA, pr$texto),
        div(class = "ag-copiar", tags$button(type = "button", class = "btn btn-default", onclick = "copiarAgente()", "Copiar para o Copilot"), span(class = "ag-info", TF("%d caracteres", pr$n_caracteres)),
            if (length(pr$cortado)) span(class = "ag-aviso", TF("(para caber, reduzi: %s)", paste(pr$cortado, collapse = ", ")))),
        tags$p(class = "ajuda", "Abra o Copilot que a sua empresa permite (Edge, Teams ou o aplicativo Microsoft 365), cole e envie. Os dados vão só para o Copilot, que mantém tudo privado dentro da sua conta; o Cinabro não recebe nada de volta além do texto que você colar abaixo."),
        div(class = "ag-passo", span("3"), "Traga a resposta"),
        textAreaInput("ag_resposta", NULL, rows = 5, width = "100%", placeholder = "Cole aqui a resposta do Copilot (com o bloco ```json ... ```)."),
        actionButton("ag_ler", "Ler a resposta", class = "btn-verde")),
      if (!is.null(le)) div(class = "ag-leitura",
        if (nzchar(le$resposta)) div(class = "ag-resposta", le$resposta),
        if (!is.null(le$erro)) div(class = "auto-aviso suave", le$erro),
        if (length(le$validas)) div(tags$b("Ações sugeridas"), tags$ul(class = "ag-acoes", lapply(seq_along(le$validas), function(i) { a <- le$validas[[i]]
          tags$li(class = if (a$ok) "ok" else "falha", if (a$ok) checkboxInput(paste0("ag_ok_", i), a$descricao, value = TRUE) else tagList(span(class = "ag-x", "\u2716"), span(a$descricao), span(class = "ag-motivo", paste0(" — ", a$motivo)))) })),
          if (any(vapply(le$validas, function(a) isTRUE(a$ok), NA))) actionButton("ag_aplicar", "Aplicar as marcadas", class = "btn-verde auto-grande")),
        if (!length(le$validas) && is.null(le$erro)) tags$p(class = "ajuda", "O Copilot não sugeriu nenhuma mudança: é só uma explicação.")),
      div(class = "ag-rodape", downloadLink("ag_base", "Baixar a base de conhecimento do Cinabro (.md)"), " · para a TI colocar no Copilot Studio ou anexar ao Copilot")))
  })
  observeEvent(input$ag_plano_chk, { if (!is.null(input$ag_plano_chk)) ag$ctx <- if (isTRUE(input$ag_plano_chk)) "plano" else "grafico" }, ignoreInit = TRUE)
}
