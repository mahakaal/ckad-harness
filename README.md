# ckad-harness

Un simulatore per l'esame **CKAD** (Certified Kubernetes Application Developer). Crea un cluster Kubernetes locale con *kind* e propone 78 scenari d'esercizio, ognuno con correzione automatica. Gli scenari sono distribuiti sui cinque domini del curriculum CKAD. Hai a disposizione un'interfaccia tmux simile a quella dell'esame vero: la domanda è sempre visibile a sinistra e il terminale sta a destra.

Ti serve solo **Docker Desktop** avviato. Nel container trovi già `kubectl`, `helm`, `kind`, `docker`, `vim` e `nano`.

## Avvio

```bash
git clone https://github.com/mahakaal/ckad-harness.git
cd ckad-harness
./sim              # la prima volta costruisce l'immagine e crea il cluster "ckad-sim", poi apre il workspace
```

| Comando | Cosa fa |
|---|---|
| `./sim` | apre il workspace tmux, creando il cluster se manca |
| `./sim shell` | apre una shell semplice, senza tmux |
| `./sim ckad <args>` | lancia un solo comando, per esempio `./sim ckad stats` |
| `./sim test` | esegue i test offline |
| `./sim build` | ricostruisce l'immagine |
| `./sim down` | elimina il cluster kind |
| `./sim purge` | elimina cluster, immagine e progressi salvati |

### Windows

Serve **Docker Desktop** con backend WSL2 e container Linux (l'impostazione predefinita). Al posto di `./sim` usa `sim.cmd`, che accetta gli stessi comandi e funziona sia da PowerShell sia da cmd:

```powershell
git clone https://github.com/mahakaal/ckad-harness.git
cd ckad-harness
.\sim.cmd              # equivale a ./sim
.\sim.cmd ckad stats   # equivale a ./sim ckad stats
```

- `sim.cmd` lancia `sim.ps1` con `-ExecutionPolicy Bypass`, quindi non devi cambiare la policy di PowerShell. Usa PowerShell 7 se è installato, altrimenti Windows PowerShell 5.1.
- Usa **Windows Terminal**: tmux, colori, mouse e i simboli della barra di stato funzionano bene. La vecchia console di cmd.exe può mostrare caratteri sbagliati.
- Il fuso orario di Windows viene convertito nel formato IANA (per esempio `Europe/Rome`) per il timer e lo storico. Per forzarlo: `$env:TZ = "Europe/Rome"` prima di lanciare `sim.cmd`.
- Il file `.gitattributes` mantiene i fine riga LF anche con `core.autocrlf=true`. Se hai clonato prima che esistesse e vedi errori come `$'\r': command not found`, riclona oppure lancia `git rm --cached -r . ; git reset --hard`. L'immagine rimuove comunque i CR durante la build.
- Il cluster kind gira nella VM WSL2 di Docker Desktop. Con meno di 4 GB assegnati a WSL2 il cluster può essere lento: il limite si cambia in `%UserProfile%\.wslconfig` (`[wsl2]` → `memory=6GB`).

## Il workspace

```
┌───────── domanda (40%) ─────────┬──────────── terminale (60%) ────────────┐
│ QUESTION 3 / 16  weight 6%      │ ckad [default] ~ $ k get pods           │
│ ■●●○○○⚑○○○○○○○○○                │                                         │
│ ─────────────────────           │                                         │
│ Run a parallel Job              │                                         │
│ In namespace batch-work ...     │                                         │
└─────────────────────────────────┴─────────────────────────────────────────┘
 CKAD   Q 3/16 │ ⚑ 1 │ ⏱ 01:23:45                          │ ^b m menu
```

- Il pannello della domanda **si aggiorna da solo** quando cambi task, quindi non devi spostare il focus per leggerlo. Lo scorri con la rotellina del mouse.
- La barra in basso mostra la domanda corrente, le domande segnate (⚑) e il timer. Il timer diventa rosso negli ultimi 15 minuti.
- Tutti i tasti funzionano **da qualsiasi pannello**:

| Tasto | Azione |
|---|---|
| `Ctrl-b m` oppure `F1` | menu contestuale |
| `Ctrl-b n` / `Ctrl-b p` | domanda successiva / precedente |
| `Ctrl-b g` | vai alla domanda N |
| `Ctrl-b f` | segna o togli il segno ⚑ alla domanda |
| `Ctrl-b l` | elenco delle domande, in un popup |
| `Ctrl-b c` / `Ctrl-b h` / `Ctrl-b S` | verifica / suggerimento / soluzione (in pratica) |
| `Ctrl-b P` | mette in pausa o riprende il timer |
| `Ctrl-b E` | termina l'esame e mostra il report |
| `Ctrl-b z` | allarga il terminale a tutto schermo (premi di nuovo per tornare) |
| `Ctrl-b Tab` | passa da un pannello all'altro |
| `Ctrl-b q` | esce |

La shell è già configurata come conviene il giorno dell'esame:
- `k` come alias di `kubectl`, con completamento automatico
- `$do` vale `--dry-run=client -o yaml` e `$now` vale `--force --grace-period 0`
- `kn <ns>` cambia il namespace corrente
- vim è impostato per lo YAML
- il prompt mostra il namespace corrente

## Pratica

```bash
ckad list                 # scenari divisi per dominio, con il tuo punteggio migliore
ckad start helm           # basta un prefisso o una parte dell'id
ckad random network       # scenario casuale non ancora superato, filtrabile per dominio
ckad check                # correzione: ✔/✘ per ogni controllo, con il motivo
ckad hint                 # suggerimenti progressivi, più link alla documentazione
ckad solution             # soluzione commentata
ckad solve                # applica la soluzione
ckad reset                # pulisce lo scenario
ckad stats                # progressi per dominio e storico degli esami
```

Esempio di correzione:

```
  ✔ Job checksum exists                                 10 pt
  ✘ completions is 4                                    15 pt
      ↳ expected '4', got '1'
  Score 85/100  ████████████████████░░░░  NOT YET
```

## Simulazione d'esame

```bash
ckad exam start                          # 16 task, 120 minuti
ckad exam start --tasks 6 --duration 45  # versione breve
ckad exam start --domain network         # solo un dominio
ckad exam start --assist                 # permette check e hint durante l'esame
ckad exam start --fresh                  # privilegia gli scenari che non hai ancora superato
```

- I task vengono scelti **in proporzione ai pesi CKAD**: Design 20%, Deployment 20%, Observability 15%, Configuration & Security 25%, Networking 20%. Viene presa al massimo una variante per argomento.
- **Tutti gli ambienti vengono preparati all'inizio, in parallelo.** Quando passi da una domanda all'altra il lavoro fatto resta com'è e niente viene resettato.
- La modalità predefinita è realistica: niente `check`, `hint` o `solution` finché l'esame non è finito.
- `ckad exam end` corregge tutto e mostra il report: punteggio per task, per dominio, verdetto (soglia 66%) e l'elenco dei controlli mancati. Lo storico finisce in `ckad stats`.
- Alla fine di ogni esame viene salvato anche un **report Markdown** nella cartella `reports/` del repo, con data e ora nel nome (per esempio `reports/ckad-2026-12-25_15-10.md`). Contiene i punteggi, i controlli mancati e i task da ripassare, a partire da quelli che pesano di più. Per gli esami già fatti: `ckad exam report --save-all`.

## Domini e scenari

78 scenari che coprono tutti gli argomenti del curriculum CKAD, con 2–3 varianti per argomento. In un esame viene estratta **una sola variante per argomento**, quindi ogni simulazione è bilanciata e diversa dalla precedente.

| Dominio (peso) | Argomenti e varianti |
|---|---|
| **Application Design and Build** (20%) — 16 | immagini: build, export, build-arg · Job: base, indexed, da riparare · CronJob: base, suspend/timeZone · multi-container: sidecar nativo, sidecar classico, adapter · init container: contenuto, attesa di un Service · volumi: PVC, PV statico · tipi di workload: DaemonSet, StatefulSet |
| **Application Deployment** (20%) — 15 | rolling update: maxSurge/maxUnavailable, pause/resume, Recreate · rollback: precedente, revisione specifica · canary: rilascio, promozione · blue/green: switch, Service di anteprima · Helm: install/upgrade/uninstall, values/template, rollback · Kustomize: overlay, patch e configMapGenerator · HPA |
| **Observability and Maintenance** (15%) — 15 | probe: HTTP/TCP/startup, exec · probe da riparare: liveness, readiness · log: crash, multi-container · eventi · `kubectl top` · troubleshooting: immagine/risorse, CrashLoopBackOff, OOMKilled, ConfigMap mancante · `kubectl debug` con container effimero · API deprecate: Deployment/Ingress/HPA, PDB/CronJob |
| **Environment, Configuration and Security** (25%) — 19 | ConfigMap: env/file, envFrom da env-file, aggiornamento e immutable · Secret: env/volume/decodifica, envFrom e imagePullSecrets · securityContext: base, capabilities e precedenza · RBAC: Role, riparazione, ClusterRole · ServiceAccount con token proiettato · ResourceQuota: risorse, conteggio oggetti · requests/limits: quota da rispettare, QoS Guaranteed · CRD: uso, ricerca · Pod Security: restricted, baseline |
| **Services and Networking** (20%) — 13 | Service: ClusterIP/NodePort, porte con nome, cambio di tipo · Service da riparare: selettore, targetPort · DNS e Service headless · Ingress: host/path, TLS, riparazione · NetworkPolicy: 3-tier, egress con DNS, namespaceSelector · NetworkPolicy tramite label |

`ckad list` mostra l'elenco completo con il tuo punteggio migliore. I file che chiedono le domande stanno in `/opt/course/<id>/`, che viene conservato tra una sessione e l'altra.

### Come prepararsi con il simulatore

1. Fai **tutti gli scenari almeno una volta** in pratica (`ckad random`), leggendo `ckad solution` anche quando li superi: spesso c'è un modo più veloce.
2. Poi passa agli esami completi con `ckad exam start --fresh`: privilegia le varianti che non hai ancora superato.
3. Ripeti finché non superi regolarmente il **66%** con tempo avanzato. `ckad stats` mostra i domini più deboli; `ckad exam start --domain <dominio>` li allena in modo mirato.

## Riferimento comandi

Tutti i comandi si lanciano dentro il workspace, oppure dall'host con `./sim ckad <comando>`. Gli id degli scenari accettano un prefisso o una parte unica del nome (`ckad start rollback-rev`).

### Pratica

| Comando | Alias | Cosa fa |
|---|---|---|
| `ckad list [dominio] [--json]` | `ls` | elenco degli scenari con il punteggio migliore |
| `ckad start <id\|random> [--domain D]` | `s` | prepara uno scenario e mostra la domanda |
| `ckad random [dominio]` | `r` | scenario casuale, preferendo quelli non ancora superati |
| `ckad question` | `q` | mostra di nuovo la domanda corrente |
| `ckad check [--json]` | `c` | corregge il lavoro: ✔/✘ per ogni controllo, con il motivo |
| `ckad hint [--all]` | `h` | suggerimento successivo (o tutti), con i link alla documentazione |
| `ckad solution` | | soluzione di riferimento commentata |
| `ckad solve` | | applica la soluzione di riferimento |
| `ckad reset [id]` | | pulisce lo scenario corrente o quello indicato |
| `ckad reset --all [--yes]` | | pulisce tutti gli scenari |
| `ckad status` | `st` | cosa è in corso (pratica o esame) |
| `ckad stats` | | progressi per dominio e storico degli esami |

### Esame

| Comando | Alias | Cosa fa |
|---|---|---|
| `ckad exam start [--tasks N] [--duration MIN] [--domain D]... [--assist] [--fresh]` | | avvia una simulazione (predefinito: 16 task, 120 minuti) |
| `ckad exam list` | | tutte le domande, con segni e timer |
| `ckad exam question` | | mostra la domanda corrente |
| `ckad next` / `ckad prev` | `n` / `p` | domanda successiva / precedente (il lavoro resta) |
| `ckad goto N` | `g N` | vai alla domanda N |
| `ckad flag [N]` | `f` | segna o togli il segno a una domanda |
| `ckad exam pause` / `resume` / `toggle-pause` | | ferma o riprende il timer |
| `ckad exam end [--yes] [--keep]` | | corregge tutto e mostra il report (`--keep` non pulisce le risorse) |
| `ckad exam report [--save\|--save-all]` | | mostra di nuovo l'ultimo report, oppure salva in Markdown l'ultimo esame o tutti |
| `ckad exam abort` | | annulla l'esame senza correggerlo |

Opzioni di `exam start`: `--domain` si può ripetere; `--assist` abilita `check`, `hint` e `solution` durante l'esame; `--fresh` sceglie per prime le varianti non ancora superate.

### Cluster e manutenzione

| Comando | Cosa fa |
|---|---|
| `ckad cluster up [--images\|--no-images] [--no-addons]` | crea il cluster `ckad-sim`, precarica le immagini e installa metrics-server |
| `ckad cluster status` | stato dei nodi e del contesto |
| `ckad cluster images` | ricarica le immagini precaricate sui nodi |
| `ckad cluster addons` | reinstalla metrics-server |
| `ckad cluster down [--yes]` | elimina il cluster |
| `ckad doctor` | controlla l'ambiente e suggerisce le correzioni |
| `ckad validate [--jobs N] <id...\|--all>` | verifica gli scenari: setup → correzione < 100 → soluzione → correzione = 100 → pulizia |
| `ckad ids` / `ckad domains` | elenco degli id / dei domini |
| `ckad welcome` / `ckad version` | schermata iniziale / versione |

### Launcher sull'host (`./sim`, su Windows `.\sim.cmd`)

| Comando | Cosa fa |
|---|---|
| `./sim` oppure `./sim workspace` | apre il workspace tmux, costruendo l'immagine e creando il cluster se mancano |
| `./sim shell` | shell semplice nel container, senza tmux |
| `./sim ckad <args>` | esegue un solo comando `ckad` |
| `./sim build` | ricostruisce l'immagine |
| `./sim test` | esegue i test offline |
| `./sim down` | elimina il cluster kind |
| `./sim purge` | elimina cluster, immagine e progressi salvati |
| `./sim help` | aiuto del launcher |

## Note

- Il cluster si chiama `ckad-sim` (contesto `kind-ckad-sim`), ha 2 nodi e usa Kubernetes v1.35.8. È separato da `cka-cluster`. Per cambiare versione usa `CKAD_K8S_VERSION`.
- metrics-server viene installato alla creazione del cluster, se c'è rete, così `kubectl top` funziona.
- Non c'è un ingress controller: per l'Ingress viene corretto l'oggetto, non il traffico.
- Il comando `ckad doctor` controlla l'ambiente e propone la correzione per ogni problema trovato.
- Per scrivere nuovi scenari vedi [docs/SCENARIOS.md](docs/SCENARIOS.md).
