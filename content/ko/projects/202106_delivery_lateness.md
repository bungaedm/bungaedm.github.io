---
project_category: course
aliases: ["/posts/project/202106_delivery_lateness/", "/posts/202106_delivery_lateness/"]
date: "2021-06-04T10:08:56+09:00"
description: null
draft: false
title: "택배회사직원 지각시간"
weight: 1
---

## 택배회사직원 지각시간 분석
- 분석기간: 2021 June
- 본 프로젝트는 통계자료분석 최종과제로 진행한 분석과제이다.

## 1. 배경
회사 입장에서 직원의 지각 관리는 중요한 업무다. 지각은 업무시간을 10분, 1시간 잃는 문제를 넘어 직원의 성실함을 보여주는 지표이기 때문이다. 배달의민족 사훈 중 하나가 "9시 1분은 9시가 아니다"일 만큼 부지런함은 강조되는 덕목이다.

이 보고서에서는 **브라질 택배회사 직원들의 지각시간**을 분석했다. 택배 업무는 빠른 처리가 미덕이라 직원의 근면 성실함이 더 중요하다. 지각시간과 관련된 특징을 찾고, 지각을 줄일 방법을 알아봤다.

## 2. 분석 방법
###### 데이터
직원 36명의 지각 740건을 수집했다. 지각 날짜, 직원의 키, 몸무게, BMI, 출퇴근 거리, 자녀 유무, 흡연 여부 등이 들어 있다.
- BMI, 출퇴근 거리 같은 수치형 변수는 MinMax scaling을 했다.
- 교육수준, 흡연 여부 같은 명목형 변수는 두 범주(예: 대졸 여부, Y/N)로 나눴다.
- 지각 사유가 빠진 43건을 빼고 **697건**을 분석했다.

| 변수 | 설명 | 처리 |
| :--- | :--- | :--- |
| **absenteeism** | 지각시간 | 0: 4시간 이하 지각 / 1: 4시간 초과 8시간 이하 지각 / 2: 16시간 이상 지각(결근) |
| **service_time (ST)** | 근무시간 | [수치형] MinMax scaling |
| **body_mass_index (BMI)** | BMI 지수 | [수치형] weight / height², MinMax scaling |
| age | 나이 | [수치형] MinMax scaling |
| work_load_average_day | 일평균 업무량 | [수치형] MinMax scaling |
| hit_target | 업무 수행도 | [수치형] MinMax scaling |
| distance_from_residence_to_work | 출퇴근 거리 | [수치형] MinMax scaling |
| **social_drinker (Dr)** | 음주 여부 | [명목형] 0: 음주 X / 1: 음주 O |
| **social_smoker (Sm)** | 흡연 여부 | [명목형] 0: 금연 / 1: 흡연 |
| **son_yn (Son)** | 자녀 여부 | [명목형] 0: 자녀 없음 / 1: 자녀 있음 |
| **reason_for_absence_disease (Dis)** | 질병 사유 | [명목형] 0: 질병 아님 / 1: 질병 (사유 코드 1~14, 17~21) |
| education (Edu) | 교육수준 | [명목형] 0: 고졸 이하 / 1: 대졸 이상 |

###### 타겟: 지각시간
지각시간은 1시간부터 120시간까지 다양해서 4시간과 8시간을 기준으로 세 그룹으로 나눴다.
1. **4시간 이하**: 반차 수준이다. 점심시간 전에 와서 일한 것과 비슷하다.
2. **4시간 초과 8시간 이하**: 그날 업무를 충분히 하지 못했을 것이다.
3. **8시간 초과**: 가장 짧은 값이 16시간이다. 최소 하루 이상 일을 못 했으므로 '지각'이 아니라 ‘**결근**’으로 보고 따로 분석했다.

## 3. 분석 결과
### 3-1. 로지스틱 회귀
8시간 이하로 지각한 634건을 4시간 기준으로 나눠 로지스틱 회귀를 적합했다.

`$$\log\left(\frac{\Pr(\text{4~8시간 지각})}{\Pr(\text{4시간 이하 지각})}\right) = -1.55 - 2.64 \times \text{근무시간} + 0.74 \times \text{음주} + 0.97 \times \text{흡연} + 1.58 \times \text{BMI} + 0.58 \times \text{자녀} + 2.15 \times \text{질병사유}$$`

| 변수 조합 | AIC |
| :--- | ---: |
| ST + Dr + Sm + BMI + Son + Dis + Edu + age | 672.8 |
| ST + Dr + Sm + BMI + Son + Dis + Edu | 671.38 |
| **ST + Dr + Sm + BMI + Son + Dis** | **670.4** |
| ST + Dr + BMI + Son + Dis | 674.05 |

| ANOVA | 자유도 | 이탈도 | 잔차 이탈도 | p-value |
| :--- | ---: | ---: | ---: | ---: |
| (Null) | | | 813.42 | |
| service_time | 1 | 6.398 | 807.02 | 0.011* |
| social_drinker | 1 | 7.852 | 799.17 | 0.005** |
| social_smoker | 1 | 8.883 | 790.28 | 0.003** |
| body_mass_index | 1 | 6.561 | 783.72 | 0.01* |
| son_yn | 1 | 4.826 | 778.89 | 0.028* |
| reason_for_absence_disease | 1 | 122.496 | 656.40 | 2.2e-16*** |

| 예측 \ 실제 | 4시간 이하 지각 | 4~8시간 지각 | 합계 |
| :--- | ---: | ---: | ---: |
| 4시간 이하 지각 | 326 (51.4%) | 53 (8.4%) | 379 |
| 4~8시간 지각 | 92 (14.5%) | 163 (25.7%) | 255 |
| 합계 | 418 | 216 | 634 |

| Accuracy | Sensitivity | Specificity | Precision | F1-score |
| ---: | ---: | ---: | ---: | ---: |
| 0.77 | 0.78 | 0.75 | 0.86 | 0.82 |

**해석**
1. 술을 마시고 담배를 피울수록, BMI가 높을수록, 자녀가 있고 질병 사유일수록 지각시간이 길었다.
2. 반대로 근무시간(근속)이 길수록 지각시간은 짧았다.

### 3-2. 지각 사유와 결근 사유
{{< img src="/images/posts/project/202106_delivery_lateness/fig/reason_by_lateness.webp" width="560px" position="center" >}}
<p style='text-align: center; color: gray'>지각시간대별 질병 사유 비율</p>

지각 사유는 호흡기 질환, 근골격계 손상 같은 질병과 심리상담, 환자 동행 같은 그 외 사유로 나뉜다.
- 4시간 이하 지각은 대부분 심리상담이나 물리치료를 받고 오느라 늦었다.
- 질병 때문일수록 지각시간이 길었다. 16시간 이상(결근)의 90% 이상은 질병으로 인한 불가피한 결근이었다.

### 3-3. 잦은 지각
지각 횟수가 가장 많은 5명을 살펴봤다. 1위는 113회, 5위도 40회 이상 지각했다. 이들의 지각시간 중앙값은 모두 4시간을 넘지 않았고, 사유는 대부분 심리상담이나 물리치료였다.

## 4. 종합 결론
지각시간은 음주, 흡연, BMI와 유의한 관계가 있었고, 질병이 있으면 지각을 넘어 결근으로 이어졌다. 많은 직원이 몸과 마음 양쪽의 치료를 받고 있다.

- **직원 건강 관리**: 사내 헬스장이나 건강 장려 이벤트가 도움이 될 것이다. 단, 근무시간이 길수록 지각이 짧았다고 해서 업무 강도를 높이면 안 된다. 결국 건강 악화로 이어진다.
- **육아 지원**: 자녀가 있으면 지각시간이 길었다. 사내 유치원을 운영하면 가족 일로 인한 지각을 일부 줄일 수 있다. 효율적으로 운영하려면 자녀 정보가 더 필요하다.
- **잦은 지각 예방**: 한 명이 지각하면 다른 사람이 일을 더 하게 되어 팀 분위기를 흐린다. 자주 지각하는 사람 대부분이 심리상담이나 물리치료를 사유로 들었으므로, 사내 상담사와 물리치료사를 고용해 예약제로 운영하면 충성도와 업무 효율을 함께 챙길 수 있다.

## 5. 한계점과 제언
지각하지 않는 직원의 데이터까지 있어야 지각을 예방할 힌트를 더 얻을 수 있다. 예를 들어 회사 가까이 사는 사람이 지각하지 않는다면 사택 운영을 고려해볼 수 있다.

{{<expand "R 코드">}}
```r
### 1. Setting
library(tidyverse)
library(caret)
library(car)
library(corrplot)

absent <- read.csv('Absenteeism_at_work.csv')
absent <- janitor::clean_names(absent)
absent_raw <- absent # 원본 보존
head(absent)

### 2. EDA
table(absent$absenteeism_time_in_hours)
hist(absent$absenteeism_time_in_hours)
absent %>% filter(absenteeism_time_in_hours == 0)
absent %>% filter(reason_for_absence == 0)

table(absent$id)
table(absent$month_of_absence)
table(absent$reason_for_absence)
sort(table(absent$reason_for_absence), decreasing = TRUE)
table(absent$transportation_expense) # 사람(id)마다 일괄적용
table(absent$service_time)
table(absent$age)
table(absent$work_load_average_day)
table(absent$hit_target)
table(absent$disciplinary_failure) # 징계 여부
table(absent$education)
table(absent$son)
table(absent$social_drinker)
table(absent$social_smoker)
table(absent$pet)
hist(absent$weight)
hist(absent$height)
table(absent$body_mass_index) # bmi = weight/height^2*100

### 3. Data Preprocessing
# minmax scaler
minmax <- function(x, na.rm = TRUE) {
    return((x - min(x)) / (max(x) - min(x)))
}
# 기본 전처리
tmp <- absent %>%
    filter(reason_for_absence != 0) %>% # 정보 없는 거 제거하기
    mutate(son_yn = ifelse(son >= 1, 1, 0), # 자식 여부
           pet_yn = ifelse(pet >= 1, 1, 0), # 애완동물 여부
           reason_for_absence_disease = ifelse(reason_for_absence %in% c(1:14, 17:21), 1, 0), # 사유==질병 여부
           age = minmax(age),
           transportation_expense = minmax(transportation_expense),
           distance_from_residence_to_work = minmax(distance_from_residence_to_work),
           service_time = service_time/24,
           work_load_average_day = minmax(as.numeric(gsub(",", "", work_load_average_day))),
           hit_target = minmax(hit_target),
           body_mass_index = minmax(body_mass_index),
           education = ifelse(education == 1, 0, 1), # 대졸 이상으로 binary 구분
           absenteeism = case_when(
               absenteeism_time_in_hours <= 4 ~ 0, # 4시간 이하 지각
               absenteeism_time_in_hours <= 8 ~ 1, # 8시간 이하 지각
               TRUE ~ 2)) %>%                      # 16시간 이상 지각
    select(-son, -pet, -weight, -height, -absenteeism_time_in_hours, -reason_for_absence) %>%
    select(-pet_yn, -transportation_expense) # 무의미한 변수일거라고 상식적으로 판단

# 지각과 결근 구분
absent_oneday <- tmp %>% filter(absenteeism != 2)
absent_serious <- tmp %>% filter(absenteeism == 2)

### 4-1. Logistic Regression
lm1 <- glm(absenteeism ~ . -id -month_of_absence -day_of_the_week -seasons,
           data = absent_oneday, family = 'binomial')
summary(lm1)
lm1_step <- step(lm1)
summary(lm1_step)
anova(lm1_step, test = 'Chisq')
names(lm1_step$coefficients)
lm1_reduced <- glm(absenteeism ~ service_time + social_drinker + social_smoker + body_mass_index +
                       son_yn + reason_for_absence_disease,
                   data = absent_oneday, family = 'binomial')
summary(lm1_reduced)
exp(lm1_reduced$coefficients)
vif(lm1_reduced)

for (p in seq(0.1, 0.9, by = 0.01)) { # 최적의 cutoff point 찾기
    absent_pred <- predict(lm1_step, newdata = absent_oneday, type = 'response')
    absent_pred[absent_pred >= p] <- 1
    absent_pred[absent_pred < p] <- 0
    a <- confusionMatrix(as.factor(absent_pred), as.factor(absent_oneday$absenteeism))
    cat('criterion:', p, '/ Accuracy:', a$overall['Accuracy'], '\n')
}

absent_pred <- predict(lm1_step, newdata = absent_oneday, type = 'response')
criterion = .3
absent_pred[absent_pred >= criterion] <- 1
absent_pred[absent_pred < criterion] <- 0
confusionMatrix(as.factor(absent_pred), as.factor(absent_oneday$absenteeism))
confusionMatrix(as.factor(absent_pred), as.factor(absent_oneday$absenteeism))$table
confusionMatrix(as.factor(absent_pred), as.factor(absent_oneday$absenteeism))$overall['Accuracy']

### 4-2. Descriptive Analysis
### (1) 지각
absent_oneday %>%
    group_by(absenteeism) %>%
    summarise(# m_expense = mean(transportation_expense),
              m_distance = mean(distance_from_residence_to_work),
              m_smoke = mean(social_smoker),
              m_bmi = mean(body_mass_index),
              # m_pet = mean(pet_yn),
              m_disease = mean(reason_for_absence_disease))

### (2) 결근
tmp %>% group_by(absenteeism, reason_for_absence_disease) %>% summarise(n = n()) # 병으로 인한 지각은 불가피
tmp %>% group_by(absenteeism, reason_for_absence_disease) %>% tally() %>%
    group_by(absenteeism) %>% mutate(perc = 100*n/sum(n),
                                     reason_for_absence_disease = ifelse(reason_for_absence_disease == 1, '질병O', '질병X'),
                                     absenteeism = case_when(
                                         absenteeism == 0 ~ "4시간 이하 지각",
                                         absenteeism == 1 ~ "4시간 초과 8시간 이하 지각",
                                         TRUE ~ "결근(16시간 이상 지각)"),
                                     absenteeism = factor(absenteeism)) %>%
    ggplot(aes(x = reason_for_absence_disease, y = perc, fill = reason_for_absence_disease)) +
    geom_bar(stat = 'identity') + xlab('') + ylab('Percentage(%)') + facet_wrap(~absenteeism) +
    geom_text(aes(label = paste0(round(perc, 1), '%')), vjust = 1.5) +
    ggtitle('지각시간대별 지각사유에 따른 비율') +
    theme(legend.position = 'None')

### (3) 사람 단위
for (i in 1:36) {
    tbl <- absent %>% filter(id == i) %>% select(month_of_absence) %>% table()
    tbl <- data.frame(tbl)
    cat(i)
    print(tbl)
    cat('\n')
}

# 잦은 지각 & 특정 달에 많이 자리를 비운 사람들
absent %>% group_by(id) %>% tally() %>% arrange(desc(n))
absent %>% filter(id == 3) %>% select(reason_for_absence) %>% table()  # top1) 사내 상담사, 물리치료사 고용
absent %>% filter(id == 28) %>% select(reason_for_absence) %>% table() # top2) 사내 상담사 고용
absent %>% filter(id == 34) %>% select(reason_for_absence) %>% table() # top3) 사내 상담사, 물리치료사 고용
absent %>% filter(id == 22) %>% select(reason_for_absence) %>% table() # top4) 사내 상담사, 물리치료사 고용
absent %>% filter(id == 20) %>% select(reason_for_absence) %>% table() # top5) 사내 상담사 고용
absent %>% filter(id == 11) %>% select(reason_for_absence) %>% table() # top6)
absent %>% filter(id == 15) %>% select(reason_for_absence) %>% table() # top7) 사내 상담사 고용

absent %>% filter(id == 3) %>% summarise(m = median(absenteeism_time_in_hours))
absent %>% filter(id == 28) %>% summarise(m = median(absenteeism_time_in_hours))
absent %>% filter(id == 34) %>% summarise(m = median(absenteeism_time_in_hours))
absent %>% filter(id == 22) %>% summarise(m = median(absenteeism_time_in_hours))
absent %>% filter(id == 20) %>% summarise(m = median(absenteeism_time_in_hours))

# 출퇴근거리 & 교통비
absent_raw %>% distinct(id, transportation_expense, distance_from_residence_to_work) %>% View
```
{{</expand>}}

<!-- 원본 보고서 캡처(202106_delivery_lateness-1~8.png)는 static/images/posts/project/202106_delivery_lateness/ 에 그대로 남겨두었다. -->
