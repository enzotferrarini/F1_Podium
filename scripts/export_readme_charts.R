library(tidyverse)
library(scales)

theme_set(theme_minimal())

data_file <- "f1_circuit_aware_data_2006_2024.csv"

race_results <- read_csv(data_file, show_col_types = FALSE)

analysis_data <- race_results %>%
  filter(grid > 0, grid <= 20, !is.na(position)) %>%
  mutate(
    is_podium = if_else(position <= 3, 1L, 0L),
    era = if_else(season >= 2014, "Hybrid era (2014-2024)", "V8 era (2006-2013)"),
    era = factor(era, levels = c("V8 era (2006-2013)", "Hybrid era (2014-2024)")),
    circuit_id = forcats::fct_infreq(factor(circuit_id))
  )

dir.create("images", showWarnings = FALSE)

observed_grid_rates <- analysis_data %>%
  group_by(grid) %>%
  summarise(
    podium_rate = mean(is_podium),
    .groups = "drop"
  )

overall_plot <- observed_grid_rates %>%
  ggplot(aes(grid, podium_rate)) +
  annotate(
    "rect",
    xmin = 0.5,
    xmax = 5.5,
    ymin = 0,
    ymax = 1,
    fill = "#E10600",
    alpha = 0.05
  ) +
  geom_area(fill = "#E10600", alpha = 0.12) +
  geom_line(linewidth = 1.2, color = "#111111") +
  geom_point(size = 2.8, color = "#E10600") +
  geom_point(size = 1.2, color = "white") +
  scale_x_continuous(breaks = 1:20) +
  scale_y_continuous(labels = percent_format(), limits = c(0, 0.85)) +
  labs(
    title = "Observed podium rate by starting position",
    subtitle = "The podium curve falls off sharply once you move beyond the front few grid slots",
    x = "Grid position",
    y = "Observed podium rate"
  ) +
  theme(
    plot.title = element_text(face = "bold"),
    plot.subtitle = element_text(color = "grey35"),
    panel.grid.minor.x = element_blank()
  )

ggsave(
  filename = "images/overall_podium_rate.png",
  plot = overall_plot,
  width = 9,
  height = 6,
  dpi = 180
)

era_model <- glm(
  is_podium ~ splines::ns(grid, df = 3) * era,
  data = analysis_data,
  family = binomial()
)

era_curve_data <- crossing(
  grid = 1:20,
  era = levels(analysis_data$era)
) %>%
  mutate(
    era = factor(era, levels = levels(analysis_data$era)),
    prob = predict(era_model, newdata = ., type = "response")
  )

era_plot <- era_curve_data %>%
  ggplot(aes(grid, prob, color = era, linetype = era)) +
  geom_line(linewidth = 1.3) +
  scale_x_continuous(breaks = c(1, 5, 10, 15, 20)) +
  scale_y_continuous(labels = percent_format(), limits = c(0, 1)) +
  scale_color_manual(values = c(
    "V8 era (2006-2013)" = "#4D4D4D",
    "Hybrid era (2014-2024)" = "#E10600"
  )) +
  scale_linetype_manual(values = c(
    "V8 era (2006-2013)" = "dashed",
    "Hybrid era (2014-2024)" = "solid"
  )) +
  labs(
    title = "Has qualifying importance changed across eras?",
    subtitle = "Hybrid-era curves are slightly steeper at the front, but the overall pattern is stable",
    x = "Starting grid position",
    y = "Estimated podium probability",
    color = NULL,
    linetype = NULL
  ) +
  theme(legend.position = "bottom")

ggsave(
  filename = "images/era_comparison.png",
  plot = era_plot,
  width = 9,
  height = 6,
  dpi = 180
)

showcase_circuits <- c("monaco", "monza", "hungaroring", "spa", "suzuka", "interlagos")

showcase_data <- analysis_data %>%
  filter(circuit_id %in% showcase_circuits) %>%
  mutate(circuit_id = factor(circuit_id, levels = showcase_circuits))

curve_plot_data <- showcase_data %>%
  group_by(circuit_id, grid) %>%
  summarise(
    prob = mean(is_podium),
    .groups = "drop"
  ) %>%
  mutate(
    circuit_id = factor(circuit_id, levels = levels(showcase_data$circuit_id))
  )

track_colors <- c(
  monaco = "#F8766D",
  monza = "#B79F00",
  hungaroring = "#00BFC4",
  spa = "#619CFF",
  suzuka = "#00BA38",
  interlagos = "#F564E3"
)

showcase_plot <- curve_plot_data %>%
  ggplot(aes(grid, prob, color = circuit_id)) +
  geom_line(linewidth = 1.3) +
  geom_point(size = 2.4) +
  facet_wrap(~ circuit_id, ncol = 3) +
  scale_color_manual(values = track_colors) +
  scale_x_continuous(breaks = c(1, 5, 10, 15, 20)) +
  scale_y_continuous(labels = percent_format(), limits = c(0, 1)) +
  labs(
    title = "How track style changes podium odds",
    subtitle = "Observed podium probability by starting position (2006-2024)",
    x = "Starting grid position",
    y = "Observed podium probability"
  ) +
  theme(
    legend.position = "none",
    strip.text = element_text(face = "bold"),
    panel.grid.minor = element_line(color = "grey90")
  )

ggsave(
  filename = "images/showcase_circuit_curves.png",
  plot = showcase_plot,
  width = 11,
  height = 7,
  dpi = 180
)
