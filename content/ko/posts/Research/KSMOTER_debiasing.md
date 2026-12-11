---
date: "2023-03-15T10:08:56+09:00"
description: null
draft: false
title: KSMOTER Debiasing
weight: 1
aliases: ["/posts/paper/ksmoter_debiasing/", "/posts/ml/paper/ksmoter_debiasing/", "/posts/ksmoter_debiasing/"]
---

## KDE SMOTE for Imbalanced Regression Debiasing
- 연구기간: 2023 February ~ 2023 June
- 석사학위논문의 후속논문
- 학습데이터와 평가데이터가 다른 상황에서 우수한 성능을 보임
- 한국데이터마이닝학회 SAS학생논문경진대회 우수상

## 1. Introduction
###### 회귀분석을 위한 불균형 데이터 방법론이 부족하다
불균형 데이터(imbalanced data)를 다루는 논문은 대부분 분류(classification)에 집중되어 있다. 회귀에서는 "소수 클래스"가 정해져 있지 않아서, 무엇을 늘려야 할지부터 정의해야 한다.

###### 훈련 데이터와 평가 데이터의 분포가 다르다
수집 기간 차이나 데이터 손실 때문에 훈련 데이터와 평가 데이터의 타겟 분포가 다를 수 있다. 훈련 데이터에 적게 들어 있는 구간은 평가 때 예측이 크게 틀린다.

{{< img src="/images/posts/paper/ksmoter_debiasing/fig/train_test_dist.webp" width="460px" position="center" >}}
<p style='text-align: center; color: gray'>타겟 분포가 다른 훈련 데이터(왼쪽)와 평가 데이터(오른쪽)</p>

###### 접근 방식
회귀의 불균형을 분류의 불균형처럼 다룬다. 핵심은 타겟값을 기준으로 **majority / minority를 어떻게 정의하고 나눌지**다.

## 2. Problem Definition
- **Relevance**: 타겟값의 중요도, 즉 얼마나 드문지(rareness)
- **Relevance function** `$\phi(y): \mathcal{Y} \to [0, 1]$`: 0은 가장 흔한 값, 1은 가장 드문 값

{{< img src="/images/posts/paper/ksmoter_debiasing/fig/relevance_function.webp" width="420px" position="center" >}}
<p style='text-align: center; color: gray'>Relevance function 예시: 위에서부터 φ(y), 박스플롯, 히스토그램</p>

threshold `$t$`와 타겟의 중앙값 `$m$`으로 데이터를 세 그룹으로 나눈다.

`$$\mathcal{D}_{rare} = \{\langle x, y \rangle \in \mathcal{D} : \phi(y) \ge t\}$$`

| 그룹 | 정의 |
| :--- | :--- |
| RareHigh | `$\mathcal{D}_{rareHigh} = \{\langle x, y \rangle \in \mathcal{D} : \phi(y) \ge t,\ y \ge m\}$` |
| RareLow | `$\mathcal{D}_{rareLow} = \{\langle x, y \rangle \in \mathcal{D} : \phi(y) \ge t,\ y < m\}$` |
| Normal | `$\mathcal{D}_{norm} = \mathcal{D} \setminus \mathcal{D}_{rare}$` |

## 3. Related Works
**Utility-based Regression** (Torgo & Ribeiro, 2007)은 박스플롯을 기준으로 relevance function을 만든다. 중앙값 근처는 0, 박스플롯 바깥쪽 극단값으로 갈수록 1이 된다.

{{< img src="/images/posts/paper/ksmoter_debiasing/fig/boxplot_relevance.webp" width="460px" position="center" >}}
<p style='text-align: center; color: gray'>Boxplot 기반 relevance function</p>

이 방식은 분포의 양 끝만 드물다고 보기 때문에, **봉우리가 여러 개인 분포(multimodal)에서는 봉우리 사이의 빈 구간을 잡아내지 못한다.** SMOGN 같은 기존 오버샘플링 기법이 이 relevance function을 쓴다.

## 4. Method: KSMOTER
{{< img src="/images/posts/paper/ksmoter_debiasing/fig/ksmoter_overview.webp" width="720px" position="center" >}}

1. **KDE relevance function**으로 rareness를 계산하고, 데이터를 RareLow, RareHigh, Normal로 나눈다.
2. RareLow, RareHigh를 각각 오버샘플링해 합성 데이터를 만든다.
3. 이후 원하는 모델과 결합해 분석한다.

### 4-1. KDE Relevance Function
{{< img src="/images/posts/paper/ksmoter_debiasing/fig/kde_relevance_steps.webp" width="760px" position="center" >}}

1. 타겟변수에 KDE를 적합해 밀도 `$d$`를 구한다.
2. `$1 - d$`를 계산한다. 밀도가 낮을수록 드물고 중요한 값이다.
3. MinMax scaling으로 0~1 사이 값으로 바꾼다.
4. 이 값이 threshold 이상이면 Rare, 아니면 Normal로 분류한다.
5. Rare 중 중앙값보다 작으면 RareLow, 크면 RareHigh로 나눈다.

{{< img src="/images/posts/paper/ksmoter_debiasing/fig/kde_bandwidth.webp" width="460px" position="center" >}}
<p style='text-align: center; color: gray'>bandwidth 방식에 따른 relevance function. 노란 점선이 threshold 0.6</p>

하이퍼파라미터는 `$bw_{method} = scott/3$`, `$kernel = Gaussian$`, `$t = 0.6$`을 제안한다. bandwidth를 기본값보다 좁게 잡아야 봉우리 사이의 골짜기가 드러난다.

### 4-2. Generating Synthetic Cases
RareLow, RareHigh 각각에 대해 SMOTE처럼 합성 데이터를 만든다.

1. 각 데이터(case)마다 k개의 최근접 이웃 중 하나를 랜덤으로 고른다(neigh).
2. 변수별로 case와 neigh 사이의 값을 랜덤으로 만든다(new). 범주형 변수는 둘 중 하나를 고른다.
3. new의 타겟값은 case, neigh와의 거리의 역수를 가중치로 한 가중평균이다. 가까운 쪽의 타겟을 더 많이 반영한다.

{{< img src="/images/posts/paper/ksmoter_debiasing/fig/synthetic_case.webp" width="420px" position="center" >}}

`$$d_1 = dist(case, new) = \sqrt{5}, \quad d_2 = dist(neigh, new) = 3\sqrt{5}$$`
`$$new[target] = \frac{d_2 \times case[target] + d_1 \times neigh[target]}{d_1 + d_2}$$`
`$$= \frac{3\sqrt{5} \times 12 + \sqrt{5} \times 6}{4\sqrt{5}} = \frac{42}{4} = 10.5$$`

{{<expand "Pseudo-code">}}
```text
Algorithm 1. KDE Relevance Function φ
Input : y (target), kernel (default Gaussian), bwmethod (scott, silverman, scott/3, silverman/3)
Output: relevance

1  bandwidth ← bwmethod에 따라 계산 (scott/3, silverman/3은 각각의 1/3)
2  d ← KDE(y, kernel, bandwidth)
3  d_inv ← 1 - d
4  return MinMaxScale(d_inv)

Algorithm 2. KSMOTER
Input : D, φ, t (threshold), k (KNN), N_repeat, bwmethod
Output: 원데이터 + 합성데이터

1  m ← median(y)
2  D_rareHigh ← {(x, y) ∈ D : φ(y) ≥ t, y ≥ m}
3  D_rareLow  ← {(x, y) ∈ D : φ(y) ≥ t, y < m}
4  D_norm     ← D \ (D_rareHigh ∪ D_rareLow)
5  if N_repeat is None:            # Normal과 균형이 맞도록 반복 횟수를 정함
6      N_H, N_L ← |D_norm| 대비 |D_rareHigh|, |D_rareLow| 비율로 결정
7  else:
8      N_H, N_L ← N_repeat
9  newH ← genSynthCases(D_rareHigh, k, N_H)
10 newL ← genSynthCases(D_rareLow,  k, N_L)
11 return D ∪ newH ∪ newL

Algorithm 3. genSynthCases(D_r, k, N_repeat)
1  if rows(D_r) < k + 1: return D_r
2  수치형 변수는 scaling, 범주형 변수는 one-hot encoding (KNN용)
3  for each case ∈ D_r (N_repeat번 반복):
4      neigh ← KNN(k, case) 중 하나를 랜덤으로 선택
5      for 수치형 변수 var:  a ~ U(0, 1);  new[var] ← a·case[var] + (1-a)·neigh[var]
6      for 범주형 변수 var:  new[var] ← case[var], neigh[var] 중 랜덤
7      d1 ← DIST(case, new);  d2 ← DIST(neigh, new)
8      new[y] ← (d2·case[y] + d1·neigh[y]) / (d1 + d2)
9      newCases ← newCases ∪ {new}
10 return newCases
```
{{</expand>}}

## 5. Experiments
###### 데이터
모든 데이터셋에서 훈련 데이터와 평가 데이터의 타겟 분포가 다르도록 나눴다.

| Type | Dataset | N.train | N.test | P |
| :--- | :--- | ---: | ---: | ---: |
| Simulation | simulData1 | 1027 | 300 | 6 |
| Simulation | simulData2 | 962 | 300 | 6 |
| Real World | a1 | 45 | 40 | 11 |
| Real World | a2 | 39 | 40 | 11 |
| Real World | a4 | 24 | 40 | 11 |
| Real World | a5 | 35 | 40 | 11 |
| Real World | a6 | 35 | 40 | 11 |
| Real World | a7 | 27 | 40 | 11 |
| Real World | acc | 516 | 347 | 14 |
| Real World | ava | 425 | 343 | 15 |
| Real World | bos | 125 | 102 | 13 |
| Real World | cpu | 1341 | 1639 | 12 |
| Real World | fuel | 495 | 341 | 37 |
| Real World | heat | 1782 | 1480 | 12 |
| Real World | maxt | 460 | 340 | 32 |

###### 실험 설정
| 항목 | 내용 |
| :--- | :--- |
| 검증 | 3 repeated 5-fold CV, 100 iterations |
| 모델 | XGBoost |
| 하이퍼파라미터 | `$N_{repeat} = 2$`, `$bw_{method} = scott/3$`, `$t = 0.6$`, `$k = 5$` |
| 평가지표 | MSE (`$\mathcal{D}$`, `$\mathcal{D}_{rareHigh}$`, `$\mathcal{D}_{rareLow}$`, `$\mathcal{D}_{norm}$` 각각) |
| 비교 대상 | Original, Random Oversampling (RO), SMOGN |

## 6. Results
### 6-1. Simulation Data
{{< img src="/images/posts/paper/ksmoter_debiasing/fig/mse_simulation.webp" width="560px" position="center" >}}

- 원데이터보다 모든 구간에서 MSE가 크게 줄었고, RO와는 비슷하거나 더 좋았다.
- SMOGN은 boxplot 기반 relevance function이 다봉분포의 Rare 구간을 잡지 못해 합성 데이터를 만들지 못했다.

| Method | `$\mathcal{D}$` | `$\mathcal{D}_{rareHigh}$` | `$\mathcal{D}_{rareLow}$` | `$\mathcal{D}_{norm}$` |
| :--- | ---: | ---: | ---: | ---: |
| Original | 3 | 3 | 3 | 3 |
| RO | **1.5** | **1.09** | 1.57 | **1.5** |
| KSMOTER | **1.5** | 1.91 | **1.43** | **1.5** |
<p style='text-align: center; color: gray'>방법별 평균 순위 (낮을수록 좋음)</p>

| KSMOTER vs. | `$\mathcal{D}$` | `$\mathcal{D}_{rareHigh}$` | `$\mathcal{D}_{rareLow}$` | `$\mathcal{D}_{norm}$` |
| :--- | :---: | :---: | :---: | :---: |
| simulData1: Orig | <.001 | <.001 | <.001 | <.001 |
| simulData1: RO | <.001 | 1 | <.001 | <.001 |
| simulData2: Orig | <.001 | <.001 | <.001 | <.001 |
| simulData2: RO | 1 | 1 | 0.932 | 1 |
<p style='text-align: center; color: gray'>Wilcoxon signed-rank test p-value</p>

simulData1에서는 KSMOTER가 전반적으로 우위였고, simulData2에서는 RO와 유의한 차이가 없었다.

### 6-2. Real World Data
{{< img src="/images/posts/paper/ksmoter_debiasing/fig/mse_realworld.webp" width="560px" position="center" >}}

- 원데이터, RO, SMOGN보다 MSE가 낮았다.
- 일부 데이터에서는 역시 SMOGN이 합성 데이터를 만들지 못했다.

| Method | `$\mathcal{D}$` | `$\mathcal{D}_{rareHigh}$` | `$\mathcal{D}_{rareLow}$` | `$\mathcal{D}_{norm}$` |
| :--- | ---: | ---: | ---: | ---: |
| Original | 2.62 | 2.73 | 2.17 | 2.63 |
| RO | 2.15 | 1.71 | **1.84** | 2.33 |
| SMOGN | 2.92 | 3.33 | 2.70 | 2.33 |
| KSMOTER | **1.77** | **1.70** | 2.37 | **2.04** |
<p style='text-align: center; color: gray'>방법별 평균 순위 (낮을수록 좋음)</p>

| KSMOTER vs. | `$\mathcal{D}$` | `$\mathcal{D}_{rareHigh}$` | `$\mathcal{D}_{rareLow}$` | `$\mathcal{D}_{norm}$` |
| :--- | :---: | :---: | :---: | :---: |
| acc: Orig | <0.001 | <0.001 | <0.001 | <0.001 |
| acc: RO | <0.001 | <0.001 | 0.341 | <0.001 |
| acc: SMOGN | <0.001 | <0.001 | <0.001 | <0.001 |
| bos: Orig | <0.001 | <0.001 | <0.001 | <0.001 |
| bos: RO | <0.001 | 0.428 | <0.001 | <0.001 |
<p style='text-align: center; color: gray'>Wilcoxon signed-rank test p-value (acc, bos)</p>

`$\mathcal{D}_{rareLow}$`를 빼면 모든 경우에 순위가 가장 높았고, 대부분의 데이터에서 성능 개선이 유의했다.

## 7. Conclusions
1. **Relevance function 개선**
    - KDE를 써서 주변 값의 분포까지 고려하므로, 기존 방식으로는 Rare를 구분할 수 없던 다봉분포에도 쓸 수 있다.
    - 하이퍼파라미터로 `$bw_{method} = scott/3$`, `$N_{repeat} = 2$`, `$t = 0.6$`을 제안한다.
2. **Train & test debiasing**
    - 훈련과 평가 데이터의 분포가 다를 때, 즉 특정 구간의 데이터 일부가 손실됐거나 샘플링이 고르지 못했을 때 유용하다.

## Reference
1. Branco, P., Torgo, L., & Ribeiro, R. P. (2017). SMOGN: a pre-processing approach for imbalanced regression. *First International Workshop on Learning with Imbalanced Domains: Theory and Applications*, 36–50.
2. Camacho, L., Douzas, G., & Bacao, F. (2022). Geometric SMOTE for regression. *Expert Systems with Applications*, 116387.
3. Douzas, G., & Bacao, F. (2019). Geometric SMOTE a geometrically enhanced drop-in replacement for SMOTE. *Information Sciences*, 501, 118–135.
4. Silverman, B. W. (1986). *Density estimation for statistics and data analysis* (Vol. 26). CRC press.
5. Steininger, M., Kobs, K., Davidson, P., Krause, A., & Hotho, A. (2021). Density-based weighting for imbalanced regression. *Machine Learning*, 110, 2187–2211.
6. Ren, J., Zhang, M., Yu, C., & Liu, Z. Bayesian Imbalanced Regression Debiasing.
7. Torgo, L., & Ribeiro, R. (2007). Utility-based regression. *European Conference on Principles of Data Mining and Knowledge Discovery*, 597–604. Springer.
8. Torgo, L., Ribeiro, R. P., Pfahringer, B., & Branco, P. (2013). SMOTE for Regression. *Progress in Artificial Intelligence, EPIA 2013*, LNCS 8154. Springer.
9. Yang, Y., Zha, K., Chen, Y., Wang, H., & Katabi, D. (2021). Delving into deep imbalanced regression. *International Conference on Machine Learning*, 11842–11851.

<!-- 원본 발표 슬라이드(슬라이드1~31.png)는 static/images/posts/paper/ksmoter_debiasing/ 에 그대로 남겨두었다. -->
