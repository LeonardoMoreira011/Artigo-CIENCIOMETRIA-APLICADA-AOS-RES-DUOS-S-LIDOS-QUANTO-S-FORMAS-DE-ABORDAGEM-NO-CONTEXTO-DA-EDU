# -*- coding: utf-8 -*-
"""Monta a planilha de exemplo do MODO AUTOMÁTICO (várias abas, como o time recebe do laboratório) a partir dos CSV fictícios.
Uso: python3 gerar_xlsx_exemplo.py   → grava graficos_R/dados/exemplo_relatorio_automatico.xlsx   (precisa de: pip install openpyxl)"""
import csv, os, datetime, sys
sys.path.insert(0, os.environ.get('PYLIB', ''))
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
AQUI = os.path.dirname(os.path.abspath(__file__)); DADOS = os.path.join(AQUI, 'dados')
SAIDA = os.path.normpath(os.path.join(AQUI, '..', 'graficos_R', 'dados', 'exemplo_relatorio_automatico.xlsx'))
def ler(nome):
    with open(os.path.join(DADOS, nome), encoding='utf-8') as f: return list(csv.reader(f, delimiter=';'))
def num(x):
    try: return float(x.replace(',', '.'))
    except Exception: return x
wb = Workbook(); wb.remove(wb.active)
neg = Font(bold=True, color='FFFFFF'); fundo = PatternFill('solid', fgColor='2F6670')
def aba(nome, linhas, titulo=None, nota=None, data_col=None):
    ws = wb.create_sheet(nome); r0 = 1
    if titulo: ws.cell(1, 1, titulo).font = Font(bold=True, size=13); r0 = 3
    for i, l in enumerate(linhas):
        for j, v in enumerate(l):
            if i == 0:
                c = ws.cell(r0, j + 1, v); c.font = neg; c.fill = fundo; c.alignment = Alignment(horizontal='center', wrap_text=True)
            else:
                if data_col is not None and j == data_col:
                    d, m, a = v.split('/'); c = ws.cell(r0 + i, j + 1, datetime.date(int(a), int(m), int(d))); c.number_format = 'dd/mm/yyyy'
                else: ws.cell(r0 + i, j + 1, num(v) if i > 0 else v)
    if nota: ws.cell(r0 + len(linhas) + 2, 1, nota).font = Font(italic=True, color='666666')
    for col in ws.columns: ws.column_dimensions[col[0].column_letter].width = 16
    return ws
aba('Interesse de busca', ler('01_interesse_busca_ativos.csv'), data_col=0)
aba('Eficácia clínica', ler('02_eficacia_clinica_ativos.csv'), titulo='Redução de rugas em 8 semanas (n = 30 por ativo)', nota='Fonte: estudo interno (dados fictícios).')
aba('Dose-resposta', ler('03_dose_resposta_hidratacao.csv'))
aba('Estabilidade 40C', ler('04_estabilidade_retinol_40C.csv'))
aba('Janela ótima', ler('05_janela_otima_ph_concentracao.csv'))
aba('Penetração na pele', ler('06_penetracao_na_pele.csv'))
aba('Protótipos', ler('07_comparacao_prototipos.csv'))
aba('Benefícios por ativo', ler('08_beneficios_por_ativo.csv'))
aba('Potencial por UF', ler('09_potencial_mercado_estados.csv'))
# réplicas em formato longo (grupos que se repetem): vira boxplot
import random; random.seed(5); ln = [['Tratamento', 'Hidratação (%)']]
for g, mu in (('Controle', 12), ('Fórmula A', 19), ('Fórmula B', 25), ('Fórmula C', 31)):
    for _ in range(10): ln.append([g, '%.1f' % random.gauss(mu, 3)])
aba('Réplicas por fórmula', ln)
ws = wb.create_sheet('Leia-me'); ws['A1'] = 'Planilha de exemplo do modo automático do Cinabro (dados fictícios).'; ws['A3'] = 'Cada aba é uma tabela; esta aba só tem texto e é ignorada.'
wb.move_sheet('Leia-me', offset=-len(wb.sheetnames) + 1)
wb.save(SAIDA); print('gravado', SAIDA, wb.sheetnames)

# ---- segunda planilha, "difícil": como o time costuma receber (notas no topo, números em texto com vírgula, colunas vazias, tabela seguida de comentários) ----
wb2 = Workbook(); wb2.remove(wb2.active)
ws = wb2.create_sheet('Vendas 2025'); ws['A1'] = 'Relatório comercial (confidencial)'; ws['A2'] = 'Gerado em 10/01/2026 — valores em R$ mil'
cab = ['Região', 'Vendas', 'Meta', '', 'Variação (%)']
for j, v in enumerate(cab): ws.cell(5, j + 1, v)
dados = [('Norte', '1.250,5', '1.100,0', '13,7%'), ('Nordeste', '3.480,2', '3.600,0', '-3,3%'), ('Centro-Oeste', '2.010,0', '1.900,0', '5,8%'), ('Sudeste', '8.900,9', '8.500,0', '4,7%'), ('Sul', '4.320,4', '4.000,0', '8,0%')]
for i, (r, v, m, d) in enumerate(dados):
    ws.cell(6 + i, 1, r); ws.cell(6 + i, 2, v); ws.cell(6 + i, 3, m); ws.cell(6 + i, 5, d)
ws.cell(13, 1, 'Obs.: dados preliminares.')
ws2 = wb2.create_sheet('Ensaio'); ws2['A1'] = 'Ensaio de temperatura'
for j, v in enumerate(['Tempo (min)', 'Amostra A', 'Desvio A', 'Amostra B', 'Desvio B']): ws2.cell(3, j + 1, v)
for i in range(8): ws2.cell(4 + i, 1, i * 5); ws2.cell(4 + i, 2, round(20 + 4.2 * i, 1)); ws2.cell(4 + i, 3, round(0.8 + 0.1 * i, 2)); ws2.cell(4 + i, 4, round(18 + 3.1 * i, 1)); ws2.cell(4 + i, 5, round(0.7 + 0.12 * i, 2))
ws3 = wb2.create_sheet('Datas em texto')
for j, v in enumerate(['Mês', 'Pedidos']): ws3.cell(1, j + 1, v)
for i, (d, q) in enumerate([('01/01/2025', 120), ('01/02/2025', 135), ('01/03/2025', 150), ('01/04/2025', 149), ('01/05/2025', 171), ('01/06/2025', 180)]): ws3.cell(2 + i, 1, d); ws3.cell(2 + i, 2, q)
wb2.create_sheet('Vazia')
SAIDA2 = os.path.normpath(os.path.join(AQUI, '..', 'graficos_R', 'dados', 'exemplo_automatico_dificil.xlsx')); wb2.save(SAIDA2); print('gravado', SAIDA2)
