# Implementation

How each analysis works, what it costs, and what it found. Written from the source code. For signatures and the CSV format, see the [reference](reference.md).

**Contents:** [The problem](#the-problem) · [Loading](#loading-the-data) · [Menu](#the-menu) · [Daily returns](#daily-returns) · [Moving average](#simple-moving-average) · [Max profit](#max-profit) · [Runs](#up-and-down-runs) · [Complexity](#complexity-summary) · [Testing](#how-it-was-tested) · [Limitations](#limitations)

## The problem

Given daily prices for one share, report how it moves, smooth its trend, find its streaks, and simulate trading it with perfect hindsight. The assignment was for a programming fundamentals module, so the calculations are written out rather than taken from a library.

### Not to be confused with Stock-Analysis-Toolkit

| | This repository | [Stock-Analysis-Toolkit](https://github.com/nyx-ulrix/Stock-Analysis-Toolkit) |
| --- | --- | --- |
| Module | INF1002 Programming Fundamentals | INF1008 Data Structures & Algorithms |
| Input | Daily share prices | Files of plain numbers |
| Purpose | Analyse a share | Measure the running time of algorithms |
| Structure | Analyses are imported modules sharing one loaded file | Each program is a separate process |

## Loading the data

Source: [Data_breakdown.py](../Scripts/Data_breakdown.py)

1. Build the path from the module's own location, so the app works from any folder.
2. Open the file with `csv.DictReader`, which names each value by its column.
3. Check that all seven required columns are in the header. Extra columns are ignored.
4. Append each value to its column's list: prices as `float`, volume as `int`, dates as text.
5. Convert the lists to tuples and return them in a dictionary.

Collecting into lists first matters. Tuples can't grow, so adding to one would copy it every time and make loading O(n²). This way it is O(n).

## The menu

Source: [main.py](../Scripts/main.py)

Each question is a loop that ends only on valid input. `int()` raises `ValueError` for text, and a range check covers the rest. `run_analysis()` calls the chosen module, and asks for the period first if the choice is the moving average. The outer loop continues on `y` or `yes`, in any case.

## Daily returns

Source: [Daily_returns.py](../Scripts/Daily_returns.py)

For each day after the first:

```
return[i] = (close[i] - close[i-1]) / close[i-1] × 100
```

| Statistic | Method |
| --- | --- |
| Mean | Sum divided by count |
| Median | Middle of the sorted returns, or the mean of the two middle values |
| Standard deviation | Square root of the mean squared distance from the mean (population form, dividing by n) |
| Win rate | Share of returns above zero |
| Longest streak | A counter that rises on each matching day and resets on any other |
| Cumulative return | Last close ÷ first close − 1 |

A day with no change is neither a win nor part of a streak. Sorting for the median makes this O(n log n); everything else is one pass.

The cumulative return isn't the sum of the daily returns, because percentages compound. For NVDA it is 1,924%.

## Simple moving average

Source: [SMA.py](../Scripts/SMA.py)

The average of the last k closes, for each day that has k days of history:

```python
for i in range(sma_period - 1, len(close_prices)):
    sma_value = sum(close_prices[i - sma_period + 1:i + 1]) / sma_period
```

This gives n − k + 1 values, starting on day k. The dates for the chart start at the same place, so the average lines up with the day it ends on. Each window is summed from scratch, so the time is O(n · k). A running total would reduce it to O(n).

A larger k gives a smoother line that reacts later. On NVDA the first five 50-day values are 6.43, 6.41, 6.40, 6.38 and 6.37.

## Max profit

Source: [Buy_Sell_Algorithmn.py](../Scripts/Buy_Sell_Algorithmn.py)

`StockTradingAlgorithm` starts with $1,000 and walks through the days once:

```
i = 0
while i is before the last day:
    while low[i] ≥ low[i+1]: i += 1         find a local low
    if i is the last day: stop
    shares = whole shares the cash can buy at low[i]
    if shares is 0: i += 1 and continue

    j = i + 1
    while high[j] ≤ high[j+1]: j += 1       find the next local high
    sell all shares at high[j]
    record the trade
    i = j + 1
```

```mermaid
stateDiagram-v2
    [*] --> Falling
    Falling --> Falling: next low is not higher
    Falling --> Holding: next low is higher, buy at the low
    Holding --> Holding: next high is not lower
    Holding --> Falling: next high is lower, sell at the high
    Falling --> [*]: last day
    Holding --> [*]: last day, sell at the high
```

**Every trade makes a profit.** The search stops at day i only if low[i] < low[i+1]. The sale is on day i + 1 or later at a high of at least high[i+1], and a day's high is never below its low. So the sale price is above the purchase price.

**Reinvestment.** The cash left after rounding down to whole shares is kept and joins the proceeds of the sale. On NVDA the first trade buys 172 shares at $5.78 on 6 January 2020 and sells at $6.32 on 13 January for a profit of $93.40.

**Cost.** i and j only move forward, so the time is O(n). Space is O(number of trades).

### Why this is not the maximum

With $1,000, take four days with lows 10, 11, 12, 13 and highs 14, 15, 16, 17.

| Plan | Trades | Final value |
| --- | --- | --- |
| The algorithm | Buy at 10, sell at 17 on day 4 | $1,700 |
| Better | Buy at 10, sell at 15 on day 2; buy at 12 on day 3, sell at 17 on day 4 | $2,125 |

The algorithm holds while the highs keep rising. It doesn't notice that the next day's low is below today's high, so selling and buying back would earn more.

The gap is large on real data. The app turns $1,000 into about **$31.5 trillion** over 267 trades on NVDA. A dynamic programme that looks for the best sequence under the same rules (buy at a low, sell at a high on a later day, never buy on a day of a sale), but allows part shares, reaches about **$7.96 quadrillion**. That check was run separately and isn't part of the repository.

Neither figure means anything as an investment result. Both assume knowledge of the future, exact fills at the day's extremes, no fees and unlimited shares to buy.

## Up and down runs

Source: [Upward_downward_runs.py](../Scripts/Upward_downward_runs.py)

`up_and_down_trend_cal` compares each close with the next, keeping the previous direction and the length of the current streak:

```mermaid
stateDiagram-v2
    [*] --> Flat
    Flat --> Up: higher, streak = 1
    Flat --> Down: lower, streak = 1
    Flat --> Flat: same
    Up --> Up: higher, streak + 1
    Down --> Down: lower, streak + 1
    Up --> Down: lower, save the up streak
    Down --> Up: higher, save the down streak
    Up --> Flat: same, save the up streak
    Down --> Flat: same, save the down streak
```

The transitions are written as `match` cases with guards. The two changes of direction come first, then the three "same price" cases, then the general up and down cases that continue a streak. The order matters: a change of direction would also match the general cases. After the loop, the streak still running is saved, so one that reaches the last day counts.

Example, closes 1 2 3 3 3 2 1 2 3 4:

| Move | 1→2 | 2→3 | 3→3 | 3→3 | 3→2 | 2→1 | 1→2 | 2→3 | 3→4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Code | 1 | 1 | 0 | 0 | 2 | 2 | 1 | 1 | 1 |
| Streak | 1 | 2 | 0 | 0 | 1 | 2 | 1 | 2 | 3 |

The longest up streak is 3 and the longest down streak is 2.

`plotgraph` draws each move as a two-point line: blue up, red down, grey unchanged. NVDA has 650, 540 and 2 of each.

## Complexity summary

n is the number of days and k the averaging period.

| Part | Time | Extra space |
| --- | --- | --- |
| Loading | O(n) | O(n) |
| Daily returns | O(n log n), from the sort | O(n) |
| Moving average | O(n · k) | O(n) |
| Max profit | O(n) | O(trades) |
| Runs | O(n) | O(n) |
| Runs chart | O(n) line objects | O(n) |

## How it was tested

`python Scripts/test_analysis.py` uses plain `assert` statements, and passes.

| Check | What it proves |
| --- | --- |
| Closes 100, 110, 99 give 10% and −10% | The return formula |
| The ten-price example above gives the codes shown | Direction codes, including unchanged days |
| Lows and highs 5, 4, 6, 3, 8 with $100 give trades on days 1 to 2 and 3 to 4, ending at $400 | Finding lows and highs, whole shares and reinvestment |
| On NVDA, the runs module and the returns module count the same number of up days | Two independent methods agree |

The charts, menus and error cases have no automated checks. The streak lengths are printed rather than returned, so they aren't asserted either. All four menu options were run by script on the NVDA file, with chart windows turned off, and gave the results in the [README](../README.md#results-on-nvda).

## Limitations

- **Very short files.** One row causes a division by zero in daily returns, because there are no moves to average. A file with a header and no rows fails when the date range is printed.
- **Bad files stop the app.** A missing column or a `null` price ends the program with a traceback.
- **Row order isn't checked.** A file with the newest day first gives reversed results without a warning.
- **Unadjusted for dividends.** The analyses use `Close`, not `Adj Close`.
- **Docstrings that don't match the code.** The trading module says shares can be bought and sold on the same day, but a sale is always at least one day later. The example in `SMA.py` uses a period of 3 and calls it a 5-day average.
- **Compiled files in Git.** `Scripts/__pycache__` is in `.gitignore`, but files committed earlier are still tracked.
