-- A1 Distribusi Produksi & Total Revenue per Primary Genre 
SELECT
  primary_genre,
  COUNT(*) AS total_film,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pangsa_produksi_pct,
  COUNT(revenue) AS jumlah_film_berpendapatan,
  ROUND(SUM(revenue) / 1e9, 2) AS total_revenue_miliar_usd
FROM `tmdb_dataset.analytic_movies`
WHERE primary_genre != 'Unknown'
GROUP BY primary_genre
ORDER BY total_film DESC;

-- A2 Rata-rata & Median Revenue serta Rating per Genre (Sampel Film Komersial)
SELECT
  primary_genre,
  COUNT(*) AS jumlah_film_komersial,
  ROUND(AVG(revenue) / 1e6, 2) AS avg_revenue_juta_usd,
  ROUND(APPROX_QUANTILES(revenue, 2)[OFFSET(1)] / 1e6, 2) AS median_revenue_juta_usd,
  ROUND(AVG(vote_average), 2) AS avg_rating
FROM `tmdb_dataset.analytic_movies`
WHERE revenue IS NOT NULL AND primary_genre != 'Unknown'
GROUP BY primary_genre 
HAVING jumlah_film_komersial >= 30
ORDER BY avg_revenue_juta_usd DESC;

-- A3 Tren Produksi per Dekade & Proporsi Tanggal Default 1 Januari
SELECT
  CAST(FLOOR(release_year / 10) * 10 AS INT64) AS dekade,
  release_era,
  COUNT(*) AS total_rilis,
  COUNTIF(is_jan1_date = TRUE) AS jumlah_tgl_1_jan,
  ROUND(COUNTIF(is_jan1_date = TRUE) * 100.0 / COUNT(*), 2) AS persen_tgl_1_jan
FROM `tmdb_dataset.analytic_movies`
GROUP BY dekade, release_era
ORDER BY dekade ASC;

-- A4 Profil Skala Anggaran (Budget Tier) pada Film dengan Anggaran Valid
SELECT
  budget_tier,
  COUNT(*) AS jumlah_film_berbudget,
  COUNT(profit) AS jumlah_film_lengkap_profit,
  ROUND(AVG(budget) / 1e6, 2) AS avg_budget_juta_usd,
  ROUND(AVG(revenue) / 1e6, 2) AS avg_revenue_juta_usd,
  ROUND(AVG(profit) / 1e6, 2) AS avg_profit_juta_usd
FROM `tmdb_dataset.analytic_movies`
WHERE budget_tier IS NOT NULL
GROUP BY budget_tier
ORDER BY budget_tier ASC;

-- A5 Pola Musiman (Q1-Q4 & Bulan) pada Era Modern (>= 2000)
SELECT
  release_quarter,
  release_month,
  COUNT(*) AS total_rilis_modern,
  COUNT(revenue) AS jumlah_film_komersial,
  ROUND(AVG(revenue) / 1e6, 2) AS avg_revenue_juta_usd,
  ROUND(APPROX_QUANTILES(revenue, 2)[OFFSET(1)] / 1e6, 2) AS median_revenue_juta_usd,
  ROUND(AVG(popularity), 2) AS avg_popularity
FROM `tmdb_dataset.analytic_movies`
WHERE release_era = 'Modern (>= 2000)'
GROUP BY release_quarter, release_month
ORDER BY release_month ASC;

-- A6 Komparasi Efisiensi ROI & Win Rate Antar Budget Tier
SELECT
  budget_tier,
  COUNT(*) AS jumlah_sampel_roi,
  COUNTIF(profit > 0) AS jumlah_balik_modal,
  ROUND(SAFE_DIVIDE(COUNTIF(profit > 0) * 100.0, COUNT(*)), 2) AS win_rate_pct,
  ROUND(AVG(roi_pct), 2) AS avg_roi_pct,
  ROUND(APPROX_QUANTILES(roi_pct, 2)[OFFSET(1)], 2) AS median_roi_pct
FROM `tmdb_dataset.analytic_movies`
WHERE roi_pct IS NOT NULL
GROUP BY budget_tier
ORDER BY budget_tier ASC;

-- A7 Uji Korelasi Pearson 
WITH corr_stats AS (
  SELECT
    COUNTIF(budget IS NOT NULL AND revenue IS NOT NULL) AS n_budget_rev,
    ROUND(CORR(budget, revenue), 4) AS c_budget_rev,
    COUNTIF(budget IS NOT NULL AND roi_pct IS NOT NULL) AS n_budget_roi,
    ROUND(CORR(budget, roi_pct), 4) AS c_budget_roi,

    COUNTIF(runtime IS NOT NULL AND revenue IS NOT NULL) AS n_runtime_rev,
    ROUND(CORR(runtime, revenue), 4) AS c_runtime_rev,
    COUNTIF(runtime IS NOT NULL AND roi_pct IS NOT NULL) AS n_runtime_roi,
    ROUND(CORR(runtime, roi_pct), 4) AS c_runtime_roi,

    COUNTIF(popularity IS NOT NULL AND revenue IS NOT NULL) AS n_pop_rev,
    ROUND(CORR(popularity, revenue), 4) AS c_pop_rev,
    COUNTIF(popularity IS NOT NULL AND roi_pct IS NOT NULL) AS n_pop_roi,
    ROUND(CORR(popularity, roi_pct), 4) AS c_pop_roi,

    COUNTIF(vote_average IS NOT NULL AND revenue IS NOT NULL) AS n_vote_rev,
    ROUND(CORR(vote_average, revenue), 4) AS c_vote_rev,
    COUNTIF(vote_average IS NOT NULL AND roi_pct IS NOT NULL) AS n_vote_roi,
    ROUND(CORR(vote_average, roi_pct), 4) AS c_vote_roi
  FROM `tmdb_dataset.analytic_movies`
)
SELECT 'budget' AS variabel, n_budget_rev AS n_sampel_rev, c_budget_rev AS corr_revenue, n_budget_roi AS n_sampel_roi, c_budget_roi AS corr_roi FROM corr_stats
UNION ALL
SELECT 'runtime', n_runtime_rev, c_runtime_rev, n_runtime_roi, c_runtime_roi FROM corr_stats
UNION ALL
SELECT 'popularity', n_pop_rev, c_pop_rev, n_pop_roi, c_pop_roi FROM corr_stats
UNION ALL
SELECT 'vote_average', n_vote_rev, c_vote_rev, n_vote_roi, c_vote_roi FROM corr_stats;

-- A8.1 Top 3 Film per Budget Tier & Market Share (RANK + SUM OVER)
SELECT
  budget_tier,
  RANK() OVER (PARTITION BY budget_tier ORDER BY revenue DESC) AS peringkat_tier,
  title,
  release_year,
  primary_genre,
  ROUND(revenue / 1e6, 2) AS revenue_juta_usd,
  roi_pct,
  ROUND(revenue * 100.0 / SUM(revenue) OVER (PARTITION BY budget_tier), 2) AS market_share_tier_pct
FROM `tmdb_dataset.analytic_movies`
WHERE budget_tier IS NOT NULL
  AND revenue IS NOT NULL
  AND roi_pct IS NOT NULL
  AND vote_count >= 100
QUALIFY peringkat_tier <= 3
ORDER BY budget_tier ASC, peringkat_tier ASC;

-- A8.2 Moving Average 5-Tahunan Pendapatan Era Modern (AVG OVER ROWS BETWEEN)
WITH yearly_rev AS (
  SELECT
    release_year,
    COUNT(*) AS jumlah_film_komersial,
    ROUND(AVG(revenue) / 1e6, 2) AS avg_revenue_juta_usd
  FROM `tmdb_dataset.analytic_movies`
  WHERE release_era = 'Modern (>= 2000)' AND revenue IS NOT NULL AND release_year <= 2024
  GROUP BY release_year
)
SELECT
  release_year,
  jumlah_film_komersial,
  avg_revenue_juta_usd,
  ROUND(AVG(avg_revenue_juta_usd) OVER (
    ORDER BY release_year ASC
    ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
  ), 2) AS moving_avg_5yr_juta_usd
FROM yearly_rev
ORDER BY release_year ASC;
