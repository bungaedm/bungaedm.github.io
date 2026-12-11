---
date: "2021-01-21T10:08:56+09:00"
description: Gibbs Sampling
draft: false
title: Gibbs Sampling
weight: 6
aliases: ["/posts/fcb06/"]
---

## Chapter 06. <br> Posterior Approximation with the Gibbs sampler
본 포스팅은 **First Course in Bayesian Statistical Methods**를 참고하였다.
5장까지는 사후분포를 식으로 바로 구할 수 있는 conjugate prior를 다뤘다. 이번 장에서는 사후분포를 직접 구하기 어려울 때, **표본을 뽑아서** 사후분포를 근사하는 방법인 Gibbs sampler를 살펴보자.

### 1. A Semi-conjugate prior distribution
정규모형 `$Y_1, \dots, Y_n \sim N(\theta, \sigma^2)$`에서 평균과 분산에 각각 따로 사전분포를 준다.
$$\theta \sim N(\mu_0, \tau_0^2)$$
$$1/\sigma^2 \sim \text{gamma}(\nu_0/2,\ \nu_0\sigma_0^2/2)$$

5장의 conjugate prior는 `$\theta$`의 사전분산이 `$\sigma^2$`에 비례하도록(`$\tau_0^2 = \sigma^2/\kappa_0$`) 묶여 있었다. 여기서는 둘을 **독립**으로 두기 때문에 결합 사후분포 `$p(\theta, \sigma^2 | y)$`가 알려진 분포 꼴이 되지 않는다.

하지만 한 모수를 고정하면 다른 모수의 조건부 분포는 여전히 익숙한 꼴이 된다. 이런 사전분포를 semi-conjugate라고 부른다.

- `$\sigma^2$`를 알 때 `$\theta$`의 조건부 사후분포
$$\theta | \sigma^2, y \sim N(\mu_n, \tau_n^2)$$
$$\mu_n = \frac{\mu_0/\tau_0^2 + n\bar{y}/\sigma^2}{1/\tau_0^2 + n/\sigma^2}, \quad \tau_n^2 = \left(\frac{1}{\tau_0^2} + \frac{n}{\sigma^2}\right)^{-1}$$

- `$\theta$`를 알 때 `$1/\sigma^2$`의 조건부 사후분포
$$1/\sigma^2 | \theta, y \sim \text{gamma}(\nu_n/2,\ \nu_n\sigma_n^2(\theta)/2)$$
$$\nu_n = \nu_0 + n, \quad \sigma_n^2(\theta) = \frac{1}{\nu_n}\left[\nu_0\sigma_0^2 + \sum_{i=1}^{n}(y_i - \theta)^2\right]$$

### 2. Discrete approximations
가장 단순한 방법은 격자(grid)로 근사하는 것이다.
1. `$\theta$`와 `$1/\sigma^2$` 각각에 대해 값 100개씩 격자를 만든다.
2. 격자의 모든 점에서 `$p(\theta)\, p(1/\sigma^2)\, p(y | \theta, \sigma^2)$`를 계산한다.
3. 전체 합이 1이 되도록 나눠 이산 사후분포로 쓴다.

모수가 2개면 `$100^2$`개 점이면 되지만, 모수가 `$p$`개면 `$100^p$`개가 필요하다. 모수가 조금만 많아져도 계산이 불가능해지기 때문에(차원의 저주) 다른 방법이 필요하다.

### 3. Sampling from the conditional distributions
결합 사후분포에서 바로 뽑을 수는 없어도, **조건부 분포에서는 뽑을 수 있다**는 점을 이용한다.

`$\sigma^{2(1)}$`이 `$p(\sigma^2|y)$`에서 뽑힌 값이라고 하자. 여기서 `$\theta^{(1)} \sim p(\theta | \sigma^{2(1)}, y)$`를 뽑으면 `$(\theta^{(1)}, \sigma^{2(1)})$`는 결합 사후분포에서 뽑은 표본이 된다. 문제는 처음의 `$\sigma^{2(1)}$`을 어떻게 얻느냐인데, 이를 해결하는 것이 Gibbs sampler다.

### 4. Gibbs Sampling
초기값 `$\sigma^{2(0)}$`에서 시작해 두 조건부 분포를 번갈아 뽑는다. `$s = 1, \dots, S$`에 대해

1. `$\theta^{(s)} \sim p(\theta | \sigma^{2(s-1)}, y)$`
2. `$1/\sigma^{2(s)} \sim p(1/\sigma^2 | \theta^{(s)}, y)$`

모수가 `$p$`개인 일반적인 경우에도 같다. 각 모수를 나머지 모두의 **가장 최근 값**에 조건부로 하나씩 갱신한다.
$$\phi_j^{(s)} \sim p(\phi_j | \phi_1^{(s)}, \dots, \phi_{j-1}^{(s)}, \phi_{j+1}^{(s-1)}, \dots, \phi_p^{(s-1)}, y)$$

```r
# 정규모형 Gibbs sampler (FCB 6장 예제 흐름)
mu0 <- 1.9; t20 <- 0.95^2; s20 <- 0.01; nu0 <- 1
n <- length(y); mean.y <- mean(y); var.y <- var(y)

S <- 1000
PHI <- matrix(nrow = S, ncol = 2)
phi <- c(mean.y, 1 / var.y)   # 초기값 (theta, 1/sigma^2)

for (s in 1:S) {
  # theta | sigma^2, y
  mun <- (mu0 / t20 + n * mean.y * phi[2]) / (1 / t20 + n * phi[2])
  t2n <- 1 / (1 / t20 + n * phi[2])
  phi[1] <- rnorm(1, mun, sqrt(t2n))

  # 1/sigma^2 | theta, y
  nun <- nu0 + n
  s2n <- (nu0 * s20 + (n - 1) * var.y + n * (mean.y - phi[1])^2) / nun
  phi[2] <- rgamma(1, nun / 2, nun * s2n / 2)

  PHI[s, ] <- phi
}
```

* 회귀계수까지 포함한 다변량 예시와 Gibbs sampler의 여러 종류(systematic, random, grouped, collapsed)는 [Gibbs Sampler](/posts/statistics/bayesian/gibbs_sampler/)에 따로 정리했다.

### 5. General properties of the Gibbs sampler
- 뽑힌 표본 `$\phi^{(1)}, \phi^{(2)}, \dots$`는 **마르코프 체인**이다. 다음 값은 바로 앞 값에만 의존한다.
- 따라서 표본들은 서로 **독립이 아니다**. 그래도 `$S$`가 충분히 크면 표본의 분포는 목표 사후분포로 수렴한다.
$$\Pr(\phi^{(s)} \in A) \to \int_A p(\phi | y) d\phi \quad (s \to \infty)$$
- 사후평균, 분위수 같은 요약값은 표본의 평균, 분위수로 근사한다.
$$\frac{1}{S}\sum_{s=1}^{S} g(\phi^{(s)}) \to E[g(\phi) | y]$$
- Gibbs sampler는 Monte Carlo처럼 독립 표본을 뽑는 방법이 아니라, MCMC(Markov chain Monte Carlo)의 한 종류다.

### 6. Introduction to MCMC diagnostics
표본이 독립이 아니기 때문에 "충분히 수렴했는지", "충분히 많이 뽑았는지"를 확인해야 한다.
- **Traceplot**: 반복 횟수에 따른 표본 값을 그린다. 한 구간에 머물지 않고 고르게 오르내리면(mixing) 좋다.
- **Burn-in**: 초기값의 영향을 받는 앞부분 표본은 버린다.
- **Autocorrelation**: 표본 간 자기상관이 크면 같은 `$S$`라도 정보가 적다. 일정 간격으로 표본을 골라 쓰기도 한다(thinning).
- **Effective sample size (ESS)**: 자기상관을 고려했을 때 독립 표본 몇 개와 맞먹는지를 나타낸다.
```r
library(coda)
acf(PHI[, 1])
effectiveSize(PHI)
```

### Conclusion
<p style='text-align: center'> semi-conjugate 분포를 모두 알면 full conditional probability를 아는 것과 거의 같다. </p> <br>

---
<br> 
<p style='text-align: center; color:gray'> 혹시 궁금한 점이나 잘못된 내용이 있다면, 댓글로 알려주시면 적극 반영하도록 하겠습니다. </p>

<br>
<br>
