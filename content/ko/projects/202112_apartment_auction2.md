---
project_category: course
aliases: ["/posts/project/202112_apartment_auction2/", "/posts/202112_apartment_auction2/"]
date: "2021-12-15T10:08:56+09:00"
description: null
draft: false
title: "아파트 경매가격 예측 2"
weight: 1
---

## 아파트 경매가격 예측
- 분석기간: 2021 October ~ 2021 December
- 같은 해 ESC에서 진행했던 파이널프로젝트와 데이터는 같다.
- 하지만 다양한 아이디어를 시도해보고 싶어서 아예 다른 방법론을 적용하여 분석을 시도해보았다.

## 1. 데이터

서울·부산 지역 최근 2년간 아파트 경매 약 1,900건의 등기부, 임차, 감정가, 유찰 횟수 등의 정보를 담은 데이터다. 최종 목표는 아파트 낙찰가(Hammer_price)를 예측하는 것이다.

그런데 낙찰가와 최저경매액(Minimum_sales_price)의 상관계수가 **0.9946**으로, 다른 변수와 비교할 수 없을 만큼 강하다. 경매 특성상 대부분의 낙찰가가 최저경매액에서 몇 배 이상 벗어나지 않기 때문이다. 이대로라면 최저경매액이 다른 변수들의 설명력을 다 잡아먹게 되므로, 타겟을 **낙찰가 상승 비율**로 바꾸었다.

`$$\text{target} = \frac{\text{낙찰가}}{\text{최저경매액}} \times 100$$`

| 구분 | 변수명 | 설명 |
|---|---|---|
| 연속형 | Claim_price | 경매 신청인의 청구 금액 대비 최저매각가격 (비율) |
| | Auction_count | 총경매횟수 |
| | Total_appraisal_ratio | 총감정가 대비 최저매각가격 (비율) |
| | Auction_duration | 경매지속일 |
| | Relative_height | 건물 상대적 높이 (현재층/전체층) |
| | Total_auction_area | 경매 총 면적 (land area + building area) |
| | Age_of_Building | 건물 연식 (최초 경매일 − 최초등기일, 연단위) |
| 범주형 | Apartment_usage | 아파트(1) or 주상복합(0) |
| | Share_auction_YorN | 지분경매(1) or 지분경매 아님(0) |
| | Tenant | 임차인 있음(1) or 임차인 없음(0) |
| | Auction_class_random | 임의 경매(1) or 강제 경매(0) |
| | Seoul | 서울(1) or 부산(0) |
| 타겟 | target | 낙찰가 상승 비율 (낙찰가/최저경매액×100) |

## 2. 연구의 중요성

명목형 변수의 활용법을 두 가지 측면에서 다시 조명해보고자 했다.

1. **one-hot encoding이 아닌 다른 방식.** 명목형 변수를 일종의 종속변수로 보고 로지스틱 회귀를 돌린 뒤, cutoff를 통과하기 전의 확률을 변수로 쓴다. 예를 들어 Seoul(1이면 서울, 0이면 부산)을 '서울일 확률'로 바꾸는 것이다. 0과 1뿐인 이산형 변수를 0~1 사이의 연속형 변수처럼 쓸 수 있다는 점이 장점이 될 것으로 기대했다.
2. **데이터 불균형 측면에서 명목형 변수 보완.** 불균형 문제는 보통 분류 문제에서 종속변수가 한쪽으로 치우친 경우 SMOTE 같은 oversampling/undersampling으로 다룬다. 그런데 종속변수가 아닌 변수의 불균형을 맞춰주어도 성능이 오르지 않을까? 변수 중요도로 파악한 중요한 명목형 변수의 불균형을 맞춰주면, 그 변수가 가진 정보량이 늘어날 수 있다. 모든 변수에 SMOTE를 할지, 중요도(또는 상관계수)에 따라 골라서 할지는 성능 테스트로 정하기로 했다.

## 3. 연구 배경

[1]에서는 fMRI 데이터로 장면을 분류하는 linear kernel SVM을 학습시키면서, loss function을 AWL(activity weighted loss)로 설정했다.

`$$\phi_\varphi(x,z) = \max\big(0,\ (1-z)\cdot M(x,z)\big), \quad M(x,z) = \begin{cases} 1 + c_x, & z < 1 \\ 1, & \text{o.w.} \end{cases}$$`

확신을 가질수록 fMRI에 나타나는 뇌 활성(voxel activity)의 activity weight `$c_x$`가 높아진다. 즉, 확신을 가졌는데도 잘못 분류한 경우에 더 큰 페널티를 준다. 여기서 `$c_x$`는 뇌영상 데이터에 Platt probability를 적용해서 구하는데, Platt probability란 모델의 결과값을 다시 로지스틱 회귀로 보정한 값이다. 확신하는 정도를 확률로 나타내는 것이다.

[1]에서는 HL(Hinge Loss)을 AWL로 바꾸기만 했는데도 성능이 눈에 띄게 좋아졌다. 저자들은 activity weight가 부족한 feature representation을 보완해주었다고 해석했다. 여기서 아이디어를 얻어 **0, 1로 나뉜 명목형 변수를 0~1 사이의 확률값으로 변환**해보기로 했다.

그리고 일반적으로 종속변수의 불균형이 없으면 각 클래스에 대해 충분한 정보가 있다고 본다. 하지만 이를 직접 성능 비교로 확인해본 경험은 아직 없었다. 회귀 문제에서는 종속변수의 불균형을 파악하기도 애매하다. 그래서 **눈여겨볼 만한 명목형 변수를 일종의 종속변수로 보고 불균형을 맞춰주면** 예측 성능이 오를 것으로 기대했다.

## 4. 연구 결과

모든 방법에서 XGBoost로 성능을 평가했다. 타겟인 낙찰가는 평균 약 4.7억, 중앙값 약 3.6억으로 값이 크기 때문에, 예측이 조금만 빗나가도 RMSE가 크게 변한다. 그래서 해당 대회 1등 RMSE(**28,079,459**)와 비교해 얼마나 좋은지를 살폈다.

이 데이터는 DACON에서 가져온 것이라 평가 데이터의 정답이 제공되지 않는다. 그래서 훈련 데이터를 **7:3**으로 나누어 훈련용/평가용으로 사용했다.

**비교대조군**: 파라미터 튜닝 없이 XGBoost에 적합한 결과 RMSE는 **45,226,500**, 1등 대비 **1.61배**였다.

{{< img src="/images/posts/project/202112_apartment_auction2/fig/fi_baseline.webp" width="520px" position="center" >}}
<p style='text-align: center; color: gray'>Figure 2. Feature Importance (Standard XGBoost)</p>

### 4-1. 실험 1: 명목형 변수 처리 (Platt's Probability)

명목형 변수를 일종의 타겟으로 보고 0~1 사이의 확률값으로 바꾼 뒤 성능을 비교했다. 예를 들어 지분경매 여부(Share_auction_YorN)를 0과 1로 나누는 대신 '지분경매일 확률'로 바꾸는 것이다. 이렇게 하면 단순히 지분경매 여부가 아니라 지분경매의 특징을 얼마나 띠는지로 의미가 바뀌기 때문에, 이 변수가 유의하다면 성능도 오를 것으로 예상했다.

#### 4-1-1. 실험 1-1: Logistic Regression

`sklearn.linear_model`의 LogisticRegression으로 명목형 변수들을 확률값으로 바꾸었다. 입력은 훈련 데이터 중 연속형 변수만 사용했다. 정확도는 모두 0.5를 넘었다.

| Apartment_usage | Share_auction_YorN | Tenant | Auction_class_random | Seoul |
|---|---|---|---|---|
| 0.864 | 0.959 | 0.704 | 0.751 | 0.641 |

XGBoost에 적합한 결과 RMSE는 **45,530,710**, 1등 대비 **1.62배**로 대조군과 유의미한 차이가 없었다.

{{< img src="/images/posts/project/202112_apartment_auction2/fig/fi_exp1_lr.webp" width="520px" position="center" >}}
<p style='text-align: center; color: gray'>Figure 3. Feature Importance (Categorical Variable Tuning – Logistic Regression)</p>

#### 4-1-2. 실험 1-2: Random Forest

`sklearn.ensemble`의 RandomForestClassifier로 같은 작업을 했다. 입력은 4-1-1과 같다. 정확도는 모두 1에 가까웠다.

| Apartment_usage | Share_auction_YorN | Tenant | Auction_class_random | Seoul |
|---|---|---|---|---|
| 1.0 | 1.0 | 0.999 | 0.999 | 1.0 |

RMSE는 **43,954,95**(원문 표기 그대로), 1등 대비 **1.565배**로 소폭 좋아졌다. 다만 큰 차이는 아니었고, 명목형 변수의 불균형 때문에 확률값이 과적합되었기 때문이라고 볼 수 있다.

{{< img src="/images/posts/project/202112_apartment_auction2/fig/fi_exp1_rf.webp" width="520px" position="center" >}}
<p style='text-align: center; color: gray'>Figure 4. Feature Importance (Categorical Variable Tuning – Random Forest)</p>

#### 4-1-3. 실험 1 정리

| | 대조군 | Logistic Regression | Random Forest |
|---|---|---|---|
| RMSE | 45,226,500 | 45,530,710 | 43,954,95 |
| 1등 대비 | 1.61배 | 1.62배 | 1.565배 |
| 데이터 크기 (훈련/평가) | 1323 / 567 | 1323 / 567 | 1323 / 567 |

로지스틱 회귀로 변환했을 때는 성능 향상이 없었고, 랜덤포레스트로 변환했을 때는 소폭 향상되었다.

명목형 변수의 변수 중요도 순위 (괄호 밖은 명목형 변수 5개 중 순위, 괄호 안은 전체 11개 변수 중 순위):

| 명목형 변수 | 대조군 | Logistic Regression | Random Forest |
|---|---|---|---|
| Apartment_usage | 1 (7) | 2 (2) | 1 (1) |
| Share_auction_YorN | 2 (8) | 1 (1) | 2 (4) |
| Seoul | 3 (9) | 3 (5) | 4 (6) |
| Auction_class_random | 4 (10) | 5 (10) | 5 (7) |
| Tenant | 5 (11) | 4 (7) | 3 (5) |

대조군에서 하위권이던 명목형 변수들이 변환 후 위로 올라왔다. 예측 성능은 크게 나아지지 않았지만, **명목형 변수들의 정보를 끌어올렸다**는 점에서 의미 있는 시도였다.

### 4-2. 실험 2: 명목형 변수 SMOTE (Upsampling)

대조군에서는 모든 명목형 변수의 중요도가 하위권이었다. 실제로 정보가 없어서일 수도 있지만, XGBoost가 이 변수들의 정보를 충분히 활용하지 못한 것일 수도 있다. 그래서 명목형 변수 일부를 일종의 종속변수로 보고, 나머지 독립변수를 그대로 넣어 SMOTE(`imblearn.over_sampling`)로 불균형을 1에 가깝게 맞춘 뒤 성능을 쟀다. 모든 실험에서 XGBoost는 파라미터 튜닝 없이 적합했다.

#### 4-2-1. 실험 2-1: 중요도가 높은 변수 SMOTE

Figure 2~4를 종합하면 명목형 변수 중 **Apartment_usage**의 중요도가 가장 높았다. 이 변수의 정보량을 늘려 성능을 올려보려 했다.

- 데이터: 훈련 2286개, 평가 980개
- RMSE **43,582,466**, 1등 대비 **1.55배**

소폭 좋아졌지만 큰 차이는 없었다. upsampling 전에도 Apartment_usage에서 얻을 수 있는 정보는 이미 얻고 있었다고 해석할 수 있다.

{{< img src="/images/posts/project/202112_apartment_auction2/fig/fi_smote_apt_usage.webp" width="520px" position="center" >}}
<p style='text-align: center; color: gray'>Figure 5. Feature Importance (SMOTE – Apartment_usage)</p>

#### 4-2-2. 실험 2-2: 중요도가 낮은 변수 SMOTE

이번에는 중요도가 가장 낮았던 **Auction_class_random**을 upsampling했다. 중요도가 낮은 건 정보가 없어서일 수도 있지만, 정보를 충분히 활용하지 못해서일 수도 있기 때문이다.

- 데이터: 훈련 1988개, 평가 852개
- RMSE **41,903,732**, 1등 대비 **1.49배**

RMSE가 400만 가까이 줄어, 대조군보다 성능이 유의미하게 좋아졌다.

{{< img src="/images/posts/project/202112_apartment_auction2/fig/fi_smote_auction_class.webp" width="520px" position="center" >}}
<p style='text-align: center; color: gray'>Figure 6. Feature Importance (SMOTE – Auction_class_random)</p>

#### 4-2-3. 실험 2-3: 불균형도(IR)가 큰 변수 SMOTE (1개)

세 번째로는 불균형도(Imbalanced Ratio)를 기준으로 골랐다. 불균형도가 클수록 변수의 정보가 분석기에 균형 있게 반영되지 못할 것이라 보았다.

| Apartment_usage | Share_auction_YorN | Tenant | Auction_class_random | Seoul |
|---|---|---|---|---|
| 6.354 | **23.231** | 2.387 | 3.021 | 1.829 |

불균형도가 가장 큰 **Share_auction_YorN**을 upsampling했다.

- 데이터: 훈련 2536개, 평가 1088개
- RMSE **39,398,958**, 1등 대비 **1.40배**

RMSE가 600만 가까이 줄었다.

{{< img src="/images/posts/project/202112_apartment_auction2/fig/fi_smote_share.webp" width="520px" position="center" >}}
<p style='text-align: center; color: gray'>Figure 7. Feature Importance (SMOTE – Share_auction_YorN)</p>

#### 4-2-4. 실험 2-4: 불균형도가 큰 변수 SMOTE (2개)

2-3의 결과가 좋아서, 불균형도가 가장 큰 Share_auction_YorN과 그다음인 Apartment_usage를 차례로 upsampling했다.

- 데이터: 훈련 4214개, 평가 1806개
- RMSE **34,171,101**, 1등 대비 **1.22배**

RMSE가 1,000만 이상 줄었다. 평가 데이터는 다르지만, 해당 대회 **4등과 5등 사이**에 해당하는 결과다.

{{< img src="/images/posts/project/202112_apartment_auction2/fig/fi_smote_share_apt.webp" width="520px" position="center" >}}
<p style='text-align: center; color: gray'>Figure 8. Feature Importance (SMOTE – Share_auction_YorN, Apartment_usage)</p>

#### 4-2-5. 실험 2 정리

| | 대조군 | 높은 중요도 SMOTE<br>(Apartment_usage) | 낮은 중요도 SMOTE<br>(Auction_class_random) | 불균형도 SMOTE 1개<br>(Share_auction_YorN) | 불균형도 SMOTE 2개<br>(+ Apartment_usage) |
|---|---|---|---|---|---|
| RMSE | 45,226,500 | 43,582,466 | 41,903,732 | 39,398,958 | **34,171,101** |
| 1등 대비 | 1.61배 | 1.55배 | 1.49배 | 1.40배 | **1.22배** |
| 훈련/평가 | 1323 / 567 | 2286 / 980 | 1988 / 852 | 2536 / 1088 | 4214 / 1806 |

- **변수 중요도 기준**: 중요도가 높은 변수는 큰 향상이 없었고, 낮은 변수에서 유의미한 향상이 있었다. 낮은 중요도를 보인 변수가 사실은 유의미한 정보를 가지고 있었고, Table 5와 연결해 보면 연속형이 아니라 명목형이었기 때문에 생긴 문제라고 볼 수 있다.
- **불균형도 기준**: 불균형도가 클수록 정보가 덜 반영된다고 보는 게 합리적이다. 가장 큰 Share_auction_YorN만 SMOTE해도 유의미하게 좋아졌고, Apartment_usage까지 더하자 더 크게 좋아졌다.

종합하면, 변수 중요도보다 **불균형도 관점에서 명목형 변수를 upsampling**하는 방식이 유의미한 성능 향상으로 이어졌다.

## 5. 결론

### 5-1. 의의

명목형 변수의 처리를 종합적으로 다뤘다는 데 의미가 있다. 종속변수만 SMOTE하는 것이 아니라, **독립변수도 SMOTE하는 기준과 방식**을 생각해본 연구다.

- one-hot encoding처럼 이분법적으로 나누면 변수가 가진 의미를 디테일하게 반영하지 못하고, 변수가 불균형하면 더욱 그렇다.
- 실험 1에서는 [1]의 Platt probability 아이디어로 명목형 변수를 0~1 사이 확률값으로 바꾸었다. 예측 성능은 크게 오르지 않았지만, 명목형 변수의 정보를 연속형 변수와 비슷한 수준으로 끌어올렸다.
- 실험 2에서는 불균형한 명목형 변수가 알고리즘에 정보를 충분히 주지 못하는 문제를 다뤘다. 변수 중요도 기준으로 고르면 소폭, 불균형도 기준으로 고르면 더 큰 폭으로 성능이 향상되었다.

### 5-2. 한계

1. **데이터 크기.** 원래는 train 1,933개, test 829개지만 test의 낙찰가가 제공되지 않아 train만 7:3으로 나눠 썼다. 그래서 SMOTE의 효과가 아니라 데이터가 늘어서 생긴 향상이라는 비판이 있을 수 있다. 데이터가 늘어도 성능이 오르지 않은 실험 2-1도 있지만, 향상 폭이 가장 컸던 2-4가 데이터 크기도 가장 컸다. 다만 이 연구의 핵심은 독립변수 중 명목형 변수를 upsampling할 때 **불균형도를 기준으로 제시**했다는 점이다.
2. **연속형 변수의 불균형은 고려하지 않았다.** [2]에 따르면 분류뿐 아니라 회귀에서도 imbalance를 정의할 수 있다. 추후 이를 참고해 보완할 수 있다.
3. **binary 명목형 변수만 다뤘다.** 3개 이상의 값을 갖는 명목형 변수에는 어떻게 적용할지 고민이 더 필요하다. 또 실험 1은 연속형 변수들로 명목형 변수를 예측했기 때문에 다중공선성 문제에서 자유롭지 않다.

## 6. 참고문헌

1. Fong, R. C., Scheirer, W. J., & Cox, D. D. (2018). Using human brain activity to guide machine learning. *Scientific Reports*, 8(1), 1-10.
2. Yang, Y., Zha, K., Chen, Y. C., Wang, H., & Katabi, D. (2021). Delving into Deep Imbalanced Regression. arXiv preprint arXiv:2102.09554.

<!-- 원본 보고서 이미지(202112_apartment_auction2-01~13.png)는 static/images/posts/project/202112_apartment_auction2/ 에 그대로 보관 -->
