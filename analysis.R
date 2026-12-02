rm(list = ls())
graphics.off()

setwd("/Users/sofial/Desktop/religion-2026")

packages <- c("haven", "dplyr", "tidyr", "ggplot2")

missing_packages <- packages[
  !packages %in% installed.packages()[, "Package"]
]

if (length(missing_packages) > 0) {
  stop(
    "Не встановлені пакети: ",
    paste(missing_packages, collapse = ", ")
  )
}

library(haven)
library(dplyr)
library(tidyr)
library(ggplot2)

data_file <- "data/ZA7503_v3-0-0.dta"

if (!file.exists(data_file)) {
  stop("Файл даних не знайдено: ", data_file)
}

cat("Робоча папка:", getwd(), "\n")
cat("Файл даних знайдено:", file.exists(data_file), "\n")
cat("Пакети успішно підключені.\n")




data <- read_dta(data_file)

cat("Кількість рядків:", nrow(data), "\n")
cat("Кількість стовпців:", ncol(data), "\n")

cat("Назви змінних:\n")
print(names(data))

cat("Перші 6 рядків:\n")
print(head(data))


nl <- data %>%
  filter(S003 == 528)

cat("Кількість респондентів із Нідерландів:", nrow(nl), "\n")

cat("Роки опитування:\n")
print(table(nl$S020, useNA = "ifany"))

cat("Коди хвиль EVS:\n")
print(table(nl$S002EVS, useNA = "ifany"))




cat("Рік народження:\n")
print(table(nl$X002, useNA = "ifany"))

cat("Віра в Бога (F050):\n")
print(table(nl$F050, useNA = "ifany"))

cat("Релігійна належність (F024):\n")
print(table(nl$F024, useNA = "ifany"))

cat("Релігійна практика (F028):\n")
print(table(nl$F028, useNA = "ifany"))

cat("Ваги (S017):\n")
summary(nl$S017)




cat("Підписи F050:\n")
print(attr(nl$F050, "labels"))

cat("Підписи F024:\n")
print(attr(nl$F024, "labels"))

cat("Підписи F028:\n")
print(attr(nl$F028, "labels"))

cat("Підписи X002:\n")
print(attr(nl$X002, "labels"))





nl_clean <- nl %>%
  mutate(
    year = as.numeric(S020),
    birth = ifelse(as.numeric(X002) > 0, as.numeric(X002), NA_real_),
    believe = ifelse(as.numeric(F050) %in% c(0, 1), as.numeric(F050), NA_real_),
    belong = ifelse(as.numeric(F024) %in% c(0, 1), as.numeric(F024), NA_real_),
    practice = case_when(
      as.numeric(F028) %in% 1:3 ~ 1,
      as.numeric(F028) %in% 4:8 ~ 0,
      TRUE ~ NA_real_
    ),
    weight = as.numeric(S017)
  )

cat("Кількість рядків:", nrow(nl_clean), "\n")

cat("Перевірка believing:\n")
print(table(nl_clean$believe, useNA = "ifany"))

cat("Перевірка belonging:\n")
print(table(nl_clean$belong, useNA = "ifany"))

cat("Перевірка practice:\n")
print(table(nl_clean$practice, useNA = "ifany"))

cat("Перевірка пропущених років народження:\n")
print(sum(is.na(nl_clean$birth)))





nl_clean <- nl_clean %>%
  mutate(
    cohort = cut(
      birth,
      breaks = c(-Inf, 1929, 1939, 1949, 1959, 1969, 1979, Inf),
      labels = c(
        "до 1930",
        "1930-1939",
        "1940-1949",
        "1950-1959",
        "1960-1969",
        "1970-1979",
        "1980+"
      )
    )
  )

cat("Кількість респондентів у когортах:\n")
print(table(nl_clean$cohort, useNA = "ifany"))

cat("Когорти за роками опитування:\n")
print(table(nl_clean$year, nl_clean$cohort, useNA = "ifany"))




cat("S017:\n")
summary(as.numeric(nl_clean$S017))

cat("pwght:\n")
summary(as.numeric(nl_clean$pwght))

cat("Кореляція між вагами:\n")
cor(
  as.numeric(nl_clean$S017),
  as.numeric(nl_clean$pwght),
  use = "complete.obs"
)




cat("Опис змінної S017:\n")
print(attr(nl$S017, "label"))
print(attr(nl$S017, "labels"))

cat("Опис змінної pwght:\n")
print(attr(nl$pwght, "label"))
print(attr(nl$pwght, "labels"))

cat("Кількість респондентів із X002 = 1937 у 2017 році:\n")
print(sum(nl_clean$year == 2017 & as.numeric(nl_clean$X002) == 1937, na.rm = TRUE))

nl_clean <- nl_clean %>%
  mutate(
    birth = ifelse(
      year == 2017 & as.numeric(X002) == 1937,
      NA_real_,
      birth
    ),
    cohort = cut(
      birth,
      breaks = c(-Inf, 1929, 1939, 1949, 1959, 1969, 1979, Inf),
      labels = c(
        "до 1930",
        "1930-1939",
        "1940-1949",
        "1950-1959",
        "1960-1969",
        "1970-1979",
        "1980+"
      )
    )
  )

cat("Кількість респондентів без точного року народження:\n")
print(sum(is.na(nl_clean$birth)))

cat("Когорти після виправлення:\n")
print(table(nl_clean$cohort, useNA = "ifany"))

cat("Когорти за роками опитування після виправлення:\n")
print(table(nl_clean$year, nl_clean$cohort, useNA = "ifany"))

cat("Кількість нульових і від'ємних S017:\n")
sum(as.numeric(nl_clean$S017) <= 0, na.rm = TRUE)

cat("Кількість нульових і від'ємних pwght:\n")
sum(as.numeric(nl_clean$pwght) <= 0, na.rm = TRUE)





nl_summary_wave <- nl_clean %>%
  pivot_longer(
    cols = c(believe, belong, practice),
    names_to = "indicator",
    values_to = "value"
  ) %>%
  filter(!is.na(value), !is.na(weight), weight > 0) %>%
  group_by(year, indicator) %>%
  summarise(
    n = n(),
    weighted_pct = 100 * weighted.mean(value, weight),
    unweighted_pct = 100 * mean(value),
    .groups = "drop"
  )

cat("Результати за роками:\n")
print(nl_summary_wave)

nl_summary_cohort <- nl_clean %>%
  pivot_longer(
    cols = c(believe, belong, practice),
    names_to = "indicator",
    values_to = "value"
  ) %>%
  filter(!is.na(value), !is.na(cohort), !is.na(weight), weight > 0) %>%
  group_by(year, cohort, indicator) %>%
  summarise(
    n = n(),
    weighted_pct = 100 * weighted.mean(value, weight),
    unweighted_pct = 100 * mean(value),
    .groups = "drop"
  )

cat("Результати за роками та когортами:\n")
print(nl_summary_cohort, n = Inf)




nl_summary_wave$indicator <- factor(
  nl_summary_wave$indicator,
  levels = c("believe", "belong", "practice"),
  labels = c("Віра в Бога", "Релігійна належність", "Релігійна практика")
)

p_wave <- ggplot(
  nl_summary_wave,
  aes(x = year, y = weighted_pct, color = indicator, group = indicator)
) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  scale_x_continuous(breaks = c(1981, 1990, 1999, 2008, 2017)) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(
    title = "Зміни релігійності в Нідерландах, 1981–2017",
    x = "Рік опитування",
    y = "Частка респондентів (%)",
    color = "Показник"
  ) +
  theme_minimal()

print(p_wave)

ggsave(
  "religion_trends_netherlands.png",
  plot = p_wave,
  width = 9,
  height = 6,
  dpi = 300
)







nl_forecast <- nl_summary_wave %>%
  group_by(indicator) %>%
  group_modify(~ {
    model <- lm(weighted_pct ~ year, data = .x)
    prediction <- predict(
      model,
      newdata = data.frame(year = 2036),
      interval = "prediction",
      level = 0.80
    )
    
    data.frame(
      forecast_2036 = prediction[1, "fit"],
      lower_80 = prediction[1, "lwr"],
      upper_80 = prediction[1, "upr"]
    )
  }) %>%
  ungroup()

cat("Прогноз релігійності в Нідерландах на 2036 рік:\n")
print(nl_forecast)




nl_forecast <- nl_summary_wave %>%
  group_by(indicator) %>%
  group_modify(~ {
    model_data <- .x %>%
      mutate(logit_pct = qlogis(weighted_pct / 100))
    
    model <- lm(logit_pct ~ year, data = model_data)
    
    prediction <- predict(
      model,
      newdata = data.frame(year = 2036),
      interval = "prediction",
      level = 0.80
    )
    
    data.frame(
      forecast_2036 = 100 * plogis(prediction[1, "fit"]),
      lower_80 = 100 * plogis(prediction[1, "lwr"]),
      upper_80 = 100 * plogis(prediction[1, "upr"])
    )
  }) %>%
  ungroup()

cat("Прогноз на 2036 рік із логіт-трансформацією:\n")
print(nl_forecast)






nl_validation <- nl_summary_wave %>%
  group_by(indicator) %>%
  group_modify(~ {
    train <- .x %>% filter(year < 2017) %>%
      mutate(logit_pct = qlogis(weighted_pct / 100))
    
    model <- lm(logit_pct ~ year, data = train)
    
    prediction <- predict(
      model,
      newdata = data.frame(year = 2017),
      interval = "prediction",
      level = 0.80
    )
    
    actual <- .x %>%
      filter(year == 2017) %>%
      pull(weighted_pct)
    
    predicted <- 100 * plogis(prediction[1, "fit"])
    
    data.frame(
      actual_2017 = actual,
      predicted_2017 = predicted,
      error = predicted - actual,
      absolute_error = abs(predicted - actual),
      lower_80 = 100 * plogis(prediction[1, "lwr"]),
      upper_80 = 100 * plogis(prediction[1, "upr"])
    )
  }) %>%
  ungroup()

cat("Перевірка прогнозу на даних 2017 року:\n")
print(nl_validation)




cat("Мінімальні розміри когорт у кожній хвилі:\n")

print(
  nl_summary_cohort %>%
    group_by(year, cohort) %>%
    summarise(
      min_n = min(n),
      max_n = max(n),
      .groups = "drop"
    )
)

cat("Когорти з менше ніж 30 спостереженнями:\n")

print(
  nl_summary_cohort %>%
    filter(n < 30)
)





nl_summary_cohort$indicator <- factor(
  nl_summary_cohort$indicator,
  levels = c("believe", "belong", "practice"),
  labels = c("Віра в Бога", "Релігійна належність", "Релігійна практика")
)

p_cohort <- nl_summary_cohort %>%
  filter(n >= 30) %>%
  ggplot(
    aes(
      x = year,
      y = weighted_pct,
      color = cohort,
      group = cohort
    )
  ) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2) +
  facet_wrap(~ indicator) +
  scale_x_continuous(breaks = c(1981, 1990, 1999, 2008, 2017)) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(
    title = "Релігійність за поколіннями в Нідерландах",
    x = "Рік опитування",
    y = "Частка респондентів (%)",
    color = "Когорта народження"
  ) +
  theme_minimal()

print(p_cohort)

ggsave(
  "religion_by_cohort_netherlands.png",
  plot = p_cohort,
  width = 11,
  height = 7,
  dpi = 300
)




write.csv(
  nl_summary_wave,
  "summary_by_wave.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

write.csv(
  nl_summary_cohort,
  "summary_by_cohort.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

write.csv(
  nl_forecast,
  "forecast_2036.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

write.csv(
  nl_validation,
  "forecast_validation.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

cat("Файли збережено:\n")
print(list.files(pattern = "\\.csv$|\\.png$"))

