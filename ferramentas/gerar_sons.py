"""Gera as musicas e os sons do jogo em rolima--downhill/sons. Precisa de numpy.
O Python que vem com o Blender serve: python gerar_sons.py [pasta de saida]"""
import sys, wave, pathlib
import numpy as np

T = 22050
SAIDA = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else next(pathlib.Path(__file__).resolve().parent.parent.glob("rolim*--downhill")) / "sons"
SAIDA.mkdir(exist_ok=True)
R = np.random.default_rng(32)


def gravar(nome, x, pico=0.85):
    x = x / max(np.abs(x).max(), 1e-6) * pico
    with wave.open(str(SAIDA / f"{nome}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(T)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def tempo(s): return np.arange(int(s * T)) / T
def ruido(n): return R.uniform(-1, 1, n)


def passa(x, f0, f1):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / T)
    X[(f < f0) | (f > f1)] = 0
    return np.fft.irfft(X, len(x))


def nota(m): return 440 * 2 ** ((m - 69) / 12)


def sanfona(m, s):
    t = tempo(s); f = nota(m); x = 0
    for d in (-0.6, 0.7):                      # duas palhetas desafinadas dao o som de fole
        for h, a in ((1, 1), (2, .55), (3, .42), (4, .2), (5, .16), (6, .07)):
            x = x + a * np.sin(2 * np.pi * (f + d) * h * t)
    return x * np.minimum(t / .02, 1) * np.minimum((s - t) / .04, 1).clip(0) * .2


def baixo(m, s):
    t = tempo(s); f = nota(m)
    return (np.sin(2 * np.pi * f * t) + .35 * np.sin(4 * np.pi * f * t)) * np.exp(-t * 5) * np.minimum(t / .005, 1)


def zabumba(forte):
    t = tempo(.32)
    if forte: return np.sin(2 * np.pi * (58 * t + 5 * (1 - np.exp(-t * 30)))) * np.exp(-t * 11)
    return passa(ruido(len(t)), 900, 3500) * np.exp(-t * 45) * .7


def triangulo(aberto):
    t = tempo(.28 if aberto else .06)
    return (np.sin(2 * np.pi * 4100 * t) + .6 * np.sin(2 * np.pi * 6250 * t) + .3 * ruido(len(t))) * np.exp(-t * (9 if aberto else 60)) * .16


def por(x, s, y, v=1.0):
    i = int(s * T); n = np.arange(i, i + len(y)) % len(x)   # o que passa do fim volta ao comeco: laco perfeito
    np.add.at(x, n, y * v)


def baiao(bpm, cheia):
    b = 60 / bpm; compassos = 16; x = np.zeros(int(compassos * 2 * b * T))
    # Sol mixolidio, melodia propria
    acordes = [55, 55, 60, 55, 53, 53, 55, 55, 55, 55, 60, 60, 62, 60, 55, 55]
    frases = [[(0, 71, .5), (.5, 74, .5), (1, 74, .25), (1.25, 72, .25), (1.5, 71, .5)],
              [(0, 69, .5), (.5, 71, .25), (.75, 69, .25), (1, 67, 1)],
              [(0, 72, .5), (.5, 76, .5), (1, 76, .25), (1.25, 74, .25), (1.5, 72, .5)],
              [(0, 74, .75), (.75, 71, .25), (1, 67, 1)],
              [(0, 69, .5), (.5, 72, .5), (1, 77, .5), (1.5, 76, .5)],
              [(0, 74, .25), (.25, 72, .25), (.5, 69, .5), (1, 65, 1)],
              [(0, 67, .25), (.25, 71, .25), (.5, 74, .5), (1, 77, .25), (1.25, 76, .25), (1.5, 74, .5)],
              [(0, 71, .5), (.5, 69, .5), (1, 67, 1)]]
    for c in range(compassos):
        s = c * 2 * b; r = acordes[c]
        terca = 4 if r in (55, 60, 53) else 3
        for p in (.5, 1.5) if not cheia else (.25, .75, 1.25, 1.75):
            for m in (r + 12, r + 12 + terca, r + 19): por(x, s + p * b, sanfona(m, b * .2), .32)
        for p, m in ((0, r - 12), (.75, r - 12), (1, r - 5), (1.5, r - 12)): por(x, s + p * b, baixo(m, b * .7), .55)
        if cheia or c >= 8 or c % 2 == 0:
            for q, m, d in frases[c % 8]:
                por(x, s + q * b, sanfona(m + (12 if cheia and c >= 8 and c % 4 < 2 else 0), d * b * .95), .75)
        for p in (0, .75, 1.5) if cheia else (0, .75): por(x, s + p * b, zabumba(True), .95 if cheia else .5)
        if cheia:
            for p in (.5, 1.0, 1.75): por(x, s + p * b, zabumba(False), .4)
        for k in range(8): por(x, s + k * b / 4, triangulo(k % 4 == 2), .9 if cheia else .5)
    return np.tanh(x * .8)


gravar("musica_menu", baiao(92, False), .7)
gravar("musica_corrida", baiao(126, True), .8)

# Ambiente do bairro: brisa, passarinhos e um cachorro longe
n = 24 * T
x = np.zeros(n); br = passa(ruido(n), 80, 700)
x += br * .10 * (1 + .5 * np.sin(2 * np.pi * np.arange(n) / n * 3))


def latido(f):
    t = tempo(.17); e = np.sin(np.pi * t / .17) ** .6
    return (np.sign(np.sin(2 * np.pi * (f * t + 260 * t * (.17 - t)))) * .5 + passa(ruido(len(t)), 300, 2400)) * e


for _ in range(26):
    s = R.uniform(0, 23.5); f = R.uniform(2300, 4200)
    for k in range(R.integers(2, 6)):
        t = tempo(R.uniform(.05, .11)); d = R.uniform(-9000, 9000)
        por(x, s + k * .13, np.sin(2 * np.pi * (f * t + d * t * t)) * np.sin(np.pi * t / t[-1]), R.uniform(.03, .1))
for s in (5.2, 5.6, 16.9, 17.2, 17.6): por(x, s, passa(latido(420), 200, 1300), .12)
gravar("ambiente_bairro", x, .6)

gravar("latido", np.concatenate([latido(480), np.zeros(int(.07 * T)), latido(520)]))
t = tempo(.3); gravar("buraco", (np.sin(2 * np.pi * (95 * t - 90 * t * t)) + passa(ruido(len(t)), 200, 2600) * .8) * np.exp(-t * 18))
t = tempo(.4); gravar("moeda", (np.sin(2 * np.pi * 1318 * t) * (t < .07) + np.sin(2 * np.pi * 1760 * t) * (t >= .07)) * np.exp(-t * 7), .5)
t = tempo(.05); gravar("clique", np.sin(2 * np.pi * 900 * t) * np.exp(-t * 90), .5)
t = tempo(.16); gravar("bip", np.sin(2 * np.pi * 660 * t) * np.minimum((.16 - t) / .03, 1), .5)
t = tempo(.5); gravar("ja", (np.sin(2 * np.pi * 990 * t) + .5 * np.sin(2 * np.pi * 1485 * t)) * np.exp(-t * 4), .6)
x = np.zeros(int(1.5 * T))
for i, m in enumerate((67, 71, 74, 79)): por(x, i * .13, sanfona(m, .16 if i < 3 else .8))
for m in (71, 74): por(x, .39, sanfona(m, .8), .7)
gravar("vitoria", x[: int(1.4 * T)], .7)
t = tempo(.55); gravar("tombo", np.sin(2 * np.pi * (700 * t - 480 * t * t + 6 * np.sin(2 * np.pi * 9 * t) / 9)) * np.minimum((.55 - t) / .1, 1), .4)


# --- Musicas dos outros mapas ---

def corda(m, s, brilho=.5, some=3.0):
    """Corda dedilhada por Karplus-Strong, feita em blocos do tamanho do periodo."""
    n = int(s * T); p = max(int(T / nota(m)), 2); b = R.uniform(-1, 1, p)
    b = brilho * b + (1 - brilho) * (b + np.roll(b, 1) + np.roll(b, 2)) / 3
    y = np.zeros(n + p); i = 0
    while i < n:
        y[i:i + p] = b[: len(y[i:i + p])]
        b = (.5 * b + .5 * np.roll(b, 1)) * .997; i += p
    t = tempo(s); y = y[: len(t)]
    return y * np.exp(-t * some) * np.minimum((s - t) / .02, 1).clip(0)


def pandeiro(forte):
    t = tempo(.12)
    return passa(ruido(len(t)), 3500, 9500) * np.exp(-t * (30 if forte else 60)) * (.7 if forte else .35)


def surdo(alto):
    t = tempo(.45)
    return np.sin(2 * np.pi * ((82 if alto else 62) * t + 3 * (1 - np.exp(-t * 25)))) * np.exp(-t * 7)


def tamborim():
    t = tempo(.07)
    return (np.sin(2 * np.pi * 720 * t) + passa(ruido(len(t)), 1500, 6000)) * np.exp(-t * 70) * .5


def acorde(r, menor=False): return (r, r + (3 if menor else 4), r + 7, r + 12)


def viola(bpm):
    """Pagode de viola em la maior: tercas em duas cordas, baixo alternado e palmas."""
    b = 60 / bpm; comp = 16; x = np.zeros(int(comp * 2 * b * T))
    tons = [57, 57, 62, 62, 64, 64, 57, 57, 57, 57, 62, 57, 64, 62, 57, 57]
    frases = [[0, 2, 4, 7, 4, 2, 4, 0], [7, 9, 7, 4, 2, 4, 2, 0], [4, 4, 7, 9, 12, 9, 7, 4], [12, 9, 7, 4, 7, 4, 2, 0]]
    for c in range(comp):
        s = c * 2 * b; r = tons[c]
        por(x, s, corda(r - 12, b * 1.4, .3, 2.2), 1.0); por(x, s + b, corda(r - 5, b * 1.2, .3, 2.5), .85)
        for k in (.25, .75, 1.25, 1.5, 1.75):
            for m in acorde(r): por(x, s + k * b + m * .0002, corda(m, b * .3, .8, 9), .3)
        if c % 4 != 3 or c > 8:
            for k, g in enumerate(frases[(c // 2) % 4] if c % 2 == 0 else frases[(c // 2 + 1) % 4][::-1]):
                for d in (0, 4 if g % 12 in (0, 7) else 3): por(x, s + k * b / 4, corda(r + 12 + g + d, b * .5, .9, 5), .5)
        for k in (.5, 1.25, 1.75): por(x, s + k * b, passa(ruido(int(.05 * T)), 700, 3000) * np.exp(-tempo(.05) * 70), .55)
        por(x, s, zabumba(True), .5); por(x, s + b * 1.25, zabumba(True), .4)
    return np.tanh(x * .75)


def samba(bpm):
    b = 60 / bpm; comp = 16; x = np.zeros(int(comp * 2 * b * T))
    harm = [(60, 0), (57, 1), (62, 1), (55, 0)] * 2 + [(65, 0), (64, 1), (62, 1), (55, 0), (60, 0), (57, 1), (55, 0), (60, 0)]
    mel = [[(0, 12), (.75, 11), (1.25, 9)], [(.25, 7), (.75, 9), (1.5, 12)], [(0, 14), (.5, 12), (1, 9), (1.75, 5)], [(.25, 7), (.75, 11), (1.25, 14)]]
    tel = (0, .5, .75, 1.25, 1.75); cav = (0, .25, .75, 1.0, 1.5)
    for c in range(comp):
        s = c * 2 * b; r, me = harm[c]
        for k in cav:
            for m in acorde(r, me): por(x, s + k * b, corda(m + 12, b * .22, .9, 12), .3)
        for k, m in ((0, r - 24), (.75, r - 17), (1, r - 17), (1.75, r - 24)): por(x, s + k * b, baixo(m + 12 if m < 36 else m, b * .7), .5)
        for q, g in mel[c % 4]: por(x, s + q * b, corda(60 + g + (12 if c >= 8 else 0), b * .8, .6, 4) + sanfona(60 + g, b * .8)[: len(corda(60, b * .8))] * .35, .8)
        for k in tel: por(x, s + k * b, tamborim(), .5)
        for k in range(8): por(x, s + k * b / 4, pandeiro(k % 4 == 3), .55)
        por(x, s, surdo(True), .45); por(x, s + b, surdo(False), .95)
    return np.tanh(x * .8)


def quadrilha(bpm):
    """Marchinha de festa junina em fa, sanfona na frente."""
    b = 60 / bpm; comp = 16; x = np.zeros(int(comp * 2 * b * T))
    harm = [53, 53, 60, 60, 60, 60, 53, 53, 58, 58, 53, 53, 60, 60, 53, 53]
    mel = [[69, 69, 72, 69], [67, 65, 69, 0], [67, 67, 70, 67], [65, 64, 67, 0], [72, 70, 67, 64], [67, 70, 72, 0], [69, 72, 77, 72], [69, 67, 65, 0],
           [74, 74, 70, 74], [77, 74, 70, 0], [72, 72, 69, 72], [77, 72, 69, 0], [70, 67, 64, 67], [72, 70, 67, 64], [65, 69, 72, 77], [77, 72, 65, 0]]
    for c in range(comp):
        s = c * 2 * b; r = harm[c]
        por(x, s, baixo(r - 12, b * .6), .7); por(x, s + b, baixo(r - 5, b * .6), .6)
        for k in (.5, 1.5):
            for m in acorde(r): por(x, s + k * b, sanfona(m + 12, b * .22), .35)
        for k, m in enumerate(mel[c]):
            if m: por(x, s + k * b / 2, sanfona(m + 5, b * .45), .85); por(x, s + k * b / 2, sanfona(m + 17, b * .45), .3)
        por(x, s, zabumba(True), .9); por(x, s + b, zabumba(True), .8)
        for k in (.5, 1.5): por(x, s + k * b, zabumba(False), .5)
        for k in range(8): por(x, s + k * b / 4, triangulo(k % 4 == 2), .8)
    return np.tanh(x * .8)


gravar("musica_viola", viola(112), .8)
gravar("musica_samba", samba(104), .8)
gravar("musica_quadrilha", quadrilha(132), .8)


# --- Ambientes dos outros mapas ---

def canto(x, ate, f0, f1, v, quantos):
    for _ in range(quantos):
        s = R.uniform(0, ate); f = R.uniform(f0, f1)
        for k in range(R.integers(2, 5)):
            t = tempo(R.uniform(.06, .14)); d = R.uniform(-7000, 7000)
            por(x, s + k * .16, np.sin(2 * np.pi * (f * t + d * t * t)) * np.sin(np.pi * t / t[-1]), R.uniform(.3, 1) * v)


def vento(n, f0, f1, ciclos, v): return passa(ruido(n), f0, f1) * v * (1 + .7 * np.sin(2 * np.pi * np.arange(n) / n * ciclos))


def sino(f):
    t = tempo(3.0)
    return sum(a * np.sin(2 * np.pi * f * h * t) * np.exp(-t * q) for h, a, q in ((.5, .5, 1), (1, 1, 1.4), (1.19, .5, 2), (2, .5, 2.6), (2.74, .3, 4)))


def cacarejo():
    x = np.zeros(int(.75 * T))
    for i, f in enumerate((620, 700, 980)):
        t = tempo(.09 if i < 2 else .28); y = np.sign(np.sin(2 * np.pi * (f * t - 300 * t * t + 5 * np.sin(2 * np.pi * 30 * t) / 30)))
        por(x, i * .15, passa(y, 500, 4000) * np.sin(np.pi * t / t[-1]) ** .5)
    return x


def mugido():
    t = tempo(1.1); f = 120 + 45 * np.sin(np.pi * t / 1.1); y = np.sign(np.sin(2 * np.pi * np.cumsum(f) / T)) + .4 * ruido(len(t))
    return passa(y, 100, 750) * np.sin(np.pi * t / 1.1) ** .5


def miado():
    t = tempo(.6); f = 520 + 380 * np.sin(np.pi * t / .6); p = np.cumsum(f) / T
    return sum(a * np.sin(2 * np.pi * h * p) for h, a in ((1, 1), (2, .6), (3, .35), (4, .2))) * np.sin(np.pi * t / .6) ** .7


n = 16 * T
x = vento(n, 60, 500, 2, .3) + vento(n, 700, 2200, 3, .05); canto(x, 15.4, 1700, 3000, .05, 12)
for s in (3.1, 11.4):                                   # gralha longe
    for k in range(3): por(x, s + k * .28, passa(np.sign(np.sin(2 * np.pi * (900 * tempo(.16) - 900 * tempo(.16) ** 2))), 600, 3000) * np.sin(np.pi * tempo(.16) / .16), .05)
gravar("ambiente_serra", x, .55)
x = vento(n, 90, 600, 2, .10); canto(x, 15.4, 700, 1100, .03, 14)
for s in (2, 4.2, 6.4): por(x, s, sino(392), .07)
for _ in range(40):                                     # conversa na praca, sem palavra nenhuma
    t = tempo(R.uniform(.12, .3)); f = R.uniform(110, 230)
    por(x, R.uniform(0, 15.6), passa(np.sign(np.sin(2 * np.pi * f * t)), 250, 1100) * np.sin(np.pi * t / t[-1]), .025)
gravar("ambiente_centro", x, .5)
onda = np.clip(np.sin(2 * np.pi * np.arange(n) / n * 3), 0, 1) ** 1.5 + .25
x = passa(ruido(n), 150, 3500) * onda * .35 + vento(n, 60, 350, 2, .12)
for s in (4.3, 4.8, 5.2, 12.1, 12.5):                   # gaivota
    t = tempo(.32); por(x, s, np.sin(2 * np.pi * np.cumsum(1500 + 700 * np.sin(np.pi * t / .32)) / T) * np.sin(np.pi * t / .32), .05)
gravar("ambiente_orla", x, .5)
x = vento(n, 80, 600, 2, .09); canto(x, 15.4, 2300, 3800, .05, 16)
for s, y, v in ((1.5, cacarejo(), .10), (7.2, mugido(), .10), (9.6, cacarejo(), .07), (13.5, mugido(), .06)): por(x, s, y, v)
t = np.arange(n) / T; x += np.sin(2 * np.pi * 4300 * t) * (np.sin(2 * np.pi * 17 * t) > .3) * .012
gravar("ambiente_fazenda", x, .5)
x = vento(n, 90, 500, 2, .07) + np.sin(2 * np.pi * 4500 * t) * (np.sin(2 * np.pi * 14 * t) > .4) * .014
for _ in range(260): por(x, R.uniform(0, 15.9), passa(ruido(int(.012 * T)), 900, 6000), R.uniform(.03, .22))   # fogueira
for _ in range(70):
    q = tempo(R.uniform(.12, .3)); f = R.uniform(120, 300)
    por(x, R.uniform(0, 15.6), passa(np.sign(np.sin(2 * np.pi * f * q)), 300, 1500) * np.sin(np.pi * q / q[-1]), .03)
for s in (5.0, 12.4):                                   # rojao longe
    q = tempo(.5); por(x, s, passa(ruido(len(q)), 60, 700) * np.exp(-q * 9), .3)
gravar("ambiente_festa", x, .5)
n = 8 * T
x = passa(ruido(n), 500, 9000) * .3 + passa(ruido(n), 120, 500) * .2
for _ in range(240): q = tempo(.03); por(x, R.uniform(0, 7.9), np.sin(2 * np.pi * R.uniform(900, 2600) * q) * np.exp(-q * 160), R.uniform(.03, .16))
gravar("ambiente_chuva", x, .5)

gravar("galinha", cacarejo(), .6); gravar("mugido", mugido(), .7); gravar("miado", miado(), .5)
t = tempo(.28); gravar("lata", (np.sin(2 * np.pi * 2093 * t) + .6 * np.sin(2 * np.pi * 3520 * t) + .4 * np.sin(2 * np.pi * 5274 * t)) * np.exp(-t * 16) + passa(ruido(len(t)), 3000, 9000) * np.exp(-t * 90) * .4, .5)
print("ok", sorted(p.name for p in SAIDA.glob("*.wav")))
