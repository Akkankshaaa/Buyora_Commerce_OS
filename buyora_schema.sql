-- Buyora e-commerce database schema
-- Target: MySQL 8.4 LTS (InnoDB, utf8mb4). Review and test before production use.
-- Run against a local development instance, not a production server.

CREATE DATABASE IF NOT EXISTS buyora
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE buyora;

-- Identity and access control
CREATE TABLE IF NOT EXISTS users (
  user_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  email VARCHAR(254) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NULL,
  account_status VARCHAR(20) NOT NULL DEFAULT 'active',
  email_verified_at DATETIME(6) NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (user_id),
  UNIQUE KEY uq_users_email (email),
  KEY idx_users_status_created (account_status, created_at),
  CONSTRAINT chk_users_status CHECK (account_status IN ('active','locked','pending','closed'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS roles (
  role_id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_code VARCHAR(40) NOT NULL,
  description VARCHAR(200) NULL,
  PRIMARY KEY (role_id),
  UNIQUE KEY uq_roles_code (role_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_roles (
  user_id BIGINT UNSIGNED NOT NULL,
  role_id SMALLINT UNSIGNED NOT NULL,
  granted_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (user_id, role_id),
  KEY idx_user_roles_role (role_id, user_id),
  CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_addresses (
  address_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  label VARCHAR(40) NULL,
  recipient_name VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NULL,
  address_line1 VARCHAR(200) NOT NULL,
  address_line2 VARCHAR(200) NULL,
  city VARCHAR(100) NOT NULL,
  state_region VARCHAR(100) NULL,
  postal_code VARCHAR(20) NOT NULL,
  country_code CHAR(2) NOT NULL,
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (address_id),
  KEY idx_addresses_user_default (user_id, is_default, address_id),
  CONSTRAINT fk_addresses_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_sessions (
  session_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) NOT NULL,
  expires_at DATETIME(6) NOT NULL,
  revoked_at DATETIME(6) NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  device_label VARCHAR(160) NULL,
  PRIMARY KEY (session_id),
  UNIQUE KEY uq_sessions_token_hash (token_hash),
  KEY idx_sessions_user_expiry (user_id, expires_at),
  CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Catalog
CREATE TABLE IF NOT EXISTS categories (
  category_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_category_id BIGINT UNSIGNED NULL,
  name VARCHAR(120) NOT NULL,
  slug VARCHAR(160) NOT NULL,
  description TEXT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (category_id),
  UNIQUE KEY uq_categories_slug (slug),
  KEY idx_categories_parent_active (parent_category_id, is_active),
  CONSTRAINT fk_categories_parent FOREIGN KEY (parent_category_id) REFERENCES categories(category_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS brands (
  brand_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(120) NOT NULL,
  slug VARCHAR(160) NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (brand_id),
  UNIQUE KEY uq_brands_name (name),
  UNIQUE KEY uq_brands_slug (slug)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS products (
  product_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  category_id BIGINT UNSIGNED NOT NULL,
  brand_id BIGINT UNSIGNED NULL,
  name VARCHAR(220) NOT NULL,
  slug VARCHAR(240) NOT NULL,
  description TEXT NULL,
  product_status VARCHAR(20) NOT NULL DEFAULT 'draft',
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (product_id),
  UNIQUE KEY uq_products_slug (slug),
  KEY idx_products_category_status_date (category_id, product_status, created_at),
  KEY idx_products_brand_status (brand_id, product_status),
  FULLTEXT KEY ft_products_text (name, description),
  CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT,
  CONSTRAINT fk_products_brand FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE SET NULL,
  CONSTRAINT chk_products_status CHECK (product_status IN ('draft','active','archived'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS product_variants (
  variant_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  product_id BIGINT UNSIGNED NOT NULL,
  sku VARCHAR(80) NOT NULL,
  variant_name VARCHAR(160) NULL,
  attributes_json JSON NULL,
  price DECIMAL(12,2) NOT NULL,
  compare_at_price DECIMAL(12,2) NULL,
  weight_grams INT UNSIGNED NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (variant_id),
  UNIQUE KEY uq_variants_sku (sku),
  KEY idx_variants_product_active (product_id, is_active),
  CONSTRAINT fk_variants_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
  CONSTRAINT chk_variants_price CHECK (price >= 0),
  CONSTRAINT chk_variants_compare_price CHECK (compare_at_price IS NULL OR compare_at_price >= price)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS product_images (
  image_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  product_id BIGINT UNSIGNED NOT NULL,
  image_url VARCHAR(2048) NOT NULL,
  alt_text VARCHAR(240) NULL,
  sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (image_id),
  KEY idx_product_images_order (product_id, sort_order, image_id),
  CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Warehousing and stock
CREATE TABLE IF NOT EXISTS warehouses (
  warehouse_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  warehouse_code VARCHAR(40) NOT NULL,
  name VARCHAR(120) NOT NULL,
  city VARCHAR(100) NOT NULL,
  country_code CHAR(2) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (warehouse_id),
  UNIQUE KEY uq_warehouses_code (warehouse_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory (
  warehouse_id BIGINT UNSIGNED NOT NULL,
  variant_id BIGINT UNSIGNED NOT NULL,
  quantity_on_hand INT UNSIGNED NOT NULL DEFAULT 0,
  quantity_reserved INT UNSIGNED NOT NULL DEFAULT 0,
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (warehouse_id, variant_id),
  KEY idx_inventory_variant (variant_id, warehouse_id),
  CONSTRAINT fk_inventory_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id) ON DELETE RESTRICT,
  CONSTRAINT fk_inventory_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE RESTRICT,
  CONSTRAINT chk_inventory_reserved CHECK (quantity_reserved <= quantity_on_hand)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory_movements (
  movement_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  warehouse_id BIGINT UNSIGNED NOT NULL,
  variant_id BIGINT UNSIGNED NOT NULL,
  movement_type VARCHAR(24) NOT NULL,
  quantity_bucket VARCHAR(16) NOT NULL DEFAULT 'on_hand',
  quantity_change INT NOT NULL,
  reference_type VARCHAR(40) NULL,
  reference_id VARCHAR(80) NULL,
  reason VARCHAR(240) NULL,
  created_by_user_id BIGINT UNSIGNED NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (movement_id),
  KEY idx_movements_variant_date (variant_id, created_at),
  KEY idx_movements_reference (reference_type, reference_id),
  CONSTRAINT fk_movements_inventory FOREIGN KEY (warehouse_id, variant_id) REFERENCES inventory(warehouse_id, variant_id) ON DELETE RESTRICT,
  CONSTRAINT fk_movements_user FOREIGN KEY (created_by_user_id) REFERENCES users(user_id) ON DELETE SET NULL,
  CONSTRAINT chk_movements_type CHECK (movement_type IN ('receipt','reserve','release','ship','return','adjustment','damage')),
  CONSTRAINT chk_movements_bucket CHECK (quantity_bucket IN ('on_hand','reserved')),
  CONSTRAINT chk_movements_nonzero CHECK (quantity_change <> 0)
) ENGINE=InnoDB;

-- Shopping state
CREATE TABLE IF NOT EXISTS carts (
  cart_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NULL,
  guest_token_hash CHAR(64) NULL,
  cart_status VARCHAR(20) NOT NULL DEFAULT 'active',
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (cart_id),
  UNIQUE KEY uq_carts_guest_hash (guest_token_hash),
  KEY idx_carts_user_status (user_id, cart_status, updated_at),
  CONSTRAINT fk_carts_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
  CONSTRAINT chk_carts_owner CHECK (user_id IS NOT NULL OR guest_token_hash IS NOT NULL),
  CONSTRAINT chk_carts_status CHECK (cart_status IN ('active','converted','abandoned'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cart_items (
  cart_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  cart_id BIGINT UNSIGNED NOT NULL,
  variant_id BIGINT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  added_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (cart_item_id),
  UNIQUE KEY uq_cart_items_variant (cart_id, variant_id),
  KEY idx_cart_items_variant (variant_id),
  CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES carts(cart_id) ON DELETE CASCADE,
  CONSTRAINT fk_cart_items_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE RESTRICT,
  CONSTRAINT chk_cart_items_qty CHECK (quantity > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS wishlists (
  wishlist_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(100) NOT NULL DEFAULT 'My wishlist',
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (wishlist_id),
  UNIQUE KEY uq_wishlists_user (user_id),
  CONSTRAINT fk_wishlists_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS wishlist_items (
  wishlist_id BIGINT UNSIGNED NOT NULL,
  variant_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (wishlist_id, variant_id),
  KEY idx_wishlist_items_variant (variant_id),
  CONSTRAINT fk_wishlist_items_wishlist FOREIGN KEY (wishlist_id) REFERENCES wishlists(wishlist_id) ON DELETE CASCADE,
  CONSTRAINT fk_wishlist_items_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Promotions and orders
CREATE TABLE IF NOT EXISTS coupons (
  coupon_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(60) NOT NULL,
  discount_type VARCHAR(16) NOT NULL,
  discount_value DECIMAL(12,2) NOT NULL,
  minimum_order_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  maximum_discount_amount DECIMAL(12,2) NULL,
  valid_from DATETIME(6) NOT NULL,
  valid_until DATETIME(6) NOT NULL,
  max_redemptions INT UNSIGNED NULL,
  per_user_limit INT UNSIGNED NOT NULL DEFAULT 1,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (coupon_id),
  UNIQUE KEY uq_coupons_code (code),
  KEY idx_coupons_active_window (is_active, valid_from, valid_until),
  CONSTRAINT chk_coupons_type CHECK (discount_type IN ('percent','fixed')),
  CONSTRAINT chk_coupons_value CHECK (discount_value > 0),
  CONSTRAINT chk_coupons_minimum CHECK (minimum_order_amount >= 0),
  CONSTRAINT chk_coupons_maximum CHECK (maximum_discount_amount IS NULL OR maximum_discount_amount >= 0),
  CONSTRAINT chk_coupons_percent CHECK (discount_type <> 'percent' OR discount_value <= 100),
  CONSTRAINT chk_coupons_window CHECK (valid_until > valid_from),
  CONSTRAINT chk_coupons_user_limit CHECK (per_user_limit > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS orders (
  order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_number VARCHAR(40) NOT NULL,
  user_id BIGINT UNSIGNED NULL,
  coupon_id BIGINT UNSIGNED NULL,
  customer_email_snapshot VARCHAR(254) NOT NULL,
  order_status VARCHAR(24) NOT NULL DEFAULT 'pending_payment',
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  subtotal_amount DECIMAL(12,2) NOT NULL,
  discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  shipping_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  grand_total DECIMAL(12,2) NOT NULL,
  placed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  row_version INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (order_id),
  UNIQUE KEY uq_orders_number (order_number),
  KEY idx_orders_user_placed (user_id, placed_at),
  KEY idx_orders_status_placed (order_status, placed_at),
  KEY idx_orders_coupon (coupon_id),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
  CONSTRAINT fk_orders_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(coupon_id) ON DELETE SET NULL,
  CONSTRAINT chk_orders_status CHECK (order_status IN ('pending_payment','paid','processing','packed','shipped','delivered','cancelled','partially_refunded','refunded','payment_failed')),
  CONSTRAINT chk_orders_amounts CHECK (subtotal_amount >= 0 AND discount_amount >= 0 AND shipping_amount >= 0 AND tax_amount >= 0 AND grand_total >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_items (
  order_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  variant_id BIGINT UNSIGNED NULL,
  sku_snapshot VARCHAR(80) NOT NULL,
  product_name_snapshot VARCHAR(220) NOT NULL,
  variant_name_snapshot VARCHAR(160) NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  line_total DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (order_item_id),
  KEY idx_order_items_order (order_id, order_item_id),
  KEY idx_order_items_variant (variant_id),
  CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
  CONSTRAINT fk_order_items_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE SET NULL,
  CONSTRAINT chk_order_items_quantity CHECK (quantity > 0),
  CONSTRAINT chk_order_items_amounts CHECK (unit_price >= 0 AND discount_amount >= 0 AND tax_amount >= 0 AND line_total >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_addresses (
  order_address_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  address_type VARCHAR(12) NOT NULL,
  recipient_name VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NULL,
  address_line1 VARCHAR(200) NOT NULL,
  address_line2 VARCHAR(200) NULL,
  city VARCHAR(100) NOT NULL,
  state_region VARCHAR(100) NULL,
  postal_code VARCHAR(20) NOT NULL,
  country_code CHAR(2) NOT NULL,
  PRIMARY KEY (order_address_id),
  UNIQUE KEY uq_order_addresses_type (order_id, address_type),
  CONSTRAINT fk_order_addresses_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
  CONSTRAINT chk_order_addresses_type CHECK (address_type IN ('shipping','billing'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS returns (
  return_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  return_number VARCHAR(40) NOT NULL,
  order_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NULL,
  return_status VARCHAR(24) NOT NULL DEFAULT 'requested',
  reason_code VARCHAR(60) NOT NULL,
  customer_note VARCHAR(800) NULL,
  requested_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  reviewed_at DATETIME(6) NULL,
  received_at DATETIME(6) NULL,
  closed_at DATETIME(6) NULL,
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (return_id),
  UNIQUE KEY uq_returns_number (return_number),
  KEY idx_returns_order_status (order_id, return_status),
  KEY idx_returns_user_date (user_id, requested_at),
  CONSTRAINT fk_returns_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE RESTRICT,
  CONSTRAINT fk_returns_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
  CONSTRAINT chk_returns_status CHECK (return_status IN ('requested','approved','rejected','in_transit','received','inspected','refund_pending','refunded','closed','cancelled'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS return_items (
  return_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  return_id BIGINT UNSIGNED NOT NULL,
  order_item_id BIGINT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  condition_code VARCHAR(20) NOT NULL DEFAULT 'unknown',
  resolution VARCHAR(20) NOT NULL DEFAULT 'refund',
  refund_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (return_item_id),
  UNIQUE KEY uq_return_items_line (return_id, order_item_id),
  KEY idx_return_items_order_item (order_item_id),
  CONSTRAINT fk_return_items_return FOREIGN KEY (return_id) REFERENCES returns(return_id) ON DELETE CASCADE,
  CONSTRAINT fk_return_items_order_item FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id) ON DELETE RESTRICT,
  CONSTRAINT chk_return_items_quantity CHECK (quantity > 0),
  CONSTRAINT chk_return_items_condition CHECK (condition_code IN ('unknown','new','opened','damaged','defective')),
  CONSTRAINT chk_return_items_resolution CHECK (resolution IN ('refund','replacement','store_credit')),
  CONSTRAINT chk_return_items_refund CHECK (refund_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
  payment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  provider VARCHAR(40) NOT NULL,
  provider_payment_id VARCHAR(160) NULL,
  idempotency_key VARCHAR(120) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  currency CHAR(3) NOT NULL,
  payment_status VARCHAR(24) NOT NULL DEFAULT 'initiated',
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (payment_id),
  UNIQUE KEY uq_payments_idempotency (idempotency_key),
  UNIQUE KEY uq_payments_provider_id (provider, provider_payment_id),
  KEY idx_payments_order_status (order_id, payment_status),
  CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE RESTRICT,
  CONSTRAINT chk_payments_amount CHECK (amount > 0),
  CONSTRAINT chk_payments_status CHECK (payment_status IN ('initiated','pending','authorized','captured','failed','cancelled','partially_refunded','refunded'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS refunds (
  refund_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  payment_id BIGINT UNSIGNED NOT NULL,
  return_id BIGINT UNSIGNED NULL,
  provider_refund_id VARCHAR(160) NULL,
  amount DECIMAL(12,2) NOT NULL,
  refund_status VARCHAR(24) NOT NULL DEFAULT 'requested',
  reason VARCHAR(240) NULL,
  requested_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  completed_at DATETIME(6) NULL,
  PRIMARY KEY (refund_id),
  UNIQUE KEY uq_refunds_provider_id (payment_id, provider_refund_id),
  KEY idx_refunds_status_requested (refund_status, requested_at),
  CONSTRAINT fk_refunds_payment FOREIGN KEY (payment_id) REFERENCES payments(payment_id) ON DELETE RESTRICT,
  CONSTRAINT fk_refunds_return FOREIGN KEY (return_id) REFERENCES returns(return_id) ON DELETE SET NULL,
  CONSTRAINT chk_refunds_amount CHECK (amount > 0),
  CONSTRAINT chk_refunds_status CHECK (refund_status IN ('requested','processing','succeeded','failed','cancelled'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payment_webhook_events (
  webhook_event_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  provider VARCHAR(40) NOT NULL,
  provider_event_id VARCHAR(180) NOT NULL,
  payment_id BIGINT UNSIGNED NULL,
  event_type VARCHAR(120) NOT NULL,
  payload_json JSON NOT NULL,
  processing_status VARCHAR(20) NOT NULL DEFAULT 'received',
  received_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  processed_at DATETIME(6) NULL,
  last_error VARCHAR(500) NULL,
  PRIMARY KEY (webhook_event_id),
  UNIQUE KEY uq_webhook_provider_event (provider, provider_event_id),
  KEY idx_webhooks_status_received (processing_status, received_at),
  CONSTRAINT fk_webhooks_payment FOREIGN KEY (payment_id) REFERENCES payments(payment_id) ON DELETE SET NULL,
  CONSTRAINT chk_webhooks_status CHECK (processing_status IN ('received','processing','processed','failed','ignored'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS coupon_redemptions (
  redemption_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  coupon_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NULL,
  order_id BIGINT UNSIGNED NOT NULL,
  discount_amount DECIMAL(12,2) NOT NULL,
  redeemed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (redemption_id),
  UNIQUE KEY uq_redemptions_order (order_id),
  KEY idx_redemptions_coupon_user (coupon_id, user_id, redeemed_at),
  CONSTRAINT fk_redemptions_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(coupon_id) ON DELETE RESTRICT,
  CONSTRAINT fk_redemptions_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
  CONSTRAINT fk_redemptions_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE RESTRICT,
  CONSTRAINT chk_redemptions_discount CHECK (discount_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS shipments (
  shipment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  carrier VARCHAR(80) NULL,
  tracking_number VARCHAR(160) NULL,
  shipment_status VARCHAR(24) NOT NULL DEFAULT 'pending',
  shipped_at DATETIME(6) NULL,
  delivered_at DATETIME(6) NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (shipment_id),
  UNIQUE KEY uq_shipments_tracking (carrier, tracking_number),
  KEY idx_shipments_order_status (order_id, shipment_status),
  CONSTRAINT fk_shipments_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE RESTRICT,
  CONSTRAINT chk_shipments_status CHECK (shipment_status IN ('pending','label_created','in_transit','out_for_delivery','delivered','exception','returned'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS shipment_events (
  shipment_event_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  shipment_id BIGINT UNSIGNED NOT NULL,
  event_status VARCHAR(24) NOT NULL,
  event_message VARCHAR(500) NULL,
  event_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (shipment_event_id),
  KEY idx_shipment_events_time (shipment_id, event_at),
  CONSTRAINT fk_shipment_events_shipment FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS product_reviews (
  review_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  product_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  order_item_id BIGINT UNSIGNED NULL,
  rating TINYINT UNSIGNED NOT NULL,
  title VARCHAR(160) NULL,
  review_text TEXT NULL,
  review_status VARCHAR(20) NOT NULL DEFAULT 'pending',
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (review_id),
  UNIQUE KEY uq_reviews_order_item (order_item_id),
  KEY idx_reviews_product_status_date (product_id, review_status, created_at),
  KEY idx_reviews_user_date (user_id, created_at),
  CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
  CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
  CONSTRAINT fk_reviews_order_item FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id) ON DELETE SET NULL,
  CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),
  CONSTRAINT chk_reviews_status CHECK (review_status IN ('pending','published','rejected','hidden'))
) ENGINE=InnoDB;

-- Reliability, idempotency, messaging, and audit
CREATE TABLE IF NOT EXISTS idempotency_keys (
  idempotency_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  operation_scope VARCHAR(80) NOT NULL,
  idempotency_key VARCHAR(160) NOT NULL,
  request_hash CHAR(64) NOT NULL,
  response_status SMALLINT UNSIGNED NULL,
  response_json JSON NULL,
  expires_at DATETIME(6) NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (idempotency_id),
  UNIQUE KEY uq_idempotency_scope_key (operation_scope, idempotency_key),
  KEY idx_idempotency_expiry (expires_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS outbox_events (
  event_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  aggregate_type VARCHAR(60) NOT NULL,
  aggregate_id VARCHAR(80) NOT NULL,
  event_type VARCHAR(120) NOT NULL,
  payload_json JSON NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  published_at DATETIME(6) NULL,
  attempt_count INT UNSIGNED NOT NULL DEFAULT 0,
  last_error VARCHAR(500) NULL,
  PRIMARY KEY (event_id),
  KEY idx_outbox_publish (published_at, created_at),
  KEY idx_outbox_aggregate (aggregate_type, aggregate_id, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
  audit_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  actor_user_id BIGINT UNSIGNED NULL,
  action_code VARCHAR(100) NOT NULL,
  entity_type VARCHAR(80) NOT NULL,
  entity_id VARCHAR(100) NULL,
  metadata_json JSON NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (audit_id),
  KEY idx_audit_entity_time (entity_type, entity_id, created_at),
  KEY idx_audit_actor_time (actor_user_id, created_at),
  CONSTRAINT fk_audit_actor FOREIGN KEY (actor_user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Suggested initial roles; there are no default passwords or accounts.
INSERT IGNORE INTO roles (role_code, description) VALUES
  ('customer', 'Standard shopping customer'),
  ('catalog_manager', 'Manage catalogue and product content'),
  ('fulfillment_operator', 'Manage inventory and shipments'),
  ('support_agent', 'Read support-relevant order details'),
  ('admin', 'Privileged administrative role; protect carefully');

-- Example smoke checks after running the file:
-- SHOW TABLES;
-- SELECT table_name FROM information_schema.tables WHERE table_schema = 'buyora' ORDER BY table_name;
-- SELECT VERSION();
