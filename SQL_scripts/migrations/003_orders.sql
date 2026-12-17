BEGIN;

CREATE TYPE ORDER_STATUS AS ENUM (
    'created',
    'ready',
    'picked_up',
    'delivered'
);

CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    delivery_address_id BIGINT NOT NULL,
    establishment_id BIGINT NOT NULL REFERENCES establishments (id) ON DELETE RESTRICT,
    pickup_address_id BIGINT NOT NULL REFERENCES addresses (id) ON DELETE RESTRICT,
    sector_id BIGINT NOT NULL REFERENCES sectors (id) ON DELETE RESTRICT,
    status ORDER_STATUS NOT NULL DEFAULT 'created',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    ready_at TIMESTAMPTZ,
    paid_at TIMESTAMPTZ,
    CONSTRAINT orders_customer_delivery_address_fk
        FOREIGN KEY (customer_id, delivery_address_id)
        REFERENCES customer_addresses (customer_id, address_id) ON DELETE RESTRICT,
    CONSTRAINT orders_ready_at_check CHECK (ready_at >= created_at),
    CONSTRAINT orders_paid_at_check CHECK (paid_at >= created_at)
);

CREATE TABLE order_items (
    order_id BIGINT NOT NULL REFERENCES orders (id) ON DELETE RESTRICT,
    product_id BIGINT NOT NULL REFERENCES products (id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(12, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT order_items_quantity_check CHECK (quantity > 0),
    CONSTRAINT order_items_unit_price_check
        CHECK (unit_price >= 0 AND unit_price <> 'NaN'::NUMERIC)
);

CREATE TABLE order_status_history (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders (id) ON DELETE RESTRICT,
    previous_status ORDER_STATUS,
    new_status ORDER_STATUS NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT order_status_history_transition_check
        CHECK (previous_status IS DISTINCT FROM new_status)
);

COMMIT;
