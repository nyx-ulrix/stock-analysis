# Stock Analysis Toolkit

**A console app that reads daily share prices from a CSV and answers four questions about them.**

[**Live demo**](https://stocks.liewjiaen.com) · [Implementation](docs/implementation.md) · [Architecture](docs/architecture.md) · [Decisions](docs/decisions.md) · [Function reference](docs/reference.md) · [Guide and FAQ](docs/guide.md)

![Python 3.10+](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)
![matplotlib](https://img.shields.io/badge/matplotlib-3.x-11557C)
![No pandas](https://img.shields.io/badge/statistics-hand--written-417E38)
![INF1002](https://img.shields.io/badge/coursework-INF1002-555555)

A price history holds simple answers that are tedious to work out by hand: how much does this share move in a day, what is the trend, how long do its streaks last, and what could perfect hindsight have earned? This app works them out from any Yahoo Finance style CSV. The statistics and algorithms are written in plain Python, without pandas or NumPy calls. Five years of NVIDIA (NVDA) prices are included.

![Demo: a scripted run through all four analyses](docs/media/demo.gif)

[Watch the full recording](docs/media/demo.mp4), a replay of a real scripted run made by [make_media.py](docs/make_media.py)

Built as a group project for **INF1002 Programming Fundamentals** by group P15-8, September to October 2025. Fixes, a self-check and documentation followed in December 2026.

> The similarly named [Stock-Analysis-Toolkit](https://github.com/nyx-ulrix/Stock-Analysis-Toolkit) repository is a different project. It benchmarks sorting, FFT and other algorithms and has no share prices in it. [How the two differ](docs/implementation.md#not-to-be-confused-with-stock-analysis-toolkit).

## Contents

[Features](#features) · [Screenshots](#screenshots) · [Results on NVDA](#results-on-nvda) · [Skills demonstrated](#skills-demonstrated) · [System diagram](#system-diagram) · [Data flow](#data-flow) · [Engineering trade-offs](#engineering-trade-offs) · [Tech stack](#tech-stack) · [Quickstart](#quickstart) · [Configuration](#configuration) · [Testing](#testing) · [Project structure](#project-structure) · [Documentation](#documentation) · [Credits](#credits)

## Features

| # | Analysis | What it shows | Output |
| --- | --- | --- | --- |
| 1 | Daily returns | Day-to-day % change of the close: mean, median, standard deviation, best and worst day, win rate, longest streaks and cumulative return | Console |
| 2 | Simple moving average | The close with an N-day average over it; you choose N | Chart and first five values |
| 3 | Max profit | $1,000 traded with hindsight: buy at each local low, sell at the next local high, reinvest everything | Every trade in a table |
| 4 | Up and down runs | Days up and down and the longest streak of each, with each day of the price line coloured by direction | Chart and counts |

You can run as many analyses as you like in one session, and add another share by dropping its CSV into `Datasets/`.

## Screenshots

| Daily returns | Max profit trades |
| --- | --- |
| ![Daily returns statistics in the console](docs/media/terminal-daily-returns.png) | ![Max profit trade table](docs/media/terminal-max-profit.png) |
| **50-day moving average** | **Up and down runs** |
| ![Close price with a 50-day simple moving average](docs/media/sma.png) | ![Close price coloured by up and down days](docs/media/runs.png) |

## Results on NVDA

2 January 2020 to 27 September 2024, 1,193 trading days:

| Measure | Value |
| --- | --- |
| Mean and median daily return | 0.31% and 0.33% |
| Standard deviation | 3.44% |
| Best and worst day | +24.37% and −18.45% |
| Up, down and unchanged days | 650, 540 and 2 (54.5% up) |
| Longest up and down streak | 10 and 7 days |
| Buy and hold | +1,924% |
| Hindsight trading | $1,000 becomes about $31.5 trillion over 267 trades |

The last row is not a strategy. It trades at each day's exact low and high, already knowing the days ahead, with no fees and no limit on order size. It is also not the highest possible figure: [the greedy rule can miss better sequences of trades](docs/implementation.md#why-this-is-not-the-maximum).

## Skills demonstrated

- **Python fundamentals:** modules, a class with state, tuples and dictionaries, and `match` with guards ([Upward_downward_runs.py](Scripts/Upward_downward_runs.py)).
- **Data handling:** CSV parsing with a column check and typed values ([Data_breakdown.py](Scripts/Data_breakdown.py)).
- **Statistics from first principles:** mean, median, standard deviation, win rate and streaks ([Daily_returns.py](Scripts/Daily_returns.py)).
- **Algorithms:** a sliding-window average ([SMA.py](Scripts/SMA.py)), a greedy trough-and-peak search ([Buy_Sell_Algorithmn.py](Scripts/Buy_Sell_Algorithmn.py)) and a streak-counting state machine.
- **Visualisation:** matplotlib time series with real dates.
- **Usability and checks:** menus that ask again after invalid input ([main.py](Scripts/main.py)), a one-click Windows launcher and a self-check that compares two modules with each other ([test_analysis.py](Scripts/test_analysis.py)).

## System diagram

```mermaid
flowchart LR
    BAT["Windows launcher (.bat)"] --> MAIN
    CSV[("Datasets/*.csv<br/>daily prices")] --> DB["Data_breakdown.py<br/>load and check"]
    DB -- "dictionary of tuples" --> MAIN["main.py<br/>menus"]
    MAIN -- "1" --> DR["Daily_returns.py"]
    MAIN -- "2" --> SMA["SMA.py"]
    MAIN -- "3" --> BS["Buy_Sell_Algorithmn.py"]
    MAIN -- "4" --> UD["Upward_downward_runs.py"]
    DR --> CON["Console"]
    BS --> CON
    SMA --> CON
    UD --> CON
    SMA --> PLT["Chart window"]
    UD --> PLT
```

## Data flow

1. `main.py` lists the CSV files in `Datasets/` and asks for one.
2. `get_data_tuples()` reads it once, checks the seven required columns and returns a dictionary of tuples, one per column.
3. The menu passes that dictionary to the chosen analysis, which prints its results or opens a chart.
4. The menu returns, and the loaded data is used again. Nothing is written to disk.

[Full architecture](docs/architecture.md)

## Engineering trade-offs

| Choice | Benefit | Cost |
| --- | --- | --- |
| [Statistics written by hand](docs/decisions.md#adr-1-write-the-statistics-by-hand) | Every formula is visible, and there is one dependency | More code, and slower than NumPy on large files |
| [Prices held in tuples](docs/decisions.md#adr-2-load-the-csv-once-into-a-dictionary-of-tuples) | One analysis can't alter the data for the next | The whole file stays in memory |
| [Greedy trading rule](docs/decisions.md#adr-3-find-trades-with-a-greedy-trough-and-peak-search) | One pass, and every trade is easy to follow | Doesn't find the true maximum |
| [Recalculate each window](docs/decisions.md#adr-4-recalculate-every-moving-average-window) | Short, and no rounding error builds up | O(n · k) rather than O(n) |
| [One line per day in the runs chart](docs/decisions.md#adr-5-draw-each-day-as-its-own-line) | Each day gets its own colour | 1,192 line objects for the bundled data |

## Tech stack

| Layer | Technology |
| --- | --- |
| Language | Python 3.10 or newer, for `match` |
| Standard library | `csv`, `os`, `datetime` |
| Charts | matplotlib, the only third-party package |
| Launcher | Windows batch file |

## Quickstart

**Windows, one click.** Install [Python 3.10 or newer](https://www.python.org/downloads/) and tick "Add python.exe to PATH". Then double-click **`Click me to run stock analysis project.bat`**. It installs matplotlib if needed and starts the app.

**Any system:**

```bash
git clone https://github.com/nyx-ulrix/stock-analysis-project.git
cd stock-analysis-project
python -m pip install -r requirements.txt
python Scripts/main.py
```

A session looks like this:

```text
Select a CSV file (1-1): 1
Date Range: 2020-01-02 to 2024-09-27

1. Daily Returns Analysis
2. Simple Moving Average (SMA) Analysis
3. Max Profit calculation
4. Upward/Downward Runs Analysis

Select analysis type (1-4): 1
Mean Daily Return: 0.31%
Median Daily Return: 0.33%
Standard Deviation of Daily Returns: 3.44%
```

## Configuration

There are no settings files, environment variables or accounts, and the app makes no network calls. The average's period is asked for on screen. The starting capital is one number in the code; [the guide](docs/guide.md#change-the-starting-capital-for-max-profit) shows where. To use another share, [add its CSV](docs/guide.md#2-analyse-another-stock).

There is nothing to deploy: the app runs locally.

## Testing

```bash
python Scripts/test_analysis.py
```

It prints `all checks passed`. The checks use small worked examples and the NVDA file. [What they cover](docs/implementation.md#how-it-was-tested)

## Project structure

```text
Click me to run stock analysis project.bat   one-click launcher (Windows)
requirements.txt                              matplotlib
Datasets/NVDA_daily_data.csv                  sample data, Yahoo Finance format
Scripts/
  main.py                    dataset picker and analysis menu
  Data_breakdown.py          CSV loader and column check
  Daily_returns.py           option 1
  SMA.py                     option 2
  Buy_Sell_Algorithmn.py     option 3
  Upward_downward_runs.py    option 4
  test_analysis.py           self-check
docs/                        documentation, media and the media script
```

## Documentation

| Document | Contents |
| --- | --- |
| [implementation.md](docs/implementation.md) | Each algorithm step by step, with complexity, results and limitations |
| [architecture.md](docs/architecture.md) | Modules, data contract, control flow and errors |
| [decisions.md](docs/decisions.md) | The design decisions and what each one costs |
| [reference.md](docs/reference.md) | CSV format and every function |
| [guide.md](docs/guide.md) | Tutorials, how-to guides, development, troubleshooting and FAQ |

## Credits

Group project by INF1002 group P15-8. The commit history shows who worked on each part. The sample prices are in Yahoo Finance's export format.
