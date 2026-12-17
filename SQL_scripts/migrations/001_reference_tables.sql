BEGIN;

CREATE TABLE addresses (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address_text TEXT NOT NULL,
    x_m INTEGER NOT NULL,
    y_m INTEGER NOT NULL
);

CREATE TABLE customers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    email TEXT UNIQUE,
    registered_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    archived_at TIMESTAMPTZ
);

CREATE TABLE sectors (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    grid_column INTEGER NOT NULL,
    grid_row INTEGER NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    UNIQUE (grid_column, grid_row)
);

CREATE TABLE vehicles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plate_number TEXT NOT NULL UNIQUE,
    model TEXT NOT NULL,
    load_capacity_kg NUMERIC(10, 2) NOT NULL,
    CONSTRAINT vehicles_load_capacity_kg_check
        CHECK (load_capacity_kg > 0 AND load_capacity_kg <> 'NaN'::NUMERIC)
);

COMMIT;
