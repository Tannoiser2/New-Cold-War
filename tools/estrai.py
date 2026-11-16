#!/usr/bin/env python3
"""Costruisce grafica e dati generati a partire dal modulo TTS estratto di New Cold War.
Uso: python3 -I tools/estrai.py <cartella Mods del modulo> <cartella del progetto>
Produce: assets/mappa/mappa.webp, assets/pezzi/*.png, scripts/dati_gen.gd, cartelle di lavoro per tools/carte.py."""
import json, os, sys, glob
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
MODS, PRJ = sys.argv[1], sys.argv[2]
IMG = os.path.join(MODS, 'Images')

def trova(coda):
    f = glob.glob(os.path.join(IMG, '*' + coda + '.*'))
    assert f, coda
    return f[0]

# ---- mappa: il tavolo del modulo, 6378x4234, ridotta a 4096 di larghezza ----
mappa = Image.open(trova('995785504A7D83394CE1C4E719')).convert('RGB')
LARGH = 4096
SC = LARGH / mappa.size[0]
ALT = round(mappa.size[1] * SC)
mappa.resize((LARGH, ALT), Image.LANCZOS).save(PRJ + '/assets/mappa/mappa.webp', quality=86, method=6)

# ---- pedine e tessere ----
PEZZI = {
    'ctrl_US': '4BF155B8', 'ctrl_EU': 'A88C2B62', 'ctrl_RU': '2D3F66B7', 'ctrl_CN': '14107353',
    'pv_US': '6F4B7B36', 'pv_EU': '61EE605F', 'pv_RU': 'B39C9597', 'pv_CN': '6BFEBF83',
    'cento_US': 'E8D09B21', 'cento_EU': 'BCF286B4', 'cento_RU': '76F09B76', 'cento_CN': 'FFE61CCD',
    'prest_US': 'F6789888', 'prest_EU': '2C51E228', 'prest_RU': '2571A402', 'prest_CN': '44FEC889',
    'op_US': '3BE66EFC', 'op_EU': '8DE41FCA', 'op_RU': 'A5138F18', 'op_CN': 'E8532C51',
    'opneg_US': '8A651E1D', 'opneg_EU': '623740E4', 'opneg_RU': 'ABA183FE', 'opneg_CN': '9B269A3F',
    'mris_US': '08095FEA', 'mris_EU': '2DE9983A', 'mris_RU': 'EDD816B1', 'mris_CN': '6D778588',
    'mneg_US': 'E30214F2', 'mneg_EU': '80B58723', 'mneg_RU': '3543FCBD', 'mneg_CN': '0AB60B62',
    'golpe_US': '2F284A6D', 'golpe_EU': 'E3186491', 'golpe_RU': 'BE15C90B', 'golpe_CN': 'AFDC1E51',
    'stab_B': 'E0303E97', 'stab_R': '24388CE1', 'media': 'FBD57E9C', 'turno': '12FC9CED',
    'mod_piu': '65E16C39', 'mod_meno': '325743A8',
    'lucch_EU1': 'C350F7FA', 'lucch_EU2': '26E146A2', 'lucch_CN2': 'C66D24AA', 'lucch_CN3': '32EB4540',
    'veto_US1': 'B73396E9', 'veto_US2': '74AA9E7D', 'veto_US3': '8B02BAFD', 'veto_USX': '84DD26AF',
    'veto_EU1': 'EB86DB2B', 'veto_EU2': 'D9980B83', 'veto_EU3': '2D3F2530',
    'veto_RU1': '489FA553', 'veto_RU2': '46100A5E', 'veto_RU3': '1B1CB26B', 'veto_RUX': '38E00726',
    'veto_CN1': '6D0F898C', 'veto_CN2': 'A1F62BC4', 'veto_CN3': 'D1848CB9', 'veto_P': '95AFD49F',
    'ev_cons1992': '95FCC35A', 'ev_cinagiap': '200F5C89', 'ev_dissenso': '8008EB21', 'ev_farc': 'DCB179A1',
    'ev_netanyahu': 'FD144361', 'ev_trump': '46FA589A', 'ev_kurd': '02AB7BE7', 'ev_fakenews': 'E2972CDA',
    'ev_pace': '37BAC676', 'ev_unsc': 'EE98B92F', 'ev_sanzioni': 'F91C7300', 'ev_isrpal': '10E33C94',
    'ev_sumatra': '929E3E7B', 'ev_911': '7E968BB5',
    'sub_sahel': '5893DB07', 'sub_maghreb': '3743B9EC', 'sub_marnero': '925B8A8D', 'sub_caraibi': '09760B29',
    'sub_asiacentrale': '21FB5800', 'sub_corno': '97266C05', 'sub_golfo': '4A140BE4', 'sub_africacentrale': 'CDBCE5A1',
    'sub_conosud': 'F53F1BDF', 'sub_corea': 'DBC34A63', 'sub_ande': '409D2954', 'sub_marcinese': '0DD449EE',
    'sub_india': 'CE5F9BB6', 'sub_presa': 'E9EA2174',
}
for nome, coda in PEZZI.items():
    im = Image.open(trova(coda)).convert('RGBA')
    lato = 300 if nome.startswith('sub_') else (220 if nome.startswith(('veto_', 'ev_')) else 160)
    if nome.startswith(('stab_', 'lucch_', 'mod_')):
        lato = 128
    im.thumbnail((lato, lato), Image.LANCZOS)
    im.save(f'{PRJ}/assets/pezzi/{nome}.png')

# dorsi delle carte
Image.open(trova('826FB119E617C2C47E72EBD76E2CEFE81B05B4EA')).convert('RGB').resize((400, 559), Image.LANCZOS).save(PRJ + '/assets/carte/dorso.webp', quality=85)
DORSI_OB = {'CN': '2830DDFF50CE098F710203878C16110819C8A4BE', 'EU': 'EECB8E8F474F50FDB5829021C9648EC869317897',
            'RU': '664D7864813DF1E0BA808EF4C31E67D6B83155D7', 'US': '283B4DEC49106F6E4B421DCDE65DABBC62D2AD81'}
for p, coda in DORSI_OB.items():
    Image.open(trova(coda)).convert('RGB').resize((400, 559), Image.LANCZOS).save(f'{PRJ}/assets/obiettivi/dorso_{p}.webp', quality=85)

# ---- posizioni sulla mappa (in punti della mappa da 4096) ----
def r(x, y):
    return [round(x * SC), round(y * SC)]
px = json.load(open(PRJ + '/tools/paesi_px.json'))
NOMI = {'Dominican Rep': 'dominicana', 'El Salvador': 'salvador', 'Costa Rica': 'costarica', 'Czech Rep': 'cechia',
        'Balkan Rep': 'balcani', 'Baltic Rep': 'baltici', 'Caucasian Rep': 'caucaso', 'Saudi Arabia': 'arabia',
        'Gulf States': 'golfo', 'DPR Korea': 'coreanord', 'South Korea': 'coreasud', 'Ivory Coast': 'avorio',
        'South Africa': 'sudafrica'}
paesi = {NOMI.get(k, k.lower()): r(*v) for k, v in px.items()}

def da(crop, sc, pts):
    ox, oy = crop[0] * 6378 / 1800, crop[1] * 6378 / 1800
    return [r(ox + x / sc, oy + y / sc) for x, y in pts]
CS, EM, AF, AS, TR = ((90, 250), 0.9086561), ((500, 200), 0.7551669), ((420, 610), 1.0), ((780, 600), 1.0), ((1150, 230), 0.6233596)
gen = {'paesi': paesi}
# tracciato dei PV: caselle sul bordo, 0..99
pv = []
S0 = 6378 / 1800
for n in range(0, 34):
    pv.append(r((1728 - n * 50.33) * S0, 1131 * S0))
for n in range(34, 51):
    pv.append(r(63 * S0, (1080 - (n - 34) * 60.6) * S0))
for n in range(51, 83):
    pv.append(r((72 + (n - 51) * 53.3) * S0, 62 * S0))
for n in range(83, 100):
    pv.append(r(1738 * S0, (108 + (n - 83) * 60.9) * S0))
gen['pv'] = pv
gen['turni'] = da(*TR, [(232, 330), (312, 290), (398, 255), (540, 222), (630, 218), (722, 222), (866, 255), (951, 290), (1035, 330)])
gen['prestigio'] = da(*TR, [(160, 668), (248, 628), (345, 592), (440, 572), (540, 560), (640, 558), (740, 565), (838, 584), (930, 612), (1022, 650), (1108, 692)])
gen['media'] = da(*TR, [(247, 808), (320, 773), (395, 745), (470, 727), (549, 714), (627, 712), (707, 716), (785, 729), (862, 747), (937, 773), (1009, 808)])
gen['mris'] = dict(zip(['CN', 'RU', 'US', 'EU'], da(*TR, [(158, 800), (195, 858), (1098, 800), (1062, 858)])))
gen['opris'] = dict(zip(['RU', 'US', 'CN', 'EU'], da(*TR, [(492, 1243), (765, 1243), (492, 1505), (765, 1508)])))
gen['centro'] = da(*TR, [(627, 1375)])[0]
gen['regioni'] = {
    'CAM': da(*CS, [(410, 135), (502, 135), (594, 135), (686, 135)]),
    'SAM': da(*CS, [(873, 823), (965, 823), (1057, 823), (1149, 823)]),
    'EUR': da(*EM, [(258, 117), (334, 117), (410, 117), (487, 117)]),
    'MEA': da(*EM, [(1608, 390), (1684, 390), (1760, 390), (1837, 390)]),
    'AFR': da(*AF, [(543, 170), (644, 170), (745, 170), (847, 170)]),
    'ASI': da(*AS, [(597, 185), (698, 185), (798, 185), (900, 185)]),
    'SEA': da(*AS, [(1200, 970), (1302, 970), (1402, 970), (1503, 970)]),
}
gen['lucchetti'] = {
    'CAM_EU': da(*CS, [(410, 250)])[0], 'CAM_CN': da(*CS, [(686, 250)])[0],
    'SAM_EU': da(*CS, [(873, 940)])[0], 'SAM_CN': da(*CS, [(1149, 940)])[0],
    'MEA_EU': da(*EM, [(1608, 488)])[0], 'MEA_CN': da(*EM, [(1837, 488)])[0],
    'AFR_CN': da(*AF, [(847, 302)])[0], 'ASI_EU': da(*AS, [(596, 315)])[0], 'SEA_EU': da(*AS, [(1200, 1098)])[0],
}
gen['sub'] = {
    'caraibi': da(*CS, [(1033, 615)])[0], 'ande': da(*CS, [(375, 1302)])[0], 'conosud': da(*CS, [(1032, 1388)])[0],
    'marnero': da(*EM, [(765, 1028)])[0], 'golfo': da(*EM, [(1248, 790)])[0],
    'maghreb': da(*AF, [(992, 508)])[0], 'sahel': da(*AF, [(1168, 718)])[0], 'corno': da(*AF, [(1320, 1062)])[0],
    'africacentrale': da(*AF, [(349, 1105)])[0], 'asiacentrale': da(*AS, [(634, 473)])[0], 'corea': da(*AS, [(1029, 449)])[0],
    'india': da(*AS, [(396, 1130)])[0], 'marcinese': da(*AS, [(569, 1578)])[0],
}
gen['eventi'] = {
    'farc': da(*CS, [(379, 915)])[0], 'isrpal': da(*EM, [(1084, 502)])[0], 'netanyahu': da(*EM, [(1513, 484)])[0],
    'kurd': da(*EM, [(497, 1030)])[0], 'cinagiap': da(*AS, [(1290, 480)])[0], 'cons1992': da(*AS, [(940, 710)])[0],
    'sumatra': da(*AS, [(758, 1432)])[0], 'unsc': da(*TR, [(403, 120)])[0], '911': da(*TR, [(490, 97)])[0],
    'dissenso': da(*TR, [(582, 85)])[0], 'fakenews': da(*TR, [(675, 85)])[0], 'sanzioni': da(*TR, [(769, 97)])[0],
    'trump': da(*TR, [(860, 115)])[0],
}
with open(PRJ + '/scripts/dati_gen.gd', 'w', encoding='utf-8') as f:
    f.write('## Dati generati da tools/estrai.py dal modulo TTS: posizioni sulla mappa (in punti della mappa da %d x %d).\n' % (LARGH, ALT))
    f.write('## Non modificare a mano: si rigenera con lo script.\nclass_name DatiGen\nextends RefCounted\n\n')
    f.write('const MAPPA_DIM := Vector2(%d, %d)\n' % (LARGH, ALT))
    for k, v in gen.items():
        f.write('const %s := %s\n' % (k.upper(), json.dumps(v, ensure_ascii=False)))
print('fatto', len(paesi), 'paesi')
