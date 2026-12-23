# Treinador de Conversas sobre Dinheiro · ARA 3997

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="Treinador de Conversas sobre Dinheiro logo">

**Treinador prático de educação financeira em família com desafios semanais e registro de progresso.** Crystal, local-first, trilingual (EN/PT/ES).

## O que faz

Treinador prático de educação financeira em família com desafios semanais e registro de progresso. A demo é offline e determinística: mesma entrada, mesma saída, sempre.

- Desafio semanal funciona quando o valor é pequeno o bastante para repetir toda semana.
- Registre o progresso no mesmo dia: o percentual de adesão só é honesto com registros reais.
- Perdeu uma semana? Recomece a contagem, mantenha o valor: sequência se reconstrói mais rápido que orçamento.
- Suba o valor semanal só depois de duas semanas completas no nível atual.

![Print da interface](assets/print.png)

## Como rodar

Você precisa do [Crystal](https://crystal-lang.org/install/) 1.10+ (sem shards, só stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Depois abra <http://127.0.0.1:39970> — EN by default, PT/ES in the selector (preference saved).

## Exemplo real (demo determinística)

Entradas (see `exemplo/entrada.json`):

- **Valor do desafio semanal** = `75`
- **Semanas do desafio** = `12.0`
- **Semanas concluídas até aqui** = `6.0`
- **Taxa de acerto até aqui (%)** = `75.0`

Saídas:

- **Meta total do desafio**: `900.0`
- **Guardado até aqui**: `337.5`
- **Adesão até aqui (%)**: `50.0`
- **Ainda falta**: `562.5`

```console
$ ./bin/ara3997 demo
Money Talks Coach
{"agent": "ara3997", "name": "Money Talks Coach", "inputs": [75, 12.0, 6.0, 75.0], "result": [900.0, 337.5, 50.0, 562.5]}
$ ./bin/ara3997 calculate 75 12.0 6.0 75.0 3
```

![Figura principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3997","port":39970}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitetura

Programa Crystal único: núcleo de cálculo puro, CLI e `HTTP::Server` da stdlib só em `127.0.0.1`. A página trilíngue (EN padrão, PT, ES, preferência salva em `localStorage`) vai embutida no binário; a mesma fórmula roda no navegador, na CLI e no `POST /api/calculate`, e os specs prendem os três aos mesmos números.

## Privacidade

Local e privado: sem conta, sem nuvem, sem telemetria, sem requisições externas. Seus números financeiros nunca saem desta máquina; exportação e importação são arquivos JSON locais que você controla.

## Limites honestos

Ferramenta educativa de organização apenas: sem recomendação financeira personalizada, sem conectar conta bancária, sem promessa de retorno e sem recomendação de produto, investimento, empréstimo, imposto ou seguro para o seu caso. Cada número é digitado por você, as taxas são premissas que você escolhe e cenários são aritmética, não previsão. Decisões reais pedem sua própria pesquisa e, quando importa, profissional qualificado e fontes oficiais (extratos, contratos, receita, seguradora).

## Testes

`make check` roda `crystal tool format --check`, `crystal spec` (matemática do núcleo com caso financeiro conferido à mão, variante, validação, limites educativos nos três idiomas, exportação/importação locais, página trilíngue, exemplo de acessibilidade - skip link, foco visível, aria-live, movimento reduzido, textos alternativos - READMEs linkados, gráfico determinístico), a demo, diff do gráfico e build limpo.

## Licença

MIT © 2026 allyxzs. Part of the ARA family (39xx · Personal Finance & Everyday Economy).
