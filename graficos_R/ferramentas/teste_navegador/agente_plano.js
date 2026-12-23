// Teste no navegador (Playwright) da TARCILA no contexto do modo automático + download da base + ação de tipo de gráfico.
// Rode com o app aberto: node agente_plano.js <pasta para as imagens>
const { chromium } = require('playwright'); const fs = require('fs');
const OUT = process.argv[2] || require('os').tmpdir();
(async () => {
  const b = await chromium.launch({ args: ['--no-sandbox'] });
  const ctx = await b.newContext({ viewport: { width: 1500, height: 950 }, deviceScaleFactor: 1, acceptDownloads: true });
  const p = await ctx.newPage(); let falhas = 0;
  const ok = (n, c, x) => { console.log((c ? 'OK   ' : 'FALHA') + ' ' + n + (x !== undefined ? '  [' + x + ']' : '')); if (!c) falhas++; };
  p.on('pageerror', e => { console.log('PAGEERROR', e.message); falhas++; });
  const idle = async () => { await p.waitForTimeout(500); await p.waitForFunction(() => !document.documentElement.classList.contains('shiny-busy'), null, { timeout: 180000 }); await p.waitForTimeout(700); };
  await p.goto(process.env.CINABRO_URL || 'http://127.0.0.1:8421/'); await p.waitForSelector('#abrir_auto', { timeout: 60000 }); await p.waitForTimeout(1500);
  await p.waitForSelector('#retomar_nao', { timeout: 3000 }).then(() => p.click('#retomar_nao')).catch(() => {}); await p.getByRole('button', { name: 'Entendi' }).click({ timeout: 4000 }).catch(() => {}); await p.waitForTimeout(600);
  // 1) relatório automático aberto → "Perguntar à Tarcila" → comando do Copilot muda o relatório e a tela volta
  await p.click('#abrir_auto'); await p.waitForSelector('#auto_exemplo'); await p.click('#auto_exemplo'); await p.waitForSelector('.auto-cartao', { timeout: 90000 }); await idle();
  await p.click('#abrir_agente_plano'); await p.waitForSelector('#ag_pergunta'); await p.waitForTimeout(500);
  await p.fill('#ag_pergunta', 'deixe só as abas 1 e 2 e use a paleta magma'); await p.click('#ag_preparar'); await p.waitForSelector('#ag_texto_pronto'); await idle();
  const t1 = await p.inputValue('#ag_texto_pronto');
  ok('a pergunta do relatório traz as abas do plano e o formato "comando"', t1.includes('RELATÓRIO AUTOMÁTICO') && t1.includes('"tipo":"comando"') && t1.length <= 7600, t1.length);
  ok('no relatório os dados das tabelas não vão (só o plano)', t1.includes('DADOS: (não enviados)') || !t1.includes('AMOSTRA'));
  const resp = '```json\n{\n "resposta": "Oi, eu sou a Tarcila! Deixei as abas 1 e 2.",\n "acoes": [\n  {"tipo":"comando","texto":"só linha_pontos"},\n  {"tipo":"comando","texto":"paleta magma"}\n ]\n}\n```';
  await p.fill('#ag_resposta', resp); await p.click('#ag_ler'); await p.waitForSelector('.ag-acoes'); await idle();
  ok('lê o JSON em várias linhas e mostra 2 ações válidas', (await p.$$('.ag-acoes li.ok')).length === 2);
  await p.click('#ag_aplicar'); await p.waitForSelector('.auto-cartao', { timeout: 30000 }); await idle(); await p.waitForTimeout(1000);
  ok('depois de aplicar, volta para o relatório automático', await p.isVisible('.auto-cartao'));
  const msgs = await p.textContent('#auto-chat'); ok('o assistente do relatório respondeu ao pedido aplicado', /linha|paleta|magma/i.test(msgs), msgs.slice(-90));
  await p.click('.modal-footer button:has-text("Fechar")'); await p.waitForTimeout(800);
  // 2) botão do topo = contexto do gráfico (mesmo com relatório aberto antes); tipo de gráfico aplicado; baixar a base
  await p.selectOption('#exemplo', 'ensaio_temperatura.csv').catch(() => {}); await p.waitForFunction(() => document.querySelector('#previa img'), null, { timeout: 90000 }); await idle();
  await p.click('#abrir_agente'); await p.waitForSelector('#ag_pergunta'); await p.waitForTimeout(500);
  ok('o botão do topo abre no contexto do gráfico (checkbox do relatório desmarcado)', !(await p.$eval('#ag_plano_chk', e => e.checked)));
  await p.fill('#ag_pergunta', 'mude para barras'); await p.click('#ag_preparar'); await p.waitForSelector('#ag_texto_pronto'); await idle();
  await p.fill('#ag_resposta', '{"resposta":"Pronto.","acoes":[{"tipo":"tipo_grafico","valor":"barras"}]}'); await p.click('#ag_ler'); await p.waitForSelector('.ag-acoes'); await idle();
  await p.click('#ag_aplicar'); await idle(); await p.waitForTimeout(1500); await idle();
  ok('aplicou o tipo de gráfico = barras', (await p.inputValue('#tipo_grafico')) === 'barras', await p.inputValue('#tipo_grafico'));
  await p.click('#abrir_agente'); await p.waitForSelector('#ag_base');
  const [dl] = await Promise.all([p.waitForEvent('download', { timeout: 60000 }), p.click('#ag_base')]);
  const f = OUT + '/base.md'; await dl.saveAs(f); const txt = fs.readFileSync(f, 'utf8');
  ok('o download da base de conhecimento traz campos, paletas e a Tarcila', txt.length > 100000 && txt.includes('tri_azimute') && txt.includes('Tarcila'), txt.length);
  await b.close(); console.log(falhas ? '\n' + falhas + ' FALHA(S)' : '\nTudo certo.'); process.exit(falhas ? 1 : 0);
})();
