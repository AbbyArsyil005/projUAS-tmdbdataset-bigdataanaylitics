-- Melakukan data cleaning
-- Buat tabel baru 
CREATE OR REPLACE TABLE `tmdb_dataset.clean_movies`

-- klaster berdasarkan tahun rilis dan bahasa asli
CLUSTER BY release_year, original_language AS
WITH dedup_id AS (
  SELECT
    id,
    TRIM(title) AS title,
    SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING)) AS release_date,
    EXTRACT(YEAR FROM SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING))) AS release_year,
    status,
  -- durasi film yang ekstrim dipotong
    CASE WHEN runtime > 0 AND runtime <= 600 THEN runtime ELSE NULL END AS runtime,
  -- budget nilai tidak wajar dipotong
    CASE WHEN budget >= 1000 AND budget <= 500000000 THEN budget ELSE NULL END AS budget,
  -- sama kasusnya dengan revenue
    CASE WHEN revenue >= 1000 AND revenue < 3000000000 THEN revenue ELSE NULL END AS revenue,
  -- vote_count yang bernilai 0 dijadikan Null
    CASE WHEN vote_count > 0 AND vote_average > 0 THEN vote_average ELSE NULL END AS vote_average,
    vote_count,
    popularity,
    original_language,
    COALESCE(NULLIF(TRIM(genres), ''), 'Unknown') AS genres,
    adult
  FROM `tmdb_dataset.raw_movies`
  WHERE title IS NOT NULL 
    AND TRIM(title) != ''
    AND release_date IS NOT NULL
  -- release_date dijadikan DATE
    AND SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING)) IS NOT NULL
  -- Hanya film dari tahun 1900 hingga 2026 saja 
    AND EXTRACT(YEAR FROM SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING))) BETWEEN 1900 AND 2026
  -- Hanya film yang dirilis
    AND status = 'Released' 
  -- Untuk kenyamanan akademik, filter semua film dewasa
    AND adult = FALSE       
  QUALIFY ROW_NUMBER() OVER (PARTITION BY id ORDER BY popularity DESC, vote_count DESC) = 1
)

  -- Partisi agar film dengan judul yang sama bisa bertahan karena tahunnya berbeda (seperti film Avengers nama yang sama ada semua tetapi beda tahun)
SELECT *
FROM dedup_id
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY LOWER(title), release_year 
  ORDER BY popularity DESC, vote_count DESC
) = 1;
