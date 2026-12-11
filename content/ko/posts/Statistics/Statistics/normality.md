---
collapsible: false
date: "2021-02-21T10:08:56+09:00"
description: Q-Q plot, Shapiro-Wilk, K-S, Anderson-Darling
draft: false
title: 정규성 검정
weight: 3
aliases: ["/posts/normality/"]
---

# 정규성 검정

t검정, 분산분석, 회귀분석의 잔차처럼 많은 모수적 방법은 정규분포를 가정한다. 정규성 검정은 이 가정이 데이터에서 크게 어긋나지 않는지 확인하는 과정이다.

### 가설
- `$H_0$`: 데이터는 정규분포를 따른다.
- `$H_1$`: 데이터는 정규분포를 따르지 않는다.

즉, p-value가 유의수준보다 **작으면** 정규성을 기각한다. 대부분의 검정과 달리 "기각하지 못하기"를 바라는 검정이라는 점이 헷갈리기 쉽다.

### 1. 시각적 확인
- **히스토그램**: 종 모양인지, 한쪽으로 치우치지 않았는지 본다.
- **Q-Q plot**: 표본의 분위수와 정규분포의 이론적 분위수를 짝지어 찍은 그림이다. 점들이 직선 위에 있으면 정규분포에 가깝다.
  - 양 끝이 직선에서 벗어나 S자를 그리면 꼬리가 두껍거나(첨도) 얇은 것이다.
  - 한쪽으로만 휘면 왜도가 있는 것이다.

### 2. 검정 방법

| 검정 | 특징 | 언제 |
| :--- | :--- | :--- |
| Shapiro-Wilk | 순서통계량과 정규 기대값의 상관을 본다. 검정력이 높은 편 | 표본이 작거나 중간일 때 (대략 `$n \le 5000$`) |
| Kolmogorov-Smirnov (K-S) | 경험적 누적분포함수와 이론 누적분포함수의 최대 거리 | 모수(평균, 분산)를 **알고 있을 때**. 표본에서 추정했다면 Lilliefors 보정 |
| Anderson-Darling | K-S와 비슷하지만 꼬리 부분에 가중치를 더 준다 | 꼬리 모양이 중요할 때 |
| Jarque-Bera | 왜도와 첨도로 판단 | 표본이 클 때, 계량경제 쪽에서 자주 씀 |

K-S 통계량은 다음과 같다.
$$D_n = \sup_x |F_n(x) - F(x)|$$

Jarque-Bera 통계량은 왜도 `$S$`, 첨도 `$K$`로 계산한다.
$$JB = \frac{n}{6}\left(S^2 + \frac{(K-3)^2}{4}\right)$$

### 3. 주의할 점
- **표본이 크면 거의 항상 기각된다.** 아주 작은 차이도 유의하게 잡히기 때문이다. 이때는 p-value보다 Q-Q plot과 왜도·첨도의 크기를 보고 판단하는 편이 낫다.
- **표본이 작으면 거의 기각되지 않는다.** 검정력이 낮아서 "정규성을 만족한다"는 근거로 쓰기 어렵다.
- 회귀분석에서 정규성을 확인할 대상은 Y 자체가 아니라 **잔차**다.
- 표본이 충분히 크면 중심극한정리 덕분에 평균에 대한 검정은 정규성 위반에 비교적 강건하다.

### 4. 정규성을 만족하지 않을 때
- 변수 변환: 로그, 제곱근, Box-Cox 변환
- [비모수 검정](/posts/statistics/statistics/nonparametric/) 사용: t검정 대신 Wilcoxon, 분산분석 대신 Kruskal-Wallis

### 5. 코드
```python
from scipy import stats
import statsmodels.api as sm

stats.shapiro(x)                          # Shapiro-Wilk
stats.kstest(x, 'norm', args=(x.mean(), x.std(ddof=1)))  # K-S (모수를 추정했으므로 참고용)
sm.stats.diagnostic.lilliefors(x)         # Lilliefors 보정 K-S
stats.anderson(x, dist='norm')            # Anderson-Darling
stats.jarque_bera(x)                      # Jarque-Bera

sm.qqplot(x, line='s')                    # Q-Q plot
```

```r
shapiro.test(x)
ks.test(x, "pnorm", mean(x), sd(x))
nortest::ad.test(x)

qqnorm(x); qqline(x)
```
