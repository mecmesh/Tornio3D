# Crea "distribuzione/Tornio3D.html": un solo file con dentro anche la libreria 3D,
# da dare agli studenti (funziona senza internet, basta aprirlo con Chrome o Edge).
# Se trova il simulatore del tornio CNC Haas, lo mette dentro lo stesso file (stanza unica con i due torni).
# Uso:  python crea-distribuzione.py
import os, base64, shutil, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
HAAS_DIR = os.path.join(os.path.expanduser('~'), 'Desktop', 'Lezioni', 'hass sim')
HAAS = os.path.join(HAAS_DIR, 'distribuzione', 'TornioCNC-Haas.html')

html = open(os.path.join(here, 'index.html'), encoding='utf-8').read()
lib = open(os.path.join(here, 'lib', 'three-r170.js'), encoding='utf-8').read()
tag = '<script src="lib/three-r170.js"></script>'
assert html.count(tag) == 1, 'riga della libreria non trovata in index.html'
html = html.replace(tag, '<script>\n' + lib + '</script>')

# simulatore Haas: prima lo ricrea dal suo progetto (così è sempre l'ultima versione), poi lo incorpora
if os.path.exists(os.path.join(HAAS_DIR, 'crea-distribuzione.py')):
    subprocess.run([sys.executable, os.path.join(HAAS_DIR, 'crea-distribuzione.py')], check=False)
if os.path.exists(HAAS):
    data = open(HAAS, 'rb').read()
    os.makedirs(os.path.join(here, 'haas'), exist_ok=True)
    shutil.copyfile(HAAS, os.path.join(here, 'haas', 'TornioCNC-Haas.html'))   # per le prove con il server locale
    inject = '<script>window.__HAAS_B64="' + base64.b64encode(data).decode('ascii') + '";</script>\n'
    assert html.count('</head>') == 1
    html = html.replace('</head>', inject + '</head>')
    print('Incluso il simulatore Haas:', HAAS, f'({len(data)//1024} KB)')
else:
    print('ATTENZIONE: simulatore Haas non trovato in', HAAS, '- il tornio CNC non si potrà aprire')

os.makedirs(os.path.join(here, 'distribuzione'), exist_ok=True)
out = os.path.join(here, 'distribuzione', 'Tornio3D.html')
open(out, 'w', encoding='utf-8').write(html)
print('Creato', out, f'({len(html)//1024} KB)')
