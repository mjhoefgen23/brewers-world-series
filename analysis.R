# Milwaukee's 2026 postseason, from Statcast rows to the three research questions.
# Run from the RStudio project directory. No downloads are needed.
library(dplyr)

# Q1. Rank the entire staff once, then use just the five leaders in every view.
# The input also contains other clubs and some duplicated games outside Milwaukee.
raw <- read.csv("statcast_combined.csv", na.strings = c("", "NA"),
                stringsAsFactors = FALSE, fileEncoding = "UTF-8")
mil <- raw |>
  filter(game_year == 2026, game_type %in% c("F", "D", "L", "W"),
         (home_team == "MIL" & inning_topbot == "Top") |
         (away_team == "MIL" & inning_topbot == "Bot")) |>
  select(game_pk, game_date, inning, at_bat_number, pitch_number, pitcher,
         player_name, home_team, balls, strikes, type, description, events,
         pitch_name, release_speed, release_spin_rate, plate_x, plate_z,
         launch_speed, launch_angle, launch_speed_angle, bb_type, delta_home_win_exp) |>
  distinct() |>
  arrange(game_pk, at_bat_number, pitch_number) |>
  mutate(
    # Positive changes always favor Milwaukee. Negative changes remain negative.
    brewers_wpa = if_else(home_team == "MIL", delta_home_win_exp, -delta_home_win_exp),
    wpa = brewers_wpa,
    ev = coalesce(events, ""),
    is_k = ev %in% c("strikeout", "strikeout_double_play"),
    is_walk = ev %in% c("walk", "intent_walk"),
    is_hit = ev %in% c("single", "double", "triple", "home_run"),
    # One official at-bat per qualifying PA, even when the play records two outs.
    is_ab = is_hit | is_k | ev %in% c("field_out", "force_out", "field_error",
      "fielders_choice", "fielders_choice_out", "double_play",
      "grounded_into_double_play", "triple_play"),
    thrown = !is.na(pitch_name) & description != "automatic_ball",
    batted = type == "X", hard = batted & launch_speed >= 95,
    line_drive = batted & bb_type == "line_drive",
    barrel = batted & launch_speed_angle == 6
  )
stopifnot(!anyNA(mil$wpa), !anyDuplicated(mil[c("game_pk", "at_bat_number", "pitch_number")]))
leaders <- mil |>
  group_by(pitcher, player_name) |>
  summarise(wpa_total = sum(wpa), .groups = "drop") |>
  arrange(desc(wpa_total), player_name) |>
  slice_head(n = 5) |>
  mutate(rank_no = row_number(), surname = sub(",.*", "", player_name),
         key = tolower(surname),
         full_name = paste(sub(".*, ", "", player_name), surname))

top <- semi_join(mil, leaders, by = "pitcher")
# MLB's official scorer assigns outs and earned runs. Score changes alone cannot
# distinguish inherited runners or unearned runs. Store IP in thirds for arithmetic.
# Source: https://www.mlb.com/brewers/stats/pitching/postseason-cumulative
# 2026 postseason, retrieved December 18, 2026. Only the five selected lines are used.
scoring <- read.csv("mlb_pitching_2026.csv", stringsAsFactors = FALSE)
stopifnot(!anyDuplicated(scoring$pitcher), setequal(leaders$pitcher, scoring$pitcher))
lines <- top |>
  group_by(pitcher) |>
  summarise(hits = sum(is_hit), walks = sum(is_walk), strikeouts = sum(is_k),
            at_bats = sum(is_ab), n_thrown = sum(thrown), .groups = "drop") |>
  left_join(leaders, by = "pitcher") |>
  left_join(scoring, by = c("pitcher", "player_name")) |>
  arrange(rank_no)
stopifnot(!anyNA(lines), all(lines$hits == lines$hits_check),
          all(lines$walks == lines$walks_check),
          all(lines$strikeouts == lines$strikeouts_check),
          all(round(lines$hits / lines$at_bats, 3) == lines$avg_check))

# Pool numerators and denominators before taking rates. This keeps long and short
# appearances weighted by the innings or at-bats they actually contribute.
metrics <- function(rows) {
  outs <- sum(rows$outs_recorded)
  ip <- outs / 3
  list(wpa = sum(rows$wpa_total), innings = paste0(outs %/% 3, ".", outs %% 3),
       era = 9 * sum(rows$earned_runs) / ip, k = sum(rows$strikeouts),
       baa = sum(rows$hits) / sum(rows$at_bats),
       whip = sum(rows$walks + rows$hits) / ip, pitches = sum(rows$n_thrown))
}

# Q2. Keep the one automatic ball in WPA, but never assign it a pitch type.
arsenal <- top |>
  filter(thrown) |>
  group_by(pitcher, pitch_name) |>
  summarise(uses = n(), pitch_wpa = sum(wpa), mph = mean(release_speed),
            rpm = mean(release_spin_rate), .groups = "drop") |>
  group_by(pitcher) |>
  mutate(usage = uses / sum(uses)) |>
  arrange(desc(pitch_wpa), desc(uses), pitch_name, .by_group = TRUE) |>
  ungroup()
# One shared scale for each metric within a pitcher's arsenal.
velocity_and_spin <- top |>
  filter(thrown) |>
  select(pitcher, pitch_name, release_speed, release_spin_rate) |>
  tidyr::pivot_longer(c(release_speed, release_spin_rate),
                      names_to = "measure", values_to = "value")
best_pitch <- arsenal |>
  group_by(pitcher) |>
  slice_max(pitch_wpa, n = 1, with_ties = FALSE) |>
  ungroup() |>
  left_join(lines, by = "pitcher") |>
  arrange(rank_no)

# Q3. Identify complete plate appearances BEFORE filtering to the five names.
# A pitching change could otherwise look like the end of a plate appearance.
# Use the actual count before pitch two, excluding any first-pitch endings.
starts <- mil |>
  group_by(game_pk, at_bat_number) |>
  filter(n_distinct(pitcher) == 1, n() > 1, first(pitch_number) == 1,
         nth(pitch_number, 2) == 2, !last(ev) %in% c("", "truncated_pa")) |>
  summarise(pitcher = first(pitcher),
            opening = paste0(nth(balls, 2), "-", nth(strikes, 2)),
            strikeout = last(is_k), in_play = last(batted),
            hard_hit = last(hard), .groups = "drop") |>
  filter(opening %in% c("0-1", "1-0")) |>
  semi_join(leaders, by = "pitcher")
compare_starts <- function(ids) {
  starts |>
    filter(pitcher %in% ids) |>
    group_by(opening) |>
    summarise(pa = n(), k = sum(strikeout), bbe = sum(in_play),
              hh = sum(hard_hit), .groups = "drop") |>
    arrange(opening)
}

# Each Statcast record belongs to exactly one pre-pitch count group.
count_groups <- function(df) {
  labels <- c("First pitch", "Ahead", "Even", "Behind", "Full count")
  df |>
    mutate(stage = case_when(
      balls == 0 & strikes == 0 ~ "First pitch",
      balls == 3 & strikes == 2 ~ "Full count",
      strikes > balls ~ "Ahead",
      balls == strikes ~ "Even",
      TRUE ~ "Behind"),
      stage = factor(stage, levels = labels)) |>
    group_by(stage) |>
    summarise(records = n(), added = sum(wpa), .groups = "drop")
}

# Data checks for this particular October 2026 extract. Revisit the written
# findings if using a different season or replacing the source data.
stopifnot(n_distinct(mil$game_pk) == 13, n_distinct(mil$pitcher) == 12,
          nrow(top) == 1036, sum(top$thrown) == 1035, sum(top$batted) == 175,
          sum(lines$outs_recorded) == 207, sum(lines$earned_runs) == 7,
          sum(lines$at_bats) == 233, sum(lines$strikeouts) == 60,
          round(sum(top$wpa), 3) == 4.427, nrow(starts) == 229,
          sum(starts$in_play) == 150, sum(top$hard) == 66,
          all(complete.cases(top[top$batted, c("launch_speed", "launch_angle",
                                              "launch_speed_angle", "bb_type")])),
          all(complete.cases(top[top$thrown, c("plate_x", "plate_z",
                                              "release_speed", "release_spin_rate")])) )

# Check the prose against the data and both sets of denominators.
summary_by_start <- compare_starts(lines$pitcher)
stopifnot(identical(lines$key, c("ashby", "megill", "gasser", "hall", "misiorowski")),
          all(best_pitch$pitch_name == c("Sinker", "4-Seam Fastball", "Sinker",
                                         "Sinker", "4-Seam Fastball")),
          round(best_pitch$pitch_wpa[1], 3) > max(lines$wpa_total[-1]),
          all(summary_by_start$pa == c(149, 80)),
          all(summary_by_start$k == c(43, 17)),
          all(summary_by_start$bbe == c(100, 50)),
          all(summary_by_start$hh == c(37, 22)),
          sum(top$thrown & top$strikes == 2) == 336,
          sum(top$barrel) == 9, sum(top$line_drive) == 35)
