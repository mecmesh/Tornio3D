# Tornio parallelo · simulatore 3D

Simulatore 3D di un tornio parallelo per la scuola, con un tornio CNC nella stessa stanza.
Ideato da **Federico Celli** · ISI Garfagnana · Laboratorio di macchine utensili.

**▶ Apri il simulatore: https://mecmesh.github.io/Tornio3D/**

## Cosa si può fare

- Tornire un pezzo vero con carro, slitta trasversale e carrellino superiore, ognuno con il suo tamburo graduato (1 divisione = 0,1 mm).
- Usare 4 utensili (sgrossatore, troncatore, bareno, godronatore), la contropunta, la punta da centri e la punta elicoidale.
- Usare i cicli automatici, il refrigerante e l'avanzamento automatico, regolando velocità e avanzamento con le leve del cambio e della scatola Norton.
- Misurare il pezzo, vedere il disegno quotato e salvare o caricare il lavoro e gli esercizi.
- Comandarlo con un joystick o un controller Xbox (vedi [JOYSTICK.md](JOYSTICK.md)).
- Usarlo in **realtà virtuale** con Meta Quest, con i controller o con le **mani**: prendi i volantini e li giri (il carro segue subito la mano), prendi il pezzo e ne vedi il disegno quotato, fai scorrere la contropunta sul bancale e sposti a mano le leve del cambio velocità e della scatola Norton.
- Spostarti nella stanza senza controller: per pochi passi cammini; per andare più lontano punti uno dei cerchi sul pavimento (mandrino, carro, contropunta, banco, tornio CNC) e fai il pizzico, oppure giri il **palmo in su**, punti con le dita dove vuoi andare e fai il pizzico (teletrasporto).
- Il pannello dei comandi in VR sta vicino a te, in basso a destra, e ti segue quando ti sposti: premi i pulsanti **toccandoli con la punta dell'indice**, come su uno schermo. Ha le stesse funzioni del pannello normale, divise in schede (Comandi, Pezzo, Utensili, Movimento, Avanzamento, Contropunta, Cicli).
- Quando afferri un volantino, il suo tamburo graduato compare **dietro il pezzo** e resta nella tua visuale: guardi il pezzo e leggi il tamburo insieme.
- Aprire il tornio CNC (simulatore del controllo in stile Haas) nella stessa stanza.

## Come si usa

| Dove | Come |
|---|---|
| **Online** | Apri https://mecmesh.github.io/Tornio3D/ con Chrome o Edge. |
| **Senza internet** | Scarica [`distribuzione/Tornio3D.html`](distribuzione/Tornio3D.html): è un solo file e contiene tutto. Aprilo con Chrome o Edge. |
| **Meta Quest** | Apri https://mecmesh.github.io/Tornio3D/ nel browser del visore e premi il pulsante della VR. La realtà virtuale funziona solo con un indirizzo `https://`. |

Il manuale è in [Manuale-Tornio3D.pdf](Manuale-Tornio3D.pdf).

## Cartelle

- `index.html`: il programma (usa `lib/three-r170.js` e `haas/`).
- `distribuzione/`: il file unico da dare agli studenti e gli script per Windows.
- `versioni/`: tutte le versioni (V1 … V14).
- `crea-distribuzione.py`: ricrea `distribuzione/Tornio3D.html` da `index.html`.

## Licenza

© 2026 Federico Celli · [Creative Commons BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.it).
Puoi usarlo, copiarlo e modificarlo, alle seguenti condizioni:
- devi citare l'autore;
- non puoi usarlo per scopi commerciali;
- se lo modifichi, devi condividerlo con la stessa licenza.

La grafica 3D usa [three.js](https://threejs.org) (licenza MIT, © three.js authors).

Il simulatore del tornio CNC è un progetto didattico: non è un prodotto Haas Automation e non è collegato né approvato da Haas Automation. "Haas" è un marchio dei rispettivi proprietari e qui è usato solo per indicare lo stile del controllo simulato.
