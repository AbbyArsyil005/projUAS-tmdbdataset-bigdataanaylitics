-- Untuk Metrik kualitas data di tabel 5.3 
-- Sebelum Cleaning (raw_movies)
SELECT
  '1. Sebelum (raw_movies)' AS tahap,
  COUNT(*) AS jumlah_baris,
  -- Persentase baris yang kosong pada kolom inti (title, release_date, atau genres)
  ROUND(
    COUNTIF(
      title IS NULL OR TRIM(title) = '' OR
      release_date IS NULL OR TRIM(CAST(release_date AS STRING)) = '' OR
      genres IS NULL OR TRIM(genres) = ''
    ) * 100.0 / COUNT(*), 2
  ) AS persentase_data_kosong,
  -- Duplikat berdasarkan ID
  COUNT(*) - COUNT(DISTINCT id) AS jumlah_duplikat_id,
  -- Duplikat berdasarkan Judul + Tahun Rilis (untuk yang bertanggal valid)
  COUNTIF(title IS NOT NULL AND SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING)) IS NOT NULL)
  - COUNT(DISTINCT CASE 
      WHEN title IS NOT NULL AND SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING)) IS NOT NULL 
      THEN CONCAT(LOWER(TRIM(title)), '_', CAST(EXTRACT(YEAR FROM SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING))) AS STRING))
    END) AS jumlah_duplikat_judul_tahun,
  -- Baris yang mengandung nilai di luar rentang wajar (runtime, budget, revenue, tahun, atau vote_average=0 tanpa vote)
  COUNTIF(
    runtime <= 0 OR runtime > 600 OR
    budget < 1000 OR budget > 500000000 OR
    revenue < 1000 OR revenue >= 3000000000 OR
    EXTRACT(YEAR FROM SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING))) < 1900 OR
    EXTRACT(YEAR FROM SAFE.PARSE_DATE('%Y-%m-%d', CAST(release_date AS STRING))) > 2026 OR
    (vote_count = 0 AND vote_average IS NOT NULL)
  ) AS jumlah_nilai_di_luar_rentang
FROM `tmdb_dataset.raw_movies`

UNION ALL

-- Sesudah Cleaning (clean_movies)
SELECT
  '2. Sesudah (clean_movies)' AS tahap,
  COUNT(*) AS jumlah_baris,
  ROUND(
    COUNTIF(
      title IS NULL OR TRIM(title) = '' OR
      release_date IS NULL OR
      genres IS NULL OR TRIM(genres) = ''
    ) * 100.0 / COUNT(*), 2
  ) AS persentase_data_kosong,
  COUNT(*) - COUNT(DISTINCT id) AS jumlah_duplikat_id,
  COUNT(*) - COUNT(DISTINCT CONCAT(LOWER(title), '_', CAST(release_year AS STRING))) AS jumlah_duplikat_judul_tahun,
  COUNTIF(
    runtime <= 0 OR runtime > 600 OR
    budget < 1000 OR budget > 500000000 OR
    revenue < 1000 OR revenue >= 3000000000 OR
    release_year < 1900 OR release_year > 2026 OR
    (vote_count = 0 AND vote_average IS NOT NULL)
  ) AS jumlah_nilai_di_luar_rentang
FROM `tmdb_dataset.clean_movies`;

SELECT
  table_id AS nama_tabel,
  row_count AS jumlah_baris,
  ROUND(size_bytes / (1024 * 1024), 2) AS ukuran_mb
FROM `tmdb_dataset.__TABLES__`
WHERE table_id IN ('raw_movies', 'clean_movies');

------------------------------------------------------------------------
-- Untuk melihat sebaran data clean
SELECT
  COUNT(*) AS total_baris_sesudah,
  COUNT(DISTINCT id) AS total_id_unik,
  COUNT(*) - COUNT(DISTINCT id) AS jumlah_duplikat,
  COUNTIF(title IS NULL) AS null_title,
  COUNTIF(release_date IS NULL) AS null_release_date,
  COUNTIF(genres IS NULL) AS null_genres,
  COUNTIF(runtime <= 0 OR runtime > 600) AS invalid_runtime,
  COUNTIF(budget < 0 OR budget > 500000000) AS invalid_budget,
  COUNTIF(revenue < 0 OR revenue > 3500000000) AS invalid_revenue
FROM `tmdb_dataset.clean_movies`;

--------------------------------------------------------------------------

-- Ini opsional, hanya untuk melihat top 10 film dari berbagai kolom

-- Top 10 Skor Popularitas Tertinggi
SELECT id, title, release_year, popularity, vote_count, vote_average
FROM `tmdb_dataset.clean_movies`
ORDER BY popularity DESC
LIMIT 10;

-- Top 10 Jumlah Vote Terbanyak
SELECT id, title, release_year, vote_count, vote_average, revenue
FROM `tmdb_dataset.clean_movies`
ORDER BY vote_count DESC
LIMIT 10;

-- Top 10 Durasi Terpanjang (batas maksimal 600 menit / 10 jam)
SELECT id, title, release_year, runtime, status, genres
FROM `tmdb_dataset.clean_movies`
WHERE runtime IS NOT NULL
ORDER BY runtime DESC
LIMIT 10;

SELECT id, title, release_year, status, budget, revenue, vote_average
FROM `tmdb_dataset.clean_movies`
WHERE budget IS NOT NULL
ORDER BY budget DESC
LIMIT 10;

SELECT id, title, release_year, status, budget, revenue, vote_average
FROM `tmdb_dataset.clean_movies`
WHERE revenue IS NOT NULL
ORDER BY revenue DESC
LIMIT 10;
