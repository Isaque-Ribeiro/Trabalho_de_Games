#!/usr/bin/env python3
"""Golem de areia: JPG com xadrez desenhado (docs/art_reference/golem_sheet_source.jpg) -> atlas com alfa real
em assets/characters/monsters/golem/golem_sheet.png, quadros alinhados pelos PÉS, e mede onde fica a BOCA.
Uso (raiz do projeto):  python3 tools/slice_golem_sheet.py      Requer: pillow, numpy, scipy.
Grade de origem: 4 colunas x 3 linhas.  Linha 1 = parado | linha 2 = abrindo a boca | linha 3 = boca aberta (disparo).
As 3 linhas olham para a DIREITA (sem espelhar). Se uma folha futura vier virada, ponha o índice da linha em MIRROR_ROWS.
Atlas: 4 colunas x 3 linhas, célula 400x260, pés na linha FEET (=236), centro do corpo em x=200."""
from PIL import Image
import numpy as np
from scipy import ndimage as ndi
SRC = 'docs/art_reference/golem_sheet_source.jpg'
OUT = 'assets/characters/monsters/golem/golem_sheet.png'
COLS, ROWS = 4, 3
OW, OH, FEET, CX = 400, 260, 236, 200
MIRROR_ROWS = set()                 # as 3 linhas já olham para a DIREITA (conferido pela continuidade 2 -> 3)
A = np.array(Image.open(SRC).convert('RGB')).astype(int); H, W = A.shape[:2]
CW, CH = W // COLS, H // ROWS
mx = A.max(axis=2); sat = mx - A.min(axis=2); lum = A.mean(axis=2)
# ---- fundo: xadrez neutro ligado à borda + cinzas típicos do xadrez + pretos puros (bolsões fechados). A boca (max>=20) fica.
cand = (sat < 12) & (lum < 100)
lab, _ = ndi.label(cand)
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
bg = np.isin(lab, list(border)) | ((sat < 8) & (lum >= 56) & (lum <= 82)) | ((mx <= 11) & (sat <= 6))
fg = ndi.binary_opening(~bg, iterations=1)
alpha = (np.clip(ndi.gaussian_filter(fg.astype(float), 0.7), 0, 1) * 255).astype(np.uint8)
RGBA = np.dstack([A.astype(np.uint8), alpha])
MARG = 40
atlas = Image.new('RGBA', (OW * COLS, OH * ROWS), (0, 0, 0, 0))
info = {}
for r in range(ROWS):
    frames = []
    for c in range(COLS):
        x0, x1 = c * CW - MARG, (c + 1) * CW + MARG
        x0c, x1c = max(x0, 0), min(x1, W)
        reg_fg = fg[r * CH:(r + 1) * CH, x0c:x1c]
        lab2, k = ndi.label(reg_fg)
        keep = np.zeros_like(reg_fg)
        for i in range(1, k + 1):
            ys, xs = np.where(lab2 == i)
            cx = xs.mean() + x0c
            if c * CW <= cx < (c + 1) * CW and len(xs) >= 25:      # só pedaços DESTA célula (ignora braço do vizinho)
                keep |= (lab2 == i)
        img = RGBA[r * CH:(r + 1) * CH, x0c:x1c].copy()
        img[:, :, 3] = np.where(ndi.binary_dilation(keep, iterations=2), img[:, :, 3], 0)
        if r in MIRROR_ROWS: img = img[:, ::-1]
        a = img[:, :, 3] > 128
        l3, k3 = ndi.label(a); sizes = ndi.sum(a, l3, range(1, k3 + 1)); main = l3 == (int(np.argmax(sizes)) + 1)
        ys, xs = np.where(main)
        frames.append((img, float(xs.mean()), int(ys.max())))
    cx_row = float(np.median([f[1] for f in frames]))              # alinhamento horizontal CONSTANTE por linha
    for c, (img, cx, yb) in enumerate(frames):
        dx, dy = int(round(CX - cx_row)), FEET - yb
        tile = Image.new('RGBA', (OW, OH), (0, 0, 0, 0))
        tile.paste(Image.fromarray(img, 'RGBA'), (dx, dy), Image.fromarray(img, 'RGBA'))
        atlas.paste(tile, (c * OW, r * OH))
        if r == 2:                                                  # mede a BOCA (maior mancha escura da cabeça)
            t = np.array(tile); dark = (t[:, :, :3].max(axis=2) <= 45) & (t[:, :, 3] > 200)
            dark[:60] = False; dark[200:] = False
            lb, kk = ndi.label(dark); sz = ndi.sum(dark, lb, range(1, kk + 1)); m = lb == (int(np.argmax(sz)) + 1)
            yy, xx = np.where(m); info.setdefault('mouth', []).append((xx.min() - CX, xx.max() - CX, FEET - yy.min(), FEET - yy.max()))
atlas.save(OUT)
print('atlas', atlas.size, '| célula', (OW, OH), '| pés', FEET)
m = np.array(info['mouth']); med = np.median(m, axis=0)
print('BOCA (px relativos aos pés, +x = frente): x_trás=%d x_frente=%d | altura_topo=%d altura_base=%d' % tuple(med))
