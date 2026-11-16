#!/usr/bin/env python3
"""Ricompone in italiano le carte di New Cold War sulla grafica originale del modulo TTS.
Uso: python3 -I tools/carte.py <cartella Mods del modulo> <cartella del progetto> [numero carta...]
Titoli e testi vengono da scripts/carte.gd e scripts/dati.gd; le icone nel testo sono ritagliate dalle carte originali.
Produce assets/carte/NNN.webp (carte Evento) e assets/obiettivi/NN.webp (carte Obiettivo)."""
import glob, os, re, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage
Image.MAX_IMAGE_PIXELS = None
MODS, PRJ = sys.argv[1], sys.argv[2]
SOLO = [int(x) for x in sys.argv[3:]]
IMG = os.path.join(MODS, 'Images')
F_TIT = PRJ + '/assets/font/BebasNeue-Regular.ttf'
F_TXT = PRJ + '/assets/font/BarlowCondensed-Medium.ttf'
F_COR = PRJ + '/assets/font/BarlowCondensed-SemiBoldItalic.ttf'
CW, CH = 815, 1111

def foglio(coda):
    return Image.open(glob.glob(os.path.join(IMG, '*' + coda + '.*'))[0]).convert('RGB')

def carta_da(im, i):
    r, c = divmod(i, 10)
    return im.crop((c * CW, r * CH, c * CW + CW, r * CH + CH))

# ---------------------------------------------------------------- dati dal gioco
def leggi_carte():
    src = open(PRJ + '/scripts/carte.gd', encoding='utf-8').read()
    out = {}
    parti = re.split(r'\n\t(\d+): \{', src)
    for k in range(1, len(parti), 2):
        n, corpo = int(parti[k]), parti[k + 1]
        d = {'n': n}
        for campo in ['p', 'k', 'it', 'tx']:
            m = re.search(r'"%s": "((?:[^"\\]|\\.)*)"' % campo, corpo)
            d[campo] = m.group(1) if m else ''
        d['d'] = int(re.search(r'"d": (\d)', corpo).group(1))
        d['nv'] = '"nv": true' in corpo
        m = re.search(r'"non": \[([^\]]*)\]', corpo)
        d['non'] = re.findall(r'"(\w+)"', m.group(1)) if m else []
        out[n] = d
    return out

def leggi_obiettivi():
    src = open(PRJ + '/scripts/dati.gd', encoding='utf-8').read()
    out = {}
    for m in re.finditer(r'\t(\d+): \{"p": "(\w+)", "pv": (\d+), "t": "((?:[^"\\]|\\.)*)"', src):
        out[int(m.group(1))] = {'p': m.group(2), 'pv': int(m.group(3)), 't': m.group(4)}
    return out

def banda(d):
    if d['k'] == 'crisi':
        return "NON SI PUÒ SCAMBIARE, SCARTARE\nNÉ BLOCCARE COL VETO"
    non = {('EU',): "NON GIOCABILE DALL'UE", ('CN', 'EU'): "NON GIOCABILE DA CINA O UE",
           ('US', 'RU'): "NON GIOCABILE DA USA O RUSSIA,\nNÉ DALLA CINA IN EUROPA", ('RU',): "NON GIOCABILE DALLA RUSSIA"}.get(tuple(d['non']), '')
    if d['k'] == 'neg':
        return (non + ".\nGIOCA SEMPRE COME OP") if non else "GIOCA SEMPRE COME OP"
    if d['nv']:
        return "NON SOGGETTA A VETO"
    return non

# ---------------------------------------------------------------- icone ritagliate dagli originali
def trova_icone(im):
    a = np.asarray(im).astype(int)[550:880, 196:738]
    lab, _ = ndimage.label(a.sum(axis=2) / 3 < 120)
    out = []
    for sl in ndimage.find_objects(lab):
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        if 26 <= min(w, h) and max(w, h) <= 56 and 0.6 < w / h < 1.6:
            out.append((sl[0].start + 550, sl[1].start + 196, w, h))
    return sorted(out)

def maschera_icona(im, box):
    y, x, w, h = box
    r = np.asarray(im.crop((x - 2, y - 2, x + w + 2, y + h + 2))).astype(float)
    lum = r.sum(axis=2) / 3
    sfondo = np.percentile(lum, 97)
    alfa = np.clip((sfondo - lum) / (sfondo - 25), 0, 1)
    return Image.fromarray((alfa * 255).astype(np.uint8), 'L')

def prepara_icone(ev1, ev2):
    def c(n):
        return carta_da(ev1, n - 1) if n <= 69 else carta_da(ev2, n - 70)
    fonti = {'pos': (129, 0), 'pv': (133, 0), 'pr': (47, 0), 'me': (77, 2), 'mr': (11, 0), 'op': (120, 0), 'm+': (33, 0), 'm-': (8, 0)}
    out = {}
    for nome, (n, k) in fonti.items():
        im = c(n)
        out[nome] = maschera_icona(im, trova_icone(im)[k])
    return out

# ---------------------------------------------------------------- riempimento dello sfondo
def riempi(im, x0, y0, x1, y1, tieni=None):
    """Cancella il testo: ogni riga prende il colore del suo bordo destro (dove non c'è mai testo)."""
    a = np.asarray(im).copy()
    for y in range(y0, y1):
        col = np.median(a[y, x1 - 12:x1 - 3].reshape(-1, 3), axis=0)
        riga = np.tile(col, (x1 - x0, 1))
        if tieni is not None:
            m = tieni[y, x0:x1]
            riga[m] = a[y, x0:x1][m]
        a[y, x0:x1] = riga
    return Image.fromarray(a.astype(np.uint8))

def maschera_distintivi(im):
    """I cerchietti arancioni e i riquadri degli eventi permanenti sporgono nell'area del testo: non vanno toccati."""
    a = np.asarray(im).astype(int)
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    arancio = (r > 200) & (g > 120) & (g < 190) & (b > 60) & (b < 140) & (r - b > 90)
    scuro = (r < 45) & (g < 55) & (b < 85)
    m = np.zeros(a.shape[:2], bool)
    m[540:985, 150:236] = arancio[540:985, 150:236]
    m = ndimage.binary_dilation(m, iterations=14)
    s = np.zeros(a.shape[:2], bool)
    s[820:990, 150:200] = scuro[820:990, 150:200]
    s = ndimage.binary_dilation(s, iterations=6)
    out = m | s
    out[:, 236:] = False
    out[:540] = False
    return out

# ---------------------------------------------------------------- testo
def larg(d, t, f):
    return d.textlength(t, font=f)

def spezza(d, parole, f, dim_ic, largh):
    righe, riga, w = [], [], 0.0
    sp = larg(d, ' ', f)
    for p in parole:
        pw = dim_ic if p.startswith('{') else larg(d, p, f)
        if riga and w + sp + pw > largh:
            righe.append((riga, w))
            riga, w = [], 0.0
        w += (sp if riga else 0) + pw
        riga.append(p)
    if riga:
        righe.append((riga, w))
    return righe

def scrivi_testo(im, testo, icone, box, colore, dim0=41, dim_min=24):
    if not testo:
        return im
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(im)
    parole = []
    for p in testo.split(' '):
        # un'icona può avere punteggiatura attaccata: "{pv}." -> icona + "."
        m = re.match(r'^(.*?)(\{[a-z+\-]+\})(.*)$', p)
        if m:
            if m.group(1):
                parole.append(m.group(1))
            parole.append(m.group(2) + ('|' + m.group(3) if m.group(3) else ''))
        else:
            parole.append(p)
    dim = dim0
    while True:
        f = ImageFont.truetype(F_TXT, dim)
        ic = round(dim * 0.98)
        righe = spezza(d, parole, f, ic, x1 - x0)
        alt = len(righe) * dim * 1.14
        if alt <= y1 - y0 or dim <= dim_min:
            break
        dim -= 1
    sp = larg(d, ' ', f)
    y = y0 + (y1 - y0 - alt) / 2
    for riga, w in righe:
        x = x0 + (x1 - x0 - w) / 2
        for k, p in enumerate(riga):
            if k:
                x += sp
            if p.startswith('{'):
                nome, _, coda = p.partition('|')
                m = icone[nome[1:-1]].resize((ic, ic), Image.LANCZOS)
                im.paste(Image.new('RGB', (ic, ic), colore), (round(x), round(y + dim * 0.17)), m)
                x += ic
                if coda:
                    d.text((x + 1, y), coda, font=f, fill=colore)
                    x += larg(d, coda, f)
            else:
                d.text((x, y), p, font=f, fill=colore)
                x += larg(d, p, f)
        y += dim * 1.14
    return im

def scrivi_centrato(im, testo, font, box, colore, dim0, interlinea=1.0, dim_min=20):
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(im)
    dim = dim0
    while True:
        f = ImageFont.truetype(font, dim)
        if '\n' in testo:
            righe = testo.split('\n')
        else:
            righe = [testo]
            if larg(d, testo, f) > x1 - x0:
                # due righe bilanciate
                pp = testo.split(' ')
                meglio = None
                for k in range(1, len(pp)):
                    a, b = ' '.join(pp[:k]), ' '.join(pp[k:])
                    m = max(larg(d, a, f), larg(d, b, f))
                    if meglio is None or m < meglio[0]:
                        meglio = (m, [a, b])
                righe = meglio[1] if meglio else righe
        ok = all(larg(d, r, f) <= x1 - x0 for r in righe) and len(righe) * dim * interlinea <= y1 - y0
        if ok or dim <= dim_min:
            break
        dim -= 2
    asc, desc = f.getmetrics()
    alt_riga = dim * interlinea
    tot = alt_riga * len(righe)
    y = y0 + (y1 - y0 - tot) / 2 + (alt_riga - (asc + desc)) / 2 + desc * 0.35
    for r in righe:
        d.text((x0 + (x1 - x0 - larg(d, r, f)) / 2, y), r, font=f, fill=colore)
        y += alt_riga
    return im

DECENNI = {1: '1° Decennio', 2: '2° Decennio', 3: '3° Decennio'}

def componi_evento(im, d, icone):
    a = np.asarray(im).astype(int)
    crisi = d['k'] == 'crisi'
    # c'è la fascia arancione in basso?
    px = a[925, 720]
    ha_banda = px[0] > 190 and px[1] < 150 and px[2] < 130
    tieni = maschera_distintivi(im)
    # titolo
    im = riempi(im, 191, 394, 739, 545)
    scuro_tit = np.asarray(im)[470, 700].sum() / 3 < 110
    im = scrivi_centrato(im, d['it'].upper(), F_TIT, (204, 400, 726, 541), (255, 255, 255) if scuro_tit else (28, 28, 30), 60, 0.98, 30)
    # testo
    y_fine = 884 if ha_banda else 965
    im = riempi(im, 191, 546, 739, y_fine, tieni)
    scuro_txt = np.asarray(im)[700, 720].sum() / 3 < 120
    im = scrivi_testo(im, d['tx'], icone, (236 if d['tx'] and len(d['tx']) > 150 else 222, 556, 728, y_fine - 8), (255, 255, 255) if scuro_txt else (28, 28, 30))
    # fascia
    testo_banda = banda(d)
    if ha_banda:
        im = riempi(im, 236, 886, 739, 964)
        # a sinistra della fascia possono sporgere i distintivi: si ridipinge solo dove c'è l'arancione della fascia
        b = np.asarray(im).copy()
        col = np.median(b[925, 700:730].reshape(-1, 3), axis=0)
        for y in range(886, 964):
            for x in range(191, 236):
                if not tieni[y, x]:
                    b[y, x] = col
        im = Image.fromarray(b)
        if testo_banda:
            im = scrivi_centrato(im, testo_banda, F_TIT, (240, 888, 734, 962), (255, 255, 255), 40, 0.95, 20)
    elif testo_banda:
        print('  attenzione: carta', d['n'], 'senza fascia ma con testo di fascia:', testo_banda)
    # decennio
    dd = ImageDraw.Draw(im)
    col = tuple(int(v) for v in np.asarray(im)[1001, 203])
    dd.rounded_rectangle((200, 978, 415, 1026), 8, fill=col)
    scuro = sum(col) / 3 < 110
    im = scrivi_centrato(im, DECENNI[d['d']], F_COR, (198, 974, 418, 1030), (255, 255, 255) if scuro else (20, 60, 100), 38, 1.0, 20)
    return im.crop((62, 64, 752, 1048))

NOMI_OB = {'CN': 'OBIETTIVO DELLA CINA', 'US': 'OBIETTIVO DEGLI USA', 'RU': 'OBIETTIVO DELLA RUSSIA', 'EU': "OBIETTIVO DELL'UE"}

def componi_obiettivo(im, d):
    a = np.asarray(im).copy()
    col = np.median(a[100:160, 90:120].reshape(-1, 3), axis=0)
    a[84:180, 84:730] = col
    im = Image.fromarray(a.astype(np.uint8))
    im = scrivi_centrato(im, NOMI_OB[d['p']], F_TIT, (90, 82, 724, 184), (255, 255, 255), 58, 1.0, 30)
    im = riempi(im, 80, 580, 734, 852)
    im = scrivi_centrato2(im, d['t'], (110, 590, 704, 846))
    return im.crop((62, 64, 752, 1048))

def scrivi_centrato2(im, testo, box):
    """Testo dell'obiettivo: a capo automatico, centrato."""
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(im)
    dim = 42
    while True:
        f = ImageFont.truetype(F_TXT, dim)
        righe = spezza(d, testo.split(' '), f, dim, x1 - x0)
        if len(righe) * dim * 1.2 <= y1 - y0 or dim <= 26:
            break
        dim -= 2
    y = y0 + (y1 - y0 - len(righe) * dim * 1.2) / 2
    for riga, w in righe:
        d.text((x0 + (x1 - x0 - w) / 2, y), ' '.join(riga), font=f, fill=(28, 28, 30))
        y += dim * 1.2
    return im

def main():
    ev1 = foglio('D376E9CB182EC228C69E2BC65CEF7D5433D546CC')
    ev2 = foglio('D7C4C33D76D0AC640C473E1A3118BD6394223000')
    icone = prepara_icone(ev1, ev2)
    carte = leggi_carte()
    assert len(carte) == 135, len(carte)
    os.makedirs(PRJ + '/assets/carte', exist_ok=True)
    for n in sorted(carte):
        if SOLO and n not in SOLO:
            continue
        im = carta_da(ev1, n - 1) if n <= 69 else carta_da(ev2, n - 70)
        out = componi_evento(im, carte[n], icone)
        out.resize((600, 856), Image.LANCZOS).save('%s/assets/carte/%03d.webp' % (PRJ, n), quality=84, method=6)
    if SOLO:
        return
    fogli = {'CN': ('0DBF6F5E0B084563FAE4F48B295808E3B8A22884', 1), 'US': ('AA3EC1501A37B245E81C424C184A87810F53CCC3', 9),
             'RU': ('7F5CE7A73C41C31DDC9E67F0886DD3501EB93EE0', 17), 'EU': ('895FAE6D002907CB0C0553B687A5CEC9534D9E13', 25)}
    ob = leggi_obiettivi()
    assert len(ob) == 32, len(ob)
    for p, (coda, primo) in fogli.items():
        f = foglio(coda)
        for k in range(8):
            out = componi_obiettivo(carta_da(f, k), ob[primo + k])
            out.resize((600, 856), Image.LANCZOS).save('%s/assets/obiettivi/%02d.webp' % (PRJ, primo + k), quality=84, method=6)
    print('carte fatte')

main()
