---
project_category: course
aliases: ["/posts/project/202005_happiness_index/", "/posts/202005_happiness_index/"]
date: "2020-05-02T10:08:56+09:00"
description: null
draft: false
title: "행복지수 예측"
weight: 1
---

# ESC 2020 SPRING Final Project
- 분석기간: 2020 May ~ 2020 June
- 연세대학교 통계학회 ESC 2020년 봄학기에 진행한 파이널 프로젝트 내용이다.

## My Role
**1. <span style='background-color: #ffbf00'>행복</span>에 대한 학술적 자료 정리**
  - 심리학에서 행복은 크게 3개의 구성요소로 나누어서 연구된다.
  - **SWB, PA, NA**이 그 3가지에 해당하며, 각각은 Subjective Well-Being(주관적 안녕감), Positive Affection(긍정적 감정), Negative Affection(부정적 감정)의 약자이다.

**2. FA modeling**
  - FAMD와 같은, 연속형 변수와 명목형 변수를 동시에 처리할 수 있는 발전된 형태의 FA를 시도해보았다.
  - 하지만 복잡한 방법론에 비해 유의미한 성능 향상이 없었으므로 FAMD는 기각하고 일반적인 FA로 접근하였다.

## What I Have Learned
**1. About FA (Factor Analysis)**
  - Domain Knowledge를 활용하여 3개로 FA를 진행하였다.
  - PCA가 아니라 FA로 접근한 이유는 해석력을 위함이다.
  - FAMD라는 FA의 발전된 방법론이 있다는 것을 알게 되었다.

## Difficulty
**1. 설문데이터**
  - 범주형 변수 처리

## Survey Questionnaire Sample
![survey sample](/images/posts/project/happiness_index/survey_sample.PNG)
## Data Sample
![data sample](/images/posts/project/happiness_index/data_sample.PNG)

## 발표 내용

**서울 주민 가구원 행복도 데이터로 행복도 회귀분석** (2020.06.04 발표, 6인 팀)

역할 분담: SVR 모델링, 변수 정리 및 Lasso 모델링, **FA 모델링(본인)**, Random Forest·XGBoost·LightGBM 모델링, 발표 자료 제작

### 1. 지난 주차까지 한 것
- 범주형 변수가 매우 많은 설문조사 데이터 전처리 → 변수 정리와 더미변수 생성
- Feature extraction 후보로 PCA, FA, FAMD를 비교했고, **FA**로 결정했다. 행복의 3요소(아래 4장)와 연결해 해석할 수 있을 것이라 기대했기 때문이다.

### 2. Our Approach
세 가지 질문에서 출발했다.
1. 가구원의 소득, 계층, 주거환경 등 다양한 변수는 서로 어떤 관련이 있는가?
2. 이 변수들로 행복도를 예측할 수 있는가?
3. 가구원의 행복도를 높이려면 어떻게 해야 하는가?

데이터 전처리 후 설문조사의 특성과 행복도를 고려해 여러 모델(SVR, Lasso, PCA·FA, Random Forest, XGBoost, LightGBM)을 적용했다. 목표는 RMSE를 낮추는 것과 함께, **RMSE를 조금 손해 보더라도 해석할 수 있는 모델**을 만드는 것이었다.

### 3. Model Selection
#### 트리 기반 모델
세 모델 모두 GridSearch로 하이퍼파라미터를 정하고 feature importance를 확인했다.

| 모델 | RMSE |
|---|---:|
| Random Forest (`RandomForestRegressor`) | 8.440 |
| XGBoost (`XGBRegressor`) | 8.753 |
| LightGBM (`LGBMRegressor`) | 8.753 |

<div class="jw-fig-row">
<a href="/images/posts/project/happiness_index/fig/rf_importance.webp"><img src="/images/posts/project/happiness_index/fig/rf_importance.webp" alt="Random Forest feature importance" loading="lazy"></a>
<a href="/images/posts/project/happiness_index/fig/xgb_importance.webp"><img src="/images/posts/project/happiness_index/fig/xgb_importance.webp" alt="XGBoost feature importance" loading="lazy"></a>
<a href="/images/posts/project/happiness_index/fig/lgb_importance.webp"><img src="/images/posts/project/happiness_index/fig/lgb_importance.webp" alt="LightGBM feature importance" loading="lazy"></a>
</div>

세 모델 모두 `Q34`가 가장 중요한 변수였고, 소득(`INC`)도 상위권이었다.

#### FA: Lasso로 변수를 고른 뒤 FA
1. **표준화 후 Lasso** (`alpha=0.1`)로 변수를 11개로 줄였다.
   `INC`, `Q9`, `Q15`, `Q18`, `Q27`, `Q28`, `Q34`, `DE2`, `Q13_n`, `GU_740`, `EDU2_2`
2. **Factor 개수 결정**: Scree plot에서 기울기가 꺾이는 지점을 보고 3개로 정했다.

{{< img src="/images/posts/project/happiness_index/fig/scree_plot.webp" width="420px" position="center" >}}

3. **3개 Factor로 FA 후 OLS**: Factor 점수를 설명변수로 행복도(`Q4B`)에 회귀했다.

| | coef | std err | t | P>\|t\| | [0.025 | 0.975] |
|---|---:|---:|---:|---:|---:|---:|
| Factor 1 | -0.5141 | 0.008 | -68.390 | 0.000 | -0.529 | -0.499 |
| Factor 2 | 0.1838 | 0.010 | 18.523 | 0.000 | 0.164 | 0.203 |
| Factor 3 | -0.0647 | 0.011 | -6.126 | 0.000 | -0.085 | -0.044 |

- 관측치 22,293개, `$R^2$`(uncentered) 0.185, F-statistic 1686
- 표준화를 복원한 RMSE: **9.900**

트리 모델보다 RMSE는 1 정도 높지만, 세 개의 Factor로 행복도를 설명할 수 있다는 점에서 해석력을 얻었다.

### 4. 결과
11개 변수의 Factor loading은 다음과 같다. 회귀계수가 음수인 Factor 1, 3에서는 loading이 음수인 변수가, 양수인 Factor 2에서는 loading이 양수인 변수가 행복도를 높이는 쪽으로 작용한다.

| 변수 | 의미 | Factor 1 | Factor 2 | Factor 3 |
|---|---|---:|---:|---:|
| INC | 임금수준 | -0.483 | 0.048 | 0.296 |
| STR | 스트레스 | 0.038 | 0.231 | -0.067 |
| CUL | 일상생활에서 문화예술의 비중 | -0.528 | -0.094 | -0.365 |
| WIT | 함께 여가생활하는 사람 | 0.253 | 0.032 | 0.013 |
| SES | 사회경제적 지위 | 0.555 | -0.290 | -0.163 |
| CMP | 계층이동 가능성 | -0.324 | 0.326 | -0.086 |
| PRD | 서울 시민으로서의 자부심 | -0.259 | 0.087 | -0.110 |
| AGE | 연령(10세 단위) | 0.396 | 0.360 | -0.038 |
| ESA | 문화환경 만족도 | -0.346 | 0.032 | -0.251 |
| GD | 강동구 거주 | -0.165 | 0.141 | 0.015 |
| EDU | 학력(고졸 여부) | -0.450 | -0.284 | 0.168 |
| **회귀계수** | | **-0.514** | **0.184** | **-0.065** |

### 5. 결과 해석 및 한계점
심리학에서 주관적 안녕감(행복)은 다음과 같이 세 요소로 설명된다.

`$$SWB = LS + FPA - FNA$$`

- SWB: Subjective Wellbeing (주관적 안녕감)
- LS: Life Satisfaction (삶의 만족)
- FPA: Frequent Positive Affect (긍정적 정서)
- FNA: Frequent Negative Affect (부정적 정서)

**결과 해석**: Factor 1과 Factor 2는 이 행복의 구성요소와 연결해 해석할 수 있었다.
**한계점**: Factor 3은 세 요소 중 어디에 해당하는지 뚜렷하게 대응시키기 어려웠다. 회귀계수도 가장 작았다.

<!-- 원래 발표 슬라이드(Slide1~17.PNG)는 static/images/posts/project/happiness_index/ 에 그대로 남겨둠 -->
