-- Run this once in phpMyAdmin (or your DB tool) against your CMSP database.
-- Adds fields so proof-of-payment submissions carry transaction ID, sender name,
-- and sender phone number alongside the uploaded file.

ALTER TABLE payments
    ADD COLUMN transaction_id VARCHAR(100) NULL AFTER proof_image,
    ADD COLUMN sender_name    VARCHAR(150) NULL AFTER transaction_id,
    ADD COLUMN sender_phone   VARCHAR(30)  NULL AFTER sender_name;
