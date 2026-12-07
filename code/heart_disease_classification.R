# Heart Disease Screening: Logistic Regression vs. KNN
# Author: Nicholas Moore
#
# Data: UCI Heart Disease dataset (Cleveland subset)
#   https://archive.ics.uci.edu/dataset/45/heart+disease
#   Download "processed.cleveland.data" and save it in data/

library(class)
library(ggplot2)

# ---- Load and prepare data ----
heart_data <- read.csv("data/processed.cleveland.data", header = FALSE, na.strings = "?")
names(heart_data) <- c("age", "sex", "cp", "trestbps", "chol", "fbs", "restecg",
                       "thalach", "exang", "oldpeak", "slope", "ca", "thal", "num")

# Remove the 6 rows with missing values and create a binary target
heart_data <- na.omit(heart_data)
heart_data$disease <- ifelse(heart_data$num > 0, 1, 0)
heart_data$num <- NULL
dim(heart_data)            # 297 patients, 14 columns
table(heart_data$disease)  # 160 no disease, 137 disease

# ---- Train/test split (70/30) ----
set.seed(123)
train_index <- sample(nrow(heart_data), 0.7 * nrow(heart_data))
train <- heart_data[train_index, ]
test  <- heart_data[-train_index, ]

# ---- Model 1: Logistic regression ----
log_model <- glm(disease ~ ., data = train, family = binomial)
summary(log_model)
log_prob <- predict(log_model, test, type = "response")
log_pred <- ifelse(log_prob > 0.5, 1, 0)

# ---- Model 2: KNN classification (predictors scaled on training data) ----
train_x <- scale(train[, -14])
test_x  <- scale(test[, -14], center = attr(train_x, "scaled:center"),
                 scale = attr(train_x, "scaled:scale"))

k_values <- seq(1, 25, by = 2)
k_acc <- sapply(k_values, function(k) {
  pred <- knn(train_x, test_x, cl = train$disease, k = k)
  mean(pred == test$disease)
})
data.frame(k = k_values, Accuracy = k_acc)

best_k <- k_values[which.max(k_acc)]
knn_pred <- knn(train_x, test_x, cl = train$disease, k = best_k)

# ---- Evaluate both models ----
evaluate <- function(actual, predicted) {
  cm <- table(Actual = factor(actual, levels = 0:1),
              Predicted = factor(predicted, levels = 0:1))
  print(cm)
  c(Accuracy    = sum(diag(cm)) / sum(cm),
    Sensitivity = cm["1", "1"] / sum(cm["1", ]),
    Specificity = cm["0", "0"] / sum(cm["0", ]))
}

log_results <- evaluate(test$disease, log_pred)
knn_results <- evaluate(test$disease, knn_pred)

results <- data.frame(Model = c("Logistic Regression", paste0("KNN (k = ", best_k, ")")),
                      rbind(log_results, knn_results), row.names = NULL)
results

# ---- Plot model comparison ----
results_long <- data.frame(Model  = rep(results$Model, 3),
                           Metric = rep(c("Accuracy", "Sensitivity", "Specificity"), each = 2),
                           Value  = c(results$Accuracy, results$Sensitivity, results$Specificity))

ggplot(results_long, aes(x = Metric, y = Value, fill = Model)) +
  geom_bar(stat = "identity", position = "dodge") +
  ggtitle("Model Comparison")
