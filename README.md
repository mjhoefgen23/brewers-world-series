# Milwaukee Brewers 2026 postseason dashboard

**[View the interactive dashboard](https://mjhoefgen23.github.io/brewers-world-series/)**

I made this dashboard for a class project about the Brewers' 2026 World Series run. It focuses on the five Brewers pitchers with the highest postseason win probability added (WPA). Choose a pitcher's photo to see his results, or select **All top 5** to see them together.

## Research questions

1. Which five Brewers pitchers had the highest total WPA in the 2026 postseason?
2. Which pitch type contributed the most WPA for each pitcher, and how often did he throw it?
3. How did strikeout and hard-hit rates differ after a first-pitch strike (0–1) versus a first-pitch ball (1–0)?

The **Pitching & WPA** tab shows pitch location, pitch mix, velocity and spin. The **Count & Contact** tab compares starting counts and batted balls. Definitions and full references are in the dashboard's other tabs.

## Data and project files

The pitch records came from MLB Statcast through [Baseball Savant](https://baseballsavant.mlb.com/statcast_search). Innings pitched and earned runs came from the [Brewers' postseason pitching statistics](https://www.mlb.com/brewers/stats/pitching/postseason-cumulative). The dashboard uses Milwaukee's perspective for WPA and limits its comparisons to the top five pitchers.

| File | Purpose |
| --- | --- |
| `index.html` | Published dashboard on GitHub Pages |
| `Final-Project-Dashboard.qmd` | Quarto dashboard source |
| `analysis.R` | Data preparation and calculations |
| `statcast_combined.csv`, `mlb_pitching_2026.csv` | Pitch data and pitching lines used by the project |
| `www/` | Images used by the dashboard |
| `START-HERE-final-project-workspace.qmd` | Walk-through of the analysis |
| `final-project.Rproj` | RStudio project file |

To work with the source, download the repository and keep these files together. Open `final-project.Rproj` in RStudio and render `Final-Project-Dashboard.qmd`. The source requires R, Quarto with dashboard support, and the R packages `knitr`, `rmarkdown`, `dplyr`, `tidyr`, `ggplot2`, `plotly`, `bslib`, `htmltools` and `base64enc`. The project ZIP also includes a standalone `Final-Project-Dashboard.html` that opens without R.

## AI assistance

I set the project's direction, cleaned the data, and made rough drafts of the visuals. I relied heavily on Gemini for code beyond what we had learned in class, including the clickable pitcher selector and display fixes. ChatGPT helped refine the research questions, check statistics, and revise the code and HTML in the later version. The dashboard's **Resources** tab has my fuller statement and references.
