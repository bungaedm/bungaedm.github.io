---
collapsible: false
date: "2022-01-12T10:08:56+09:00"
description: 혼합모형 확장모델
draft: false
title: 혼합모형 확장모델
weight: 2
aliases: ["/posts/mixed_model2/"]
---

# Mixed Model

## In short
[혼합모형이란](/posts/statistics/mixedmodel/mixed_model1/)에서 본 Random Intercepts Model은 군집(학교, 학생 등)마다 **절편만** 다르게 두는 모형이었다. 여기서는 그 모형을 넓히는 방법들을 정리한다.

1. 기울기도 군집마다 다르게 두기 (Random Slopes)
2. 군집 구조가 여러 개일 때 (Nested, Crossed)
3. 반응변수가 정규분포가 아닐 때 (GLMM)

예시는 학생 `$i$`의 학기 `$t$` 성적(gpa)을 시간(occasion)으로 설명하는 상황이다.

## 1. Random Intercepts Model (복습)
$$
gpa_{it} = (b_0 + u_{0i}) + b_1 \cdot occasion_{it} + \epsilon_{it}
$$
$$
u_{0i} \sim N(0, \tau_0^2), \quad \epsilon_{it} \sim N(0, \sigma^2)
$$

- `$b_0, b_1$`: 고정효과(fixed effect). 모든 학생에게 공통
- `$u_{0i}$`: 랜덤효과(random effect). 학생마다 다른 출발점
- 학생 내 상관(ICC)은 `$\frac{\tau_0^2}{\tau_0^2 + \sigma^2}$`이다. 전체 분산 중 학생 간 차이가 차지하는 비율로 해석한다.

## 2. Random Slopes Model
학생마다 시작점뿐 아니라 **성적이 오르는 속도**도 다르다고 보는 모형이다.
$$
gpa_{it} = (b_0 + u_{0i}) + (b_1 + u_{1i}) \cdot occasion_{it} + \epsilon_{it}
$$
`$$\begin{pmatrix} u_{0i} \\ u_{1i} \end{pmatrix} \sim N\left(\mathbf{0}, \begin{pmatrix} \tau_0^2 & \rho\tau_0\tau_1 \\ \rho\tau_0\tau_1 & \tau_1^2 \end{pmatrix}\right)$$`

- `$\rho$`는 절편과 기울기의 상관이다. 예를 들어 `$\rho < 0$`이면 처음 성적이 높은 학생일수록 덜 오른다는 뜻이다.
- 군집 수가 적거나 기울기의 분산이 작으면 추정이 잘 안 되고(singular fit) 경고가 뜬다. 이때는 상관을 0으로 두거나 랜덤 기울기를 빼는 것을 고려한다.

## 3. 군집 구조가 여러 개일 때
### Nested (계층)
학생이 학교 안에 속하는 것처럼 한 군집이 다른 군집 안에 완전히 들어가는 구조다.
$$
y_{ijk} = b_0 + u_{j} + v_{k(j)} + \epsilon_{ijk}
$$
학교 효과 `$u_j$`와, 학교 안 학급 효과 `$v_{k(j)}$`를 함께 둔다.

### Crossed (교차)
학생과 문항처럼 두 군집이 서로 엇갈리는 구조다. 모든 학생이 여러 문항을 풀고, 각 문항도 여러 학생이 푼다.
$$
y_{ij} = b_0 + u_{i} + w_{j} + \epsilon_{ij}
$$

## 4. GLMM (Generalized Linear Mixed Model)
반응변수가 합격/불합격(이항), 횟수(포아송)처럼 정규분포가 아닐 때는 GLM에 랜덤효과를 더한다.
$$
\text{logit}(P(y_{it} = 1)) = (b_0 + u_{0i}) + b_1 x_{it}, \quad u_{0i} \sim N(0, \tau_0^2)
$$
고정효과 계수는 "같은 군집 안에서" 조건부로 해석한다는 점이 일반 로지스틱 회귀와 다르다.

## 5. 모형 비교
- 고정효과는 같고 랜덤효과만 다른 모형을 비교할 때는 REML로 적합한 뒤 우도비검정이나 AIC를 본다.
- 고정효과가 다른 모형끼리 비교할 때는 ML(`REML = FALSE`)로 적합해야 한다.

## 6. 코드 (R, lme4)
```r
library(lme4)

m1 <- lmer(gpa ~ occasion + (1 | student), data = gpa)              # Random intercepts
m2 <- lmer(gpa ~ occasion + (1 + occasion | student), data = gpa)   # Random slopes
m3 <- lmer(gpa ~ occasion + (1 + occasion || student), data = gpa)  # 절편-기울기 상관 0
anova(m1, m2)

lmer(y ~ x + (1 | school/class), data = d)            # Nested
lmer(y ~ x + (1 | student) + (1 | item), data = d)    # Crossed
glmer(pass ~ x + (1 | student), family = binomial, data = d)  # GLMM
```

## Reference
https://bookdown.org/sulgi/mixed_models/
