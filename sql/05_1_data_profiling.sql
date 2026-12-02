-- kode ini dijalankan ke file raw_movies 
-- Periksa sebaran data kosong
SELECT
  COUNT(*) AS total_baris,
  COUNT(DISTINCT id) AS total_id_unik,
  COUNT(*) - COUNT(DISTINCT id) AS jumlah_duplikat_id,
  COUNTIF(title IS NULL OR TRIM(title) = '') AS kosong_title,
  COUNTIF(release_date IS NULL OR TRIM(release_date) = '') AS kosong_release_date,
  COUNTIF(genres IS NULL OR TRIM(genres) = '') AS kosong_genres,
  COUNTIF(status IS NULL OR TRIM(status) = '') AS kosong_status,
  COUNTIF(original_language IS NULL OR TRIM(original_language) = '') AS kosong_language,
  COUNTIF(overview IS NULL OR TRIM(overview) = '') AS kosong_overview,
  COUNTIF(tagline IS NULL OR TRIM(tagline) = '') AS kosong_tagline,
  COUNTIF(homepage IS NULL OR TRIM(homepage) = '') AS kosong_homepage,
  COUNTIF(production_companies IS NULL OR TRIM(production_companies) = '') AS kosong_prod_companies,
  COUNTIF(production_countries IS NULL OR TRIM(production_countries) = '') AS kosong_prod_countries
FROM `tmdb_dataset.raw_movies`;

-- periksa statistika deskriptif 
SELECT 'runtime' AS kolom, MIN(runtime) AS min_val, MAX(runtime) AS max_val, ROUND(AVG(runtime), 2) AS avg_val, APPROX_QUANTILES(runtime, 2)[OFFSET(1)] AS median_val, COUNTIF(runtime <= 0 OR runtime IS NULL) AS nol_atau_invalid FROM `tmdb_dataset.raw_movies`
UNION ALL
SELECT 'budget', MIN(budget), MAX(budget), ROUND(AVG(budget), 2), APPROX_QUANTILES(budget, 2)[OFFSET(1)], COUNTIF(budget <= 0 OR budget IS NULL) FROM `tmdb_dataset.raw_movies`
UNION ALL
SELECT 'revenue', MIN(revenue), MAX(revenue), ROUND(AVG(revenue), 2), APPROX_QUANTILES(revenue, 2)[OFFSET(1)], COUNTIF(revenue <= 0 OR revenue IS NULL) FROM `tmdb_dataset.raw_movies`
UNION ALL
SELECT 'vote_average', MIN(vote_average), MAX(vote_average), ROUND(AVG(vote_average), 2), APPROX_QUANTILES(vote_average, 2)[OFFSET(1)], COUNTIF(vote_average <= 0 OR vote_average IS NULL) FROM `tmdb_dataset.raw_movies`
UNION ALL
SELECT 'vote_count', MIN(vote_count), MAX(vote_count), ROUND(AVG(vote_count), 2), APPROX_QUANTILES(vote_count, 2)[OFFSET(1)], COUNTIF(vote_count <= 0 OR vote_count IS NULL) FROM `tmdb_dataset.raw_movies`
UNION ALL
SELECT 'popularity', MIN(popularity), MAX(popularity), ROUND(AVG(popularity), 2), APPROX_QUANTILES(popularity, 2)[OFFSET(1)], COUNTIF(popularity <= 0 OR popularity IS NULL) FROM `tmdb_dataset.raw_movies`;

-- periksa distribusi kategorikal
SELECT
  status,
  COUNT(*) AS jumlah_film,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS persentase
FROM `tmdb_dataset.raw_movies`
GROUP BY status
ORDER BY jumlah_film DESC;
SELECT
  adult,
  COUNT(*) AS jumlah_film,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS persentase
FROM `tmdb_dataset.raw_movies`
GROUP BY adult
ORDER BY jumlah_film DESC;
SELECT
  original_language,
  COUNT(*) AS jumlah_film,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS persentase
FROM `tmdb_dataset.raw_movies`
GROUP BY original_language
ORDER BY jumlah_film DESC;
