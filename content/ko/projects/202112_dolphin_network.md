---
project_category: course
aliases: ["/posts/project/202112_dolphin_network/", "/posts/202112_dolphin_network/"]
date: "2021-12-04T10:08:56+09:00"
description: null
draft: false
title: "큰돌고래 상호작용 네트워크분석"
weight: 1
---

## 큰돌고래 상호작용 네트워크분석
- 분석기간: 2021 December
- 본 프로젝트는 네트워크통계분석 최종과제로 진행한 분석과제이다.

## 1. 데이터 소개
큰돌고래(bottlenose dolphin) 개체 간의 상호작용 데이터다. 큰돌고래는 열대부터 극지방까지 다양한 곳에 사는데, 이 데이터는 남쪽 끝 뉴질랜드 피오르드랜드(Doubtful Sound)에 사는 62마리를 추적해 얻었다.

모두 같은 공동체에 속해 있지만, 두 개체 사이의 거리가 가까울 때(spatial proximity) 상호작용이 있다고 보고 기록했다. 즉 방향과 가중치가 없는(undirected, unweighted) 네트워크다.

## 2. 분석 목적
돌고래는 지능이 높고, 사회적 동물의 대표적인 예로 자주 언급된다. 그렇다면 돌고래 공동체가 인간 사회와 얼마나 비슷하게 형성되는지 살펴보는 것은 동물의 사회성 연구에 도움이 된다. 인간 사회의 대표적인 특성인 **small-world network**와 **scale-free network**가 돌고래 사회에서도 성립하는지 확인해본다.

선행 연구[2]에 따르면 큰돌고래 사이의 관계는 상당히 유동적이다. 그런데 이 데이터는 7년 동안 큰 변동 없이 유지된 안정적인 공동체에서 측정했기 때문에, 유동적인 관계 속에서도 중심축이 되는 개체가 있는지 같은 의미 있는 인사이트를 얻을 수 있을 것으로 기대했다.

## 3. 기술 통계와 시각화
{{< img src="/images/posts/project/202112_dolphin/fig/fr_kk_layout.webp" width="560px" position="center" >}}
<p style='text-align: center; color: gray'>Fruchterman-Reingold (왼쪽), Kamada-Kawai (오른쪽) layout</p>

두 layout 모두 크게 두 개의 중심축이 있고, 이를 이어주는 몇몇 개체가 보인다.

| Node | Edges | Density | Average Degree | Maximum Degree | Minimum Degree | Assortativity |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 62 | 159 | 0.084 | 5.13 | 12 | 1 | −0.04 |

- 노드가 62개인데 엣지는 159개뿐이라 밀도가 0.084로 꽤 낮다.
- Assortativity가 −0.04로 1이나 −1에 치우쳐 있지 않다. degree가 비슷한 개체끼리 연결되는 경향도 없고, 한 노드가 나머지 대부분과 연결된 불균형한 형태도 아니다.

###### 중심성
{{< img src="/images/posts/project/202112_dolphin/fig/centrality_corr.webp" width="420px" position="center" >}}
<p style='text-align: center; color: gray'>중심성 지표 간 상관관계</p>

| 지표 | 평균 |
| :--- | ---: |
| degree | 5.13 |
| betweenness | 71.89 |
| eigenvector | 0.287 |
| closeness | 0.005 |
| bonacich | 0.054 |
| page rank | 0.016 |

- 대체로 양의 상관관계다. 예를 들어 betweenness가 높은 노드는 closeness도 높을 가능성이 크다.
- Bonacich centrality는 개체끼리 경쟁적일 때도 쓸 수 있게 고유벡터 중심성을 일반화한 것이다. 정의상 노드의 중요도가 주변 노드의 중요도에 반비례하므로, 다른 지표와 강한 음의 상관이 나오는 것이 자연스럽다.

| # of triangles | Avg # of triangles | Avg Clustering Coef | Transitivity |
| ---: | ---: | ---: | ---: |
| 285 | 4 | 0.26 | 0.31 |

## 4. 모델 비교
같은 노드 수와 비슷한 밀도로 그래프를 1,000개씩 만들고, assortativity, clustering coefficient, average path length의 평균과 95% 신뢰구간을 원본과 비교했다.

### 4-1. Random Graph (Erdős–Rényi)
Assortativity가 0에 가까워서 연결에 특별한 규칙이 없을 수도 있다. 그래서 먼저 랜덤 그래프와 비교했다.

```r
random_graph <- erdos.renyi.game(n = vcount(dolphin), p.or.m = graph.density(dolphin), directed = FALSE)
```

{{< img src="/images/posts/project/202112_dolphin/fig/random_graph.webp" width="560px" position="center" >}}
<p style='text-align: center; color: gray'>큰돌고래 (왼쪽), Erdős–Rényi 모델 (오른쪽)</p>

| | assortativity | clustering coefficient | average path length |
| :--- | :---: | :---: | :---: |
| 큰돌고래 | −0.04 | 0.31 | 3.4 |
| Random Graph 평균 | −0.04 | 0.08 | 2.7 |
| Random Graph 95% CI | (−0.16, 0.09) | (0.054, 0.116) | (2.5, 2.9) |

- 원본은 두 그룹으로 나뉘어 보이지만 랜덤 그래프에는 그룹이 보이지 않는다.
- Clustering coefficient에서 차이가 컸다. 원본의 삼각형은 285개인데, 랜덤 그래프는 평균 68개, 95% 신뢰구간은 (36, 105)였다.
- 평균 거리도 신뢰구간을 벗어난다. 큰돌고래의 상호작용은 무작위로 생긴 것이 아니다.

### 4-2. Small-world Network
돌고래도 사람처럼 사회적 동물이므로 small-world 구조를 기대할 수 있다.

```r
smallworld_graph <- sample_smallworld(dim = 1, size = vcount(dolphin),
                                      nei = round(mean(knn(dolphin)$knn)),
                                      p = graph.density(dolphin))
```

{{< img src="/images/posts/project/202112_dolphin/fig/smallworld.webp" width="560px" position="center" >}}
<p style='text-align: center; color: gray'>큰돌고래 (왼쪽), Small-world 네트워크 (오른쪽)</p>

| | assortativity | clustering coefficient | average path length |
| :--- | :---: | :---: | :---: |
| 큰돌고래 | −0.04 | 0.31 | 3.4 |
| Small-world 평균 | −0.01 | 0.46 | 1.93 |
| Small-world 95% CI | (−0.07, 0.06) | (0.42, 0.49) | (1.9, 1.98) |

- Assortativity는 신뢰구간 안에 있었다.
- Clustering coefficient는 랜덤 그래프보다는 가까웠지만 신뢰구간 밖이었다.
- Average path length는 차이가 컸고, 오히려 랜덤 그래프가 더 비슷했다.
- 큰돌고래 네트워크가 small-world 특징을 가진다고 보기는 어렵다.

### 4-3. Scale-free Network
{{< img src="/images/posts/project/202112_dolphin/fig/degree_hist.webp" width="360px" position="center" >}}
<p style='text-align: center; color: gray'>큰돌고래의 degree 분포</p>

degree 분포를 보면 소수의 중심축이 연결을 주도하는 scale-free의 특징이 조금 보인다.

```r
scalefree_graph <- barabasi.game(n = vcount(dolphin), 1, 3, directed = FALSE)
```

{{< img src="/images/posts/project/202112_dolphin/fig/scalefree.webp" width="560px" position="center" >}}
<p style='text-align: center; color: gray'>큰돌고래 (왼쪽), Scale-free 네트워크 (오른쪽)</p>

| | assortativity | clustering coefficient | average path length |
| :--- | :---: | :---: | :---: |
| 큰돌고래 | −0.04 | 0.31 | 3.4 |
| Scale-free 평균 | −0.13 | 0.14 | 2.4 |
| Scale-free 95% CI | (−0.21, −0.45) | (0.13, 0.17) | (2.35, 2.45) |

세 지표 모두 달랐다. Assortativity는 둘 다 0에 가까워 의미상 차이가 크지 않을 뿐이다. scale-free라고 하려면 빈익빈 부익부 특징이 더 뚜렷해야 한다.

### 4-4. 커뮤니티 탐지
Modularity를 기준으로 클러스터링하는 `fastgreedy.community`를 썼다. Modularity는 그룹끼리 얼마나 떨어져 있는지를 나타내는 값으로, 0.52였다.

{{< img src="/images/posts/project/202112_dolphin/fig/community.webp" width="640px" position="center" >}}
<p style='text-align: center; color: gray'>커뮤니티 탐지 결과 (왼쪽), 덴드로그램 (오른쪽)</p>

- 22, 23, 15, 2마리로 이루어진 4개 그룹이 나왔다.
- 2마리 그룹은 가운데에서 허브 역할을 하는 37번과 40번이다. 37번은 degree와 eigenvector centrality가 적당히 높고, betweenness와 closeness centrality는 전체에서 가장 높았다.
- 40번은 37번과 바로 연결되어 있다. 따라서 이 둘은 하나의 그룹이라기보다 **허브 역할을 하는 노드**로 보는 편이 맞다.

### 4-5. ERGM
인접행렬의 확률모형으로 ERGM을 적합했다. edge만 넣은 모형과 edge + gwdegree 모형 모두 계수가 유의했다.

```text
ergm(formula = dolphin_net ~ edges + gwdegree(1, fixed = TRUE),
     control = control.ergm(seed = 1234))

Monte Carlo MLE Results:
               Estimate Std. Error MCMC % z value Pr(>|z|)
edges           -1.8697     0.1120      0 -16.692   <1e-04 ***
gwdeg.fixed.1   -1.5376     0.2687      0  -5.722   <1e-04 ***

     Null Deviance: 2621  on 1891  degrees of freedom
 Residual Deviance: 1076  on 1889  degrees of freedom
AIC: 1080    BIC: 1091
```

계수를 sigmoid로 바꾸면 각각 0.134, 0.177이다. 즉 이 모형에서 노드가 edge를 가질 확률은 0.134, degree 항의 확률은 0.177이다.

{{< img src="/images/posts/project/202112_dolphin/fig/ergm_gof.webp" width="480px" position="center" >}}
<p style='text-align: center; color: gray'>Goodness-of-fit plot (edges + gwdegree)</p>

하지만 goodness-of-fit plot을 보면, 특히 edgewise shared partner 관점에서 두 모형 모두 잘 맞지 않는다. 서로를 이어주는 의존적인 성향을 보려고 `kstar(2)`나 `triangle` 항도 넣어봤지만 model degeneracy 문제가 생겼다.

## 5. 결론
- Assortativity가 0에 가까워 degree에 따른 연결 규칙을 찾기 어려웠다.
- Clustering coefficient는 scale-free와 small-world 사이였고, average path length는 random, scale-free, small-world 어느 모델보다도 길었다.
- 중심이 되는 개체와 다리 역할을 하는 개체가 있지만, degree 같은 단순한 통계치로는 구분되지 않는다. 이런 특수한 노드가 소수라서 기존 모델로는 비슷한 구조를 재현하지 못한 것으로 보인다.
- **큰돌고래는 사람처럼 사회적 동물이지만, 인간 사회와는 다른 특징의 공동체를 이룬다.**

###### 한계점
- 방향이 없는 네트워크라서 상호성(reciprocity)을 볼 수 없었다.
- 상호작용 여부 외에 성별, 크기, 나이 같은 변수가 없어 추가 분석을 하지 못했다.

## Reference
1. [Network Repository: mammalia-dolphin-social](https://networkrepository.com/mammalia-dolphin-social.php) (데이터 출처)
2. Lusseau, D., Schneider, K., Boisseau, O. J., Haase, P., Slooten, E., & Dawson, S. M. (2003). The bottlenose dolphin community of Doubtful Sound features a large proportion of long-lasting associations. *Behavioral Ecology and Sociobiology*, 54(4), 396–405.

<!-- 원본 보고서 캡처(202112_dolphin-1~6.png)는 static/images/posts/project/202112_dolphin/ 에 그대로 남겨두었다. -->
