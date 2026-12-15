BEGIN;

CREATE TABLE IF NOT EXISTS events (
    event_date DATE NOT NULL,
    event_timestamp BIGINT NOT NULL,
    user_pseudo_id TEXT NOT NULL,
    event_name TEXT NOT NULL,
    session_id BIGINT NOT NULL,
    device_category TEXT,
    operating_system TEXT,
    browser TEXT,
    country TEXT,
    region TEXT,
    first_source TEXT,
    first_medium TEXT,
    first_campaign TEXT,
    transaction_id TEXT,
    purchase_revenue_usd NUMERIC,
    items_count BIGINT,
    event_datetime_utc TIMESTAMPTZ NOT NULL,
    session_key TEXT NOT NULL,
    event_key TEXT PRIMARY KEY,
    is_purchase BOOLEAN NOT NULL,
    missing_transaction_id BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS orders (
    transaction_id TEXT PRIMARY KEY,
    event_date DATE NOT NULL,
    event_timestamp BIGINT NOT NULL,
    event_key TEXT UNIQUE NOT NULL
        REFERENCES events(event_key),
    user_pseudo_id TEXT NOT NULL,
    session_key TEXT NOT NULL,
    purchase_revenue_usd NUMERIC NOT NULL
        CHECK (purchase_revenue_usd > 0),
    items_count BIGINT,
    quality_category TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS order_items (
    item_key TEXT PRIMARY KEY,
    event_key TEXT NOT NULL
        REFERENCES orders(event_key),
    item_offset BIGINT NOT NULL,
    item_id TEXT NOT NULL,
    item_name TEXT NOT NULL,
    item_brand TEXT,
    item_category TEXT,
    item_category2 TEXT,
    price_usd NUMERIC NOT NULL,
    quantity BIGINT NOT NULL
        CHECK (quantity > 0),
    item_revenue_usd NUMERIC NOT NULL
        CHECK (item_revenue_usd >= 0)
);

CREATE TABLE IF NOT EXISTS hillstrom (
    recency INTEGER,
    history_segment TEXT,
    history NUMERIC,
    mens INTEGER CHECK (mens IN (0, 1)),
    womens INTEGER CHECK (womens IN (0, 1)),
    zip_code TEXT,
    newbie INTEGER CHECK (newbie IN (0, 1)),
    channel TEXT,
    segment TEXT NOT NULL,
    visit INTEGER CHECK (visit IN (0, 1)),
    conversion INTEGER CHECK (conversion IN (0, 1)),
    spend NUMERIC CHECK (spend >= 0)
);

COMMIT;
