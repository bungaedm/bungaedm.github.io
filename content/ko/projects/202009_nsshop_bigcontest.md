---
project_category: competition
aliases: ["/posts/project/202009_nsshop_bigcontest/", "/posts/202009_nsshop_bigcontest/"]
org: "BigContest 챔피언스리그"
date: "2020-09-04T10:08:56+09:00"
description: null
draft: false
title: "NS Shop+ 홈쇼핑 매출 예측"
weight: 1
---

## [BigContest] NS Shop+ 홈쇼핑 실적 예측
- 분석기간: 2020 August ~ 2020 September
- 본 대회는 `BigContest`에서 주최한 대회로, NS Shop+의 `2020년 6월 실적을 예측`하는 것이 주목적이었다.
- 그리고 이를 바탕으로 최적 수익을 고려한 요일별/시간대별/카테고리별 `편성 최적안 방안(모형)`을 제시하는 것까지가 대회 요구사항이었다.
- 평가방법은 `MAPE`(Mean Abosolute Percentage Error) 평균절대비율오차였다.


## My Role
**1. 상품군별 데이터 해석**
  - 생활용품, 가구, 침구, 무형 카테고리 데이터 해석
  - 상품군별로 특징이 다를 것으로 판단되어 역할을 분담하여 데이터 분석을 실시하였다.

**2. 노출시간 전처리**
  - (1-1) 반올림
  - (1-2) Missing Value Imputation (`ffill`)
  - (1-3) 그룹화
<br>
  - (2-1) 노출시간 누적 및 총합 계산

**3. Business 모델에 안 맞는 데이터 처리**
  - 취급액 = 판매단가 X 주문량
  - 취급액이 판매단가보다 작은 경우는 오류이므로, 0원으로 변경

**4. 상품명 전처리**
  - (1) 브랜드 추출
  - (2) 세트 상품 여부
  - (3) 상품군별 소분류 추출

## What I Have Learned
**1. 실제 데이터는 생각보다 오류가 많다.**
  - (My Role의 3번 참고)
  
**2. 제공되지 않은 정보가 많다.**
  - 다양한 할인경로로 인해, 고객마다 할인받은 금액이 다르다.

**3. 불균형데이터 Upsampling**
  - 상품군별 데이터 개수가 달랐는데, 부족한 카테고리의 경우 n배 데이터수를 늘려주었다.
  - 이후 SMOTE와 같은 방법론이 있다는 것을 알게 되었다.

**4. 파생변수 하나가 성능 향상으로 이어진다.**
  - `누적 노출시간`이 성능 향상에 크게 기여하였다.

**5. Bayesian Optimization**
  - hyperparameter 선정 시, 사전지식을 활용하면 보다 좋은 성능으로 이어질 수 있다.

  
## Difficulty
1. 데이터가 정제되지 않거나 잘못 정제된 경우가 있었다.
2. 상품군별로 특징이 상이했다.
3. 학습데이터에 존재하지 않는 정보가 평가데이터에 존재했다.
4. 코로나로 인한 영향을 계산하기 어려웠다. 

## Result
**Best Broadcasting Schedule Suggestion**
1. 상품군별 PRIME TIME 선정
  - Prime Time이란, 해당 상품군이 가장 인기있는 시간대를 의미한다.
2. 상품군별 추천 상품
  - 매출액에 큰 부분을 차지하는 상품들은 Prime Time에 배치한다.
  - 구매수량에 영향을 받는 상품들은 비교적 애매한 시간대에 배치한다.
  - EX) 의류의 경우, prime time에 사치품(다운코트, 밍크코트)을 판매하고, 그외 시간대에는 기본 아이템(플리스 자켓, 티셔츠)을 판매한다.

---

## 발표 내용

### 1. 문제 정의
- **분석 목표**
  1. 2020년 6월 실적(취급액) 예측
  2. 최적 수익을 고려한 요일별·시간대별·상품군별 편성 최적안 제시
- **평가 방법**: MAPE (Mean Absolute Percentage Error)

`$$MAPE = \frac{100\%}{n}\sum_{t=1}^{n}\left|\frac{A_t - F_t}{A_t}\right|$$`

### 2. 데이터 이해
**제공 데이터**
1. 2019년 1월~12월 프로그램별 실적 데이터: 방송일시, 노출(분), 마더코드, 상품코드, 상품명, 상품군, 판매단가, 취급액
2. 요일별·시간대별 분단위 시청률 데이터 (단위 %)
   - 1분 단위로 집계해서 시청률이 0인 경우가 많다. → 한 방송 편성 단위로 **최대 시청률**(`max_rating`)을 계산해서 썼다.

상품군은 무형을 제외하고 11개다: 의류, 속옷, 건강기능, 생활용품, 농수축, 가전, 가구, 침구, 잡화, 이미용, 주방

### 3. EDA
#### 상품군별로 변수의 특성이 다르다
{{< img src="/images/posts/project/nsshop_bigcontest/fig/category_eda.webp" width="640px" position="center" >}}

취급액 최대값, 방송 횟수, 판매량 최대값·평균값 모두 상품군마다 크게 다르다.

#### 판매단가
{{< img src="/images/posts/project/nsshop_bigcontest/fig/price_dist.webp" width="480px" position="center" >}}

의류, 주방, 농수축, 생활용품, 건강기능, 잡화, 가구, 침구 등 outlier가 있는 상품군이 많다. → 판매단가는 **로그 변환**했다.

#### 시간대별 주문량과 취급액
![의류와 이미용의 시간대별 평균 주문량과 취급액](/images/posts/project/nsshop_bigcontest/fig/hourly_order_amount.webp)

의류는 **오후 5시**, 이미용은 **오후 9시경**에 평균 주문량과 취급액이 가장 높았다.

#### 가격대별 주문량과 취급액 (의류)
{{< img src="/images/posts/project/nsshop_bigcontest/fig/price_band_clothing.webp" width="480px" position="center" >}}

의류는 가격이 낮을수록 주문량이 많지만, 취급액은 가격이 높을수록 많다. 싸게 많이 파는 전략과 비싼 상품으로 이윤을 내는 전략이 모두 통한다.

#### EDA 결론
| 상품군 | 방송 수 | 상품군 | 방송 수 |
|---|---:|---|---:|
| 주방 | 6,571 | 잡화 | 3,695 |
| 가전 | 5,163 | 생활용품 | 2,771 |
| 의류 | 4,331 | 가구 | 2,302 |
| 속옷 | 3,910 | 이미용 | 1,305 |
| 농수축 | 3,884 | 건강기능 | 786 |
| | | 침구 | 664 |

상품군별로 변수 특성이 다르지만, 상품군마다 모델을 따로 만들지는 않았다. 건강기능, 침구 등은 데이터가 적어 따로 학습하기에 부족하기 때문이다. 대신 **상품군을 구분할 수 있는 파생변수**를 추가로 만들었다.

### 4. 전처리와 파생변수
| 구분 | 변수 | 설명 |
|---|---|---|
| 날짜 | `month`, `day`, `week`, `dayofweek`, `isWeekend`, `isHoliday`, `season` | 월, 일, 주차, 요일, 주말 여부, 공휴일 여부, 계절(분기) |
| 시청률 | `max_rating`, `avg_rating` | 일별 동일 방송 최고·평균 시청률 |
| 노출시간 | `showtime_sum`, `showtime_cumul` | 연속된 동일 상품 방송의 총 노출분, 누적 노출분 |
| 시간 | `hour`, `minute`, `timeslot` | 방송 시각 |
| 상품명 | `brand`, `payment`, `gender`, `sub_category`, `isPremium`, `setOrNot` | 브랜드, 일시불/무이자, 상품 성별, 상품군별 소분류, 명품 여부, 세트 상품 여부 |
| 날씨(외부) | `avg_temp`, `min_temp`, `max_temp`, `precipitation`, `fine_dust` | 전국 평균·최저·최고기온, 강수량, 미세먼지 (기상청, 서울시 대기환경정보) |
| 랭크 | `rank_cat`, `rank_month`, `rank_hour`, `rank_dow`, `rank_rate`, `rank_mcode`, `sub_weight` | 카테고리·월·시간·요일·시청률·마더코드별 구매력, 카테고리 가중치 |

- **연속 방송 노출시간**: 같은 상품을 20분 단위로 2~3번 이어서 방송하는 경우가 많다. 뒤쪽 방송일수록 매출이 커지는 것을 발견해서, 연속 방송의 총 노출분과 누적 노출분을 변수로 만들었다.
- **상품 소분류** (`sub_category`): 상품군마다 하위 분류 기준을 정해 각 상품을 지정했다. 예: 주방 → 냄비, 믹서기/블렌더, 전기밥솥
- **랭크 변수**: 평가 데이터에는 주문량이 없다. 이를 보완하려고 학습 데이터에서 주문량이 많았던 항목 순으로 가중치를 매겼다. 예: `rank_hour`는 시간대별 평균 주문량 순위
- **`rank_mcode`**: 평가 데이터에만 있는 마더코드는 학습 데이터에서 가장 비슷한 코드로 대신했다. ① 같은 상품군 ② 같은 소분류 ③ 판매단가 차이가 가장 작은 상품 순으로 찾았다.
- **스케일링**: 기온·강수량은 MinMaxScaler, 상품군·계절·요일·결제방식·성별·소분류는 One-hot encoding, 취급액·판매단가는 로그 변환

여러 경우를 비교했다: 전체 데이터 vs 상품군별 데이터, y를 취급액 vs 주문량, 취급액·판매단가를 원본 vs 로그 vs 상품군별 표준화

### 5. 모델링
#### 모델 선택: LightGBM
- 판매단가 분포가 심하게 치우쳐 있다. 하지만 고가 상품도 편성이 적지 않고 취급액이 높아서, outlier를 지우면 의미 있는 데이터를 버리게 된다. → **특이값에 강건한 모델**이 필요했다.
- Boosting 모델은 특이값에 강건하다고 알려져 있다. XGBoost, SVR, Random Forest와 비교했을 때 LightGBM이 초기 파라미터에서도 성능이 준수했고(추가 전처리 전 결과), fitting이 빨라 튜닝에 유리했다.

#### 하이퍼파라미터: Bayesian Optimization
Grid search는 미리 정한 조합만 보기 때문에 최적점을 놓칠 수 있고, random search는 체계적이지 않다. Bayesian optimization은 지금까지 탐색한 결과(사전지식)를 반영해 다음에 볼 하이퍼파라미터를 고르기 때문에 더 효율적으로 탐색한다.

#### Upsampling
상품군별 편성 수가 불균형하다(주방 6,571 vs 침구 664). 편성 수가 2배 이상 차이 나는 상품군을 upsampling했다.

#### Feature selection
원본의 `showtime`(노출분)을 빼고 새로 만든 `showtime_sum`, `showtime_cumul`을 넣었을 때 성능이 더 좋았다.

최종 변수: `day`, `week`, `isWeekend`, `timeslot`, `payment`, `gender`, `showtime_sum`, `isPremium`, `sub_category`, `precipitation`, `setOrNot`, `avg_temp`, `min_temp`, `max_temp`, `showtime_cumul`, `rank_mcode`, `rank_count`, `rank_cat`, `rank_month`, `rank_hour`, `rank_dow`, `rank_rate`, `sub_weight`, `log_price`

<div class="jw-fig-row">
<a href="/images/posts/project/nsshop_bigcontest/fig/importance_baseline.webp"><img src="/images/posts/project/nsshop_bigcontest/fig/importance_baseline.webp" alt="LightGBM feature importance, baseline" loading="lazy"></a>
<a href="/images/posts/project/nsshop_bigcontest/fig/importance_upsampling.webp"><img src="/images/posts/project/nsshop_bigcontest/fig/importance_upsampling.webp" alt="LightGBM feature importance, upsampling" loading="lazy"></a>
</div>

왼쪽이 baseline, 오른쪽이 upsampling 모델의 feature importance다. 둘 다 `log_price`가 가장 중요했다.

#### 결과
| MAPE (%) | 기본 파라미터 | Bayesian optimization 후 |
|---|---:|---:|
| Baseline | 37.9 | 37.4 |
| Upsampling | 23.7 | **19.0** |

LightGBM 최종 MAPE는 **19.0**이다. 상품군·시간대 관련 변수에 랭크 값을 준 것과, 상품군 간 편성 불균형을 upsampling으로 해결한 것이 효과적이었다. 예측한 2020년 6월 취급액은 가독성을 위해 백의 자리에서 반올림해 제출했다.

### 6. 최적 편성 제안
학습 데이터에서 요일·시간대·상품군별 취급액 합계를 구하고, 요일과 시간대마다 취급액이 가장 큰 상품군을 골랐다.

| 시간 | 월 | 화 | 수 | 목 | 금 | 토 | 일 |
|---|---|---|---|---|---|---|---|
| 0:00 | 속옷 | 속옷 | 의류 | 의류 | 속옷 | 의류 | 속옷 |
| 1:00 | 속옷 | 의류 | 의류 | 속옷 | 속옷 | 의류 | 농수축 |
| 2:00 | 생활용품 | 의류 | 주방 | 이미용 | 의류 | 농수축 | 이미용 |
| 6:00 | 의류 | 의류 | 속옷 | 의류 | 의류 | 의류 | 의류 |
| 7:00 | 의류 | 의류 | 의류 | 의류 | 의류 | 의류 | 의류 |
| 8:00 | 의류 | 의류 | 주방 | 의류 | 잡화 | 의류 | 의류 |
| 9:00 | 의류 | 속옷 | 의류 | 의류 | 주방 | 의류 | 의류 |
| 10:00 | 농수축 | 의류 | 주방 | 주방 | 주방 | 의류 | 의류 |
| 11:00 | 농수축 | 농수축 | 주방 | 농수축 | 농수축 | 주방 | 의류 |
| 12:00 | 주방 | 주방 | 주방 | 주방 | 농수축 | 주방 | 의류 |
| 13:00 | 주방 | 잡화 | 주방 | 주방 | 주방 | 의류 | 주방 |
| 14:00 | 속옷 | 의류 | 농수축 | 주방 | 속옷 | 주방 | 속옷 |
| 15:00 | 농수축 | 주방 | 주방 | 주방 | 주방 | 주방 | 의류 |
| 16:00 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 |
| 17:00 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 |
| 18:00 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 | 농수축 |
| 19:00 | 속옷 | 속옷 | 주방 | 속옷 | 속옷 | 농수축 | 속옷 |
| 20:00 | 가전 | 가전 | 가전 | 생활용품 | 가전 | 농수축 | 가전 |
| 21:00 | 가전 | 가전 | 가전 | 가전 | 가전 | 가전 | 가전 |
| 22:00 | 가전 | 가전 | 가전 | 가전 | 가전 | 가전 | 가전 |
| 23:00 | 생활용품 | 속옷 | 가구 | 가전 | 가전 | 가전 | 가전 |

**상품군별 Prime time**

| 상품군 | Prime time | 상품군 | Prime time |
|---|---|---|---|
| 농수축 | 4~6시 | 생활용품 | 13시, 19시 |
| 가구 | 1시, 8시 | 의류 | 17시 |
| 주방 | 7~9시 | 잡화 | 17시, 19시 |
| 가전 | 8시, 18시 | 이미용 | 20~22시 |
| 속옷 | 9~11(13)시 | 건강기능 | 21~23시 |
| 침구 | 10시, 22시 | | |

**상품군별 추천 상품**: 상품군마다 취급액(amount)과 주문량(order) 상위 30개 상품을 확인했다.
- 취급액에 큰 몫을 하는 상품은 prime time에, 주문량에 영향을 주는 상품은 비교적 애매한 시간대에 배치한다.
- 예: 의류는 prime time에 다운코트·밍크코트 같은 고가 상품을, 그 외 시간대에는 플리스 자켓·티셔츠 같은 기본 아이템을 판매한다.

| 상품군 | 취급액 상위 | 주문량 상위 |
|---|---|---|
| 가전 | TV, 냉장고 | 청소기, 세탁기 |
| 의류 | 밍크코트, 다운자켓 | 플리스 자켓, 기본 아이템 |
| 잡화 | 신발 (취급액·주문량 공통) | |
| 이미용 | 남성화장품 (공통) | |
| 건강기능 | 석류즙, 유산균, 다이어트 구미, 비트즙 (공통) | |

<!-- 원래 발표 슬라이드(NS홈쇼핑실적예측-02~40.png)는 static/images/posts/project/nsshop_bigcontest/ 에 그대로 남겨둠 -->
