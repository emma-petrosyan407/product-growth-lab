
CREATE INDEX IF NOT EXISTS idx_events_date
ON events(event_date);

CREATE INDEX IF NOT EXISTS idx_events_user_time
ON events(user_pseudo_id, event_timestamp);

CREATE INDEX IF NOT EXISTS idx_events_session_time
ON events(session_key, event_timestamp);

CREATE INDEX IF NOT EXISTS idx_events_name_date
ON events(event_name, event_date);

CREATE INDEX IF NOT EXISTS idx_orders_date
ON orders(event_date);

CREATE INDEX IF NOT EXISTS idx_orders_user
ON orders(user_pseudo_id);

CREATE INDEX IF NOT EXISTS idx_order_items_event
ON order_items(event_key);

ANALYZE events;
ANALYZE orders;
ANALYZE order_items;
ANALYZE hillstrom;

