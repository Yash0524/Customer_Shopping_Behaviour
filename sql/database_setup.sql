-- Run in MySQL 8 with a setup account before enabling the notebook load.
CREATE DATABASE IF NOT EXISTS customer_shopping CHARACTER SET utf8mb4;
USE customer_shopping;

CREATE TABLE IF NOT EXISTS customer (
    customer_id INT PRIMARY KEY,
    age INT NOT NULL,
    gender VARCHAR(32) NOT NULL,
    item_purchased VARCHAR(64) NOT NULL,
    category VARCHAR(64) NOT NULL,
    purchase_amount INT NOT NULL,
    location VARCHAR(64) NOT NULL,
    size VARCHAR(16) NOT NULL,
    color VARCHAR(32) NOT NULL,
    season VARCHAR(16) NOT NULL,
    review_rating DECIMAL(4,2) NOT NULL,
    subscription_status VARCHAR(3) NOT NULL,
    shipping_type VARCHAR(32) NOT NULL,
    discount_applied VARCHAR(3) NOT NULL,
    previous_purchases INT NOT NULL,
    payment_method VARCHAR(32) NOT NULL,
    frequency_of_purchases VARCHAR(32) NOT NULL,
    age_group VARCHAR(16) NOT NULL,
    purchase_frequency_days INT NOT NULL,
    customer_segment VARCHAR(16) NOT NULL,
    CHECK (review_rating BETWEEN 1 AND 5),
    CHECK (purchase_amount >= 0 AND previous_purchases >= 0)
) ENGINE=InnoDB;
