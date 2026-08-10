-- =========================================================
-- DATABASE WEBSITE UMKM
-- ERD: Direktori & Katalog UMKM
-- Target: MySQL 8.0+
-- =========================================================

CREATE DATABASE IF NOT EXISTS `db_umkm`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `db_umkm`;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `wa_click_logs`;
DROP TABLE IF EXISTS `aktivitas_log`;
DROP TABLE IF EXISTS `produk_foto`;
DROP TABLE IF EXISTS `marketplace_penjual`;
DROP TABLE IF EXISTS `galeri_umkm`;
DROP TABLE IF EXISTS `produk`;
DROP TABLE IF EXISTS `kategori`;
DROP TABLE IF EXISTS `umkm`;
DROP TABLE IF EXISTS `distrik`;
DROP TABLE IF EXISTS `pengumuman`;
DROP TABLE IF EXISTS `kontak`;
DROP TABLE IF EXISTS `tentang_kami`;
DROP TABLE IF EXISTS `users`;

SET FOREIGN_KEY_CHECKS = 1;

-- =========================================================
-- 1. USERS
-- =========================================================
CREATE TABLE `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `role` ENUM('admin','penjual') NOT NULL DEFAULT 'penjual',
  `status` ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `remember_token` VARCHAR(100) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 2. DISTRIK
-- =========================================================
CREATE TABLE `distrik` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_distrik` VARCHAR(100) NOT NULL,
  `alamat` TEXT DEFAULT NULL,
  `deskripsi` TEXT DEFAULT NULL,
  `foto` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_distrik_nama` (`nama_distrik`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 3. UMKM
-- =========================================================
CREATE TABLE `umkm` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `distrik_id` BIGINT UNSIGNED NOT NULL,
  `nama_umkm` VARCHAR(150) NOT NULL,
  `nama_pemilik` VARCHAR(100) NOT NULL,
  `deskripsi` TEXT DEFAULT NULL,
  `alamat` TEXT DEFAULT NULL,
  `maps_link` TEXT DEFAULT NULL,
  `latitude` DECIMAL(10,8) DEFAULT NULL,
  `longitude` DECIMAL(11,8) DEFAULT NULL,
  `no_whatsapp` VARCHAR(20) DEFAULT NULL,
  `logo` VARCHAR(255) DEFAULT NULL,
  `banner` VARCHAR(255) DEFAULT NULL,
  `status_verifikasi` ENUM('pending','disetujui','ditolak') NOT NULL DEFAULT 'pending',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_umkm_user_id` (`user_id`),
  KEY `idx_umkm_distrik_id` (`distrik_id`),
  CONSTRAINT `fk_umkm_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_umkm_distrik`
    FOREIGN KEY (`distrik_id`) REFERENCES `distrik` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 4. KATEGORI
-- =========================================================
CREATE TABLE `kategori` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_kategori` VARCHAR(100) NOT NULL,
  `icon` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_kategori_nama` (`nama_kategori`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 5. PRODUK
-- =========================================================
CREATE TABLE `produk` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `umkm_id` BIGINT UNSIGNED NOT NULL,
  `kategori_id` BIGINT UNSIGNED NOT NULL,
  `nama_produk` VARCHAR(150) NOT NULL,
  `deskripsi` TEXT DEFAULT NULL,
  `harga` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `stok` INT NOT NULL DEFAULT 0,
  `berat` DECIMAL(8,2) DEFAULT NULL,
  `satuan` VARCHAR(20) DEFAULT NULL,
  `foto_utama` VARCHAR(255) DEFAULT NULL,
  `status` ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_produk_umkm_id` (`umkm_id`),
  KEY `idx_produk_kategori_id` (`kategori_id`),
  CONSTRAINT `fk_produk_umkm`
    FOREIGN KEY (`umkm_id`) REFERENCES `umkm` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_produk_kategori`
    FOREIGN KEY (`kategori_id`) REFERENCES `kategori` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `chk_produk_harga` CHECK (`harga` >= 0),
  CONSTRAINT `chk_produk_stok` CHECK (`stok` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 6. PRODUK FOTO
-- =========================================================
CREATE TABLE `produk_foto` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `produk_id` BIGINT UNSIGNED NOT NULL,
  `foto` VARCHAR(255) NOT NULL,
  `urutan` INT NOT NULL DEFAULT 0,
  `caption` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_produk_foto_produk_id` (`produk_id`),
  CONSTRAINT `fk_produk_foto_produk`
    FOREIGN KEY (`produk_id`) REFERENCES `produk` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 7. GALERI UMKM
-- =========================================================
CREATE TABLE `galeri_umkm` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `umkm_id` BIGINT UNSIGNED NOT NULL,
  `foto` VARCHAR(255) NOT NULL,
  `keterangan` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_galeri_umkm_umkm_id` (`umkm_id`),
  CONSTRAINT `fk_galeri_umkm_umkm`
    FOREIGN KEY (`umkm_id`) REFERENCES `umkm` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 8. MARKETPLACE PENJUAL
-- =========================================================
CREATE TABLE `marketplace_penjual` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `umkm_id` BIGINT UNSIGNED NOT NULL,
  `platform` ENUM('shopee','tokopedia','tiktok','whatsapp','lainnya') NOT NULL,
  `nama_toko` VARCHAR(150) DEFAULT NULL,
  `username` VARCHAR(150) DEFAULT NULL,
  `url` TEXT NOT NULL,
  `status` ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_marketplace_umkm_id` (`umkm_id`),
  UNIQUE KEY `uk_marketplace_umkm_platform` (`umkm_id`, `platform`),
  CONSTRAINT `fk_marketplace_umkm`
    FOREIGN KEY (`umkm_id`) REFERENCES `umkm` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 9. AKTIVITAS LOG
-- =========================================================
CREATE TABLE `aktivitas_log` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `aktivitas` VARCHAR(255) NOT NULL,
  `ip_address` VARCHAR(50) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_aktivitas_log_user_id` (`user_id`),
  CONSTRAINT `fk_aktivitas_log_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 10. WA CLICK LOGS
-- =========================================================
CREATE TABLE `wa_click_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `produk_id` BIGINT UNSIGNED DEFAULT NULL,
  `umkm_id` BIGINT UNSIGNED NOT NULL,
  `ip_address` VARCHAR(50) DEFAULT NULL,
  `browser` VARCHAR(100) DEFAULT NULL,
  `clicked_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_wa_click_produk_id` (`produk_id`),
  KEY `idx_wa_click_umkm_id` (`umkm_id`),
  KEY `idx_wa_click_created_at` (`created_at`),
  CONSTRAINT `fk_wa_click_produk`
    FOREIGN KEY (`produk_id`) REFERENCES `produk` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_wa_click_umkm`
    FOREIGN KEY (`umkm_id`) REFERENCES `umkm` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 11. PENGUMUMAN
-- =========================================================
CREATE TABLE `pengumuman` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `judul` VARCHAR(150) NOT NULL,
  `isi` TEXT NOT NULL,
  `gambar` VARCHAR(255) DEFAULT NULL,
  `status` ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `slug` VARCHAR(150) DEFAULT NULL,
  `published_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_pengumuman_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 12. KONTAK
-- =========================================================
CREATE TABLE `kontak` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `alamat` TEXT DEFAULT NULL,
  `email` VARCHAR(100) DEFAULT NULL,
  `telepon` VARCHAR(20) DEFAULT NULL,
  `facebook` VARCHAR(255) DEFAULT NULL,
  `instagram` VARCHAR(255) DEFAULT NULL,
  `youtube` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- 13. TENTANG KAMI
-- =========================================================
CREATE TABLE `tentang_kami` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `judul` VARCHAR(150) NOT NULL,
  `isi` LONGTEXT NOT NULL,
  `gambar` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =========================================================
-- DATA AWAL (OPSIONAL)
-- =========================================================

INSERT INTO `kategori` (`nama_kategori`, `icon`) VALUES
('Makanan & Minuman', 'food'),
('Fashion', 'shirt'),
('Kerajinan', 'craft'),
('Jasa', 'service');

-- =========================================================
-- SELESAI
-- =========================================================
