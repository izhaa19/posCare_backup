-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: May 23, 2026 at 03:21 PM
-- Server version: 11.8.6-MariaDB-log
-- PHP Version: 7.2.34

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `u137138991_poscare`
--

-- --------------------------------------------------------

--
-- Table structure for table `anak`
--

CREATE TABLE `anak` (
  `id` int(11) NOT NULL,
  `nik_anak` varchar(16) DEFAULT NULL,
  `nama_anak` varchar(100) NOT NULL,
  `tanggal_lahir` date NOT NULL,
  `tempat_lahir` varchar(100) DEFAULT NULL,
  `jenis_kelamin` enum('L','P') NOT NULL,
  `anak_ke` int(11) DEFAULT 1,
  `alamat_domisili` text DEFAULT NULL,
  `rt_rw` varchar(10) DEFAULT NULL COMMENT 'RT/RW format: 001/005',
  `nama_kk` varchar(100) DEFAULT NULL,
  `nama_ayah` varchar(100) DEFAULT NULL,
  `nama_ibu` varchar(100) NOT NULL,
  `nik_ayah` varchar(16) DEFAULT NULL,
  `nik_ibu` varchar(16) DEFAULT NULL,
  `hp_kontak_ortu` varchar(15) DEFAULT NULL,
  `berat_badan` decimal(5,2) DEFAULT NULL COMMENT 'Berat badan terbaru (kg) - snapshot dari riwayat_pengukuran',
  `tinggi_badan` decimal(5,2) DEFAULT NULL COMMENT 'Tinggi badan terbaru (cm) - snapshot dari riwayat_pengukuran',
  `lingkar_kepala` decimal(5,2) DEFAULT NULL COMMENT 'Lingkar kepala terbaru (cm) - snapshot dari riwayat_pengukuran',
  `cara_ukur` enum('berdiri','berbaring') DEFAULT NULL COMMENT 'Cara pengukuran tinggi badan (berdiri untuk anak >= 2 tahun, berbaring untuk < 2 tahun)',
  `user_id` int(11) DEFAULT NULL,
  `status_gizi` varchar(50) DEFAULT 'Belum diukur' COMMENT 'Status gizi terbaru (8 kategori WHO)',
  `status_gizi_detail` text DEFAULT NULL COMMENT 'JSON detail z-score & kategori per indeks',
  `tanggal_penimbangan_terakhir` date DEFAULT NULL COMMENT 'Tanggal pengukuran terakhir',
  `is_deleted` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Soft delete flag: 0=aktif, 1=dihapus'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `anak`
--

INSERT INTO `anak` (`id`, `nik_anak`, `nama_anak`, `tanggal_lahir`, `tempat_lahir`, `jenis_kelamin`, `anak_ke`, `alamat_domisili`, `rt_rw`, `nama_kk`, `nama_ayah`, `nama_ibu`, `nik_ayah`, `nik_ibu`, `hp_kontak_ortu`, `berat_badan`, `tinggi_badan`, `lingkar_kepala`, `cara_ukur`, `user_id`, `status_gizi`, `status_gizi_detail`, `tanggal_penimbangan_terakhir`, `is_deleted`) VALUES
(12, '3301012024030007', 'Rina Aulia Anjani febri', '2025-09-01', 'Jakarta', 'P', 1, 'Jl. Merpati Putih No. 10, Jakarta', '005/006', 'Budi Santosa', 'Budi Santosa', 'Ani Wulandari', '3301011122334455', '3301011122334455', '081234000123', 5.00, 68.00, 35.00, 'berbaring', 1, 'Gizi Baik', '{\"zscore\":{\"tbu\":4.22,\"bbu\":-0.89,\"bbtb\":-4.39,\"imtu\":-4.39,\"lku\":null},\"overall_8\":{\"kategori\":\"Gizi Baik\",\"source\":\"BB\\/TB|IMT\\/U\",\"detail\":\"Catatan: z < −2 di proporsi → cek wasting\",\"color\":\"#10B981\",\"severity\":null}}', '2025-11-21', 0),
(66, '8518776565456789', 'bombardillo.', '2023-02-19', 'nganjuk', 'L', 1, 'JL Suomoro', '005/006', 'tungtung', 'tungtung', 'barerina', '8519987665556781', '8519876567890876', '087817656431', 16.00, 78.00, 48.00, 'berdiri', NULL, 'Stunting', '{\"zscore\":{\"tbu\":-4.67,\"bbu\":1.2,\"bbtb\":4.86,\"imtu\":4.86,\"lku\":null},\"overall_8\":{\"kategori\":\"Stunting\",\"source\":\"TB\\/U\",\"detail\":\"Sangat Pendek (Severely Stunted)\",\"color\":\"#DC2626\",\"severity\":\"severe\"}}', '2025-11-28', 0),
(74, '8512345654345675', 'Geovani', '2021-12-07', 'nganjuk', 'L', 1, 'JL SUkomoro', '005/003', 'rudi', 'Rudi', 'Rismawati', '8519892734628790', '8518735268798718', '0858972432879', 20.00, 100.00, 50.00, 'berdiri', 1, 'Gizi Lebih', '{\"zscore\":{\"tbu\":-0.66,\"bbu\":1.74,\"bbtb\":2.42,\"imtu\":2.42,\"lku\":null},\"overall_8\":{\"kategori\":\"Gizi Lebih\",\"source\":\"BB\\/TB|IMT\\/U\",\"detail\":\"> +2 s\\/d ≤ +3 SD (overweight)\",\"color\":\"#8B5CF6\",\"severity\":\"moderate\"}}', '2025-12-01', 0),
(120, '3518131005050008', 'Aulia Widya', '2024-03-12', 'nganjuk', 'P', 1, 'JL. Sukomro 14', '004/007', 'robert lewandowski', 'robert lewandowski', 'linda ayunda', '3518131005050006', '3518131005050001', '+62918381736135', 13.00, 86.30, 45.00, 'berbaring', 96, 'Beresiko Gizi Lebih', '{\"zscore\":{\"tbu\":-0.56,\"bbu\":0.78,\"bbtb\":1.06,\"imtu\":1.06,\"lku\":null},\"overall_8\":{\"kategori\":\"Beresiko Gizi Lebih\",\"source\":\"BB\\/TB|IMT\\/U\",\"detail\":\"> +1 s\\/d ≤ +2 SD (at risk)\",\"color\":\"#F59E0B\",\"severity\":\"risk\"}}', '2026-04-26', 0),
(132, '8274385453248735', 'Geonvani Junior Indonesiajr', '2022-02-04', 'nganjuk', 'L', 1, 'JL. SUkomoto', '003/004', 'yogi', 'yogi', 'elsa', '3265872515275678', '8126487654715547', '+62258742562646', 20.00, 105.30, 45.00, 'berdiri', 106, 'Beresiko Gizi Lebih', '{\"zscore\":{\"tbu\":0.94,\"bbu\":1.88,\"bbtb\":1.45,\"imtu\":1.45,\"lku\":null},\"axis\":{\"tbu\":{\"label\":\"Normal\",\"detail\":\"TB\\/U normal (≥ −1 SD)\"},\"bbu\":{\"label\":\"Normal\",\"detail\":\"BB\\/U normal (≥ −1 SD)\"},\"adiposity\":{\"label\":\"Beresiko Gizi Lebih\",\"detail\":\"> +1 s\\/d ≤ +2 SD (at risk)\",\"source\":\"BB\\/TB\"},\"lku\":null},\"overall_8\":{\"kategori\":\"Beresiko Gizi Lebih\",\"source\":\"BB\\/TB|IMT\\/U\",\"detail\":\"> +1 s\\/d ≤ +2 SD (at risk)\",\"color\":\"#F59E0B\",\"severity\":\"risk\"},\"flags\":{\"stunting\":false,\"wasting\":false,\"risk_over\":true,\"overweight\":false,\"obesity\":false}}', '2025-12-04', 0),
(135, '8673246785458154', 'Maradona Messian', '2022-02-22', 'nganjuk', 'L', 2, 'JL. Sukomro 14', '004/007', 'robert lewandowski', 'robert lewandowski', 'linda ayunda', '3518131005050006', '3518131005050001', '+62918381736135', 13.00, 87.00, 46.00, 'berdiri', 96, 'Stunting', '{\"zscore\":{\"tbu\":-4.09,\"bbu\":-1.77,\"bbtb\":0.24,\"imtu\":0.24,\"lku\":null},\"overall_8\":{\"kategori\":\"Stunting\",\"source\":\"TB\\/U\",\"detail\":\"Sangat Pendek (Severely Stunted)\",\"color\":\"#DC2626\",\"severity\":\"severe\"}}', '2026-04-26', 0),
(161, '3515131005050004', 'Dika Firnandah', '2025-01-01', 'Blitar', 'L', 1, 'Jl Barito Kecamatan Nganjuk', '003/007', 'Wafiq Mrzuk', 'Wafiq Mrzuk', 'Tiara Amora', '3515131005050002', '3515131005050003', '089301220103', 8.00, 70.00, 40.30, 'berbaring', NULL, 'Gizi Baik', '\"{\\\"zscore\\\":{\\\"tbu\\\":null,\\\"bbu\\\":null,\\\"bbtb\\\":null,\\\"imtu\\\":null,\\\"lku\\\":null},\\\"overall_8\\\":{\\\"kategori\\\":\\\"Gizi Baik\\\",\\\"source\\\":\\\"BB\\\\\\/TB|IMT\\\\\\/U\\\",\\\"detail\\\":\\\"Default normal\\\",\\\"color\\\":\\\"#10B981\\\",\\\"severity\\\":null}}\"', '2026-05-23', 0),
(162, '3517131005050003', 'Vania Hasanah', '2025-07-15', 'Nganjuk', 'P', 1, 'Jl Raya Prambon Nganjuk', '004/015', 'Sururi Nurhaqi', 'Sururi Nurhaqi', 'Febriana Amalia', '3517131005050001', '3517131005050002', '089487217712', 9.00, 75.00, 43.00, 'berbaring', NULL, 'Gizi Baik', '\"{\\\"zscore\\\":{\\\"tbu\\\":null,\\\"bbu\\\":null,\\\"bbtb\\\":null,\\\"imtu\\\":null,\\\"lku\\\":null},\\\"overall_8\\\":{\\\"kategori\\\":\\\"Gizi Baik\\\",\\\"source\\\":\\\"BB\\\\\\/TB|IMT\\\\\\/U\\\",\\\"detail\\\":\\\"Default normal\\\",\\\"color\\\":\\\"#10B981\\\",\\\"severity\\\":null}}\"', '2026-05-23', 0),
(163, '3514131005050003', 'Freeidea', '2025-03-05', 'Malang', 'P', 1, 'Jl Bengawan Solo', '004/015', 'Robert Lewandowski', 'Robert Lewandowski', 'Benjamin Sesko', '3514131005050001', '3514131005050002', '085673442211', 10.00, 75.00, 44.00, 'berbaring', NULL, 'Risiko Stunting', '\"{\\\"zscore\\\":{\\\"tbu\\\":-1.08,\\\"bbu\\\":0.4,\\\"bbtb\\\":null,\\\"imtu\\\":null,\\\"lku\\\":null},\\\"overall_8\\\":{\\\"kategori\\\":\\\"Risiko Stunting\\\",\\\"source\\\":\\\"TB\\\\\\/U\\\",\\\"detail\\\":\\\"Band programatik (\\\\u22122 s\\\\\\/d \\\\u22121 SD)\\\",\\\"color\\\":\\\"#F59E0B\\\",\\\"severity\\\":\\\"risk\\\"}}\"', '2026-05-23', 0),
(164, '3518236505800005', 'Rayyan Cherki', '2025-08-20', 'Surabaya', 'L', 1, 'Jl Kapten Kasihin', '003/012', 'Muhammad Yugas', 'Muhammad Yugas', 'Elsa Safira', '3518236505800003', '3518236505800004', '085437262911', 6.00, 50.00, 41.00, 'berbaring', 120, 'Stunting', '\"{\\\"zscore\\\":{\\\"tbu\\\":-3.46,\\\"bbu\\\":-1,\\\"bbtb\\\":1.15,\\\"imtu\\\":1.15,\\\"lku\\\":null},\\\"overall_8\\\":{\\\"kategori\\\":\\\"Stunting\\\",\\\"source\\\":\\\"TB\\\\\\/U\\\",\\\"detail\\\":\\\"Sangat Pendek (Severely Stunted)\\\",\\\"color\\\":\\\"#DC2626\\\",\\\"severity\\\":\\\"severe\\\"}}\"', '2026-05-23', 0),
(165, '3518236505800006', 'Erling Halland', '2025-08-21', 'Blitar', 'L', 2, 'Jl Kapten Kasihin', '003/012', 'Muhammad Yugas', 'Muhammad Yugas', 'Elsa Safira', '3518236505800003', '3518236505800004', '085437262911', 10.00, 80.00, 43.00, 'berdiri', 120, 'Gizi Baik', '\"{\\\"zscore\\\":{\\\"tbu\\\":4.18,\\\"bbu\\\":1.07,\\\"bbtb\\\":-1.51,\\\"imtu\\\":-1.51,\\\"lku\\\":null},\\\"overall_8\\\":{\\\"kategori\\\":\\\"Gizi Baik\\\",\\\"source\\\":\\\"BB\\\\\\/TB|IMT\\\\\\/U\\\",\\\"detail\\\":\\\"\\\\u22122 s\\\\\\/d \\\\u2264 +1 SD (normal)\\\",\\\"color\\\":\\\"#10B981\\\",\\\"severity\\\":null}}\"', '2026-05-23', 0);

-- --------------------------------------------------------

--
-- Table structure for table `edukasi_content`
--

CREATE TABLE `edukasi_content` (
  `id` int(11) NOT NULL,
  `platform` enum('youtube','tiktok','article') NOT NULL,
  `url` text NOT NULL,
  `title` varchar(255) NOT NULL,
  `category` enum('gizi','tumbuh-kembang','kesehatan','imunisasi','tips') NOT NULL,
  `thumbnail` text DEFAULT NULL,
  `duration` varchar(50) DEFAULT NULL,
  `penulis_id` int(11) DEFAULT NULL,
  `layanan` enum('balita','lansia') NOT NULL DEFAULT 'balita'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `edukasi_content`
--

INSERT INTO `edukasi_content` (`id`, `platform`, `url`, `title`, `category`, `thumbnail`, `duration`, `penulis_id`, `layanan`) VALUES
(13, 'youtube', 'https://youtu.be/-c2CCTPNXbI?si=QoDe8Yqi28x8cqhc', 'makanan sehat untuk anak', 'gizi', 'https://youtu.be/-c2CCTPNXbI?si=QoDe8Yqi28x8cqhc', '5:14', NULL, 'balita'),
(16, 'youtube', 'https://youtu.be/xJ26EcRdTnQ?si=uyEgNmfC1tUCCsxp', 'Makanan bergizi murah', 'gizi', 'https://youtu.be/xJ26EcRdTnQ?si=uyEgNmfC1tUCCsxp', '3:39', NULL, 'balita'),
(24, 'youtube', 'https://youtu.be/qIjYs-uvdy0?si=noQYprqkb78VlSAW', 'Mencerdaskan generasi melalui makan', 'gizi', 'https://youtu.be/qIjYs-uvdy0?si=noQYprqkb78VlSAW', '', NULL, 'balita'),
(25, 'youtube', 'https://youtu.be/pUKoHGbPJ34?si=zReOaUH6qhSZI1Uw', 'Parenting - Pengasuhan anak usia dini di era', 'tips', 'https://img.youtube.com/vi/pUKoHGbPJ34/maxresdefault.jpg', '', NULL, 'balita'),
(28, 'youtube', 'https://youtu.be/Aq5u1XAls3c?si=wTiAR-sExRUYfojw', 'Tumbuh Kembang dan Gizi Anak Serta Masalah Gizi Buruk dan Stunting', 'gizi', 'https://img.youtube.com/vi/Aq5u1XAls3c/maxresdefault.jpg', '', NULL, 'balita'),
(29, 'youtube', 'https://youtu.be/wiuLfH8IgS4?si=f_F8Nwhy9wvPjw92', 'Keterampilan bayi dan Balita', 'tumbuh-kembang', 'https://img.youtube.com/vi/wiuLfH8IgS4/maxresdefault.jpg', '', NULL, 'balita'),
(34, 'youtube', 'https://youtu.be/snHW62berwk?si=oem9fF77LWQ_hvEp', 'Yuk Ibu! Cegah Anak Stunting dengan Rutin Membawa Bayi/Balita ke Posyandu', 'tumbuh-kembang', 'https://img.youtube.com/vi/snHW62berwk/maxresdefault.jpg', '', NULL, 'balita'),
(35, 'youtube', 'https://youtu.be/JJ646i08QAA?si=s32tl7HRk-UBAs3-', 'GIZI SEIMBANG ITU PENTING - Riko The Series Season 03 - Episode 4', 'gizi', 'https://img.youtube.com/vi/JJ646i08QAA/maxresdefault.jpg', '', NULL, 'balita'),
(37, 'youtube', 'https://youtu.be/Ee4VkCE6DCQ?si=fqv2YR5s4wejIWmK', '510 - R U Broken 2? (Visualizer)', 'tumbuh-kembang', 'https://img.youtube.com/vi/Ee4VkCE6DCQ/maxresdefault.jpg', NULL, 1, 'balita'),
(38, 'youtube', 'https://youtu.be/qS2BQoj9WVE?si=q7I4BBd-rfvL0m86', 'cak pin', 'tumbuh-kembang', 'https://img.youtube.com/vi/qS2BQoj9WVE/maxresdefault.jpg', NULL, 1, 'balita'),
(39, 'article', 'https://youtu.be/qS2BQoj9WVE?si=q7I4BBd-rfvL0m86', 'warga', 'tumbuh-kembang', '', NULL, 1, 'balita'),
(40, 'youtube', 'https://youtu.be/qS2BQoj9WVE?si=q7I4BBd-rfvL0m86', 'sasahan', 'tumbuh-kembang', 'https://img.youtube.com/vi/qS2BQoj9WVE/maxresdefault.jpg', NULL, 1, 'balita'),
(41, 'article', 'https://youtu.be/qS2BQoj9WVE?si=q7I4BBd-rfvL0m86', 'sabung', 'imunisasi', '', NULL, 1, 'balita'),
(42, 'youtube', 'https://youtu.be/qS2BQoj9WVE?si=q7I4BBd-rfvL0m86', 'Kesehatan balita', 'kesehatan', 'https://img.youtube.com/vi/qS2BQoj9WVE/maxresdefault.jpg', NULL, 1, 'balita');

-- --------------------------------------------------------

--
-- Table structure for table `edukasi_lansia`
--

CREATE TABLE `edukasi_lansia` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `judul` varchar(255) NOT NULL,
  `deskripsi` text DEFAULT NULL,
  `platform` enum('Youtube','Tiktok','Facebook','Instagram','Artikel') NOT NULL,
  `tautan` varchar(500) NOT NULL,
  `thumbnail` varchar(500) DEFAULT NULL,
  `kategori` enum('Kesehatan Lansia','Pola Hidup Sehat','Pencegahan Penyakit','Gizi Lansia','Olahraga Lansia','Tips Lansia','Lainnya') NOT NULL DEFAULT 'Kesehatan Lansia',
  `dibuat_oleh` bigint(20) UNSIGNED DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `edukasi_lansia`
--

INSERT INTO `edukasi_lansia` (`id`, `judul`, `deskripsi`, `platform`, `tautan`, `thumbnail`, `kategori`, `dibuat_oleh`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'PENTINGNYA GIZI BAGI LANSIA !!', NULL, 'Youtube', 'https://youtu.be/qoh-bRD8hxg?si=qc-dOcZQUw_TnrPf', 'https://img.youtube.com/vi/qoh-bRD8hxg/maxresdefault.jpg', 'Gizi Lansia', 1, 1, '2026-05-11 17:24:45', '2026-05-11 17:24:45'),
(2, 'Artikel Seputar Kesehatan Lansia | Hello Sehat', NULL, 'Artikel', 'https://hellosehat.com/lansia/', 'https://hellosehat.com/lansia/', 'Kesehatan Lansia', 1, 1, '2026-05-11 17:27:26', '2026-05-11 17:27:45'),
(3, '#ngopenk BAHAS TOPIK HIPERTENSI BERSAMA dr. ADE MEIDIAN AMBARI, Sp.JP(K), Ph.D, FIHA, FAsCC, FJCS !', NULL, 'Youtube', 'https://youtu.be/0CvPzjJ9w0Q?si=JJo_GWqFOOG5Xyf8', 'https://img.youtube.com/vi/0CvPzjJ9w0Q/maxresdefault.jpg', 'Pencegahan Penyakit', 1, 1, '2026-05-11 17:49:00', '2026-05-11 17:49:00'),
(4, '510 - Mimbar (Official Lyric Visualizer)', NULL, 'Youtube', 'https://youtu.be/qS2BQoj9WVE?si=zlS0JEd2tI490yW2', 'https://img.youtube.com/vi/qS2BQoj9WVE/maxresdefault.jpg', 'Pencegahan Penyakit', 1, 1, '2026-05-12 13:23:35', '2026-05-12 13:23:35'),
(6, 'sarung', NULL, 'Artikel', 'https://youtu.be/qS2BQoj9WVE?si=zlS0JEd2tI490yW2', '', 'Kesehatan Lansia', 1, 1, '2026-05-21 22:30:32', '2026-05-21 22:30:32'),
(7, 'lansia hebat', NULL, 'Youtube', 'https://youtu.be/qS2BQoj9WVE?si=zlS0JEd2tI490yW2', 'https://img.youtube.com/vi/qS2BQoj9WVE/maxresdefault.jpg', 'Tips Lansia', 1, 1, '2026-05-22 03:33:19', '2026-05-22 03:33:19');

-- --------------------------------------------------------

--
-- Table structure for table `imunisasi`
--

CREATE TABLE `imunisasi` (
  `id` int(11) NOT NULL,
  `anak_id` int(11) NOT NULL,
  `master_vaksin_id` int(11) DEFAULT NULL,
  `tanggal` date NOT NULL,
  `umur_bulan` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `imunisasi`
--

INSERT INTO `imunisasi` (`id`, `anak_id`, `master_vaksin_id`, `tanggal`, `umur_bulan`) VALUES
(39, 12, 4, '2025-11-26', 2),
(40, 12, 3, '2025-11-26', 2),
(44, 12, 2, '2025-11-26', 2),
(45, 12, 1, '2025-11-26', 2),
(69, 66, 4, '2025-11-27', 33),
(85, 74, 1, '2025-12-01', 47),
(88, 66, 1, '2025-12-01', 33),
(144, 120, 2, '2025-12-03', 20),
(145, 120, 4, '2025-12-03', 20),
(153, 135, 1, '2026-05-11', 50);

-- --------------------------------------------------------

--
-- Table structure for table `jadwal`
--

CREATE TABLE `jadwal` (
  `id` int(11) NOT NULL,
  `nama_kegiatan` varchar(100) NOT NULL,
  `judul_kegiatan` varchar(255) DEFAULT NULL,
  `jenis_kegiatan` enum('Penimbangan','Imunisasi','Penyuluhan','Lainnya') DEFAULT 'Penimbangan',
  `tanggal` date NOT NULL,
  `tanggal_kegiatan` date DEFAULT NULL,
  `waktu_mulai` time DEFAULT NULL,
  `lokasi` varchar(200) DEFAULT NULL,
  `keterangan` text DEFAULT NULL,
  `status` enum('Terjadwal','Selesai','Dibatalkan') DEFAULT 'Terjadwal',
  `layanan` enum('balita','lansia') NOT NULL DEFAULT 'balita',
  `created_by` int(11) DEFAULT NULL,
  `dibuat_oleh` bigint(20) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `jadwal`
--

INSERT INTO `jadwal` (`id`, `nama_kegiatan`, `judul_kegiatan`, `jenis_kegiatan`, `tanggal`, `tanggal_kegiatan`, `waktu_mulai`, `lokasi`, `keterangan`, `status`, `layanan`, `created_by`, `dibuat_oleh`) VALUES
(49, 'Imunisasi Polio', NULL, 'Imunisasi', '2025-12-14', NULL, '09:30:00', 'Posyandu Kenanga di Ds. Bagorwetan 2', 'sehat', 'Terjadwal', 'balita', 1, NULL),
(52, 'Imunisasi Polio', NULL, 'Imunisasi', '2025-12-10', NULL, '08:20:00', 'Posyandu Sedap Malam di Ds. Bagorwetan 1', '', 'Terjadwal', 'balita', 1, NULL),
(58, 'Imunisasi BCG', NULL, 'Imunisasi', '2026-04-26', NULL, '09:42:00', 'Posyandu Kenanga di Ds. Bagorwetan 2', 'tes notifikasi', 'Terjadwal', 'balita', 1, NULL),
(62, 'Imunisasi BCG', NULL, 'Imunisasi', '2026-05-15', NULL, '10:10:00', 'Posyandu Sedap Malam di Ds. Bagorwetan 1', 'bawa buku posyandu pink', 'Terjadwal', 'balita', 1, NULL),
(82, 'Imunisasi DPT/HB/HiB', NULL, 'Imunisasi', '2026-05-19', NULL, '08:30:00', 'Posyandu Kenanga di Ds. Bagorwetan 2', 'lincah, teges', 'Terjadwal', 'balita', 1, NULL),
(89, 'pengambilan obat', 'pengambilan obat', 'Penimbangan', '2026-05-25', '2026-05-25', '10:00:00', 'posyandu begadung', 'wajib', 'Terjadwal', 'lansia', 1, 1),
(92, 'tes sabok', 'tes sabok', 'Penimbangan', '2026-05-21', '2026-05-21', '00:00:00', 'polije nganjuk', 'wajib', 'Terjadwal', 'lansia', 1, 1),
(93, 'tes sabok', 'tes sabok', 'Penimbangan', '2026-05-21', '2026-05-21', '10:15:00', NULL, NULL, 'Terjadwal', 'lansia', 1, 1),
(96, 'tes kesehatan lansia', 'tes kesehatan lansia', 'Penimbangan', '2026-05-23', '2026-05-23', '08:00:00', 'begadung nganjuk', 'wajib bahagia', 'Terjadwal', 'lansia', 1, 1),
(97, 'posyandu balita ceria', NULL, 'Penimbangan', '2026-05-28', NULL, '08:30:00', 'Posyandu Sedap Malam di Ds. Bagorwetan 1', 'wajib', 'Terjadwal', 'balita', 1, NULL),
(98, 'tes sabok', 'tes sabok', 'Penimbangan', '2026-05-26', '2026-05-26', '09:00:00', 'begadung', 'wajib', 'Terjadwal', 'lansia', 1, 1);

-- --------------------------------------------------------

--
-- Table structure for table `kbm_reference`
--

CREATE TABLE `kbm_reference` (
  `id` int(11) NOT NULL,
  `umur_bulan` int(11) NOT NULL COMMENT 'Umur dalam bulan (0-60)',
  `kbm_gram` int(11) NOT NULL COMMENT 'Kenaikan Berat Minimal dalam gram',
  `keterangan` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Referensi Kenaikan Berat Minimal per umur';

--
-- Dumping data for table `kbm_reference`
--

INSERT INTO `kbm_reference` (`id`, `umur_bulan`, `kbm_gram`, `keterangan`) VALUES
(1, 0, 600, 'Bulan pertama: minimal naik 600g'),
(2, 1, 900, 'Bulan 1-2: minimal naik 900g'),
(3, 2, 900, 'Bulan 2-3: minimal naik 900g'),
(4, 3, 800, 'Bulan 3-4: minimal naik 800g'),
(5, 4, 800, 'Bulan 4-5: minimal naik 800g'),
(6, 5, 700, 'Bulan 5-6: minimal naik 700g'),
(7, 6, 700, 'Bulan 6-7: minimal naik 700g'),
(8, 7, 600, 'Bulan 7-8: minimal naik 600g'),
(9, 8, 600, 'Bulan 8-9: minimal naik 600g'),
(10, 9, 500, 'Bulan 9-10: minimal naik 500g'),
(11, 10, 500, 'Bulan 10-11: minimal naik 500g'),
(12, 11, 500, 'Bulan 11-12: minimal naik 500g'),
(13, 12, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(14, 13, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(15, 14, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(16, 15, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(17, 16, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(18, 17, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(19, 18, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(20, 19, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(21, 20, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(22, 21, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(23, 22, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(24, 23, 400, 'Bulan 12-24: minimal naik 400g/bulan'),
(25, 24, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(26, 25, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(27, 26, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(28, 27, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(29, 28, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(30, 29, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(31, 30, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(32, 31, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(33, 32, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(34, 33, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(35, 34, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(36, 35, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(37, 36, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(38, 37, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(39, 38, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(40, 39, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(41, 40, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(42, 41, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(43, 42, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(44, 43, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(45, 44, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(46, 45, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(47, 46, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(48, 47, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(49, 48, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(50, 49, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(51, 50, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(52, 51, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(53, 52, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(54, 53, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(55, 54, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(56, 55, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(57, 56, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(58, 57, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(59, 58, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(60, 59, 300, 'Bulan 24-60: minimal naik 300g/bulan'),
(61, 60, 300, 'Bulan 24-60: minimal naik 300g/bulan');

-- --------------------------------------------------------

--
-- Table structure for table `kunjungan_lansia`
--

CREATE TABLE `kunjungan_lansia` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `lansia_id` bigint(20) UNSIGNED NOT NULL,
  `tanggal_kunjungan` date NOT NULL,
  `berat_badan` decimal(5,2) DEFAULT NULL,
  `tinggi_badan` decimal(5,2) DEFAULT NULL,
  `tekanan_darah` varchar(20) DEFAULT NULL,
  `status_tensi` enum('normal','prehipertensi','hipertensi1','hipertensi2') DEFAULT NULL,
  `gula_darah` decimal(5,2) DEFAULT NULL,
  `status_gula` enum('rendah','normal','tinggi','sangat_tinggi') DEFAULT NULL,
  `kolesterol` decimal(5,2) DEFAULT NULL,
  `status_kolesterol` enum('normal','batas','tinggi') DEFAULT NULL,
  `asam_urat` decimal(5,2) DEFAULT NULL,
  `status_asam_urat` enum('normal','tinggi') DEFAULT NULL,
  `ada_keluhan` tinyint(1) NOT NULL DEFAULT 0,
  `keluhan` text DEFAULT NULL,
  `obat_diberikan` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`obat_diberikan`)),
  `vitamin_diberikan` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`vitamin_diberikan`)),
  `catatan_bidan` text DEFAULT NULL,
  `dicatat_oleh` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `kunjungan_lansia`
--

INSERT INTO `kunjungan_lansia` (`id`, `lansia_id`, `tanggal_kunjungan`, `berat_badan`, `tinggi_badan`, `tekanan_darah`, `status_tensi`, `gula_darah`, `status_gula`, `kolesterol`, `status_kolesterol`, `asam_urat`, `status_asam_urat`, `ada_keluhan`, `keluhan`, `obat_diberikan`, `vitamin_diberikan`, `catatan_bidan`, `dicatat_oleh`, `created_at`, `updated_at`) VALUES
(8, 8, '2026-01-07', 53.00, 148.00, '157/80', 'hipertensi2', 144.00, 'sangat_tinggi', 159.00, 'batas', 6.00, 'normal', 1, NULL, NULL, NULL, NULL, 1, '2026-03-15 07:26:14', '2026-05-10 07:26:14'),
(26, 26, '2026-01-23', 56.00, 169.00, '116/75', 'hipertensi1', 124.00, 'normal', 194.00, 'batas', 3.00, 'normal', 1, NULL, NULL, NULL, NULL, 1, '2026-05-04 07:26:14', '2026-05-10 07:26:14'),
(39, 8, '2026-04-03', 60.00, 161.00, '134/92', 'prehipertensi', 105.00, 'normal', 186.00, 'tinggi', 5.00, 'tinggi', 1, NULL, NULL, NULL, NULL, 1, '2026-03-12 07:28:39', '2026-05-10 07:28:39'),
(57, 26, '2026-04-25', 76.00, 150.00, '126/70', 'normal', 128.00, 'sangat_tinggi', 236.00, 'tinggi', 8.00, 'tinggi', 1, NULL, NULL, NULL, NULL, 1, '2025-11-13 07:28:39', '2026-05-10 07:28:39'),
(70, 8, '2026-02-09', 58.00, 159.00, '122/93', 'normal', 122.00, 'normal', 247.00, 'batas', 8.00, 'normal', 0, NULL, NULL, NULL, NULL, 1, '2026-03-02 07:28:47', '2026-05-10 07:28:47'),
(88, 26, '2026-01-10', 45.00, 146.00, '118/90', 'hipertensi2', 167.00, 'sangat_tinggi', 246.00, 'batas', 5.00, 'normal', 1, NULL, NULL, NULL, NULL, 1, '2026-04-13 07:28:47', '2026-05-10 07:28:47'),
(101, 8, '2026-02-03', 69.00, 172.00, '134/91', 'normal', 122.00, 'normal', 190.00, 'normal', 7.00, 'normal', 0, NULL, NULL, NULL, NULL, 1, '2025-12-27 07:28:52', '2026-05-10 07:28:52'),
(119, 26, '2026-04-15', 68.00, 171.00, '134/92', 'normal', 186.00, 'sangat_tinggi', 184.00, 'tinggi', 3.00, 'normal', 1, NULL, NULL, NULL, NULL, 1, '2026-01-18 07:28:52', '2026-05-10 07:28:52'),
(139, 35, '2026-05-21', 76.00, 170.00, '120/70', 'prehipertensi', 95.00, 'normal', 188.00, 'normal', 5.60, 'normal', 0, NULL, '[\"Simvastatin\"]', '[\"Vitamin C\"]', 'wajib', 1, '2026-05-21 22:11:31', '2026-05-21 22:11:31'),
(140, 35, '2026-05-21', 70.00, 171.00, '120/70', 'prehipertensi', 80.00, 'normal', 180.00, 'normal', 4.30, 'normal', 1, 'geleng geleng', '[\"Paracetamol\",\"Amlodipin\",\"Captopril\"]', '[\"Vitamin C\",\"Vitamin B12\",\"Asam Folat\"]', 'alhamdulilah', 1, '2026-05-21 23:38:18', '2026-05-21 23:38:18'),
(142, 8, '2026-05-23', 62.00, 161.00, '100/85', 'prehipertensi', 98.00, 'normal', 172.70, 'normal', 4.70, 'normal', 1, 'Mudah Kelelahan', '[\"Amlodipin\",\"Metformin\",\"Captopril\",\"Simvastatin\"]', '[\"Vitamin C\",\"Vitamin D\",\"Vitamin B12\"]', 'Perbanyak Istirahat dulu', 1, '2026-05-23 01:49:37', '2026-05-23 01:49:37'),
(143, 38, '2026-05-23', 68.00, 150.00, '120/70', 'prehipertensi', 95.00, 'normal', 180.00, 'normal', 5.30, 'normal', 1, 'Kadang nyeri nyeri di kepala', '[\"Paracetamol\",\"Captopril\",\"Antasida\",\"Asam Mefenamat\",\"Glibenklamid\"]', '[\"Vitamin C\",\"Vitamin D\",\"Asam Folat\"]', 'Harus Lebih Banyak Istirahat', 1, '2026-05-23 16:28:49', '2026-05-23 16:28:49'),
(144, 39, '2026-05-23', 67.00, 165.00, '112/84', 'prehipertensi', 90.00, 'normal', 175.00, 'normal', 5.50, 'normal', 0, NULL, NULL, NULL, NULL, 1, '2026-05-23 16:55:08', '2026-05-23 16:55:08'),
(145, 39, '2026-05-23', 66.00, 165.00, '145/91', 'hipertensi1', 90.00, 'normal', 178.00, 'normal', 14.90, 'tinggi', 1, 'kadang nyeri nyeri', '[\"Paracetamol\",\"Amlodipin\",\"Captopril\"]', '[\"Vitamin C\",\"Vitamin D\",\"Vitamin B12\"]', 'perbanyak air putih', 1, '2026-05-23 17:14:28', '2026-05-23 17:14:28'),
(146, 40, '2026-05-23', 70.00, 169.20, '100/80', 'prehipertensi', 92.00, 'normal', 178.00, 'normal', 5.50, 'normal', 0, NULL, NULL, NULL, NULL, 1, '2026-05-23 17:56:29', '2026-05-23 17:56:29'),
(147, 41, '2026-05-23', 68.00, 170.00, '100/85', 'prehipertensi', 85.00, 'normal', 185.00, 'normal', 4.50, 'normal', 0, NULL, NULL, NULL, NULL, 1, '2026-05-23 20:31:13', '2026-05-23 20:31:13'),
(148, 41, '2026-05-23', 69.00, 170.00, '100/85', 'prehipertensi', 98.00, 'normal', 185.00, 'normal', 4.60, 'normal', 1, 'Sesak Nafas', '[\"Paracetamol\",\"Amlodipin\",\"Metformin\"]', '[\"Vitamin C\",\"Vitamin B12\",\"Asam Folat\"]', 'Kurangi Nonton Marapthon', 1, '2026-05-23 20:35:35', '2026-05-23 20:35:35');

-- --------------------------------------------------------

--
-- Table structure for table `lansia`
--

CREATE TABLE `lansia` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `nik_lansia` varchar(16) DEFAULT NULL,
  `nama_lengkap` varchar(255) NOT NULL,
  `tgl_lahir` date NOT NULL,
  `tempat_lahir` varchar(100) DEFAULT NULL,
  `jenis_kelamin` enum('L','P') NOT NULL,
  `alamat_domisili` text DEFAULT NULL,
  `rt_rw` varchar(10) DEFAULT NULL,
  `nama_kk` varchar(255) DEFAULT NULL,
  `nama_wali` varchar(255) DEFAULT NULL,
  `nik_wali` varchar(16) DEFAULT NULL,
  `hp_kontak_wali` varchar(20) DEFAULT NULL,
  `berat_badan` decimal(5,2) DEFAULT NULL,
  `tinggi_badan` decimal(5,2) DEFAULT NULL,
  `tekanan_darah` varchar(20) DEFAULT NULL,
  `gula_darah` decimal(5,2) DEFAULT NULL,
  `kolesterol` decimal(5,2) DEFAULT NULL,
  `asam_urat` decimal(5,2) DEFAULT NULL,
  `status_kesehatan` enum('Sehat','Hipertensi','Diabetes','Kolesterol Tinggi','Asam Urat Tinggi','Penyakit Jantung','Stroke','Lainnya') NOT NULL DEFAULT 'Sehat',
  `tanggal_pemeriksaan_terakhir` date DEFAULT NULL,
  `dicatat_oleh` bigint(20) UNSIGNED DEFAULT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `lansia`
--

INSERT INTO `lansia` (`id`, `user_id`, `nik_lansia`, `nama_lengkap`, `tgl_lahir`, `tempat_lahir`, `jenis_kelamin`, `alamat_domisili`, `rt_rw`, `nama_kk`, `nama_wali`, `nik_wali`, `hp_kontak_wali`, `berat_badan`, `tinggi_badan`, `tekanan_darah`, `gula_darah`, `kolesterol`, `asam_urat`, `status_kesehatan`, `tanggal_pemeriksaan_terakhir`, `dicatat_oleh`, `is_deleted`, `created_at`, `updated_at`) VALUES
(8, 107, '3518000000000008', 'Bu Sari Lestari', '1947-10-24', 'Nganjuk', 'P', 'Jl. Ahmad Yani No. 15, Nganjuk', '005/010', 'Bu Yuni Astuti', 'Kartika Sari', '3518780778606155', '089347052685', 62.00, 161.00, '100/85', 98.00, 172.70, 4.70, 'Sehat', '2026-05-23', 1, 0, NULL, '2026-05-23 01:49:37'),
(26, 96, '3518000000000026', 'Bu Dewi Kartika', '1954-09-29', 'Nganjuk', 'P', 'Jl. Sudirman No. 25, Nganjuk', '014/004', 'Bu Dewi Kartika', 'Gilang Permana', '3518131005050001', '081204830098', 63.60, 173.00, '121/94', 84.30, 248.70, 8.40, 'Hipertensi', '2026-05-09', 1, 0, NULL, '2026-05-12 08:14:50'),
(35, 112, '3518000000000029', 'Jokoju', '1950-06-14', 'Nganjuk', 'L', 'Jalan Barito no 136 Begadung Nganjuk', '006/010', 'Sujito', 'Sulis', '3518345678765434', '089501220201', 70.00, 171.00, '120/70', 80.00, 180.00, 4.30, 'Sehat', '2026-05-21', 1, 0, '2026-05-21 22:08:09', '2026-05-21 23:38:18'),
(38, 119, '3518000000000028', 'Siti Humairoh', '1961-06-23', 'Nganjuk', 'P', 'Jl raya bagor wetan', '001/005', 'Bayu Firmansyah', 'Febri Amalia', '3514131005050007', '089501220201', 68.00, 150.00, '120/70', 95.00, 180.00, 5.30, 'Sehat', '2026-05-23', 1, 0, '2026-05-23 16:27:01', '2026-05-23 20:44:34'),
(39, NULL, '3515131005050002', 'Dzaki Naufal', '1952-06-10', 'Blitar', 'L', 'Jl Citandui No 20 Bogor', '014/004', 'Dika Nanda', 'Dika Nanda', '3518131705050008', '+6287647846222', 66.00, 165.00, '145/91', 90.00, 178.00, 14.90, 'Hipertensi', '2026-05-23', 1, 0, '2026-05-23 16:42:24', '2026-05-23 17:14:28'),
(40, NULL, '3517131005050004', 'Sofiah Nurhasanah', '1952-07-10', 'Mojokerto', 'P', 'Jl Soekarno Hatta No 64', '001/006', 'Sururi Nurhaqi', 'Sururi Nurhaqi', '3518137005050009', '+6287658639232', 70.00, 169.20, '100/80', 92.00, 178.00, 5.50, 'Sehat', '2026-05-23', 1, 0, '2026-05-23 17:56:29', '2026-05-23 17:56:29'),
(41, NULL, '3518631005050002', 'Ryan Bayu', '1960-02-24', 'Ngluyu', 'L', 'Kutoharjo Nganjuk', '008/004', 'Aufa Sodikin', 'Aufa Sodikin', '3518161005050009', '+6289767252725', 69.00, 170.00, '100/85', 98.00, 185.00, 4.60, 'Sehat', '2026-05-23', 1, 0, '2026-05-23 20:31:13', '2026-05-23 20:35:35');

-- --------------------------------------------------------

--
-- Table structure for table `master_vaksin`
--

CREATE TABLE `master_vaksin` (
  `id` int(11) NOT NULL,
  `nama_vaksin` varchar(100) NOT NULL,
  `usia_standar_bulan` int(11) NOT NULL,
  `usia_minimal_bulan` int(11) DEFAULT NULL,
  `keterangan` varchar(255) DEFAULT NULL,
  `usia_maksimal_bulan` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `master_vaksin`
--

INSERT INTO `master_vaksin` (`id`, `nama_vaksin`, `usia_standar_bulan`, `usia_minimal_bulan`, `keterangan`, `usia_maksimal_bulan`) VALUES
(1, 'BCG', 0, 0, 'Diberikan segera setelah lahir untuk mencegah TBC.', 1),
(2, 'Polio ', 0, 2, 'Dosis pertama kombinasi Difteri, Pertusis, Tetanus, Hepatitis B, dan Haemophilus influenzae type b.', 4),
(3, 'DPT/HB/HiB ', 2, 3, 'Mencegah infeksi hati (liver) yang kronis, Mencegah infeksi bakteri yang dapat menyebabkan meningitis (radang selaput otak) dan pneumonia.', 4),
(4, 'Campak ', 9, 9, 'Diberikan pada usia 9 bulan untuk mencegah campak dan rubella.', 18);

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2014_10_12_000000_create_users_table', 1),
(2, '2014_10_12_100000_create_password_resets_table', 1),
(3, '2019_08_19_000000_create_failed_jobs_table', 1),
(4, '2019_12_14_000001_create_personal_access_tokens_table', 1),
(5, '2026_04_19_000000_create_core_tables', 1),
(6, '2026_04_20_000000_create_jadwal_table', 1),
(7, '2026_04_21_040412_create_sessions_table', 1),
(8, '2026_05_03_142321_update_users_role_enum_add_admin', 1),
(9, '2026_05_04_074038_add_layanan_to_jadwal_table', 2),
(10, '2026_05_04_164717_create_lansia_tables', 2),
(11, '2026_05_05_000001_update_jadwal_for_lansia', 2),
(12, '2026_05_05_000002_add_wali_lansia_role', 2),
(13, '2026_05_12_000001_add_user_id_to_lansia_table', 3);

-- --------------------------------------------------------

--
-- Table structure for table `notifikasi`
--

CREATE TABLE `notifikasi` (
  `id` int(11) NOT NULL,
  `judul` varchar(255) NOT NULL,
  `pesan` text NOT NULL,
  `tipe` varchar(50) DEFAULT 'jadwal',
  `created_at` datetime DEFAULT current_timestamp(),
  `is_read` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifikasi`
--

INSERT INTO `notifikasi` (`id`, `judul`, `pesan`, `tipe`, `created_at`, `is_read`) VALUES
(1, '💉 Jadwal Imunisasi Baru!', 'Imunisasi BCG - 26/04/2026 pukul 09:42 di Posyandu Kenanga di Ds. Bagorwetan 2', 'imunisasi', '2026-04-25 07:40:58', 1),
(2, '💉 Jadwal Imunisasi Baru!', 'Imunisasi DPT HB HIB - 28/04/2026 pukul 09:47 di Posyandu Anggrek di Dsn. Padasan', 'imunisasi', '2026-04-25 07:42:02', 1),
(3, '📅 Jadwal Posyandu Baru!', 'posyandu khusus - 26/04/2026 pukul 09:07 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-04-25 07:56:27', 1),
(4, '💉 Jadwal Imunisasi Baru!', 'Imunisasi Campak - 30/04/2026 pukul 10:10 di Posyandu Sedap Malam di Ds. Bagorwetan 1', 'imunisasi', '2026-04-25 08:06:12', 1),
(5, '📅 Jadwal Posyandu Baru!', 'posyandu rock and roll - 28/04/2026 pukul 08:18 di Posyandu Kenanga di Ds. Bagorwetan 2', 'jadwal', '2026-04-25 08:13:56', 1),
(6, '📅 Jadwal Posyandu Diperbarui', 'posyandu rock and roll - 28/04/2026 pukul 10:20 di Posyandu Kenanga di Ds. Bagorwetan 2', 'jadwal', '2026-04-25 08:14:27', 1),
(7, '📅 Jadwal Dibatalkan', 'posyandu rock and roll - 28/04/2026 pukul 10:20:00 di Posyandu Kenanga di Ds. Bagorwetan 2', 'jadwal', '2026-04-25 08:15:03', 1),
(8, '💉 Jadwal Imunisasi Baru!', 'Imunisasi Polio - 29/04/2026 pukul 08:20 di Posyandu Teratai di Dsn. Ngronggo', 'imunisasi', '2026-04-25 08:16:02', 1),
(9, '💉 Jadwal Dibatalkan', 'Imunisasi DPT HB HIB - 29/04/2026 pukul 08:20:00 di Posyandu Teratai di Dsn. Ngronggo', 'imunisasi', '2026-04-25 08:16:39', 1),
(10, '📅 Jadwal Posyandu Baru!', 'posyandu khusus bapak bapak - 27/04/2026 pukul 08:20 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-04-26 09:24:20', 1),
(11, '📅 Jadwal Penimbangan Baru!', 'posyandu test - 11/05/2026 pukul 16:30 di Posyandu Flamboyan di Dsn. Jogolewon', 'penimbangan', '2026-05-11 09:55:40', 1),
(12, '📅 Jadwal Posyandu Diperbarui', 'posyandu test 123 - 11/05/2026 pukul 16:30 di Posyandu Flamboyan di Dsn. Jogolewon', 'jadwal', '2026-05-11 09:57:13', 1),
(13, '📅 Jadwal Dibatalkan', 'posyandu test 123 - 11/05/2026 telah dibatalkan', 'jadwal', '2026-05-11 10:15:47', 1),
(14, '📅 Jadwal Posyandu Diperbarui', 'posyandu balita ceria - 12/05/2026 pukul 09:30 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-05-11 10:16:28', 1),
(15, '📅 Jadwal Posyandu Diperbarui', 'posyandu balita ceria - 12/05/2026 pukul 09:40 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-05-11 10:24:57', 1),
(16, '📅 Jadwal Posyandu Diperbarui', 'posyandu balita ceria - 12/05/2026 pukul 10:40 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-05-11 10:29:06', 1),
(17, '⏰ Pengingat Jadwal Besok!', 'posyandu balita ceria - 12/05/2026 pukul 10:40 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-05-11 10:49:19', 1),
(18, '📅 Jadwal Penimbangan Baru!', 'posyandu rutinan - 13/05/2026 pukul 09:00 di Posyandu Sedap Malam di Ds. Bagorwetan 1', 'penimbangan', '2026-05-13 01:28:11', 1),
(19, '📅 Jadwal Penimbangan Baru!', 'posyandu - 14/05/2026 pukul 08:30 di Posyandu Kenanga di Ds. Bagorwetan 2', 'penimbangan', '2026-05-13 01:28:48', 1),
(20, '📅 Jadwal Penimbangan Baru!', 'posyandu bulan mei - 18/05/2026 pukul 08:00 di Posyandu Sedap Malam di Ds. Bagorwetan 1', 'penimbangan', '2026-05-14 11:22:35', 1),
(21, '📅 Jadwal Penimbangan Baru!', 'posyandu bulan mei - 19/05/2026 pukul 08:30 di Posyandu Kenanga di Ds. Bagorwetan 2', 'penimbangan', '2026-05-14 11:23:24', 1),
(22, '📅 Jadwal Posyandu Diperbarui', 'posyandu bulan mei - 20/05/2026 pukul 08:30 di Posyandu Kenanga di Ds. Bagorwetan 2', 'jadwal', '2026-05-14 11:25:16', 1),
(23, '📅 Jadwal Posyandu Diperbarui', 'posyandu bulan mei - 18/05/2026 pukul 08:30 di Posyandu Kenanga di Ds. Bagorwetan 2', 'jadwal', '2026-05-14 11:26:17', 1),
(24, '📅 Jadwal Dibatalkan', 'posyandu bulan mei - 18/05/2026 telah dibatalkan', 'jadwal', '2026-05-14 11:28:49', 1),
(25, '📅 Jadwal Posyandu Diperbarui', 'Imunisasi BCG - 15/05/2026 pukul 10:10 di Posyandu Sedap Malam di Ds. Bagorwetan 1', 'jadwal', '2026-05-14 11:32:47', 1),
(26, '📅 Jadwal Dibatalkan', 'Imunisasi DPT HB HIB - 28/04/2026 telah dibatalkan', 'jadwal', '2026-05-14 11:34:52', 1),
(27, '📅 Jadwal Dibatalkan', 'posyandu bulan mei - 18/05/2026 telah dibatalkan', 'jadwal', '2026-05-15 04:30:41', 1),
(28, '📅 Jadwal Penimbangan Baru!', 'test notifikasi pengingat - 15/05/2026 pukul 14:10 di Posyandu Kenanga di Ds. Bagorwetan 2', 'penimbangan', '2026-05-15 13:41:57', 1),
(29, '📅 Jadwal Posyandu Diperbarui', 'test notifikasi pengingat - 15/05/2026 pukul 14:20 di Posyandu Kenanga di Ds. Bagorwetan 2', 'jadwal', '2026-05-15 13:44:14', 1),
(30, '📅 Jadwal Dibatalkan', 'test notifikasi pengingat - 15/05/2026 telah dibatalkan', 'jadwal', '2026-05-15 13:44:37', 1),
(31, '📅 Jadwal Penimbangan Baru!', 'tes pengingat notifikasi - 15/05/2026 pukul 14:25 di Posyandu Anggrek di Dsn. Padasan', 'penimbangan', '2026-05-15 13:45:22', 1),
(32, '⏰ Jadwal Dimulai 30 Menit Lagi!', 'tes pengingat notifikasi - 15/05/2026 pukul 14:25 di Posyandu Anggrek di Dsn. Padasan', 'jadwal', '2026-05-15 13:55:24', 1),
(33, '📅 Jadwal Penimbangan Baru!', 'posyandu balita ceria tes notif - 15/05/2026 pukul 15:25 di Posyandu Kenanga di Ds. Bagorwetan 2', 'penimbangan', '2026-05-15 14:53:25', 1),
(34, '📅 Jadwal Posyandu Diperbarui', 'imunisasi campak - 15/05/2026 pukul 15:30 di Posyandu Anggrek di Dsn. Padasan', 'jadwal', '2026-05-15 14:55:03', 1),
(35, '📅 Jadwal Dibatalkan', 'imunisasi campak - 15/05/2026 telah dibatalkan', 'jadwal', '2026-05-15 14:55:45', 1),
(36, '📅 Jadwal Dibatalkan', 'posyandu balita ceria tes notif - 15/05/2026 telah dibatalkan', 'jadwal', '2026-05-15 14:55:47', 1),
(37, '📅 Jadwal Dibatalkan', 'posyandu - 14/05/2026 telah dibatalkan', 'jadwal', '2026-05-15 14:55:49', 1),
(38, '📅 Jadwal Dibatalkan', 'posyandu rutinan - 13/05/2026 telah dibatalkan', 'jadwal', '2026-05-15 14:55:53', 1),
(39, '📅 Jadwal Dibatalkan', 'posyandu balita ceria - 12/05/2026 telah dibatalkan', 'jadwal', '2026-05-15 14:55:55', 1),
(40, '📅 Jadwal Dibatalkan', 'posyandu khusus bapak bapak - 27/04/2026 telah dibatalkan', 'jadwal', '2026-05-15 14:55:57', 1),
(41, '📅 Jadwal Dibatalkan', 'posyandu khusus - 26/04/2026 telah dibatalkan', 'jadwal', '2026-05-15 14:56:00', 1),
(42, '📅 Jadwal Dibatalkan', 'posyandu rutinan - 04/12/2025 telah dibatalkan', 'jadwal', '2026-05-15 14:56:02', 1),
(43, '📅 Jadwal Dibatalkan', 'Pemeriksaan secara teliti - 10/12/2025 telah dibatalkan', 'jadwal', '2026-05-15 14:56:07', 1),
(44, '📅 Jadwal Penimbangan Baru!', 'posyandu rutinan bulanan - 15/05/2026 pukul 15:30 di Posyandu Anggrek di Dsn. Padasan', 'penimbangan', '2026-05-15 14:57:05', 1),
(45, '📅 Jadwal Penimbangan Baru!', 'sss - 15/05/2026 pukul 15:32 di Posyandu Kenanga di Ds. Bagorwetan 2', 'penimbangan', '2026-05-15 15:03:15', 1),
(46, '⏰ Jadwal Dimulai 30 Menit Lagi!', 'sss - 15/05/2026 pukul 15:32 di Posyandu Kenanga di Ds. Bagorwetan 2', 'jadwal', '2026-05-15 15:03:47', 1),
(47, '📅 Jadwal Penimbangan Baru!', 'Minum - 18/05/2026 pukul 09:30 di Posyandu Teratai di Dsn. Ngronggo', 'penimbangan', '2026-05-17 14:14:51', 1),
(48, '📅 Jadwal Posyandu Diperbarui', 'Minum - 18/05/2026 pukul 10:30 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-05-17 14:15:37', 1),
(49, '📅 Jadwal Dibatalkan', 'Minum - 18/05/2026 telah dibatalkan', 'jadwal', '2026-05-17 14:15:52', 1),
(50, '💉 Jadwal Imunisasi Baru!', 'Imunisasi DPT/HB/HiB - 19/05/2026 pukul 08:30 di Posyandu Kenanga di Ds. Bagorwetan 2', 'imunisasi', '2026-05-17 14:16:44', 1),
(51, '🧓 Jadwal Posyandu Lansia Baru!', 'lincah, teges, sregep - 18/05/2026 pukul 09:00 di Pos kamling', 'jadwal_lansia', '2026-05-17 14:26:13', 1),
(52, '🧓 Jadwal Posyandu Lansia Baru!', 'test notifikasi - 19/05/2026 pukul 09:00 di polije nganjuk', 'jadwal_lansia', '2026-05-18 08:21:02', 1),
(53, '❌ Jadwal Posyandu Lansia Dibatalkan', 'test notifikasi - 19/05/2026 pukul 09:00 di polije nganjuk', 'jadwal_lansia', '2026-05-19 01:10:27', 1),
(54, '🧓 Jadwal Posyandu Lansia Baru!', 'tes notifikasi mendatang - 19/05/2026 pukul 09:00 di begadung nganjuk', 'jadwal_lansia', '2026-05-19 01:12:29', 1),
(55, '🧓 Jadwal Posyandu Lansia Baru!', 'tes notifikasi mendatang - 20/05/2026 pukul 09:30 di polije nganjuk', 'jadwal_lansia', '2026-05-19 01:14:11', 1),
(56, '⏰ Pengingat Jadwal Besok!', 'tes notifikasi mendatang - 20/05/2026 pukul 09:30 di polije nganjuk', 'jadwal', '2026-05-19 01:14:33', 1),
(57, '⏰ Pengingat Jadwal Besok!', '[Lansia] tes notifikasi mendatang - 20/05/2026 pukul 09:30 di polije nganjuk', 'jadwal_lansia', '2026-05-19 01:41:02', 1),
(58, '🧓 Jadwal Posyandu Lansia Baru!', 'pengambilan obat - 27/05/2026 pukul 08:00 di posyandu begadung', 'jadwal_lansia', '2026-05-19 14:26:38', 1),
(59, '❌ Jadwal Posyandu Lansia Dibatalkan', 'Pemeriksaan Diabetes - 13/05/2026 pukul 08:00 di Posyandu bagor wetan', 'jadwal_lansia', '2026-05-19 14:42:17', 1),
(60, '❌ Jadwal Posyandu Lansia Dibatalkan', 'pemeriksaan bulanan - 15/05/2026 pukul 09:00 di posyandu kenanga', 'jadwal_lansia', '2026-05-19 14:42:22', 1),
(61, '❌ Jadwal Posyandu Lansia Dibatalkan', 'lincah, teges, sregep - 18/05/2026 pukul 09:00 di Pos kamling', 'jadwal_lansia', '2026-05-19 14:42:29', 1),
(62, '❌ Jadwal Posyandu Lansia Dibatalkan', 'tes notifikasi mendatang - 19/05/2026 pukul 09:00 di begadung nganjuk', 'jadwal_lansia', '2026-05-19 14:42:34', 1),
(63, '❌ Jadwal Posyandu Lansia Dibatalkan', 'tes notifikasi mendatang - 20/05/2026 pukul 09:30 di polije nganjuk', 'jadwal_lansia', '2026-05-19 14:42:40', 1),
(64, '❌ Jadwal Posyandu Lansia Dibatalkan', 'kunjungn lansia - 25/05/2026 pukul 08:00 di posyandu begadung', 'jadwal_lansia', '2026-05-19 14:42:46', 1),
(65, '❌ Jadwal Posyandu Lansia Dibatalkan', 'pengambilan obat - 27/05/2026 pukul 08:00 di posyandu begadung', 'jadwal_lansia', '2026-05-19 14:42:54', 1),
(66, '❌ Jadwal Posyandu Lansia Dibatalkan', 'Pemeriksaan Kesehatan Rutinan - 29/05/2026 pukul 08:30 di posyandu begadung', 'jadwal_lansia', '2026-05-19 14:43:01', 1),
(67, '🧓 Jadwal Posyandu Lansia Baru!', 'kunjungan lansia - 20/05/2026 pukul 09:00 di posyandu begadung', 'jadwal_lansia', '2026-05-19 14:44:28', 1),
(68, '🧓 Jadwal Posyandu Lansia Baru!', 'pengambilan obat - 25/05/2026 pukul 10:00 di posyandu begadung', 'jadwal_lansia', '2026-05-19 15:01:31', 1),
(69, '📅 Jadwal Penimbangan Baru!', 'posyandu balita ceria - 20/05/2026 pukul 12:00 di Posyandu Teratai di Dsn. Ngronggo', 'penimbangan', '2026-05-20 09:41:19', 1),
(70, '📅 Jadwal Penimbangan Baru!', 'posyandu test - 21/05/2026 pukul 08:00 di Posyandu Flamboyan di Dsn. Jogolewon', 'penimbangan', '2026-05-20 09:41:46', 1),
(71, '🧓 Jadwal Posyandu Lansia Baru!', 'tes sabok - 21/05/2026 pukul 00:00 di polije nganjuk', 'jadwal_lansia', '2026-05-21 22:16:29', 1),
(72, '🧓 Jadwal Posyandu Lansia Baru!', 'tes sabok - 21/05/2026 pukul 10:16 di ', 'jadwal_lansia', '2026-05-21 22:16:53', 1),
(73, '📝 Jadwal Posyandu Lansia Diperbarui', 'tes sabok - 21/05/2026 pukul 10:15 di ', 'jadwal_lansia', '2026-05-21 22:17:27', 1),
(74, '📅 Jadwal Penimbangan Baru!', 'tes warga - 21/05/2026 pukul 07:00 di Posyandu Sedap Malam di Ds. Bagorwetan 1', 'penimbangan', '2026-05-21 22:20:57', 1),
(75, '📅 Jadwal Penimbangan Baru!', 'test kesehatan - 25/05/2026 pukul 08:30 di Posyandu Teratai di Dsn. Ngronggo', 'penimbangan', '2026-05-22 03:08:09', 1),
(76, '🧓 Jadwal Posyandu Lansia Baru!', 'tes kesehatan lansia - 23/05/2026 pukul 08:00 di begadung nganjuk', 'jadwal_lansia', '2026-05-22 03:28:45', 1),
(77, '📅 Jadwal Dibatalkan', 'test kesehatan - 25/05/2026 telah dibatalkan', 'jadwal', '2026-05-22 05:47:28', 1),
(78, '📅 Jadwal Dibatalkan', 'posyandu test - 21/05/2026 telah dibatalkan', 'jadwal', '2026-05-22 05:47:31', 1),
(79, '📅 Jadwal Dibatalkan', 'tes warga - 21/05/2026 telah dibatalkan', 'jadwal', '2026-05-22 05:47:34', 1),
(80, '📅 Jadwal Dibatalkan', 'posyandu balita ceria - 20/05/2026 telah dibatalkan', 'jadwal', '2026-05-22 05:47:37', 1),
(81, '📅 Jadwal Dibatalkan', 'posyandu rutinan bulanan - 15/05/2026 telah dibatalkan', 'jadwal', '2026-05-22 05:47:39', 1),
(82, '📅 Jadwal Dibatalkan', 'sss - 15/05/2026 telah dibatalkan', 'jadwal', '2026-05-22 05:47:42', 1),
(83, '📅 Jadwal Penimbangan Baru!', 'posyandu balita ceria - 28/05/2026 pukul 08:30 di Posyandu Sedap Malam di Ds. Bagorwetan 1', 'penimbangan', '2026-05-22 06:45:10', 1),
(84, '🧓 Jadwal Posyandu Lansia Baru!', 'tes sabok - 26/05/2026 pukul 09:00 di begadung nganjuk', 'jadwal_lansia', '2026-05-22 06:46:18', 1),
(85, '❌ Jadwal Posyandu Lansia Dibatalkan', 'kunjungan lansia - 20/05/2026 pukul 09:00 di posyandu begadung', 'jadwal_lansia', '2026-05-22 06:46:41', 1),
(86, '📝 Jadwal Posyandu Lansia Diperbarui', 'tes sabok - 26/05/2026 pukul 09:00 di begadung', 'jadwal_lansia', '2026-05-22 06:48:11', 1),
(87, '📅 Jadwal Penimbangan Baru!', 'MBG - 27/05/2026 pukul 08:00 di Posyandu Sedap Malam di Ds. Bagorwetan 1', 'penimbangan', '2026-05-23 21:18:20', 0),
(88, '📅 Jadwal Posyandu Diperbarui', 'MBG - 27/05/2026 pukul 08:00 di Posyandu Anggrek di Dsn. Padasan', 'jadwal', '2026-05-23 21:18:33', 0),
(89, '💉 Jadwal Imunisasi Baru!', 'Imunisasi Polio - 29/05/2026 pukul 08:00 di Posyandu Kenanga di Ds. Bagorwetan 2', 'imunisasi', '2026-05-23 21:19:09', 0),
(90, '📅 Jadwal Posyandu Diperbarui', 'Imunisasi Polio - 29/05/2026 pukul 08:00 di Posyandu Teratai di Dsn. Ngronggo', 'jadwal', '2026-05-23 21:19:27', 0),
(91, '📅 Jadwal Dibatalkan', 'Imunisasi Polio - 29/05/2026 telah dibatalkan', 'jadwal', '2026-05-23 21:19:31', 0),
(92, '📅 Jadwal Dibatalkan', 'MBG - 27/05/2026 telah dibatalkan', 'jadwal', '2026-05-23 21:19:39', 0);

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(63, 'App\\Models\\User', 101, 'orangtua-mobile-token', '64c508e9e5ae86aef4625d1490eff09f5621fa71dea8c9c5db83b915bc07b406', '[\"*\"]', NULL, NULL, '2026-05-14 16:55:40', '2026-05-14 16:55:40'),
(135, 'App\\Models\\User', 109, 'orangtua-mobile-token', '67f042dec5b84c8df1eabafbe8b03b774179246f9f690c9c886a01db41e2c58d', '[\"*\"]', NULL, NULL, '2026-05-21 20:51:57', '2026-05-21 20:51:57'),
(154, 'App\\Models\\User', 117, 'orangtua-mobile-token', '529fcd9602a1da169eea8900c926fde541641fb4ae90b4558c3f069cb3104e26', '[\"*\"]', NULL, NULL, '2026-05-22 06:12:18', '2026-05-22 06:12:18'),
(176, 'App\\Models\\User', 96, 'mobile-token', '516d33ada7c3b9ff48a73649f1a03da3e1cefce44dbed285a55300b33ce79ca6', '[\"*\"]', '2026-05-23 21:54:12', NULL, '2026-05-23 21:54:07', '2026-05-23 21:54:12');

-- --------------------------------------------------------

--
-- Table structure for table `riwayat_pengukuran`
--

CREATE TABLE `riwayat_pengukuran` (
  `id` int(11) NOT NULL,
  `anak_id` int(11) NOT NULL,
  `tanggal_ukur` date NOT NULL,
  `umur_hari` int(11) NOT NULL COMMENT 'Umur dalam hari saat diukur',
  `umur_bulan` decimal(5,2) NOT NULL COMMENT 'Umur dalam bulan (WHO: 1 bulan = 30.4375 hari)',
  `bb_kg` decimal(5,2) NOT NULL COMMENT 'Berat badan dalam kilogram',
  `tb_pb_cm` decimal(5,2) NOT NULL COMMENT 'Tinggi/Panjang badan dalam cm (sudah dinormalisasi)',
  `lk_cm` decimal(5,2) DEFAULT NULL COMMENT 'Lingkar kepala dalam cm',
  `cara_ukur` enum('berdiri','berbaring') NOT NULL DEFAULT 'berdiri',
  `imt` decimal(5,2) DEFAULT NULL COMMENT 'Indeks Massa Tubuh (BMI)',
  `z_tbu` decimal(6,3) DEFAULT NULL COMMENT 'Z-Score Tinggi Badan menurut Umur (HAZ)',
  `z_bbu` decimal(6,3) DEFAULT NULL COMMENT 'Z-Score Berat Badan menurut Umur (WAZ)',
  `z_bbtb` decimal(6,3) DEFAULT NULL COMMENT 'Z-Score Berat Badan menurut Tinggi Badan (WHZ)',
  `z_imtu` decimal(6,3) DEFAULT NULL COMMENT 'Z-Score IMT menurut Umur (BAZ)',
  `kat_tbu` varchar(50) DEFAULT NULL COMMENT 'Kategori TB/U (Normal, Pendek, Sangat Pendek)',
  `kat_bbu` varchar(50) DEFAULT NULL COMMENT 'Kategori BB/U (Normal, Kurang, Sangat Kurang)',
  `kat_bbtb` varchar(50) DEFAULT NULL COMMENT 'Kategori BB/TB (Normal, Kurus, Gemuk, Obesitas)',
  `kat_imtu` varchar(50) DEFAULT NULL COMMENT 'Kategori IMT/U (Normal, Kurus, Gemuk, Obesitas)',
  `overall_8` varchar(50) NOT NULL COMMENT 'Status gizi overall: Stunting, Risiko Stunting, Gizi Kurang, Beresiko Gizi Kurang, Gizi Baik, Beresiko Gizi Lebih, Gizi Lebih, Obesitas',
  `overall_source` varchar(100) DEFAULT 'WHO Child Growth Standards 2006'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Riwayat Pengukuran Antropometri & Status Gizi WHO 2006';

--
-- Dumping data for table `riwayat_pengukuran`
--

INSERT INTO `riwayat_pengukuran` (`id`, `anak_id`, `tanggal_ukur`, `umur_hari`, `umur_bulan`, `bb_kg`, `tb_pb_cm`, `lk_cm`, `cara_ukur`, `imt`, `z_tbu`, `z_bbu`, `z_bbtb`, `z_imtu`, `kat_tbu`, `kat_bbu`, `kat_bbtb`, `kat_imtu`, `overall_8`, `overall_source`) VALUES
(4, 12, '2025-11-21', 81, 2.66, 4.00, 50.00, 34.50, 'berbaring', 16.00, -4.800, -2.620, 2.660, 2.660, 'Stunting', 'Gizi Kurang', 'Gizi Lebih', 'Gizi Lebih', 'Stunting', 'TB/U'),
(5, 12, '2025-11-21', 81, 2.66, 5.00, 58.00, 39.00, 'berbaring', 14.86, -0.790, -0.890, 1.170, 1.170, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'BB/TB|IMT/U'),
(6, 12, '2025-11-21', 81, 2.66, 3.00, 50.00, 34.50, 'berbaring', 12.00, -4.800, -4.810, -0.240, -0.240, 'Stunting', 'Gizi Kurang', 'Gizi Baik', 'Gizi Baik', 'Stunting', 'TB/U'),
(7, 12, '2025-11-21', 81, 2.66, 4.00, 56.00, 34.50, 'berbaring', 12.76, -1.790, -2.620, -0.390, -0.390, 'Risiko Stunting', 'Gizi Kurang', 'Gizi Baik', 'Gizi Baik', 'Risiko Stunting', 'TB/U'),
(8, 12, '2025-11-21', 81, 2.66, 6.00, 50.00, 34.50, 'berbaring', 24.00, -4.800, 0.540, 5.030, 5.030, 'Stunting', 'Normal', 'Obesitas', 'Obesitas', 'Stunting', 'TB/U'),
(9, 12, '2025-11-21', 81, 2.66, 4.00, 68.00, 34.50, 'berbaring', 8.65, 4.220, -2.620, -8.910, -8.910, 'Normal', 'Gizi Kurang', 'Gizi Baik', 'Gizi Baik', 'Gizi Kurang', 'BB/U'),
(10, 12, '2025-11-21', 81, 2.66, 5.00, 50.00, 34.50, 'berbaring', 20.00, -4.800, -0.890, 4.150, 4.150, 'Stunting', 'Normal', 'Obesitas', 'Obesitas', 'Stunting', 'TB/U'),
(11, 12, '2025-11-21', 81, 2.66, 5.00, 50.00, 34.50, 'berbaring', 20.00, -4.800, -0.890, 4.150, 4.150, 'Stunting', 'Normal', 'Obesitas', 'Obesitas', 'Stunting', 'TB/U'),
(12, 12, '2025-11-21', 81, 2.66, 4.00, 65.00, 34.50, 'berbaring', 9.47, 2.720, -2.620, -6.640, -6.640, 'Normal', 'Gizi Kurang', 'Gizi Baik', 'Gizi Baik', 'Gizi Kurang', 'BB/U'),
(13, 12, '2025-11-21', 81, 2.66, 5.00, 68.00, 35.00, 'berbaring', 10.81, 4.220, -0.890, -4.390, -4.390, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'BB/TB|IMT/U'),
(18, 66, '2025-11-23', 1008, 33.12, 16.00, 101.00, NULL, 'berdiri', 15.68, 2.070, 1.220, -0.390, -0.390, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'BB/TB|IMT/U'),
(19, 66, '2025-11-23', 1008, 33.12, 16.00, 101.00, 54.00, 'berdiri', 15.68, 2.070, 1.220, -0.390, -0.390, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'BB/TB|IMT/U'),
(23, 74, '2025-11-24', 1813, 59.56, 20.00, 100.00, 50.00, 'berdiri', 20.00, -1.930, 1.010, 2.420, 2.420, 'Risiko Stunting', 'Normal', 'Gizi Lebih', 'Gizi Lebih', 'Risiko Stunting', 'TB/U'),
(27, 74, '2025-11-24', 1448, 47.57, 20.00, 100.00, 50.00, 'berdiri', 20.00, -0.620, 1.760, 2.420, 2.420, 'Normal', 'Normal', 'Gizi Lebih', 'Gizi Lebih', 'Gizi Lebih', 'BB/TB|IMT/U'),
(43, 66, '2025-11-26', 1011, 33.22, 16.00, 60.00, NULL, 'berdiri', 44.44, -9.920, 1.210, 8.220, 8.220, 'Stunting', 'Normal', 'Obesitas', 'Obesitas', 'Stunting', 'TB/U'),
(60, 66, '2025-11-28', 1013, 33.28, 16.00, 78.00, 48.00, 'berdiri', 26.30, -4.670, 1.200, 4.860, 4.860, 'Stunting', 'Normal', 'Obesitas', 'Obesitas', 'Stunting', 'TB/U'),
(86, 74, '2025-12-01', 1455, 47.80, 20.00, 100.00, 50.00, 'berdiri', 20.00, -0.660, 1.740, 2.420, 2.420, 'Normal', 'Normal', 'Gizi Lebih', 'Gizi Lebih', 'Gizi Lebih', 'BB/TB|IMT/U'),
(103, 120, '2025-12-03', 631, 20.69, 12.00, 89.00, 45.00, 'berbaring', 15.15, 1.690, 0.850, 0.080, 0.080, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'WHO-2006'),
(104, 120, '2025-12-03', 631, 20.73, 15.00, 100.00, 40.00, 'berbaring', 15.00, 5.430, 2.550, 0.160, 0.160, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'BB/TB|IMT/U'),
(119, 132, '2025-12-04', 1399, 46.00, 20.00, 105.30, 45.00, 'berbaring', 18.04, 0.750, 1.870, 1.570, 1.570, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'WHO-2006'),
(122, 132, '2025-12-04', 1399, 45.96, 20.00, 105.30, 45.00, 'berdiri', 18.04, 0.940, 1.880, 1.450, 1.450, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'BB/TB|IMT/U'),
(123, 132, '2025-12-04', 1399, 45.96, 20.00, 105.30, 45.00, 'berdiri', 18.04, 0.940, 1.880, 1.450, 1.450, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'BB/TB|IMT/U'),
(124, 132, '2025-12-04', 1399, 45.96, 20.00, 105.30, 45.00, 'berdiri', 18.04, 0.940, 1.880, 1.450, 1.450, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'BB/TB|IMT/U'),
(126, 135, '2025-12-04', 1381, 45.39, 21.00, 108.00, 46.00, 'berdiri', 18.00, 1.710, 2.300, 1.530, 1.530, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'WHO-2006'),
(136, 120, '2025-12-03', 631, 20.73, 15.00, 100.00, 40.00, 'berbaring', 15.00, 5.430, 2.550, 0.160, 0.160, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'BB/TB|IMT/U'),
(137, 120, '2026-04-26', 775, 25.46, 13.00, 87.00, 45.00, 'berbaring', 17.18, -0.340, 0.780, 0.880, 0.880, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'BB/TB|IMT/U'),
(138, 120, '2026-04-26', 775, 25.46, 13.00, 86.30, 45.00, 'berbaring', 17.46, -0.560, 0.780, 1.060, 1.060, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'BB/TB|IMT/U'),
(139, 135, '2025-12-04', 1381, 45.37, 21.00, 108.00, 46.00, 'berdiri', 18.00, 1.710, 2.300, 1.530, 1.530, 'Normal', 'Normal', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'Beresiko Gizi Lebih', 'BB/TB|IMT/U'),
(140, 135, '2026-04-26', 1524, 50.07, 13.00, 87.00, 46.00, 'berdiri', 17.18, -4.090, -1.770, 0.240, 0.240, 'Stunting', 'Beresiko Gizi Kurang', 'Gizi Baik', 'Gizi Baik', 'Stunting', 'TB/U'),
(141, 135, '2026-04-26', 1524, 50.07, 13.00, 87.00, 46.00, 'berdiri', 17.18, -4.090, -1.770, 0.240, 0.240, 'Stunting', 'Beresiko Gizi Kurang', 'Gizi Baik', 'Gizi Baik', 'Stunting', 'TB/U'),
(152, 161, '2026-05-23', 507, 16.66, 8.00, 70.00, 40.30, 'berbaring', 16.33, -4.420, -2.580, -0.630, -0.630, 'Stunting', 'Gizi Kurang', 'Gizi Baik', 'Tidak Dapat Dihitung', 'Stunting', 'WHO-2006'),
(153, 162, '2026-05-23', 312, 10.25, 9.00, 75.00, 43.00, 'berbaring', 16.00, 1.090, 0.430, -0.340, -0.340, 'Normal', 'Normal', 'Gizi Baik', 'Tidak Dapat Dihitung', 'Gizi Baik', 'WHO-2006'),
(154, 163, '2026-05-23', 444, 14.59, 10.00, 75.00, 44.00, 'berbaring', 17.78, -1.080, 0.400, 0.930, 0.930, 'Risiko Stunting', 'Normal', 'Gizi Baik', 'Tidak Dapat Dihitung', 'Risiko Stunting', 'WHO-2006'),
(155, 164, '2026-05-23', 276, 9.07, 6.00, 50.00, 41.00, 'berbaring', 24.00, -10.130, -3.580, -2.470, -2.470, 'Stunting', 'Gizi Kurang', 'Gizi Baik', 'Gizi Baik', 'Stunting', 'WHO-2006'),
(156, 165, '2026-05-23', 275, 9.03, 10.00, 80.70, 43.00, 'berdiri', 15.36, 4.180, 1.070, -1.510, -1.510, 'Normal', 'Normal', 'Gizi Baik', 'Gizi Baik', 'Gizi Baik', 'WHO-2006');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `nama_lengkap` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `no_telp` varchar(15) DEFAULT NULL,
  `nik` varchar(16) DEFAULT NULL,
  `role` enum('admin','kader','orangtua','wali_lansia','orangtua_lansia') NOT NULL DEFAULT 'orangtua',
  `profile_image_url` varchar(255) DEFAULT NULL,
  `reset_otp_code` varchar(10) DEFAULT NULL COMMENT 'Kode OTP 6 digit untuk reset password',
  `reset_otp_expires_at` datetime DEFAULT NULL COMMENT 'Waktu kadaluwarsa OTP (biasanya 10 menit dari request)',
  `fcm_token` varchar(255) DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `nama_lengkap`, `email`, `no_telp`, `nik`, `role`, `profile_image_url`, `reset_otp_code`, `reset_otp_expires_at`, `fcm_token`, `email_verified_at`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 'poscarenganjuk@gmail.com', '082141645671', NULL, 'admin', NULL, '920983', '2026-05-19 13:25:17', NULL, NULL, NULL, NULL, '2026-05-21 15:32:35'),
(96, 'linda12345', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'LINDA AYUNDAAA', 'meizhadva@gmail.com', '089501220277', '3518131005050001', 'orangtua_lansia', 'https://poscare.pbltifnganjuk.com/uploads/profile_images/profile_96_1778498113.jpg', '966374', '2026-05-12 01:59:40', 'e1CRTbOPQ02Dhl52UpCgyp:APA91bHMH6rMP3DPv3E34kr4bfURn5AxFJN5aL3NpASks8dvdDUnCm86KBN3Z-TAhvTkxe_Tww2aEGZ2J_DuXS1zY-S-pWlwj1EHfAf05TYKItbeWKKkFas', NULL, NULL, NULL, '2026-05-23 21:54:08'),
(99, 'kader_poscare', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Kader Posyandu', 'kader@poscare.id', NULL, NULL, 'kader', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(106, 'elsaaaa', '$2y$10$CS.U9u7aZ5DGQ/oNQ/VNtu85cLkeHeeHa6RcUwlNg36QIZgBQqAE6', 'elsa safira delonge', 'elsasafira@gmail.com', '0861543152', '8126487654715547', 'orangtua', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-15 04:15:46', '2026-05-23 21:54:08'),
(107, 'kartikaaja', '$2y$10$zZK3zetc6MxKuOv0d553JejVFJHiOcH7j40LxO7dotpehHgafzXbe', 'Kartika Sari', 'kartikasari@gmail.com', '08546434614', '3518780778606155', 'wali_lansia', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-15 04:18:14', '2026-05-23 20:44:57'),
(112, 'bayu', '$2y$10$gLan7BLEoSnGfHIl0JkRn.uSOOrs62jb9eyt7IUIPetheMBvbUReK', 'Bayuu', 'bayuju@gmail.com', '08214568745', '3518345678765434', 'orangtua_lansia', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-21 21:57:52', '2026-05-22 06:38:01'),
(115, 'bubub', '$2y$10$w1qwh20oDu0lJxBdELrnWO3ZLNm2NtY1aMPW.fwq8z6IairOIqrkC', 'Supri', 'sayangmu@gmail.com', '0821564785', '3518131005050007', 'orangtua', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-22 05:50:09', '2026-05-22 05:57:35'),
(116, 'juky', '$2y$10$etiClnkdnqRALAgx6YeyAOMDOnS8ONAD.xMTEjZT0d5JydELaArLq', 'Suarez', 'juky@gmail.com', '082156777942', '3518131005080005', 'wali_lansia', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-22 05:57:25', '2026-05-22 06:18:14'),
(117, 'Bagongle', '$2y$10$lnkRMpkZmQfgbzvSoXeXW.PpTwLLLLzjrRhhNL1ETkcojOz1sVoyy', 'Bagong', 'Bagongku@gmail.com', '08215677548', '3518507000321459', 'orangtua', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-22 06:12:18', '2026-05-22 06:12:18'),
(118, 'bagong', '$2y$10$/ZBt.9sRQV4LPC5ACpTmq.gE9viqYjPv2TlLYjSF3qsqtAuxTBBNK', 'Bagong', 'bagongle@gmail.com', '08215678412', '3518136505800022', 'orangtua', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-22 06:17:53', '2026-05-22 06:22:30'),
(119, 'febrijr', '$2y$10$OTBTzE/ZJyl8oo0v6Gvu6OJLV3xUxDxqI.p7vtVyPu00NkEcMoRHy', 'Febri Amalia', 'febriamalia@gmail.com', '08547123444', '3514131005050007', 'wali_lansia', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-23 20:44:34', '2026-05-23 20:47:14'),
(120, 'safira123', '$2y$10$ZCs.ENaIKh/LTTga6PUn1eGeHnDe1U5zaC08DluJDR2NA4qBoN96C', 'Elsa Safira', 'elsaindo@gmail.com', '08576432165', '3518236505800004', 'orangtua', NULL, NULL, NULL, NULL, NULL, NULL, '2026-05-23 20:47:05', '2026-05-23 21:04:18');

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_anak_lengkap`
-- (See below for the actual view)
--
CREATE TABLE `v_anak_lengkap` (
`id` int(11)
,`nik_anak` varchar(16)
,`nama_anak` varchar(100)
,`tanggal_lahir` date
,`tempat_lahir` varchar(100)
,`jenis_kelamin` enum('L','P')
,`anak_ke` int(11)
,`alamat_domisili` text
,`nama_kk` varchar(100)
,`nama_ayah` varchar(100)
,`nama_ibu` varchar(100)
,`nik_ayah` varchar(16)
,`nik_ibu` varchar(16)
,`hp_kontak_ortu` varchar(15)
,`umur_bulan` bigint(21)
,`umur_tahun` decimal(21,0)
,`user_id` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `who_zscore_bbu`
--

CREATE TABLE `who_zscore_bbu` (
  `id` int(11) NOT NULL,
  `jenis_kelamin` enum('L','P') NOT NULL,
  `z_score` decimal(3,1) NOT NULL,
  `usia_bulan` int(11) NOT NULL,
  `berat_badan_kg` decimal(5,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `who_zscore_bbu`
--

INSERT INTO `who_zscore_bbu` (`id`, `jenis_kelamin`, `z_score`, `usia_bulan`, `berat_badan_kg`) VALUES
(1, 'L', -3.0, 0, 2.20),
(2, 'L', -2.0, 0, 2.50),
(3, 'L', 2.0, 0, 4.40),
(4, 'L', -3.0, 6, 5.70),
(5, 'L', -2.0, 6, 6.60),
(6, 'L', 2.0, 6, 9.20),
(7, 'L', -3.0, 12, 7.20),
(8, 'L', -2.0, 12, 8.30),
(9, 'L', 2.0, 12, 11.70),
(10, 'L', -3.0, 24, 9.00),
(11, 'L', -2.0, 24, 10.30),
(12, 'L', 2.0, 24, 14.90),
(13, 'L', -3.0, 36, 10.50),
(14, 'L', -2.0, 36, 12.00),
(15, 'L', 2.0, 36, 17.20),
(16, 'L', -3.0, 48, 11.70),
(17, 'L', -2.0, 48, 13.50),
(18, 'L', 2.0, 48, 19.50),
(19, 'L', -3.0, 60, 12.80),
(20, 'L', -2.0, 60, 14.80),
(21, 'L', 2.0, 60, 21.50),
(22, 'P', -3.0, 0, 2.10),
(23, 'P', -2.0, 0, 2.40),
(24, 'P', 2.0, 0, 4.20),
(25, 'P', -3.0, 6, 5.30),
(26, 'P', -2.0, 6, 6.10),
(27, 'P', 2.0, 6, 8.60),
(28, 'P', -3.0, 12, 6.70),
(29, 'P', -2.0, 12, 7.70),
(30, 'P', 2.0, 12, 10.90),
(31, 'P', -3.0, 24, 8.40),
(32, 'P', -2.0, 24, 9.60),
(33, 'P', 2.0, 24, 13.90),
(34, 'P', -3.0, 36, 9.80),
(35, 'P', -2.0, 36, 11.20),
(36, 'P', 2.0, 36, 16.10),
(37, 'P', -3.0, 48, 11.00),
(38, 'P', -2.0, 48, 12.50),
(39, 'P', 2.0, 48, 18.20),
(40, 'P', -3.0, 60, 12.00),
(41, 'P', -2.0, 60, 13.70),
(42, 'P', 2.0, 60, 20.10),
(43, 'L', 0.0, 0, 3.30),
(44, 'L', 0.0, 6, 7.90),
(45, 'L', 0.0, 12, 9.60),
(46, 'L', 0.0, 24, 12.20),
(47, 'L', 0.0, 36, 14.30),
(48, 'L', 0.0, 48, 16.30),
(49, 'L', 0.0, 60, 18.10),
(50, 'P', 0.0, 0, 3.20),
(51, 'P', 0.0, 6, 7.30),
(52, 'P', 0.0, 12, 8.90),
(53, 'P', 0.0, 24, 11.50),
(54, 'P', 0.0, 36, 13.40),
(55, 'P', 0.0, 48, 15.30),
(56, 'P', 0.0, 60, 17.10);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `anak`
--
ALTER TABLE `anak`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nik` (`nik_anak`),
  ADD KEY `idx_anak_nama` (`nama_anak`),
  ADD KEY `idx_anak_nik` (`nik_anak`),
  ADD KEY `idx_anak_tanggal_lahir` (`tanggal_lahir`),
  ADD KEY `fk_anak_user` (`user_id`),
  ADD KEY `idx_is_deleted` (`is_deleted`);

--
-- Indexes for table `edukasi_content`
--
ALTER TABLE `edukasi_content`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_edukasi_content_penulis` (`penulis_id`);

--
-- Indexes for table `edukasi_lansia`
--
ALTER TABLE `edukasi_lansia`
  ADD PRIMARY KEY (`id`),
  ADD KEY `edukasi_lansia_platform_index` (`platform`),
  ADD KEY `edukasi_lansia_kategori_index` (`kategori`),
  ADD KEY `edukasi_lansia_is_active_index` (`is_active`);

--
-- Indexes for table `imunisasi`
--
ALTER TABLE `imunisasi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `anak_id` (`anak_id`),
  ADD KEY `idx_tanggal` (`tanggal`),
  ADD KEY `fk_imunisasi_master` (`master_vaksin_id`);

--
-- Indexes for table `jadwal`
--
ALTER TABLE `jadwal`
  ADD PRIMARY KEY (`id`),
  ADD KEY `created_by` (`created_by`),
  ADD KEY `idx_tanggal` (`tanggal`),
  ADD KEY `idx_status` (`status`);

--
-- Indexes for table `kbm_reference`
--
ALTER TABLE `kbm_reference`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `idx_umur` (`umur_bulan`);

--
-- Indexes for table `kunjungan_lansia`
--
ALTER TABLE `kunjungan_lansia`
  ADD PRIMARY KEY (`id`),
  ADD KEY `kunjungan_lansia_lansia_id_index` (`lansia_id`),
  ADD KEY `kunjungan_lansia_tanggal_kunjungan_index` (`tanggal_kunjungan`),
  ADD KEY `kunjungan_lansia_lansia_id_tanggal_kunjungan_index` (`lansia_id`,`tanggal_kunjungan`);

--
-- Indexes for table `lansia`
--
ALTER TABLE `lansia`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `lansia_nik_lansia_unique` (`nik_lansia`),
  ADD KEY `lansia_nik_lansia_index` (`nik_lansia`),
  ADD KEY `lansia_nama_lengkap_index` (`nama_lengkap`),
  ADD KEY `lansia_is_deleted_index` (`is_deleted`),
  ADD KEY `lansia_status_kesehatan_index` (`status_kesehatan`),
  ADD KEY `lansia_user_id_index` (`user_id`);

--
-- Indexes for table `master_vaksin`
--
ALTER TABLE `master_vaksin`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nama_vaksin` (`nama_vaksin`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `notifikasi`
--
ALTER TABLE `notifikasi`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`);

--
-- Indexes for table `riwayat_pengukuran`
--
ALTER TABLE `riwayat_pengukuran`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_anak_id` (`anak_id`),
  ADD KEY `idx_tanggal_ukur` (`tanggal_ukur`),
  ADD KEY `idx_overall_8` (`overall_8`),
  ADD KEY `idx_anak_tanggal` (`anak_id`,`tanggal_ukur` DESC),
  ADD KEY `idx_status_kategori` (`overall_8`,`tanggal_ukur`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_username` (`username`),
  ADD KEY `idx_role` (`role`),
  ADD KEY `idx_email` (`email`);

--
-- Indexes for table `who_zscore_bbu`
--
ALTER TABLE `who_zscore_bbu`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `idx_standard_unique` (`jenis_kelamin`,`z_score`,`usia_bulan`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `anak`
--
ALTER TABLE `anak`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=167;

--
-- AUTO_INCREMENT for table `edukasi_content`
--
ALTER TABLE `edukasi_content`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=43;

--
-- AUTO_INCREMENT for table `edukasi_lansia`
--
ALTER TABLE `edukasi_lansia`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `imunisasi`
--
ALTER TABLE `imunisasi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=158;

--
-- AUTO_INCREMENT for table `jadwal`
--
ALTER TABLE `jadwal`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT for table `kbm_reference`
--
ALTER TABLE `kbm_reference`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=62;

--
-- AUTO_INCREMENT for table `kunjungan_lansia`
--
ALTER TABLE `kunjungan_lansia`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=149;

--
-- AUTO_INCREMENT for table `lansia`
--
ALTER TABLE `lansia`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT for table `master_vaksin`
--
ALTER TABLE `master_vaksin`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=33;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `notifikasi`
--
ALTER TABLE `notifikasi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=93;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=177;

--
-- AUTO_INCREMENT for table `riwayat_pengukuran`
--
ALTER TABLE `riwayat_pengukuran`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=160;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=121;

--
-- AUTO_INCREMENT for table `who_zscore_bbu`
--
ALTER TABLE `who_zscore_bbu`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=57;

-- --------------------------------------------------------

--
-- Structure for view `v_anak_lengkap`
--
DROP TABLE IF EXISTS `v_anak_lengkap`;

CREATE ALGORITHM=UNDEFINED DEFINER=`u137138991_poscare`@`127.0.0.1` SQL SECURITY DEFINER VIEW `v_anak_lengkap`  AS SELECT `a`.`id` AS `id`, `a`.`nik_anak` AS `nik_anak`, `a`.`nama_anak` AS `nama_anak`, `a`.`tanggal_lahir` AS `tanggal_lahir`, `a`.`tempat_lahir` AS `tempat_lahir`, `a`.`jenis_kelamin` AS `jenis_kelamin`, `a`.`anak_ke` AS `anak_ke`, `a`.`alamat_domisili` AS `alamat_domisili`, `a`.`nama_kk` AS `nama_kk`, `a`.`nama_ayah` AS `nama_ayah`, `a`.`nama_ibu` AS `nama_ibu`, `a`.`nik_ayah` AS `nik_ayah`, `a`.`nik_ibu` AS `nik_ibu`, `a`.`hp_kontak_ortu` AS `hp_kontak_ortu`, timestampdiff(MONTH,`a`.`tanggal_lahir`,curdate()) AS `umur_bulan`, floor(timestampdiff(MONTH,`a`.`tanggal_lahir`,curdate()) / 12) AS `umur_tahun`, `a`.`user_id` AS `user_id` FROM `anak` AS `a` ;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `anak`
--
ALTER TABLE `anak`
  ADD CONSTRAINT `fk_anak_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `edukasi_content`
--
ALTER TABLE `edukasi_content`
  ADD CONSTRAINT `fk_edukasi_content_penulis` FOREIGN KEY (`penulis_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `imunisasi`
--
ALTER TABLE `imunisasi`
  ADD CONSTRAINT `fk_imunisasi_anak` FOREIGN KEY (`anak_id`) REFERENCES `anak` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_imunisasi_master_final` FOREIGN KEY (`master_vaksin_id`) REFERENCES `master_vaksin` (`id`);

--
-- Constraints for table `jadwal`
--
ALTER TABLE `jadwal`
  ADD CONSTRAINT `fk_jadwal_created_by_final` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `kunjungan_lansia`
--
ALTER TABLE `kunjungan_lansia`
  ADD CONSTRAINT `kunjungan_lansia_lansia_id_foreign` FOREIGN KEY (`lansia_id`) REFERENCES `lansia` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `riwayat_pengukuran`
--
ALTER TABLE `riwayat_pengukuran`
  ADD CONSTRAINT `fk_riwayat_pengukuran_anak` FOREIGN KEY (`anak_id`) REFERENCES `anak` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
