---
project_category: course
aliases: ["/posts/project/202105_apartment_auction/", "/posts/202105_apartment_auction/"]
date: "2021-05-03T10:08:56+09:00"
description: null
draft: false
title: "아파트 경매가격 예측"
weight: 1
---

# ESC 2021 SPRING Final Project
- 분석기간: 2021 May ~ 2021 June
- 연세대학교 통계학회 ESC 2021년 봄학기에 진행한 파이널 프로젝트 내용이다. 베이지안 회귀분석 코딩 파트를 맡았다.

## My Role
1. 베이지안 회귀분석 코딩
  - BMA(Bayesian Model Averaging)을 통해 최종 변수 선택
  - `conditional probability`, `g-prior`, `BMA` 과정을 모두 직접 코딩하였다. 

2. 명목형 변수 전처리
  - 심리학 논문에서 접한 Platt's Probability 개념 활용

## What I Have Learned
1. 타겟 변수 변경
  - 낙찰가(Hammer_price)가 타겟 변수였는데, 아파트마다 가격 편차가 크고 최저경매액(경매 시작 금액)이라는 변수와 큰 상관관계가 있어서 다른 변수의 설명력을 다 잡아먹는 문제가 있었다.
  - 그래서 낙찰가를 최저경매액으로 나눈 '최저경매액 대비 상승률(y2)'를 타겟 변수로 변경하여 예측 task에 활용하였다.
  - 그 결과, 성능이 크게 향상되었다.
  - 타겟 변수를 유의미하게 처리한 후 예측을 시도한 첫 번째 프로젝트여서 개인적으로 큰 배움을 얻을 수 있었다.

2. Platt's Probability
  - 흔하게 사용되는 `One-hot Encoding`이나, CatBoost에서 활용하는 `Greedy target statistics`가 아닌 새로운 방법을 시도해보았다는 데에 의의가 있다.
  - 추후 다양한 데이터에 적용해봄으로써 명목형 변수를 전처리하는 법에 대해서 연구해보고자 한다.

3. Bayesian Linear Regression
  - 빈도주의자 관점에서 MSE를 최소화하는 최적의 `$\beta$`를 찾는 것이 아니라, 베이지안 관점에서 `$\beta$`가 fixed value가 아니라 분포를 갖는 모수로서 보고 최적의 값을 찾아나가는 코딩을 할 수 있었다.
  - 해당 과정을 R이 아니라 python으로 함에 따라, `conditional probability`, `g-prior`, `BMA` 과정을 모두 직접 코딩하면서 python 코딩 실력도 적당히 향상시킬 수 있었다.

---

## 발표 내용

### 1. 데이터
- 2년 동안 서울·부산에서 진행된 아파트 경매 약 2,700건. 이상치를 제거하고 **1,878건**을 사용했다.
- 목표는 경매 물건의 **낙찰가(Hammer_price)** 예측이다.

###### 수치형 변수
| 변수 | 설명 |
| :--- | :--- |
| Claim_price | 경매 신청인의 청구금액 |
| Auction_miscarriage_count | 총 유찰횟수 |
| Minimum_sales_price | 최저매각가격 |
| Total_auction_area | 총 토지 경매면적 |
| Degree_of_height | 현재 층 / 총 층수 |
| Age_of_building | 최초경매일 − 보존등기일 |
| Auction_duration(month) | 최종경매일 − 최초경매일 |
| kospi, rain, temp_mean/min/max | 월별 코스피 지수, 강수량, 평균·최저·최고 기온 (외부 데이터) |

###### 명목형 변수
| 변수 | 설명 |
| :--- | :--- |
| Auction_class | 경매구분 (강제 / 임의) |
| Creditor | 채권자 (기업 / 개인) |
| Apartment_usage | 건물의 대표용도 (아파트 / 주상복합) |
| Specific | 기타 특이사항 (주로 1차 감정가) |
| Share_auction_YorN | 지분경매 여부 |
| Bid_common | 입찰구분 (일반 / 그 외) |
| Seoul | 지역구분 (서울 / 부산) |
| Rent | 임차인 유무 |

### 2. 타겟 변수 변경
낙찰가는 최저매각가격과 거의 직선 관계다. 그대로 예측하면 이 변수 하나가 다른 모든 변수의 설명력을 잡아먹는다.

{{< img src="/images/posts/project/apartment_auction/fig/scatter_hammer_min.webp" width="480px" position="center" >}}
<p style='text-align: center; color: gray'>최저매각가격(x)과 낙찰가(y)</p>

그래서 낙찰가를 최저매각가격으로 나눈 비율을 타겟으로 바꿨다 (ratio estimator).
`$$y_2 = \frac{\text{Hammer\_price}}{\text{Minimum\_sales\_price}}$$`

### 3. 전처리
###### 수치형: MinMax Scaling
- 스케일링 후 음수가 있으면 예측값이 음수로 나와 잔차가 커지는 경우가 있어, 0~1 사이로 매핑했다.
- Degree_of_height는 이미 비율이라 제외했다.

###### 명목형: Platt's probability
가변수(0/1)를 그대로 쓰지 않고, 각 가변수를 종속변수로 두고 나머지 변수로 로지스틱 회귀를 적합한 뒤 **cutoff를 거치기 전의 확률**로 바꿔 넣었다. 예를 들어 Seoul(1 = 서울, 0 = 부산)은 "서울일 확률"이 된다. 이산형 변수를 연속형으로 바꾸는 효과가 있다.

| 변수 | 로지스틱 회귀 Accuracy |
| :--- | ---: |
| Auction_class | 0.783 |
| Creditor | 0.776 |
| Apartment_usage | 0.862 |
| Specific | 0.977 |
| Share_auction_YorN | 0.965 |
| Bid_common | 0.945 |
| Seoul | 0.760 |
| Rent | 0.728 |

### 4. 베이지안 회귀 (BMA)
g-prior를 둔 선형회귀에서 변수 포함 여부 `$z_j \in \{0, 1\}$`를 Gibbs sampler로 뽑아, 자주 뽑힌 변수 조합을 고르는 방식이다. R 패키지 없이 Python으로 직접 구현했다.

###### 주변우도 `$\log p(y | X_z)$`
```python
def lpy_X(y, X, g = len(y), nu0 = 1):
    n = X.shape[0]
    p = X.shape[1]
    s20 = sum(sm.OLS(y, X).fit().resid**2) / sm.OLS(y, X).fit().df_resid
    if p == 0:
        Hg = 0
        s20 = statistics.mean(y**2)
    elif p > 0:
        X_T = np.transpose(X)
        Hg = (g/(g+1)) * np.dot(np.dot(X, inv(np.dot(X_T, X))), X_T)
    y_T = np.transpose(y)
    identity_mat = np.diag(np.repeat(1, n))
    i_H = identity_mat - Hg
    SSRg = np.dot(np.dot(y_T, i_H), y)
    return (-0.5
            * (n * np.log(np.pi) + p * np.log(1+g) + (nu0+n)*np.log(nu0*s20+SSRg) - nu0*np.log(nu0*s20))
            + math.lgamma((nu0+n)/2)
            + math.lgamma(nu0/2))
```
* 슬라이드 원본 그대로 옮겼다. 정확한 식은 마지막 항이 `- lgamma(nu0/2)`인데, 모든 모형에 똑같이 붙는 상수라 모형 비교 결과에는 영향이 없다.

###### g-prior 사후분포에서 `$\beta, \sigma^2$` 뽑기
```python
def lm_gprior(y, X, g=X.shape[0], nu0=1):
    s20 = sum(sm.OLS(y, X).fit().resid**2) / sm.OLS(y, X).fit().df_resid
    n = X.shape[0]; p = X.shape[1]
    X = np.asmatrix(X); y = np.asmatrix(y); y_T = np.transpose(y); X_T = np.transpose(X)
    Hg = g/(g+1)*X*inv(X_T*X)*X_T
    SSRg = y_T*(np.ones(shape=(n,n))-Hg)*y
    s2 = 1/np.random.gamma(shape=(nu0+n)/2, scale=2/(nu0*s20+SSRg))
    Vb = g/(g+1)*inv(X_T*X)
    Eb = Vb * X_T * y
    E = np.asmatrix(np.random.normal(0, np.sqrt(s2), size=(1,p)))
    beta = np.transpose(np.transpose(E*np.asmatrix(cholesky(Vb))) + Eb)
    beta = np.asarray(beta.tolist()[0])
    return beta, s2
```

###### Gibbs sampler로 `$z$` 갱신
변수를 무작위 순서로 돌면서 `$z_j$`를 하나씩 뒤집어 보고, 주변우도 비에 따라 받아들일지 정한다.
```python
tmp = X.shape[1]-1  # 독립변수 개수 -1
for s in np.arange(0, S, 1):
    for j in pd.Series(np.arange(0,tmp,1)).sample(tmp, replace = False).values:
        zp = z.copy()
        zp[j] = 1 - zp[j]
        lpy_p = lpy_X(y, X.loc[:, zp == 1])
        r = (lpy_p - lpy_c)*(-1)**(zp[j] == 0)
        z[j] = np.random.binomial(n=1, p=(1/(1+np.exp(-r))).tolist()[0], size=1)
        if z[j] == zp[j]:
            lpy_c = lpy_p
    beta = z.copy()
    if np.sum(z) > 0:
        beta[z==1] = np.asarray(lm_gprior(y, X.loc[:,z==1])[0])
    Z2[s,:] = z
    BETA2[s,:] = beta
```

###### 변수 선택 결과
1,000번 반복에서 가장 많이 뽑힌 `$z$`(1,000번 중 531번)를 최종 모형으로 썼다. 2~5위 조합의 비율은 0.117, 0.064, 0.034, 0.032로 1위와 차이가 컸다.

<div class="jw-fig-row">
<a href="/images/posts/project/apartment_auction/fig/bma_inclusion.webp"><img src="/images/posts/project/apartment_auction/fig/bma_inclusion.webp" alt="변수별 포함 확률. 빨간 선이 0.5" loading="lazy"></a>
<a href="/images/posts/project/apartment_auction/fig/bma_coef.webp"><img src="/images/posts/project/apartment_auction/fig/bma_coef.webp" alt="선택된 변수의 회귀계수" loading="lazy"></a>
</div>
<p style='text-align: center; color: gray'>왼쪽: 변수별 포함 확률 (빨간 선 0.5) · 오른쪽: 선택된 변수의 계수</p>

- **선택 (11개)**: Auction_class, Claim_price, Auction_miscarriage_count, Creditor, Apartment_usage, Share_auction_YorN, Bid_common, Degree_of_height, Age_of_building, Rent, Auction_duration(month)
- **제외**: Specific, Seoul, kospi, rain, temp_mean, temp_min, temp_max, Total_auction_area

| 변수 | 계수 |
| :--- | ---: |
| Auction_class | 0.209 |
| Claim_price | 0.000 |
| Auction_miscarriage_count | 0.101 |
| Creditor | 0.278 |
| Apartment_usage | 0.797 |
| Share_auction_YorN | −0.770 |
| Bid_common | 0.233 |
| Degree_of_height | −0.046 |
| Age_of_building | 0.000 |
| Rent | 0.372 |
| Auction_duration(month) | −0.001 |

###### 예측
1. 비율 `$y_2$`를 예측한다 (y2_pred).
2. 여기에 최저매각가격을 곱해 낙찰가로 되돌린다 (y_pred).
3. 낙찰가는 최저매각가격보다 낮을 수 없으므로, y_pred와 최저매각가격 중 큰 값을 최종 예측값으로 쓴다.

<div class="jw-fig-row">
<a href="/images/posts/project/apartment_auction/fig/residual_all.webp"><img src="/images/posts/project/apartment_auction/fig/residual_all.webp" alt="전체 잔차 플롯" loading="lazy"></a>
<a href="/images/posts/project/apartment_auction/fig/residual_10_90.webp"><img src="/images/posts/project/apartment_auction/fig/residual_10_90.webp" alt="하위 10%~상위 10% 구간 잔차 플롯" loading="lazy"></a>
</div>
<p style='text-align: center; color: gray'>잔차 플롯. 왼쪽: 전체 · 오른쪽: 예측값 하위 10%~상위 10% 구간</p>

- RMSE **59,133,901.76**원으로, 1등 팀 RMSE의 **1.959배**였다. 아파트 가격이라 RMSE 자체가 기본적으로 크다.
- 예측값이 커질수록 잔차가 퍼지는 모양이다.

### 5. 해석
- **Auction_class**: 강제경매일수록 최저가 대비 낙찰가 비율이 높다. 임의경매는 공신력이 없는 반면, 강제경매는 적법한 절차를 따라 쉽게 취소되지 않는다. 법적 보호를 받기 때문에 낙찰가가 더 높게 책정된 것으로 추정한다.
- **Apartment_usage**: 아파트가 주상복합보다 최저가 대비 낙찰가 비율이 높다. 실제 통계에서도 같은 경향이 나타난다.

| 구분 | 2009년 10월 | 2009년 12월 | 2010년 3월 |
| :--- | ---: | ---: | ---: |
| 일반아파트 | 86.7 | 83.9 | 83.7 |
| 주상복합 | 83.4 | 83.4 | 75.2 |
| 차이 | 3.3%p | 0.5%p | 8.5%p |
<p style='text-align: center; color: gray'>수도권 일반아파트와 주상복합 낙찰가율 비교 (단위: %, 자료: 지지옥션)</p>

### 6. 선형회귀와 비교
팀원들은 같은 타겟으로 빈도주의 선형회귀를 적합했다. 전진·후진 AIC로 변수를 고르고 VIF가 큰 변수를 뺐다.

| 모형 | RMSE (y2) | RMSE (낙찰가) |
| :--- | ---: | ---: |
| Full | 0.085718 | 5.543e7 |
| Backward AIC | 0.085168 | 5.528e7 |
| Backward AIC + VIF | 0.085590 | 5.373e7 |

| | 베이지안 (BMA) | 선형회귀 |
| :--- | :--- | :--- |
| 변수 수 | 11개 | 4개 (Claim_price, Auction_miscarriage_count, Creditor, Apartment_usage) |
| RMSE | 59,133,901.76 | 53,729,761.08 |
| 1등 대비 | 1.959배 | 1.78배 |

### 7. 한계점
- 파생변수를 충분히 만들지 못했다.
- 외부 데이터(코스피, 날씨)는 월 단위라 효과가 거의 없었다. BMA에서도 모두 제외됐다.
- 선형모형에 맞는 변수 변환을 찾지 못했다.

<!-- 원본 발표 슬라이드(Slide1~40.PNG)는 static/images/posts/project/apartment_auction/ 에 그대로 남겨두었다. -->
