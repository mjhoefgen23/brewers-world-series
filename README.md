# Milwaukee Brewers • 2026 postseason

Open **Final-Project-Dashboard.html** in a browser. The charts, photographs and controls are embedded, so the dashboard works offline. Open **Pitching & WPA** or **Count & Contact** to explore the five pitchers and choose a headshot to see one pitcher. **All top 5** resets both tabs.

Each tab sizes itself to the window. On a narrow screen, the pitcher buttons move to the top and the plots stack vertically. On the pitch mix table, the red lines show the means for velocity and spin. Pitch types thrown only once or twice show the individual observations. Select a batted-ball category above the scatterplot to hide or show those points.

## Editing the project

Extract the ZIP before opening **final-project.Rproj** in RStudio. The main source is **Final-Project-Dashboard.qmd**. Use Render in RStudio or run `quarto render Final-Project-Dashboard.qmd` from the project folder.

The source uses R 4.1 or newer, Quarto with dashboard support, knitr, rmarkdown, dplyr, tidyr, ggplot2, plotly, bslib, htmltools and base64enc. To install missing packages in the R console, use the command below.

```r
install.packages(c("knitr", "rmarkdown", "dplyr", "tidyr", "ggplot2", "plotly", "bslib",
                   "htmltools", "base64enc"))
```

| File | What it contains |
| --- | --- |
| Final-Project-Dashboard.qmd | Five tabs, the pitcher selector, research questions, tables, charts and interpretation |
| analysis.R | The selection of the top five, rate calculations, plate appearance comparisons and checks |
| START-HERE-final-project-workspace.qmd | An optional walk-through of the analysis, using the same R script as the dashboard |
| statcast_combined.csv | The original MLB Statcast pitch data from [Baseball Savant](https://baseballsavant.mlb.com/statcast_search), unchanged |
| mlb_pitching_2026.csv | The five selected pitchers’ outs and earned runs, plus comparison values for hits, walks, strikeouts and batting average against |
| www/ | The five original headshots and the championship photograph |

## Checks behind the numbers

- **Selection.** The initial ranking uses all Milwaukee pitchers. Every chart, card and comparison uses the five WPA leaders or one of those five. Each Statcast row contributes its change in win expectancy from Milwaukee’s perspective.
- **Pitching lines.** The [Brewers’ official postseason table](https://www.mlb.com/brewers/stats/pitching/postseason-cumulative) provided innings and earned runs for 2026. The local file stores innings as outs. The five pitchers recorded 207 outs, seven earned runs, 36 hits, 17 walks and 60 strikeouts. The 36 hits came in 233 official at-bats. The combined ERA is 0.91 and WHIP is 0.77.
- **Pitch type.** There are 1,035 pitches and one automatic ball. The pitch-type WPA totals sum to +4.435. The automatic ball contributed −0.008, bringing overall WPA to +4.427. The count groups count that record once.
- **Starting counts.** Of 259 first pitches, 26 ended the plate appearance, three appearances were truncated and one involved a pitching change. The remaining 229 include 149 that began 0–1 and 80 that began 1–0. Use those totals for strikeouts and the 100 and 50 batted balls for hard-hit rates.
- **Putaway rate.** Following [MLB’s definition](https://www.mlb.com/glossary/statcast/putaway-percentage), the numerator is strikeouts on two-strike pitches. The five pitchers recorded 60 in 336 such pitches (17.9%).

The standalone file was assembled from the original Quarto export and the revised content, with an independent calculation of the displayed values. The R source includes checks for this dataset. Rendering it again may produce minor layout differences.
