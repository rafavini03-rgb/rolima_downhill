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
print("ok", sorted(p.name for p in SAIDA.glob("*.wav")))
