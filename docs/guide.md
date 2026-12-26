# Guide: tutorials, how-tos, development, troubleshooting

## Tutorials

### 1. Your first analysis

1. Install Python 3.10 or newer. On Windows tick **Add python.exe to PATH** in the installer.
2. Double-click `Click me to run stock analysis project.bat`, or run:
   ```bash
   python -m pip install -r requirements.txt
   python Scripts/main.py
   ```
3. At **Select a CSV file**, type `1` for `NVDA_daily_data.csv` and press Enter. The app prints the date range it loaded.
4. At **Select analysis type**, type `1` (Daily Returns). You get the mean, median and spread of daily % moves, the best and worst day, the share of up days, the longest streaks and the return over the whole period.
5. Answer `y` to run another analysis, choose `2`, and enter `50` as the SMA period. A chart window opens with the close price and the 50-day average. Close the window to get back to the menu.
6. Answer `n` to quit.

### 2. Analyse another stock

The app reads any CSV in `Datasets/` that has these columns (the Yahoo Finance "Historical Data" download format):

```text
Date,Open,High,Low,Close,Adj Close,Volume
2020-01-02,5.96875,5.99775,5.918,5.99775,5.97312,237536000
```

1. Go to `https://finance.yahoo.com/quote/<TICKER>/history`, pick a range, frequency **Daily**, and download the CSV.
2. Save it into `Datasets/`, for example `Datasets/AAPL.csv`.
3. Run the app. The new file appears in the list (sorted by name); pick its number.

Rules the loader enforces:

- All seven column names must be present (extra columns are ignored).
- `Date` must be `YYYY-MM-DD`; the charts parse it.
- Prices must be numbers and `Volume` a whole number. Rows with `null` (Yahoo sometimes writes these for holidays) must be deleted first.
- Rows must be in date order, oldest first.

## How-to guides

### Run from any folder

`main.py` and `Data_breakdown.py` locate `Datasets/` relative to their own file, so `python Scripts/main.py`, `cd Scripts && python main.py` and the batch file all work.

### Change the starting capital for max profit

In `Scripts/Buy_Sell_Algorithmn.py`, `run_trading_algorithm()` creates `StockTradingAlgorithm(init_capital=1000)`. Change the number.

### Save a chart instead of showing it

The chart windows have a save button (the disk icon). To save without a window, run with a non-interactive backend and call `plt.savefig()`; `docs/make_media.py` shows how it swaps `plt.show` for a function that saves the figure.

### Use the analyses from your own script

```python
import sys; sys.path.insert(0, "Scripts")
from Data_breakdown import get_data_tuples
import Daily_returns, Upward_downward_runs

data = get_data_tuples("NVDA_daily_data.csv")
returns = Daily_returns.daily_retrun_calculator(data["close_prices"])
trend = Upward_downward_runs.up_and_down_trend_cal(data["close_prices"])
```

### Regenerate the screenshots and video

```bash
python -m pip install imageio-ffmpeg   # only if ffmpeg is not on PATH
python docs/make_media.py
```

It answers the menus with a fixed script, captures the real console output and figures, and writes `docs/media/`. It takes about a minute.

## Development

There is no build step. Install matplotlib, edit a module in `Scripts/` and run the app.

| Task | Command |
|---|---|
| Run the self-check | `python Scripts/test_analysis.py` |
| Run without chart windows | Set `MPLBACKEND=Agg` first |
| Script a whole session (macOS, Linux, Git Bash) | `printf '1\n1\nn\n' \| python Scripts/main.py` |

Run the self-check before you commit. To add a fifth analysis, follow [the steps in the architecture guide](architecture.md#adding-an-analysis). Python writes compiled files to `Scripts/__pycache__`, and older ones are still tracked by Git, so leave them out of your commit.

## Browser demo

`demo/` runs the program in a browser with [Pyodide](https://pyodide.org) (Python compiled to WebAssembly). The Python files are used as they are; nothing runs on a server.

| File | What it does |
| --- | --- |
| `index.html` | Shows the output and charts, and takes the typed answers |
| `worker.js` | Loads Pyodide from a CDN, copies in the project's files and runs the menu. `input()` waits for the page, and `plt.show()` sends its chart there |
| `config.js` | Title, start file, settings and the list of files to load. Add new scripts or datasets here |
| `serve.py` | Local preview: `python demo/serve.py`, then open the printed address |
| `nginx.conf` and the root `Dockerfile` | Hosting. The two `Cross-Origin` headers are required; without them the page can't wait for input |

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `'python' is not recognized` | Python is not on PATH. Reinstall and tick **Add python.exe to PATH**, or run with `py Scripts/main.py`. |
| The batch window opens and closes at once | Run it from a terminal to see the error: `cmd /k "Click me to run stock analysis project.bat"`. |
| `No CSV files found in the Datasets folder.` | The `Datasets/` folder is missing or has no `.csv` files. Put it next to `Scripts/`. |
| `KeyError: CSV file must contain columns: [...]` | The header row is missing a column or spells it differently (for example `Adj. Close`). Rename the header. |
| `ValueError: could not convert string to float: 'null'` | Delete the rows with `null` values. |
| `ValueError: Invalid isoformat string` when a chart opens | The `Date` column is not `YYYY-MM-DD`. Re-save it in that format. |
| `SyntaxError` near `match` | Python is older than 3.10. Upgrade. |
| No chart window appears | matplotlib is using a non-GUI backend (common over SSH or in WSL). Use a desktop session, or save charts as above. |
| `SMA period N is longer than the dataset` | Pick a period no longer than the number of rows. |

## FAQ

**Is the max-profit result a real trading strategy?**
No. It knows each day's low and the coming highs in advance and trades at those exact prices, with no fees, spreads or slippage. That is why it reaches about $31.5 trillion from $1,000 on NVDA. It isn't the highest possible figure either: [the greedy rule can miss better trades](implementation.md#why-this-is-not-the-maximum).

**Why do the daily-returns and runs analyses both report streaks?**
They count the same thing two ways: daily returns from the sign of each % change, the runs module from comparing consecutive closes. The test checks that they agree (650 up days, longest up streak 10, longest down streak 7 on NVDA).

**Why not pandas?**
The project was a programming-fundamentals assignment, so the statistics, SMA and streak logic are written out by hand.

**Does it use Adjusted Close?**
It loads it but every analysis uses `Close` (and `High` / `Low` for max profit). On NVDA the difference is the small dividend adjustment; the 2021 and 2024 splits are already reflected in both columns of the Yahoo export.
