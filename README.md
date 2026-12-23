# Money Talks Coach · ARA 3997

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="Money Talks Coach logo">

**Hands-on coach for family money education with weekly challenges and progress tracking.** Crystal, local-first, trilingual (EN/PT/ES).

## What it does

Hands-on coach for family money education with weekly challenges and progress tracking. The demo is offline and deterministic: same input, same output, every time.

- A weekly challenge works when the amount is small enough to repeat every week.
- Record progress the same day: adherence percent is honest only with real entries.
- Missed a week? Restart the count, keep the amount: streaks rebuild faster than budgets.
- Raise the weekly amount only after two full weeks at the current level.

![Screenshot](assets/print.png)

## Run it

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:39970> — EN by default, PT/ES in the selector (preference saved).

## Real example (deterministic demo)

Inputs (see `exemplo/entrada.json`):

- **Weekly challenge amount** = `75`
- **Weeks in the challenge** = `12.0`
- **Weeks completed so far** = `6.0`
- **Success rate so far (%)** = `75.0`

Outputs:

- **Challenge target total**: `900.0`
- **Set aside so far**: `337.5`
- **Adherence so far (%)**: `50.0`
- **Still to go**: `562.5`

```console
$ ./bin/ara3997 demo
Money Talks Coach
{"agent": "ara3997", "name": "Money Talks Coach", "inputs": [75, 12.0, 6.0, 75.0], "result": [900.0, 337.5, 50.0, 562.5]}
$ ./bin/ara3997 calculate 75 12.0 6.0 75.0 3
```

![Headline figure by variant](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3997","port":39970}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Architecture

Single Crystal program: pure calculation core, CLI, and a stdlib `HTTP::Server` bound to `127.0.0.1` only. The trilingual page (EN default, PT, ES, preference saved in `localStorage`) is embedded in the binary; the same formula runs in the browser, the CLI and `POST /api/calculate`, and specs pin all three to the same numbers.

## Privacy

Local-first and private: no account, no cloud, no telemetry, no external requests. Your financial numbers never leave this machine; export and import are local JSON files you control.

## Honest limits

Educational organization tool only: no personalized financial advice, no bank connection, no promise of return, and no product, investment, loan, tax or insurance recommendation for your case. Every number is one you type, rates are assumptions you choose, and scenarios are arithmetic, not forecasts. Real decisions need your own research and, when it matters, a qualified professional and official sources (bank statements, contracts, tax authority, insurer).

## Tests

`make check` runs `crystal tool format --check`, `crystal spec` (core math with a hand-checked financial case, variant factor, validation, educational limits in the three languages, local export/import, trilingual page, accessibility example - skip link, visible focus, aria-live, reduced motion, alt text - linked READMEs, deterministic chart), the demo, a chart diff and a clean build.

## License

MIT © 2026 allyxzs. Part of the ARA family (39xx · Personal Finance & Everyday Economy).
