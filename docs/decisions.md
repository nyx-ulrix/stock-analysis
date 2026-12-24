# Architecture decision records

The decisions that shape the code, with what each one costs. They were written up in December 2026 from the code and commit history. Where the reason was not recorded at the time, the record says so.

| # | Decision | Status |
| --- | --- | --- |
| [1](#adr-1-write-the-statistics-by-hand) | Write the statistics by hand | Accepted |
| [2](#adr-2-load-the-csv-once-into-a-dictionary-of-tuples) | Load the CSV once into a dictionary of tuples | Accepted |
| [3](#adr-3-find-trades-with-a-greedy-trough-and-peak-search) | Find trades with a greedy trough and peak search | Accepted |
| [4](#adr-4-recalculate-every-moving-average-window) | Recalculate every moving average window | Accepted |
| [5](#adr-5-draw-each-day-as-its-own-line) | Draw each day as its own line | Accepted |

## ADR 1: Write the statistics by hand

- **Context.** This was a programming fundamentals assignment.
- **Decision.** Mean, median, standard deviation, moving average and streaks use plain Python. matplotlib is only for drawing.
- **Consequences.** Each formula can be read and explained, and there is one package to install. In return, there is more code to check, and it would be slower than NumPy on much larger files.

## ADR 2: Load the CSV once into a dictionary of tuples

**25 September 2025**

- **Context.** Four analyses, written by different people, need the same data in one session.
- **Decision.** Read the file once, convert the values and return a tuple for each column. The commit history shows the change from lists to tuples; it doesn't record why.
- **Consequences.** Every module has the same input, and none can change it by accident. In return, all seven columns are held in memory although only four are used, and position i must mean the same day in each tuple.

## ADR 3: Find trades with a greedy trough and peak search

- **Context.** The app simulates buying low and selling high with full hindsight.
- **Decision.** Walk forward to a local low, buy, walk forward to a local high, sell, and continue on the next day. Lows decide when to buy and highs decide when to sell.
- **Consequences.** It takes one pass, and each trade can be pointed to on a chart. In return, the result isn't the maximum. When prices rise steadily it holds one position, although selling at a high and buying the next day's lower low would earn more. [Worked example](implementation.md#why-this-is-not-the-maximum)

## ADR 4: Recalculate every moving average window

- **Context.** Moving a window by one day drops one value and adds one, so a running total could do the work in O(n).
- **Decision.** Sum each window from scratch.
- **Consequences.** The code matches the definition, and rounding errors can't build up. In return, the time is O(n · k). For 1,193 days and a 50-day average that is about 57,000 additions, which is not noticeable. Why this was preferred is not recorded.

## ADR 5: Draw each day as its own line

- **Context.** A matplotlib line has one colour, and this chart needs a colour for each day.
- **Decision.** Plot every pair of neighbouring days as a separate line, and build the legend by hand so that each colour appears once.
- **Consequences.** The code is a simple loop. In return, the figure holds one object per day and gets slower to draw as the file grows. matplotlib's `LineCollection` would draw them as one object.
