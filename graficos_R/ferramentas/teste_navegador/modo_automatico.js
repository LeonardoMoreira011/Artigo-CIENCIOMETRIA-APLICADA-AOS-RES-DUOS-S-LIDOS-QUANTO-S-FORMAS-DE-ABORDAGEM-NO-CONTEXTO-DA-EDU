// Teste no navegador (Playwright) do MODO AUTOMÁTICO. Rode com o app aberto: node modo_automatico.js <pasta para as imagens>
// Percurso: botão do topo → planilha de exemplo → cartões e assistente (tire a aba, título, liderança, completo, trocar tipo) → miniaturas → gerar → baixar o ZIP → abrir o dashboard.
const { chromium } = require('playwright');
const OUT = process.argv[2];
(async () => {
  const b = await chromium.launch({ args: ['--no-sandbox'] });
  const ctx = await b.newContext({ viewport: { width: 1500, height: 950 }, deviceScaleFactor: 1.5, acceptDownloads: true });
  const p = await ctx.newPage(); let falhas = 0;
  const ok = (n, c, x) => { console.log((c ? 'OK   ' : 'FALHA') + ' ' + n + (x !== undefined ? '  [' + x + ']' : '')); if (!c) falhas++; };
  p.on('pageerror', e => { console.log('PAGEERROR', e.message); falhas++; });
  const idle = async () => { await p.waitForTimeout(500); await p.waitForFunction(() => !document.documentElement.classList.contains('shiny-busy'), null, { timeout: 180000 }); await p.waitForTimeout(700); };
  await p.goto(process.env.CINABRO_URL || 'http://127.0.0.1:8421/'); await p.waitForSelector('#abrir_auto', { timeout: 60000 }); await p.waitForTimeout(1500);
  await p.waitForSelector('#retomar_nao', { timeout: 3000 }).then(() => p.click('#retomar_nao')).catch(() => {});
  await p.waitForSelector('#retomar_nao', { timeout: 3000 }).then(() => p.click('#retomar_nao')).catch(() => {}); await p.getByRole('button', { name: 'Entendi' }).click({ timeout: 4000 }).catch(() => {}); await p.waitForTimeout(800);
  ok('o botão Modo automático está na barra do topo', await p.isVisible('#abrir_auto'));
  await p.click('#abrir_auto'); await p.waitForSelector('#auto_exemplo', { timeout: 20000 }); await p.waitForTimeout(600);
  await p.screenshot({ path: OUT + '/1_inicio.png' });
  await p.click('#auto_exemplo'); await p.waitForSelector('.auto-cartao', { timeout: 90000 }); await idle();
  const n = await p.$$eval('.auto-cartao', e => e.length); ok('o exemplo vira cartões, um por aba com tabela (10)', n === 10, n);
  ok('o assistente se apresenta', (await p.textContent('#auto-chat')).includes('propus'));
  await p.screenshot({ path: OUT + '/2_plano.png' });
  // conversa
  await p.fill('#auto_msg', 'tire a aba 3'); await p.keyboard.press('Enter'); await idle(); await p.waitForTimeout(500);
  ok('"tire a aba 3" desmarca o cartão 3', !(await p.$eval('#auto_inc_3', e => e.checked)), (await p.textContent('#auto-chat')).slice(-60));
  await p.fill('#auto_msg', 'paleta viridis'); await p.click('#auto_enviar'); await idle();
  await p.fill('#auto_msg', 'título: Relatório de teste'); await p.click('#auto_enviar'); await idle();
  ok('o título do relatório acompanha o pedido', (await p.inputValue('#auto_titulo')) === 'Relatório de teste', await p.inputValue('#auto_titulo'));
  await p.click('.auto-chip:has-text("Liderança")'); await idle();
  const marc = await p.$$eval('.auto-cartao:not(.fora)', e => e.length); ok('o atalho "Liderança" deixa só o essencial (≤ 6)', marc <= 6 && marc >= 1, marc);
  await p.fill('#auto_msg', 'completo'); await p.click('#auto_enviar'); await idle();
  await p.selectOption('#auto_tipo_2', 'pizza').catch(() => {}); await idle();
  await p.click('#auto_miniaturas'); await p.waitForSelector('.auto-mini', { timeout: 120000 }); await idle();
  ok('as miniaturas aparecem', (await p.$$('.auto-mini')).length >= 5);
  await p.screenshot({ path: OUT + '/3_miniaturas.png' });
  // gerar
  await p.click('#auto_gerar'); await p.waitForSelector('#auto_zip', { timeout: 240000 }); await idle();
  const tit = await p.textContent('.auto-pronto h3'); ok('relatório gerado', /Pronto: \d+ de \d+/.test(tit), tit);
  await p.screenshot({ path: OUT + '/4_pronto.png' });
  const [dl] = await Promise.all([p.waitForEvent('download', { timeout: 60000 }), p.click('#auto_zip')]);
  const caminho = OUT + '/relatorio.zip'; await dl.saveAs(caminho); const fs = require('fs'); ok('o ZIP baixa e não é vazio', fs.statSync(caminho).size > 20000, fs.statSync(caminho).size);
  await p.click('#auto_dash_abrir'); await p.waitForTimeout(6000);
  await p.screenshot({ path: OUT + '/5_dashboard.png' });
  ok('o editor do dashboard abriu (iframe/página do relatório)', (await p.$$('iframe')).length >= 1 || (await p.content()).includes('painel/dash_'));
  await b.close(); console.log(falhas ? '\n' + falhas + ' FALHA(S)' : '\nTudo certo.'); process.exit(falhas ? 1 : 0);
})();
