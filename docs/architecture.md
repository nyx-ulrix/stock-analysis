# Architecture

One Python process, one loaded file and four independent analysis modules. The menu is the only part that knows about all of them.

## Modules

| Module | Responsibility | Imports |
| --- | --- | --- |
| [main.py](../Scripts/main.py) | Menus, input validation and dispatch | All the modules below |
| [Data_breakdown.py](../Scripts/Data_breakdown.py) | Finds and parses a CSV | `csv`, `os` |
| [Daily_returns.py](../Scripts/Daily_returns.py) | Return statistics | None |
| [SMA.py](../Scripts/SMA.py) | Moving average and chart | matplotlib |
| [Buy_Sell_Algorithmn.py](../Scripts/Buy_Sell_Algorithmn.py) | Hindsight trades and summary table | None |
| [Upward_downward_runs.py](../Scripts/Upward_downward_runs.py) | Streaks and coloured chart | matplotlib |

The analyses never import each other. The two console-only modules work without matplotlib when imported directly, but `main.py` imports all four, so the app itself needs it.

## Data contract

`get_data_tuples()` returns a dictionary of seven tuples of equal length. Position i in each one is the same trading day.

| Key | Type | Read by |
| --- | --- | --- |
| `dates` | `str`, `YYYY-MM-DD` | SMA, trades, runs |
| `close_prices` | `float` | Returns, SMA, runs; its length sets the number of days for trades |
| `low_prices` | `float` | Trades (buying) |
| `high_prices` | `float` | Trades (selling) |
| `open_prices`, `adj_close_prices` | `float` | Loaded, not used |
| `volumes` | `int` | Loaded, not used |

Rows are expected oldest first. The loader doesn't sort or check the order.

## A session

```mermaid
sequenceDiagram
    actor User
    participant Main as main.py
    participant Load as Data_breakdown
    participant Mod as Analysis module
    Main->>User: list of CSV files
    User->>Main: 1
    Main->>Load: get_data_tuples(name)
    Load-->>Main: dictionary of tuples
    loop until the answer is not y or yes
        Main->>User: four options
        User->>Main: choice
        Main->>Mod: run with the dictionary
        Mod->>User: text, chart or both
        Main->>User: run another?
    end
```

A chart window blocks the program until it is closed, then the menu returns.

## Errors

| Situation | Handling |
| --- | --- |
| Not a number, or out of range, in a menu | Message, then the question again |
| Moving average period of 0 or less | Message, then the question again |
| Period longer than the data | Message, then back to the menu |
| No CSV files, or no `Datasets/` folder | Message, then the program ends |
| Missing column | `KeyError` naming the required columns; the program stops |
| A value that isn't a number | `ValueError`; the program stops |
| A date in another format | `ValueError` when a chart is drawn |

The loader raises errors and `main.py` doesn't catch them, so a bad file ends the program with a traceback. The [troubleshooting table](guide.md#troubleshooting) lists what each one means.

## Adding an analysis

1. Create a module in `Scripts/` with a function that takes the dictionary.
2. Import it in `main.py`.
3. Add a line to `display_analysis_menu()` and raise the upper limit.
4. Add its title to the list and a branch in `run_analysis()`.
5. Add a check to [test_analysis.py](../Scripts/test_analysis.py).
