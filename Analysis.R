setwd("D:\\SLIIT Files\\Y3 S1\\TPSM\\Assignment\\Analysis")

getwd()

install.packages("ggplot2")
install.packages("dplyr")
install.packages("corrplot")
install.packages("psych")
install.packages("tidyr")
install.packages("car")

library(ggplot2)
library(dplyr)
library(corrplot)
library(psych)
library(tidyr)
library(car)

#load dataset
data <- read.csv("tourism_accommodation_dataset.csv")

View(data)
head(data)

#rows count
nrow(data)

str(data)

#====================DATA CLEANING============================

# 1. CHECK FOR ISSUES BEFORE CLEANING
cat("=== Initial Data Quality Report ===\n")
cat("Initial rows:", nrow(data), "\n")

# Check missing values
missing_before <- colSums(is.na(data))
cat("\nMissing values before cleaning:\n")
print(missing_before)

# Check duplicates
duplicates_before <- sum(duplicated(data))
cat("\nDuplicates before cleaning:", duplicates_before, "\n")

# Check negative values in numeric columns
cat("\nNegative values check:\n")
sapply(data[, sapply(data, is.numeric)], function(x) any(x < 0, na.rm = TRUE))

# 2. REMOVE DUPLICATES
data <- data %>% distinct()
cat("\nAfter removing duplicates:", nrow(data), "rows\n")

# 3. HANDLE MISSING VALUES (NULL/NA)
# Remove rows with any missing values
data <- data %>% drop_na()

cat("After removing missing values:", nrow(data), "rows\n")

# 4. HANDLE OUTLIERS (IQR Method)
# Function to remove outliers from numeric columns
remove_outliers <- function(df) {
  numeric_cols <- sapply(df, is.numeric)
  initial_rows <- nrow(df)
  
  for (col in names(df)[numeric_cols]) {
    q1 <- quantile(df[[col]], 0.25, na.rm = TRUE)
    q3 <- quantile(df[[col]], 0.75, na.rm = TRUE)
    iqr <- q3 - q1
    lower_bound <- q1 - 1.5 * iqr
    upper_bound <- q3 + 1.5 * iqr
    
    # Filter out rows with outliers in this column
    df <- df %>% filter(df[[col]] >= lower_bound & df[[col]] <= upper_bound)
  }
  
  cat("After removing outliers:", nrow(df), "rows (removed", initial_rows - nrow(df), "outliers)\n")
  return(df)
}

# Apply outlier removal
data <- remove_outliers(data)

# 5. VERIFY CLEANING RESULTS
cat("\n=== Final Data Quality Report ===\n")
cat("Final rows:", nrow(data), "\n")
cat("Missing values remaining:", sum(is.na(data)), "\n")
cat("Duplicates remaining:", sum(duplicated(data)), "\n")

# Check for negative values again (if any should be non-negative)
cat("\nNegative values after cleaning (should be FALSE for most):\n")
sapply(data[, sapply(data, is.numeric)], function(x) any(x < 0, na.rm = TRUE))

# Optional: Remove specific negative values if they don't make sense
# For example, if response time or quality score cannot be negative:
data <- data %>% filter(service_response_time_min >= 0)
data <- data %>% filter(service_quality_score >= 0)
data <- data %>% filter(noise_level_db >= 0)

#check missing values
colSums(is.na(data))

#check negative values
sapply(data[, sapply(data, is.numeric)], function(x) any(x < 0))

#check duplicates
sum(duplicated(data))

#check outliers (updated function to return positions, not remove)
find_outliers <- function(x) {
  q1 <- quantile(x, 0.25, na.rm = TRUE)
  q3 <- quantile(x, 0.75, na.rm = TRUE)
  iqr <- q3 - q1
  lower <- q1 - 1.5*iqr
  upper <- q3 + 1.5*iqr
  which(x < lower | x > upper)
}

outlier_counts <- sapply(data[, sapply(data, is.numeric)], function(x) {
  length(find_outliers(x))
})
print("Outlier counts after cleaning:")
print(outlier_counts)

#check data types
str(data)

# Categorical variables convert into Factor
data$room_id <- as.factor(data$room_id)
data$motion_detected <- as.factor(data$motion_detected)
data$door_open <- as.factor(data$door_open)


#===================Add 2 New Columns in to data set===================

# 1.Create Timeliness_Group Column (High / Medium / Low)
data <- data %>%
  mutate(Timeliness_Group = case_when(
    service_response_time_min <= 15 ~ "High",
    service_response_time_min > 15 & service_response_time_min <= 40 ~ "Medium",
    TRUE ~ "Low"
  ))

# 2.Create Noise_Group (Quiet / Moderate / Noisy)
data <- data %>%
  mutate(Noise_Group = case_when(
    noise_level_db <= 40 ~ "Quiet",
    noise_level_db > 40 & noise_level_db <= 70 ~ "Moderate",
    TRUE ~ "Noisy"
  ))

# 3. Convert into factors and order into levels
data$Timeliness_Group <- factor(data$Timeliness_Group, 
                                levels = c("High", "Medium", "Low"))
data$Noise_Group <- factor(data$Noise_Group, 
                           levels = c("Quiet", "Moderate", "Noisy"))

#check group sizes
table(data$Timeliness_Group)
table(data$Noise_Group)


# ====================================Descriptive Analysis==========================================

#1.Descriptive Analysis for Factors

#Make Frequency Table for Factors(Categorical Variables)
table(data$motion_detected)       # 0/1
table(data$door_open)             # 0/1
table(data$Timeliness_Group)      # High / Medium / Low
table(data$Noise_Group)           # Quiet / Moderate / Noisy

# Percentage (%)
prop.table(table(data$motion_detected)) * 100
prop.table(table(data$door_open)) * 100
prop.table(table(data$Timeliness_Group)) * 100
prop.table(table(data$Noise_Group)) * 100

#2.Descriptive Analysis for Numerical Fields

# summary statistic
summary(data[, c("service_quality_score", 
                 "service_response_time_min", 
                 "temperature_c", 
                 "humidity_percent", 
                 "noise_level_db", 
                 "light_intensity_lux", 
                 "air_quality_index", 
                 "water_usage_liters", 
                 "electricity_usage_watts", 
                 "service_request_count")])

#Sd find
sapply(data[, c("service_quality_score", "service_response_time_min",
                "temperature_c", "humidity_percent", "noise_level_db", 
                "light_intensity_lux", "air_quality_index", 
                "water_usage_liters", "electricity_usage_watts", 
                "service_request_count")], sd, na.rm=TRUE)


#==========================Data Visualization Part============================

#Graph1 - Scatter Plot – Response Time vs Confidence
p1 <- ggplot(data, aes(x = service_response_time_min, y = service_quality_score)) +
  geom_point(alpha = 0.3, color = "steelblue") +
  geom_smooth(method = "lm", se = TRUE, color = "red") +
  labs(title = "Response Time vs Customer Confidence",
       x = "Service Response Time (minutes)",
       y = "Service Quality Score") +
  theme_minimal()

p1
ggsave("graph1_scatter.png", plot = p1, width = 8, height = 5)

#Graph2 - Histogram – Distribution of Service Quality Scores by Timeliness
p2 <- ggplot(data, aes(x = service_quality_score, fill = Timeliness_Group)) +
  geom_histogram(alpha = 0.6, position = "identity", bins = 30, color = "white") +
  scale_fill_manual(values = c("High" = "#66C2A5", "Medium" = "#FC8D62", "Low" = "#8DA0CB")) +
  labs(title = "Distribution of Service Quality Score by Timeliness Level") +
  theme_minimal()

p2
ggsave("graph2_histogram.png", p2, width = 8, height = 5)

#Graph 3 – Box Plot (External: Noise Group)
p3 <- ggplot(data, aes(x = Noise_Group, y = service_quality_score, fill = Noise_Group)) +
  geom_boxplot() +
  scale_fill_manual(values = c("Quiet" = "#66C2A5", "Moderate" = "#FC8D62", "Noisy" = "#8DA0CB")) +
  theme_minimal()

p3
ggsave("graph3_boxplot.png", p3, width = 8, height = 5)


#================================Inferential Analysis===========================

#Hypothesis Testing

# ===================1.Pearson Corelation Test
cor.test(data$service_response_time_min, data$service_quality_score, method = "pearson")

#====================2. Simple Linear Regression model
model_simple <- lm(service_quality_score ~ service_response_time_min, data = data)

# Model summary 
summary(model_simple)

#====================3.One-way Anova

# 3.1 -service_quality_score ~ Timeliness_Group
model_aov <- aov(service_quality_score ~ Timeliness_Group, data = data)

# ANOVA table view
summary(model_aov)

# Post-hoc test (The difference in within which categories)
TukeyHSD(model_aov)

# 3.2 -service_quality_score ~ Timeliness_Group
# Noise_Group ANOVA
noise_aov <- aov(service_quality_score ~ Noise_Group, data = data)
summary(noise_aov)
TukeyHSD(noise_aov)

# ==========================4.t - test

# 4.1 - T-test: door_open vs service_quality_score
t_door <- t.test(service_quality_score ~ door_open, data = data)
print(t_door)

# 4.2 - T-test: motion_detected vs service_quality_score
t_motion <- t.test(service_quality_score ~ motion_detected, data = data)
print(t_motion)

# ===========================5.Multiple Regression

model_full <- lm(service_quality_score ~ service_response_time_min + 
                   temperature_c + humidity_percent + noise_level_db + 
                   light_intensity_lux + air_quality_index + 
                   water_usage_liters + electricity_usage_watts + 
                   service_request_count + door_open + motion_detected, 
                 data = data)

summary(model_full)

vif(model_full)

# Key variables model
model_simple <- lm(service_quality_score ~ service_response_time_min + 
                     noise_level_db + door_open + motion_detected + 
                     service_request_count, data = data)

# Compare
summary(model_simple)$adj.r.squared
summary(model_full)$adj.r.squared

# Correlation Matrix - for external factors
library(corrplot)

num_cols <- data[, sapply(data, is.numeric)]
cor_mat <- cor(num_cols)

# 🔥 Save to file
png("correlation_matrix.png", width = 1000, height = 800)

corrplot(cor_mat,
         method = "color",
         type = "upper",
         tl.cex = 0.6,
         addCoef.col = "black",
         number.cex = 0.7,
         mar = c(1, 0, 2, 0))

mtext("Correlation Matrix of Numerical Variables",
      side = 3,
      line = 2,
      cex = 1.2,
      font = 2)

dev.off()   # 👈 IMPORTANT (saves file)

# get only numeric columns 
num_cols <- data[, sapply(data, is.numeric)]

# Correlation Matrix
cor_mat <- cor(num_cols)

print(round(cor_mat, 2))

set.seed(123)

train_index <- sample(1:nrow(data), 0.8*nrow(data))
train <- data[train_index, ]
test <- data[-train_index, ]

model_pred <- lm(service_quality_score ~ service_response_time_min, data = train)

predictions <- predict(model_pred, newdata = test)

# RMSE (prediction error)
rmse <- sqrt(mean((test$service_quality_score - predictions)^2))
rmse

