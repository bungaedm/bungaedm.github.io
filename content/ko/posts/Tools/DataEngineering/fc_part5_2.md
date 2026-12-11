---
collapsible: false
date: "2021-01-13T10:09:56+09:00"
description: 데이터 엔지니어링 구축
draft: false
title: S3 Athena
weight: 11
aliases: ["/posts/dataengineering/fc_part5_2/", "/posts/fc_part5_2/"]
---

## Part 5. 데이터 엔지니어링 구축
본 포스팅은 패스트캠퍼스(FastCampus)의 **데이터 엔지니어링 올인원 패키지 Online**을 참고하였습니다.

[이전 글](/posts/tools/dataengineering/fc_part5_1/)에서 Spotify 데이터를 Parquet 형식으로 S3에 쌓아 데이터 레이크를 만들었다. 이번에는 S3에 있는 파일을 **데이터베이스로 옮기지 않고 그대로 SQL로 조회**하는 방법을 정리한다.

### 1. Presto
- Facebook이 만든 분산 SQL 쿼리 엔진이다.
- 데이터를 직접 저장하지 않고, S3·HDFS·MySQL 등 **이미 있는 저장소에 붙어서** 쿼리만 실행한다.
- 여러 노드가 메모리에서 나눠 처리하기 때문에 대용량 데이터도 대화형으로(수 초~수십 초) 조회할 수 있다.
- 하나의 쿼리에서 서로 다른 저장소의 테이블을 조인할 수도 있다.

### 2. Serverless
- 서버(인스턴스)를 직접 띄우고 관리하지 않고, 필요한 만큼만 쓰고 쓴 만큼 비용을 내는 방식이다.
- 클러스터 크기, 패치, 장애 대응을 신경 쓰지 않아도 된다.
- 대신 실행 환경을 세밀하게 조정하기는 어렵다.
- AWS의 예: Lambda(함수 실행), Athena(쿼리), Glue(ETL)

### 3. AWS Athena
- Presto 기반의 **서버리스 쿼리 서비스**다. S3에 있는 데이터를 표준 SQL로 조회한다.
- **스캔한 데이터 양만큼** 비용이 나간다. 그래서 다음이 중요하다.
  - Parquet처럼 열 기반(columnar)·압축 형식으로 저장하면 필요한 열만 읽어서 비용과 시간이 줄어든다.
  - 날짜 등으로 **파티션**을 나눠두면 조건에 맞는 폴더만 읽는다.
- 테이블 정의(스키마)는 Glue Data Catalog에 저장된다. 실제 데이터는 S3에 그대로 있고, 테이블은 "이 경로의 파일을 이런 열로 읽어라"라는 정보일 뿐이다.
- 쿼리 결과는 지정한 S3 경로에 CSV로 저장된다.

### 4. 테이블 생성
앞에서 `dt=YYYY-MM-DD/` 형태의 폴더에 저장했으므로 `dt`를 파티션 열로 쓴다.
```sql
CREATE EXTERNAL TABLE IF NOT EXISTS top_tracks (
  id string,
  artist_id string,
  name string,
  popularity int,
  external_url string
)
PARTITIONED BY (dt string)
STORED AS PARQUET
LOCATION 's3://spotify-artists/top-tracks/'
TBLPROPERTIES ('parquet.compress' = 'SNAPPY');
```

파티션 폴더를 새로 올린 뒤에는 Athena가 알 수 있도록 파티션 정보를 갱신한다.
```sql
MSCK REPAIR TABLE top_tracks;
```

- 테이블을 지워도(`DROP TABLE`) S3의 원본 파일은 지워지지 않는다.
- 스키마를 직접 쓰는 대신 Glue Crawler로 S3를 훑어 테이블을 자동으로 만들 수도 있다.

### 5. 데이터 쿼리
```sql
-- 특정 날짜 파티션만 읽기 (스캔량 절약)
SELECT name, popularity
FROM top_tracks
WHERE dt = '2021-01-13'
ORDER BY popularity DESC
LIMIT 10;

-- 아티스트별 평균 인기도
SELECT artist_id, AVG(popularity) AS avg_popularity, COUNT(*) AS n_tracks
FROM top_tracks
WHERE dt = '2021-01-13'
GROUP BY artist_id
ORDER BY avg_popularity DESC
LIMIT 20;
```

Python에서는 boto3로 쿼리를 보내고, 결과가 저장된 S3 경로를 받아 읽는다.
```python
import boto3

athena = boto3.client('athena', region_name='ap-northeast-2')

response = athena.start_query_execution(
    QueryString="SELECT * FROM top_tracks WHERE dt = '2021-01-13' LIMIT 10",
    QueryExecutionContext={'Database': 'production'},
    ResultConfiguration={'OutputLocation': 's3://athena-query-results/'}
)
query_id = response['QueryExecutionId']

# 실행이 끝날 때까지 상태 확인
status = athena.get_query_execution(QueryExecutionId=query_id)
status['QueryExecution']['Status']['State']   # QUEUED → RUNNING → SUCCEEDED
```

* 정리하면, S3에 Parquet로 쌓고 → Athena 테이블로 정의하고 → SQL로 조회하는 흐름이 데이터 레이크의 기본 분석 경로다.
