---
collapsible: false
date: "2021-01-13T10:09:56+09:00"
description: 데이터 엔지니어링 구축
draft: false
title: Apache Spark
weight: 12
aliases: ["/posts/dataengineering/fc_part5_3/", "/posts/fc_part5_3/"]
---

## Part 5. 데이터 엔지니어링 구축
본 포스팅은 패스트캠퍼스(FastCampus)의 **데이터 엔지니어링 올인원 패키지 Online**을 참고하였습니다.

Athena가 S3 데이터를 **조회**하는 도구였다면, Spark는 대용량 데이터를 **가공하고 분석**하는 엔진이다.

### 1. Apache Spark
- 여러 컴퓨터(클러스터)에 데이터를 나눠 병렬로 처리하는 분산 처리 엔진이다.
- Hadoop MapReduce가 단계마다 중간 결과를 디스크에 쓰는 것과 달리, Spark는 **메모리에서** 처리해 훨씬 빠르다. 같은 데이터를 여러 번 읽는 반복 작업(머신러닝 등)에 특히 유리하다.
- Python(PySpark), Scala, Java, R, SQL로 쓸 수 있다.

###### 구성 요소
| 구성 | 역할 |
| :--- | :--- |
| Spark Core | 분산 처리의 기본 (RDD) |
| Spark SQL | DataFrame과 SQL로 정형 데이터 처리 |
| MLlib | 머신러닝 |
| Structured Streaming | 실시간 데이터 처리 |
| GraphX | 그래프 처리 |

###### 실행 구조
- **Driver**: 작업을 계획하고 나눠주는 프로그램 (`SparkSession`이 여기서 만들어진다)
- **Cluster Manager**: 자원 배분 (YARN, Kubernetes, Standalone)
- **Executor**: 각 노드에서 실제 계산을 하는 프로세스

###### Lazy evaluation
- **Transformation**(`select`, `filter`, `join` 등)은 바로 실행되지 않고 계획만 쌓인다.
- **Action**(`count`, `show`, `collect`, `write` 등)을 호출할 때 쌓인 계획을 최적화해서 한 번에 실행한다.

### 2. EC-2 제플린 인스턴스 생성
Spark를 실습할 환경으로 AWS **EMR**(Elastic MapReduce) 클러스터를 만들고, 그 위의 **Zeppelin** 노트북을 쓴다. EMR은 EC2 인스턴스 여러 대에 Hadoop·Spark를 미리 설치해 묶어주는 서비스다.

1. EMR 콘솔에서 클러스터 생성
   - 소프트웨어 구성: **Spark**, **Zeppelin** 선택
   - 하드웨어 구성: 마스터 노드 1대 + 코어 노드 n대 (실습은 작은 인스턴스 2~3대면 충분)
   - EC2 키 페어 지정 (SSH 접속용)
2. 마스터 노드 보안 그룹의 인바운드 규칙에 Zeppelin 포트(**8890**)와 SSH(22)를 **내 IP로만** 연다.
3. 브라우저에서 `http://<마스터 노드 퍼블릭 DNS>:8890` 으로 접속한다.
4. 노트북을 만들고 인터프리터를 `%pyspark`로 지정해 코드를 실행한다.

```python
%pyspark
# EMR에는 S3 접근이 설정되어 있어 바로 읽을 수 있다
df = spark.read.parquet("s3://spotify-artists/top-tracks/")
df.printSchema()
df.show(5)
```

* EMR은 켜져 있는 동안 계속 과금된다. 실습이 끝나면 반드시 클러스터를 **종료**(terminate)하자.

[다음 글](/posts/tools/dataengineering/fc_part5_4/)에서 PySpark로 데이터를 실제로 다뤄본다.
