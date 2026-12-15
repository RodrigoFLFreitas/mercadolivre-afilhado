# Fallback: playbook com a `agent-browser` CLI (legado)

> **Este NAO e o caminho principal.** Desde a v2.0.0 a skill dirige o WebApp
> pela [`playwright-cli`](../SKILL.md) — mais rapida (paramDlg em ~3s contra
> ~11s), com espera event-driven de verdade e sem os tres gotchas de operacao
> listados no fim deste arquivo. Use este playbook so quando a `playwright-cli`
> nao estiver disponivel na maquina e nao der para instalar.

Tudo que e do PROTHEUS — gate do `probat-harness.json`, precedencia de
`emp`/`fil`, run mudo, teto de ~60KB do XML, exclusao do arquivo no `Fechar`,
erro do `__CUSERID` — vale igual nos dois caminhos e esta so no
[SKILL.md](../SKILL.md). Aqui fica so o que muda de comando.

## Diferencas de mecanica

A `agent-browser` nao tem `run-code`, entao **nao existe `waitFor`**: cada
espera vira POLL DE SHELL sobre `snapshot`, com deadline do perfil e bail em
erro. E os TITULOS dos dialogos nao sao alcancaveis pelo `wait --text` (ele
olha `innerText`, e o titulo Protheus e canvas) — o poll tem de grepar um
CONTROLE distintivo da tela alvo.

| Playwright-cli | agent-browser |
|---|---|
| `-s=probat` | `--session probat` |
| `snapshot` | `snapshot -i` (interativos) / `snapshot` (arvore completa) |
| `eval "el => el.value" eN` | `get value '@eN'` / `is visible '@eN'` |
| `click eN` / `fill eN "v"` / `select eN "v"` | `click '@eN'` / `fill '@eN' "v"` / `select '@eN' "v"` |
| `type "texto"` | `keyboard type "texto"` |
| `mousemove x y` + `mousedown` + `mouseup` | `mouse move x y` + `mouse down left` + `mouse up left` |
| `resize 1600 900` | `set viewport 1600 900` |
| `screenshot --filename=<p>` | `screenshot <p>` |
| `--raw snapshot --filename=<p>` (+ diff) | `diff snapshot` |
| `run-code` + `waitFor` | poll de shell sobre `snapshot` |
| (sem clipboard) | `clipboard read` |
| `dialog-accept` / `dialog-dismiss` | `dialog status` / `dialog accept` |

## S0 — abrir sessao

```bash
# open DESANEXADO + validacao por get url: em shell nao-interativa ele pode
# nunca devolver o terminal, mesmo abrindo a sessao
( agent-browser --session probat --headed open "<webappUrl>" >/dev/null 2>&1 & )
for _ in $(seq 1 30); do
  agent-browser --session probat get url >/dev/null 2>&1 && break
  sleep 2
done
agent-browser --session probat get url            # DEVE ser a <webappUrl>
agent-browser --session probat set viewport 1600 900
agent-browser --session probat wait --load networkidle
agent-browser --session probat snapshot -i        # confirma startup por TEXTO
```

`headless: false` no perfil -> `--headed` no `open` (vale para a sessao
inteira). `headless: true` -> omitir (headless e o default da CLI).

Nao usar `set viewport <w> <h> 2` (retina): a imagem dobra e a conta de
coordenada quebra.

## S1/S2 — startup + espera do paramDlg

```bash
agent-browser --session probat snapshot -i
agent-browser --session probat fill '@e5' "U_runTestCompras"
agent-browser --session probat click '@e7'        # botao Ok
```

```bash
# poll ate o paramDlg (Confirmar) OU erro, deadline paramboxSec
start=$SECONDS
while [ $((SECONDS-start)) -lt $paramboxSec ]; do
  snap=$(agent-browser --session probat snapshot 2>&1)
  echo "$snap" | grep -qi "Confirmar" && break
  echo "$snap" | grep -qiE "InterFunctionCall|ERR0032|does not exist|cannot find function" && { echo "ERRO no startup"; break; }
  sleep 2
done
```

Medido no CCM: paramDlg detectado em ~11s (o poll so olha a cada 2s).

## S3 — dialogo de parametros

```bash
agent-browser --session probat snapshot -i               # refs
agent-browser --session probat get value '@e9'           # valor atual
agent-browser --session probat fill '@e9' "<valor>"
agent-browser --session probat select '@e11' "<suite>"
agent-browser --session probat screenshot <WorkDir>/shots/s3-paramdlg-preenchido.png
agent-browser --session probat click '@e14'              # Confirmar
```

Fallback teclado, quando o `fill` nao pega no canvas: clicar no campo por
coordenada, `press Control+a`, `keyboard type "<valor>"`, `press Tab`.

Fallback de clique, quando o overlay nao expoe o botao:

```bash
agent-browser --session probat mouse move <x> <y>
agent-browser --session probat mouse down left
agent-browser --session probat mouse up left
```

## S4 — aguardar o run

```bash
# poll ate o veredito (Copiar XML) OU erro, deadline runSec
start=$SECONDS; state=TIMEOUT
while [ $((SECONDS-start)) -lt $runSec ]; do
  snap=$(agent-browser --session probat snapshot 2>&1)
  echo "$snap" | grep -qi "Copiar XML" && { state=VERDICT; break; }
  echo "$snap" | grep -qiE "InterFunctionCall|ERR0032|does not exist|cannot find function" && { state=ERROR; break; }
  sleep 3
done
```

```powershell
# PowerShell — mesmo poll
$deadline = (Get-Date).AddSeconds($runSec); $state = "TIMEOUT"
do {
  $snap = agent-browser --session probat snapshot 2>&1 | Out-String
  if ($snap -match "Copiar XML") { $state = "VERDICT"; break }
  if ($snap -match "InterFunctionCall|ERR0032|does not exist|cannot find function") { $state = "ERROR"; break }
  Start-Sleep -Seconds 3
} until ((Get-Date) -gt $deadline)
```

Medido no CCM: veredito em ~22s. O loop e de shell — o agente gasta 1 turno,
nao um por poll. Harness antigo (sem tela de veredito): detectar "tela
estatica" com `diff snapshot` sem mudanca em 2 checagens seguidas.

## S5 — capturar o XML pelo canal tela

**Canal snapshot da aba XML (headed E headless, sem clipboard — preferido):**

```bash
agent-browser --session probat snapshot -i        # refs dos botoes/abas
agent-browser --session probat click '@eN'        # ref do botao/aba "XML"
agent-browser --session probat snapshot -i        # -> "textbox [ref=eM]: <?xml ..."
```

**Alternativa por clipboard (so headed):** clicar `Copiar XML` no rodape e ler
o clipboard. Em WebApp servido por `http://` (origem insegura),
`navigator.clipboard` e `undefined` no browser e o `clipboard read` da CLI
falha com `Cannot read properties of undefined (reading 'readText')` — mas o
`CopyToClipBoard` do Protheus grava no clipboard do **SO**:

```powershell
$xml = Get-Clipboard -Raw          # Windows
```
```bash
pbpaste                            # macOS
xclip -o -selection clipboard      # Linux
```

Em modo headless o Chromium NAO integra o clipboard do SO — usar o canal
snapshot.

A validacao de integridade e a mesma do caminho principal: comeca em `<?xml`,
termina em `</testsuites>`, `<testcase>` bate com o `tests=` do raiz.

## S6 — fechar

```bash
agent-browser --session probat close
```

## Gotchas exclusivos da agent-browser

| Sintoma | Causa | Fix |
|---|---|---|
| `open` NAO retorna (estoura o timeout do tool), mas a sessao subiu e navegou | comportamento do `open` em shell nao-interativa — nao desanexa. Independe de versao (visto em `0.24.1` e `0.34.0`) e de daemon duplicado (reproduz com UM daemon) | rodar o `open` desanexado (`( agent-browser ... open <url> >/dev/null 2>&1 & )`) e validar com poll de `get url` — medido em 17/08/2026 (`0.34.0`), a sessao respondeu em **1s** enquanto o `open` seguia pendurado por mais de 8min. NAO matar daemons por causa disso |
| `open` reporta ✓ mas `get url` = `about:blank`; warning "Daemon version mismatch, restarting" em TODA chamada | multiplas instalacoes do agent-browser no PATH (npm global + nvm, versoes diferentes) -> daemons DUPLICADOS; as chamadas alternam entre eles e o estado se perde | matar todos os processos `agent-browser-win32-x64.exe` (ou equivalente do SO) + chromes de `~/.agent-browser/browsers`, deixar UM daemon renascer; alinhar as instalacoes na mesma versao; SEMPRE validar `get url` apos `open` |
| Ref `@e5` some do comando no PowerShell ("Element not found" / "Missing arguments") | `@e5` sem aspas e interpretado como splatting | sempre quotar: `fill '@e5' "U_runTestCotacao"` |
| `wait --text "<titulo do dialogo>"` nunca casa e estoura ~30s | titulo Protheus e pintado no CANVAS, nao e `innerText` | poll de `snapshot` grepando um CONTROLE (`Confirmar`, `Copiar XML`); `wait --text` so ve a tela de STARTUP, que e HTML real |
| `text=...` cru ou `:has-text()` em `is`/`get` retorna false/0 | engine de seletor nao suportado | usar refs do `snapshot -i` |
| `find text "X"` clica no alvo em vez de so procurar | a action default do `find` e o clique | nao usar `find` como detector |
| `clipboard read` falha (`undefined reading 'readText'`) | WebApp em `http://` — `navigator.clipboard` indisponivel | canal snapshot da aba XML; ou clipboard do SO em headed |
| Clipboard do SO nao recebe o "Copiar XML" | modo headless — Chromium usa clipboard interno | canal snapshot da aba XML |
| Comandos da CLI dando timeout | dialog JS pendente no browser | `dialog status` / `dialog accept` |

Hardening opcional: `AGENT_BROWSER_ALLOWED_DOMAINS="<host-do-webapp>"`
restringe a navegacao ao appserver. Para forcar headed por env,
`AGENT_BROWSER_HEADED=1`.
