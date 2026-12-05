-- 7.4 Model ML
CREATE OR REPLACE MODEL `tmdb_dataset.model_movie_profitability`
OPTIONS(
  model_type = 'LOGISTIC_REG',
  input_label_cols = ['is_profitable'],
  auto_class_weights = FALSE
) AS
SELECT
  budget,
  runtime,
  release_month,
  release_era,
  primary_genre,
  CASE WHEN profit > 0 THEN 1 ELSE 0 END AS is_profitable
FROM `tmdb_dataset.analytic_movies`
WHERE budget >= 10000
  AND revenue > 0
  AND vote_count >= 100;

-- Evaluasi Performa Model
SELECT *
FROM ML.EVALUATE(MODEL `tmdb_dataset.model_movie_profitability`);
