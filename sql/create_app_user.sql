-- VNTraffic - Copyright (c) 2026 OmniChannel Holdings LLC.
-- SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
-- NONCOMMERCIAL RESEARCH USE ONLY. Commercial use requires prior written consent from
-- OmniChannel Holdings LLC - Hung Duong N. - Phone/Zalo/WhatsApp: +84943993168
--
-- Khuyên dùng khi triển khai: cho ứng dụng một tài khoản riêng thay vì root.
-- Đổi mật khẩu bên dưới rồi chạy bằng tài khoản quản trị: mysql -u root -p < sql/create_app_user.sql
CREATE DATABASE IF NOT EXISTS vntraffic CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'vntraffic_app'@'localhost' IDENTIFIED BY 'CHANGE-THIS-PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE ON vntraffic.* TO 'vntraffic_app'@'localhost';
