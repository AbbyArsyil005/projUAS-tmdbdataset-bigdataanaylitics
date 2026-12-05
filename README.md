# projUAS-tmdbdataset-bigdataanaylitics
Case Study untuk Ujian Akhir Semester Mata Kuliah Big Data

Nama : M. Arsyil Nur Izzati Pasha

NIM : 09021282429057 

Kelas : L1 Indralaya

Judul UAS : Analisis Dinamika Pasar Industri Perfilman Global Menggunakan Arsitektur Bigquery dan Looker Studio 

Dataset : (https://www.kaggle.com/datasets/asaniczka/tmdb-movies-dataset-2023-930k-movies)

Struktur Repositori
- sql
  |_ 05_1_data_profiling.sql
  |_ 05_2_data_cleaning.sql
  |_05_03_cleaning_validation.sql
  |_06_1_create_analytic_table.sql
  |_07_2_ml_logistic_regression.sql
  |_07_eda_and_kpi_analysis.sql
- BigData_Arsyil.ipynb
- README.md

Tutorial :
1. Jalankan notebook BigData_Arsyil.ipynb untuk mengunduh/memuat dataset mentah TMDB dan mengunggahnya ke tabel staging di Google BigQuery (tmdb_dataset.raw_movies).
2. Jalankan sql/05_1_data_profiling.sql di BigQuery Studio untuk mengaudit anomali data (nilai kosong, genre Unknown, dan bias tanggal 1 Januari).
3. Jalankan sql/05_2_data_cleaning.sql untuk membentuk tabel bersih (tmdb_dataset.clean_movies), lalu verifikasi hasilnya dengan sql/05_3_cleaning_validation.sql.
4. Jalankan sql/06_1_create_analytic_table.sql untuk membangun tabel analitik terpartisi dan terkluster (tmdb_dataset.analytic_movies).
5. Jalankan seluruh kueri pada sql/07_eda_and_kpi_analysis.sql (A1–A8) untuk menghasilkan metrik KPI Q1–Q3 dan evaluasi performa kueri. Opsional, jalankan kueri |_07_2_ml_logistic_regression.sql untuk melihat performa model Machine Learning untuk prediksi.
6. Hubungkan tabel tmdb_dataset.analytic_movies ke Looker Studio melalui tautan dashboard yang tercantum di README.md untuk melihat visualisasi V1–V6.

Tautan Dashboard: https://datastudio.google.com/reporting/05d4ad1a-b6eb-486a-8a2c-4f335580175c 
