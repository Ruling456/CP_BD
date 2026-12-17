BEGIN;

CREATE TABLE establishments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address_id BIGINT NOT NULL REFERENCES addresses (id) ON DELETE RESTRICT,
    name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    archived_at TIMESTAMPTZ
);

CREATE TABLE customer_addresses (
    customer_id BIGINT NOT NULL REFERENCES customers (id) ON DELETE RESTRICT,
    address_id BIGINT NOT NULL REFERENCES addresses (id) ON DELETE RESTRICT,
    label TEXT,
    archived_at TIMESTAMPTZ,
    PRIMARY KEY (customer_id, address_id)
);

CREATE TABLE products (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    establishment_id BIGINT NOT NULL REFERENCES establishments (id) ON DELETE RESTRICT,
    name TEXT NOT NULL,
    description TEXT,
    current_price NUMERIC(12, 2) NOT NULL,
    archived_at TIMESTAMPTZ,
    CONSTRAINT products_current_price_check CHECK (current_price >= 0 AND current_price <> 'NaN'::NUMERIC)
);

COMMIT;
