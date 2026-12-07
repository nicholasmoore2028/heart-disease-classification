# Heart Disease Screening (Logistic Regression vs. KNN)

**Nicholas Moore** · MS Business Analytics, University of Houston (C.T. Bauer College of Business) · R

![Model comparison](images/model-comparison.png)

## 1. Problem Statement
Heart disease is a leading cause of death, and early detection improves outcomes. A hospital needs to **flag high-risk patients from routine clinical measurements** so they can be prioritized for further testing. Because missing a sick patient costs more than a false alarm, the key metric is **sensitivity**.

## 2. Data
- **Source:** [UCI Heart Disease dataset](https://archive.ics.uci.edu/dataset/45/heart+disease), file `processed.cleveland.data`
- **Description:** 303 patients from the Cleveland Clinic with 13 clinical predictors, including age, sex, chest pain type, resting blood pressure, cholesterol, max heart rate, exercise-induced angina, ST depression, number of major vessels (`ca`) and thalassemia (`thal`). The target `num` (0-4) was converted to 0 = no disease and 1 = disease.

## 3. Data Mining Operations
**Data wrangling**
- Assigned column names and read `?` as missing; removed 6 incomplete rows, leaving **297 patients** (160 no disease, 137 disease, so the classes are reasonably balanced).
- Created the binary target `disease`.
- 70/30 train/test split (`set.seed(123)`).
- For KNN, standardized predictors using the **training set's** mean and SD, so no information leaks from the test set.

**Modeling**
1. **Logistic regression** (`glm`, binomial) with a 0.5 probability cutoff.
2. **KNN classification** (`class::knn`), testing odd k from 1 to 25; best k = 5.

**Why these algorithms:** logistic regression is the standard interpretable model for a yes/no medical outcome, and its coefficients show which clinical factors raise risk, which matters for doctors. KNN is a flexible, non-parametric benchmark that makes no assumption about the shape of the relationship, so comparing the two shows whether a simpler, explainable model gives up any accuracy.

**Libraries:** `class`, `ggplot2`

## 4. Model Outputs
| Model | Accuracy | Sensitivity | Specificity |
|---|---|---|---|
| Logistic Regression | **83.3%** | **81.8%** | 84.8% |
| KNN (k = 5) | **83.3%** | 79.5% | **87.0%** |

**Insights**
- Both models reached **83.3% accuracy** on the test set.
- Logistic regression had **higher sensitivity**, catching one more sick patient out of 44.
- KNN had higher specificity, correctly clearing one more healthy patient out of 46.
- Significant risk factors in the logistic model include the **number of major vessels (`ca`)**, **thalassemia (`thal`)**, sex, chest pain type, resting blood pressure, and ST depression.

**Recommendations**
1. Use **logistic regression for screening**, since missing a sick patient costs more than a false alarm.
2. Use its coefficients to explain risk factors to doctors and patients.
3. Send flagged patients for follow-up tests rather than treating the model as a diagnosis.
4. Retrain on a larger, more recent patient set before real use.

## 5. Limitations
- **Small dataset (297 patients, 90 in the test set):** a one-patient difference changes sensitivity by about 2 points, so results may shift with a different split.
- **k was selected on the test set**, which makes the KNN results slightly optimistic. Cross-validation on the training data would give a cleaner estimate.
- **Single hospital, older data** (Cleveland Clinic), so results may not generalize to other populations.
- Some predictors (chest pain type, `thal`) are categorical codes treated as numeric.

## 6. Was the Problem Solved?
**Largely yes.** Both models flag heart disease with about 83% accuracy from routine measurements, and logistic regression catches about 82% of sick patients while explaining *why* they were flagged. That is enough to support a **screening and prioritization tool**, not a diagnosis. It should be validated on a larger, more recent dataset before use.

## Files
| Path | Contents |
|---|---|
| [`code/heart_disease_classification.R`](code/heart_disease_classification.R) | Full analysis script |
| [`report/heart-disease-report.pdf`](report/heart-disease-report.pdf) | Knitted R Markdown report with all output |

**To run:** download `processed.cleveland.data` from the UCI link above into a `data/` folder, then run the script in R.

---
[← Back to portfolio](https://nicholasmoore2028.github.io)
