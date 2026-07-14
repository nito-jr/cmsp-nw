-- ============================================================
-- CMSP-NW Database Schema
-- Full schema including all updates: school, platform_charge,
-- and payment transaction-tracking fields (transaction_id,
-- sender_name, sender_phone).
--
-- Safe to use for a FRESH database setup. If you already have
-- data and just need the new payments columns, use
-- migration_add_transaction_fields.sql instead — do not run
-- this file against an existing database, it will fail on
-- CREATE TABLE since the tables already exist.
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------
-- Table: users
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
    `id`                 INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `name`               VARCHAR(150)  NOT NULL,
    `email`              VARCHAR(150)  NOT NULL,
    `phone`              VARCHAR(30)   DEFAULT NULL,
    `address`            VARCHAR(255)  DEFAULT NULL,
    `password`           VARCHAR(255)  NOT NULL,
    `profession`         VARCHAR(100)  DEFAULT 'Other',
    `school`             VARCHAR(150)  DEFAULT NULL,
    `year_graduation`    INT           DEFAULT NULL,
    `status`             ENUM('pending','approved') NOT NULL DEFAULT 'pending',
    `license_number`     VARCHAR(50)   DEFAULT NULL,
    `year_registration`  INT           DEFAULT NULL,
    `balance_due`        DECIMAL(12,2) NOT NULL DEFAULT 0,
    `platform_charge`    DECIMAL(12,2) NOT NULL DEFAULT 3000,
    `role`               ENUM('admin','operator','member') NOT NULL DEFAULT 'member',
    `photo`              VARCHAR(255)  DEFAULT 'default.jpg',
    `created_at`         TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY `uq_users_email` (`email`),
    KEY `idx_users_role` (`role`),
    KEY `idx_users_status` (`status`),
    KEY `idx_users_profession` (`profession`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Table: payments
-- Includes transaction_id / sender_name / sender_phone so both
-- manual proof uploads and direct MeSomb Mobile Money payments
-- carry reconciliation details.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `payments` (
    `id`              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `user_id`         INT UNSIGNED  NOT NULL,
    `amount`          DECIMAL(12,2) NOT NULL,
    `payment_type`    ENUM('application','dues','platform_charge') NOT NULL DEFAULT 'dues',
    `status`          ENUM('pending','approved','rejected') NOT NULL DEFAULT 'pending',
    `proof_image`     VARCHAR(255)  DEFAULT NULL,
    `transaction_id`  VARCHAR(100)  DEFAULT NULL,
    `sender_name`     VARCHAR(150)  DEFAULT NULL,
    `sender_phone`    VARCHAR(30)   DEFAULT NULL,
    `created_at`      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY `idx_payments_user_id` (`user_id`),
    KEY `idx_payments_status` (`status`),
    KEY `idx_payments_type` (`payment_type`),
    CONSTRAINT `fk_payments_user`
        FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- Initial admin/operator accounts:
-- Do NOT insert them here — password hashes need PHP's
-- password_hash(), which this static SQL can't reproduce
-- reliably. Instead, after creating these tables, visit
-- php/setup.php once in your browser to seed:
--   Admin:    admin@cmsp.com    / counciladmin
--   Operator: operator@cmsp.com / counciladmin
-- Then delete setup.php from the server as it warns you to.
-- ------------------------------------------------------------
