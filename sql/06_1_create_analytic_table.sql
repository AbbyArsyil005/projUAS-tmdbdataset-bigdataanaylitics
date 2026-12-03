CREATE OR REPLACE TABLE `tmdb_dataset.analytic_movies`
PARTITION BY DATE_TRUNC(release_date, YEAR)
CLUSTER BY primary_genre, release_quarter, budget_tier AS
SELECT
  id,
  title,
  release_date,
  release_year,
  CONCAT('Q', CAST(EXTRACT(QUARTER FROM release_date) AS STRING)) AS release_quarter,
  EXTRACT(MONTH FROM release_date) AS release_month,
  CASE
    WHEN release_year >= 2000 THEN 'Modern (>= 2000)'
    ELSE 'Klasik (< 2000)'
  END AS release_era,
  CASE
    WHEN EXTRACT(MONTH FROM release_date) = 1 AND EXTRACT(DAY FROM release_date) = 1 THEN TRUE
    ELSE FALSE
  END AS is_jan1_date,
  TRIM(SPLIT(genres, ',')[SAFE_OFFSET(0)]) AS primary_genre,
  genres AS all_genres,
  original_language,
  runtime,
  budget,
  revenue,
  CASE
    WHEN budget IS NOT NULL AND revenue IS NOT NULL THEN revenue - budget
    ELSE NULL
  END AS profit,
  CASE
    WHEN budget >= 10000 AND revenue IS NOT NULL THEN ROUND(((revenue - budget) / budget) * 100, 2)
    ELSE NULL
  END AS roi_pct,
  CASE
    WHEN budget IS NULL THEN NULL
    WHEN budget < 1000000 THEN '1. Micro / Indie (< $1M)'
    WHEN budget >= 1000000 AND budget < 15000000 THEN '2. Low-Mid ($1M - $15M)'
    WHEN budget >= 15000000 AND budget < 50000000 THEN '3. Mid-High ($15M - $50M)'
    ELSE '4. Blockbuster (>= $50M)'
  END AS budget_tier,
  vote_average,
  vote_count,
  popularity
FROM `tmdb_dataset.clean_movies`;
