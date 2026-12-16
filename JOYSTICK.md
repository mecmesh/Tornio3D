# Joystick per il simulatore di tornio parallelo

Specifiche per costruire un pannello comandi fisico (volantini a scatti e pulsanti), da collegare via USB al PC che fa girare il simulatore (`Tornio3D.html`, aperto con Chrome o Edge).

## Comandi del pannello

| Comando | Componente consigliato | Cosa fa nel simulatore |
|---|---|---|
| Volantino carro (Z) | encoder rotativo con scatti, manopola grande | ogni scatto sposta il carro di **0,1 mm** |
| Volantino slitta trasversale (X) | encoder rotativo con scatti | ogni scatto sposta l'utensile di **0,05 mm sul raggio**, cioè 0,1 mm sul diametro |
| Volantino cannotto (facoltativo) | encoder rotativo | ogni scatto sposta il cannotto di **0,5 mm**, solo in modalità USB seriale |
| Avvio / arresto mandrino | pulsante | accende e spegne il mandrino |
| Emergenza | pulsante a fungo | arresto di emergenza; premendolo di nuovo si ripristina |
| Avanzamento automatico | pulsante | avanzamento longitudinale verso il mandrino |
| Stop avanzamento | pulsante | ferma l'avanzamento automatico |
| Refrigerante | pulsante o interruttore | acceso / spento |
| Utensile T1, T2, T3, T4 | 4 pulsanti, oppure un selettore a 4 posizioni | ruota la torretta sulla stazione scelta |
| Contropunta | pulsante | avvicina / allontana la contropunta |
| Misura pezzo | pulsante | mostra / nasconde le quote |

Si può costruire anche solo una parte del pannello: il minimo utile sono i due volantini, avvio/arresto ed emergenza.

## Modo A — "tastiera" (il più semplice)

La scheda si presenta al PC come una tastiera USB e "scrive" i tasti del simulatore. Non servono driver né impostazioni: funziona appena collegata.

Schede adatte: Arduino **Leonardo**, **Micro**, **Pro Micro** (ATmega32U4). Non va bene Arduino Uno, che non può fare da tastiera.

| Azione | Tasto da inviare |
|---|---|
| Volantino Z, uno scatto verso il mandrino | `u` |
| Volantino Z, uno scatto verso la contropunta | `i` |
| Volantino X, uno scatto verso l'asse (toglie materiale) | `o` |
| Volantino X, uno scatto in uscita | `p` |
| Avvio / arresto mandrino | spazio |
| Emergenza | `Esc` |
| Avanzamento automatico | `f` |
| Stop avanzamento | `s` |
| Refrigerante | `c` |
| Utensile T1 … T4 | `1` … `4` |
| Contropunta | `t` |
| Misura pezzo | `m` |

Note:
- Va inviato **un tasto per ogni scatto** (pressione e rilascio), non un tasto tenuto premuto.
- Mentre si scrive in un campo del pannello (ad esempio il nome dello studente) i tasti non comandano la macchina: basta cliccare sulla vista 3D.

### Esempio (Arduino Leonardo, modo tastiera)

Librerie: `Keyboard` (già inclusa nell'IDE Arduino) ed `Encoder` di Paul Stoffregen (si installa dal Gestore librerie).

```cpp
#include <Keyboard.h>
#include <Encoder.h>

// Encoder: sul Leonardo i pin con interrupt sono 0, 1, 2, 3, 7
Encoder encZ(2, 3);          // volantino carro
Encoder encX(0, 1);          // volantino trasversale
const long IMPULSI_PER_SCATTO = 4;   // la maggior parte degli encoder con scatti dà 4 impulsi per scatto

struct Pulsante { uint8_t pin; char tasto; bool prima; unsigned long t; };
Pulsante pulsanti[] = {
  {4,  ' ',     HIGH, 0},   // avvio / arresto mandrino
  {5,  KEY_ESC, HIGH, 0},   // emergenza (fungo)
  {6,  'f',     HIGH, 0},   // avanzamento automatico
  {8,  's',     HIGH, 0},   // stop avanzamento
  {9,  'c',     HIGH, 0},   // refrigerante
  {10, '1',     HIGH, 0},   // T1
  {11, '2',     HIGH, 0},   // T2
  {12, '3',     HIGH, 0},   // T3
  {A0, '4',     HIGH, 0},   // T4
  {A1, 't',     HIGH, 0},   // contropunta
  {A2, 'm',     HIGH, 0},   // misura
};
const int N = sizeof(pulsanti) / sizeof(pulsanti[0]);
long scattiZ = 0, scattiX = 0;

void setup() {
  for (int i = 0; i < N; i++) pinMode(pulsanti[i].pin, INPUT_PULLUP);   // pulsante tra pin e GND
  Keyboard.begin();
}

void loop() {
  long z = encZ.read() / IMPULSI_PER_SCATTO;
  while (z > scattiZ) { Keyboard.write('i'); scattiZ++; }   // se il verso è sbagliato, scambia 'i' e 'u'
  while (z < scattiZ) { Keyboard.write('u'); scattiZ--; }

  long x = encX.read() / IMPULSI_PER_SCATTO;
  while (x > scattiX) { Keyboard.write('o'); scattiX++; }   // se il verso è sbagliato, scambia 'o' e 'p'
  while (x < scattiX) { Keyboard.write('p'); scattiX--; }

  for (int i = 0; i < N; i++) {
    bool ora = digitalRead(pulsanti[i].pin);
    if (ora != pulsanti[i].prima && millis() - pulsanti[i].t > 30) {   // antirimbalzo 30 ms
      pulsanti[i].t = millis();
      pulsanti[i].prima = ora;
      if (ora == LOW) Keyboard.write(pulsanti[i].tasto);               // invia alla pressione
    }
  }
}
```

**Attenzione:** una scheda in modo tastiera scrive davvero sul PC. Mentre la si programma conviene tenere scollegati i pulsanti, oppure aggiungere un interruttore "abilita" letto nel `setup()`.

## Modo B — "USB seriale" (con luci di ritorno)

La scheda manda righe di testo sulla porta seriale e il simulatore risponde con lo stato della macchina, così sul pannello si possono accendere delle spie (mandrino acceso, emergenza, collisione…).

- Funziona con **qualsiasi Arduino** (anche Uno) e con Chrome o Edge.
- Nel simulatore: sezione **Joystick esterno**, pulsante **Collega joystick (USB)**, poi si sceglie la porta. Va ripetuto ogni volta che si riapre la pagina.
- Impostazioni della porta: **115200 baud**, righe terminate da `\n`.

### Dal joystick al simulatore

| Riga | Significato |
|---|---|
| `Z+n` / `Z-n` | n scatti del volantino carro: `+` verso la contropunta, `-` verso il mandrino |
| `X+n` / `X-n` | n scatti del volantino trasversale: `+` verso l'asse, `-` in uscita |
| `Q+n` / `Q-n` | n scatti del cannotto (0,5 mm l'uno), con la contropunta avvicinata |
| `KEY:SPINDLE` | avvio / arresto mandrino (alterna) |
| `KEY:START` / `KEY:STOP` | mandrino acceso / spento |
| `KEY:ESTOP` | emergenza (alterna) |
| `KEY:FEED` / `KEY:FEEDSTOP` | avanzamento automatico / stop |
| `KEY:COOL` | refrigerante |
| `KEY:T1` … `KEY:T4` | cambio utensile |
| `KEY:TAIL` | avvicina / allontana contropunta |
| `KEY:DRILL` | foratura automatica con la contropunta |
| `KEY:MEASURE` | misura pezzo |
| `KEY:ZEROZ` | azzera Z sulla faccia del pezzo |

### Dal simulatore al joystick

Il simulatore manda una riga solo quando qualcosa cambia.

| Riga | Significato |
|---|---|
| `HELLO` | collegamento riuscito |
| `SPINDLE:0` / `SPINDLE:1` | mandrino spento / acceso |
| `ESTOP:0` / `ESTOP:1` | emergenza non attiva / attiva |
| `COOL:0` / `COOL:1` | refrigerante |
| `TOOL:1` … `TOOL:4` | utensile in lavoro |
| `COLL` | collisione o fermo macchina (ad esempio per far lampeggiare una spia o suonare un cicalino) |

### Esempio (Arduino Uno, modo seriale)

```cpp
#include <Encoder.h>

Encoder encZ(2, 3);                  // sull'Uno solo i pin 2 e 3 hanno interrupt:
Encoder encX(4, 5);                  // il secondo encoder funziona in polling (va bene a mano)
const long IMPULSI_PER_SCATTO = 4;
const uint8_t P_MANDRINO = 6, P_EMERG = 7, P_AVANZ = 8, P_STOP = 9;
const uint8_t LED_MANDRINO = 10, LED_EMERG = 11, LED_COLL = 12;
long scattiZ = 0, scattiX = 0;
bool prima[4] = {HIGH, HIGH, HIGH, HIGH};
const uint8_t pin[4] = {P_MANDRINO, P_EMERG, P_AVANZ, P_STOP};
const char* cmd[4] = {"KEY:SPINDLE", "KEY:ESTOP", "KEY:FEED", "KEY:FEEDSTOP"};
String riga = "";
unsigned long collFino = 0;

void setup() {
  Serial.begin(115200);
  for (int i = 0; i < 4; i++) pinMode(pin[i], INPUT_PULLUP);
  pinMode(LED_MANDRINO, OUTPUT); pinMode(LED_EMERG, OUTPUT); pinMode(LED_COLL, OUTPUT);
}

void loop() {
  long z = encZ.read() / IMPULSI_PER_SCATTO;
  if (z != scattiZ) { Serial.print(z > scattiZ ? "Z+" : "Z-"); Serial.println(abs(z - scattiZ)); scattiZ = z; }
  long x = encX.read() / IMPULSI_PER_SCATTO;
  if (x != scattiX) { Serial.print(x > scattiX ? "X+" : "X-"); Serial.println(abs(x - scattiX)); scattiX = x; }

  for (int i = 0; i < 4; i++) {
    bool ora = digitalRead(pin[i]);
    if (ora != prima[i]) { delay(15); prima[i] = ora; if (ora == LOW) Serial.println(cmd[i]); }
  }

  while (Serial.available()) {                       // messaggi dal simulatore
    char c = Serial.read();
    if (c == '\n') {
      if (riga == "SPINDLE:1") digitalWrite(LED_MANDRINO, HIGH);
      if (riga == "SPINDLE:0") digitalWrite(LED_MANDRINO, LOW);
      if (riga == "ESTOP:1")   digitalWrite(LED_EMERG, HIGH);
      if (riga == "ESTOP:0")   digitalWrite(LED_EMERG, LOW);
      if (riga == "COLL")      collFino = millis() + 1500;
      riga = "";
    } else if (c != '\r') riga += c;
  }
  digitalWrite(LED_COLL, millis() < collFino ? HIGH : LOW);
}
```

## Consigli per il progetto

- **Encoder:** ne servono con scatti (detent), ad esempio 20 o 24 scatti per giro. Su una manopola grande, con un disco graduato stampato in 3D, sembrano veri tamburi graduati. Nel simulatore il carro fa 200 divisioni per giro (20 mm) e la slitta trasversale 100 divisioni per giro (10 mm sul diametro).
- **Collegamenti:** pulsanti tra pin e GND, con `INPUT_PULLUP`; niente resistenze esterne.
- **Accessibilità:** pulsanti grandi e ben distanziati, colori diversi per funzione (verde avvio, rosso emergenza), un incavo o un rilievo al tatto sui comandi principali. Una base pesante o con piedini antiscivolo aiuta chi ha meno forza o precisione nei movimenti.
- **Sicurezza:** il pannello comanda solo il simulatore. Il fungo di emergenza è comunque un buon modo per abituarsi al gesto.
