# Avisos de terceiros (NOTICE)

## Licença do Cinabro e uso de IA

- O código do Cinabro é de Leonardo Moreira e está sob a **licença MIT** (arquivo `LICENSE`). Para citar, veja `CITATION.cff` e a seção "Licença e como citar" do `LEIAME.md`.
- **Transparência:** a concepção do programa, os requisitos, as decisões de design, a revisão e os testes são do autor. O código foi desenvolvido com a **assistência de ferramentas de IA generativa** (Claude, da Anthropic), sob a direção e a revisão do autor.
- O nome "Cinabro" e o emblema não são licenciados como marca para terceiros. Os pacotes do R e os trabalhos listados abaixo mantêm as suas próprias licenças.

O Cinabro usa, sem alterar, os trabalhos abaixo. Cada um tem a sua licença; os avisos exigidos estão aqui e nos cabeçalhos dos arquivos.

## Fontes do letreiro (nome e frase do cabeçalho)
- **Titan One** — Copyright 2011 Rodrigo Fuenzalida (nome "CINABRO"). **Kaushan Script** — Copyright 2011 Pablo Impallari e Igino Marini (frase em latim). As duas sob **SIL Open Font License 1.1**; os textos completos estão em `fontes/Letreiro/OFL-TitanOne.txt` e `fontes/Letreiro/OFL-KaushanScript.txt` e devem acompanhar os arquivos quando o projeto for distribuído. Só a interface do app e os arquivos da pasta `identidade/` usam essas fontes; os gráficos continuam em Barlow.

## Fonte Barlow
- Barlow, Barlow Condensed e Barlow Semi Condensed — Copyright 2017 The Barlow Project Authors (https://github.com/jpt/barlow). Licença **SIL Open Font License 1.1**. O texto completo está em `fontes/Barlow/OFL.txt` e deve acompanhar os arquivos da fonte quando o projeto for distribuído.

## Paletas de cores (cores em `R/02_paletas_dados.R`)
- **ColorBrewer** (`brewer_*`) — Copyright 2002 Cynthia Brewer, Mark Harrower e The Pennsylvania State University. Licença estilo Apache (http://colorbrewer.org). Nota de agradecimento exigida: *"Colors from ColorBrewer, Cynthia A. Brewer, Geography, Pennsylvania State University."* O nome "ColorBrewer" não pode ser usado no nome de um produto derivado sem permissão.
- **cmocean** (`cmo_*`) — Copyright 2015 Kristen M. Thyng. Licença MIT. Referência: Thyng, Greene, Hetland, Zimmerle e DiMarco (2016), *Oceanography* 29(3).
- **Scientific Colour Maps** (`crameri_*`) — Fabio Crameri. Licença MIT. Referências: Crameri (2018), Zenodo, https://doi.org/10.5281/zenodo.1243862; Crameri, Shephard e Heron (2020), *Nature Communications* 11, 5444.
- **viridis, magma, plasma, cividis, inferno, turbo, mako e rocket** — pacote R *viridisLite* (Garnier et al., licença MIT); usado quando instalado.
- A paleta `cinabro` (cores da marca e variações) e os gradientes `cinabro_degrade`, `petroleo_degrade`, `azul_degrade` e `divergente_cinabro` são originais deste projeto.

## Pacotes R usados (instalados à parte, não incluídos)
ggplot2, scales, patchwork, ragg, systemfonts, shiny, svglite, devEMF, viridisLite, sf, vegan, ggrepel, readxl, zip — cada um com a sua licença (MIT, GPL ou similar); veja o `DESCRIPTION` de cada pacote.

> Esta lista foi montada de boa-fé a partir da documentação pública de cada trabalho. Antes de publicar o projeto como software livre, confira os textos oficiais das licenças acima.

## Mapas, PCA/CA/CCA

- **Contornos dos mapas** (`mapas/*.geojson`): Natural Earth (naturalearthdata.com), escalas 1:50m, `admin_0_countries` e `admin_1_states_provinces` — domínio público. As fronteiras seguem a visão do Natural Earth.
- **vegan** (pacote R; PCA, CA e CCA): Oksanen et al., licença GPL-2 ou posterior. **sf** (mapas): Pebesma, GPL-2/MIT. **ggrepel** (rótulos): Slowikowski, GPL-3.

## Mascote Tarcila

A imagem da **Tarcila** (`app_shiny/www/tarcila.png`) foi gerada com a ferramenta de IA do Canva a pedido do titular do Cinabro; o uso segue os termos do Canva para conteúdo gerado. Se a imagem for usada como marca registrada, o titular deve conferir esses termos antes do registro.
