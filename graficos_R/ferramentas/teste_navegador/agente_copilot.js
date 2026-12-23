// Teste no navegador (Playwright) do ESPECIALISTA (Copilot). Rode com o app aberto: node agente_copilot.js <pasta para as imagens>
// Percurso: exemplo carregado → botão Copilot → pergunta → "Preparar" (a pergunta cabe no chat) → resposta simulada do Copilot (ações válidas e inválidas) → conferir → aplicar → os campos mudaram.
const { chromium } = require('playwright');
const OUT = process.argv[2] || require('os').tmpdir();
(async () => {
  const b = await chromium.launch({ args: ['--no-sandbox'] });
  const ctx = await b.newContext({ viewport: { width: 1500, height: 950 }, deviceScaleFactor: 1.5, permissions: ['clipboard-read', 'clipboard-write'] });
  const p = await ctx.newPage(); let falhas = 0;
  const ok = (n, c, x) => { console.log((c ? 'OK   ' : 'FALHA') + ' ' + n + (x !== undefined ? '  [' + x + ']' : '')); if (!c) falhas++; };
  p.on('pageerror', e => { console.log('PAGEERROR', e.message); falhas++; });
  const idle = async () => { await p.waitForTimeout(500); await p.waitForFunction(() => !document.documentElement.classList.contains('shiny-busy'), null, { timeout: 120000 }); await p.waitForTimeout(700); };
  await p.goto(process.env.CINABRO_URL || 'http://127.0.0.1:8421/'); await p.waitForSelector('#abrir_agente', { timeout: 60000 }); await p.waitForTimeout(1500);
  await p.waitForSelector('#retomar_nao', { timeout: 3000 }).then(() => p.click('#retomar_nao')).catch(() => {}); await p.getByRole('button', { name: 'Entendi' }).click({ timeout: 4000 }).catch(() => {}); await p.waitForTimeout(600);
  await p.selectOption('#exemplo', 'ensaio_temperatura.csv'); await p.waitForFunction(() => document.querySelector('#previa img')); await idle();
  ok('o botão Copilot está na barra do topo', await p.isVisible('#abrir_agente'));
  await p.click('#abrir_agente'); await p.waitForSelector('#ag_pergunta', { timeout: 20000 }); await p.waitForTimeout(500);
  await p.fill('#ag_pergunta', 'quero deixar a linha mais grossa, mudar a cor das barras de erro e usar uma paleta boa para daltônicos');
  await p.click('#ag_preparar'); await p.waitForSelector('#ag_texto_pronto', { timeout: 30000 }); await idle();
  const texto = await p.inputValue('#ag_texto_pronto');
  ok('a pergunta preparada cabe no chat (≤ 7.600) e traz base, campos, dados e a pergunta', texto.length <= 7600 && texto.includes('CINABRO:') && texto.includes('erro_cor') && texto.includes('Amostra A') && texto.includes('PERGUNTA DO USUÁRIO'), texto.length);
  await p.screenshot({ path: OUT + '/1_pergunta.png' });
  await p.click('text=Copiar para o Copilot'); await p.waitForTimeout(600);
  const clip = await p.evaluate(() => navigator.clipboard.readText()).catch(() => '');
  ok('o botão copia a pergunta para a área de transferência', clip === texto, clip.length);
  const resposta = 'Claro! Aqui vai:\n```json\n{"resposta": "Deixei a linha mais grossa, as barras de erro em azul-petróleo e a paleta cividis, que funciona bem para daltonismo.", "acoes": [' +
    '{"tipo":"campo","id":"linha_espessura_pt","valor":3},{"tipo":"campo","id":"erro_cor","valor":"#2F6670"},{"tipo":"paleta","valor":"cividis"},' +
    '{"tipo":"campo","id":"simbolo_tamanho_pt","valor":999},{"tipo":"campo","id":"campo_inventado","valor":1},{"tipo":"campo","id":"coluna_x","valor":"Coluna fantasma"}]}\n```\nQualquer dúvida, é só perguntar.';
  await p.fill('#ag_resposta', resposta); await p.click('#ag_ler'); await p.waitForSelector('.ag-acoes', { timeout: 20000 }); await idle();
  ok('a resposta é lida: 3 ações válidas e 3 recusadas com o motivo', (await p.$$('.ag-acoes li.ok')).length === 3 && (await p.$$('.ag-acoes li.falha')).length === 3, (await p.textContent('.ag-acoes')).replace(/\s+/g, ' ').slice(0, 200));
  ok('mostra o texto da resposta do Copilot', (await p.textContent('.ag-resposta')).includes('cividis'));
  await p.evaluate(() => { const m = document.querySelector('#shiny-modal'); if (m) m.scrollTop = m.scrollHeight; }); await p.waitForTimeout(500);
  await p.screenshot({ path: OUT + '/2_acoes.png' });
  await p.click('#ag_aplicar'); await idle(); await p.waitForTimeout(1500); await idle();
  ok('aplicou: grossura da linha = 3', parseFloat(await p.inputValue('#linha_espessura_pt')) === 3, await p.inputValue('#linha_espessura_pt'));
  ok('aplicou: paleta = cividis', (await p.inputValue('#cores_paleta')) === 'cividis', await p.inputValue('#cores_paleta'));
  ok('não aplicou o valor absurdo (tamanho do ponto continua o padrão)', parseFloat(await p.inputValue('#simbolo_tamanho_pt')) !== 999, await p.inputValue('#simbolo_tamanho_pt'));
  await p.screenshot({ path: OUT + '/3_aplicado.png' });
  await b.close(); console.log(falhas ? '\n' + falhas + ' FALHA(S)' : '\nTudo certo.'); process.exit(falhas ? 1 : 0);
})();
