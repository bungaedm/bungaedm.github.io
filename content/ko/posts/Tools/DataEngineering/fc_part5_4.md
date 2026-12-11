---
collapsible: false
date: "2021-01-13T10:09:56+09:00"
description: 데이터 엔지니어링 구축
draft: false
title: Pyspark
weight: 13
aliases: ["/posts/dataengineering/fc_part5_4/", "/posts/fc_part5_4/"]
---

## Part 5. 데이터 엔지니어링 구축
본 포스팅은 패스트캠퍼스(FastCampus)의 **데이터 엔지니어링 올인원 패키지 Online**을 참고하였습니다.

[이전 글](/posts/tools/dataengineering/fc_part5_3/)에서 만든 EMR Zeppelin 노트북(`%pyspark`)에서 S3의 Spotify 데이터를 다룬다.

### 1. Spark RDD
- RDD(Resilient Distributed Dataset)는 Spark의 가장 기본적인 데이터 단위다.
- 여러 노드에 나뉘어 저장되고(distributed), 한 번 만들면 바뀌지 않으며(immutable), 노드가 죽어도 만들어진 과정(lineage)을 따라 다시 계산할 수 있다(resilient).
- 스키마가 없어서 자유롭지만, Spark가 최적화해주지 못한다.
```python
rdd = sc.parallelize([1, 2, 3, 4, 5])
rdd.map(lambda x: x * 2).filter(lambda x: x > 4).collect()   # [6, 8, 10]
```

### 2. Spark Dataframes
- 열 이름과 타입(스키마)이 있는 분산 테이블이다. pandas DataFrame과 비슷하게 쓰지만 여러 노드에 나뉘어 있다.
- Catalyst 옵티마이저가 실행 계획을 최적화해주기 때문에 보통 RDD보다 빠르다. 실무에서는 대부분 DataFrame을 쓴다.
```python
top_tracks = spark.read.parquet("s3://spotify-artists/top-tracks/")
audio_features = spark.read.parquet("s3://spotify-artists/audio-features/")

top_tracks.printSchema()
top_tracks.count()
```

### 3. Select Subset Columns
```python
from pyspark.sql import functions as F

top_tracks.select("id", "artist_id", "name", "popularity").show(5)

# 열 이름 바꾸기, 새 열 만들기
top_tracks.withColumnRenamed("id", "track_id") \
          .withColumn("is_hit", F.col("popularity") >= 80) \
          .show(5)
```

### 4. Filter Rows
```python
top_tracks.filter(F.col("popularity") >= 80).show()
top_tracks.where("popularity >= 80 AND dt = '2021-01-13'").show()   # SQL 조건식도 가능
```

### 5. Create UDF
Spark 내장 함수로 안 되는 처리는 Python 함수를 UDF(User Defined Function)로 등록해 쓴다.
```python
from pyspark.sql.types import StringType

def tempo_level(tempo):
    if tempo is None:
        return None
    return "fast" if tempo >= 120 else "slow"

tempo_udf = F.udf(tempo_level, StringType())
audio_features.withColumn("tempo_level", tempo_udf("tempo")).show(5)
```
* Python UDF는 데이터를 Python 프로세스로 넘겼다가 받아오기 때문에 느리다. 가능하면 `F.when`처럼 내장 함수를 먼저 쓰자.
```python
audio_features.withColumn(
    "tempo_level", F.when(F.col("tempo") >= 120, "fast").otherwise("slow")
)
```

### 6. Join
```python
tracks = top_tracks.select(F.col("id").alias("track_id"), "artist_id", "name", "popularity")
features = audio_features.select(F.col("id").alias("track_id"), "danceability", "energy", "tempo")

joined = tracks.join(features, on="track_id", how="inner")
joined.show(5)
```
* 한쪽 테이블이 작으면 `F.broadcast(features)`로 작은 쪽을 모든 노드에 복사해 셔플을 줄일 수 있다.

### 7. SQL
DataFrame을 임시 뷰로 등록하면 SQL로도 같은 작업을 할 수 있다.
```python
joined.createOrReplaceTempView("tracks")

spark.sql("""
    SELECT artist_id,
           AVG(popularity)   AS avg_popularity,
           AVG(danceability) AS avg_danceability
    FROM tracks
    GROUP BY artist_id
    ORDER BY avg_popularity DESC
    LIMIT 10
""").show()
```

### 8. 데이터분석 with Spark
```python
# 기술통계
joined.describe("popularity", "danceability", "energy", "tempo").show()

# 상관계수
joined.stat.corr("popularity", "danceability")

# 그룹별 집계
joined.groupBy(F.col("popularity") >= 80) \
      .agg(F.avg("energy").alias("avg_energy"), F.count("*").alias("n")) \
      .show()
```

### 9. 시각화 with Spark
Spark DataFrame은 바로 그래프를 그릴 수 없으므로, **집계해서 작아진 결과만** pandas로 가져와 그린다. 원본 전체를 `toPandas()`하면 드라이버 메모리가 터질 수 있다.
```python
import matplotlib.pyplot as plt

pdf = joined.select("danceability", "popularity").sample(fraction=0.1).toPandas()

plt.scatter(pdf["danceability"], pdf["popularity"], alpha=0.3)
plt.xlabel("danceability")
plt.ylabel("popularity")
plt.show()
```
* Zeppelin에서는 `z.show(df)`로 결과를 바로 표·막대·선 그래프로 볼 수도 있다.
