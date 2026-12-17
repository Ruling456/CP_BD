BEGIN;

CREATE TABLE couriers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sector_id BIGINT NOT NULL REFERENCES sectors (id) ON DELETE RESTRICT,
    vehicle_id BIGINT UNIQUE REFERENCES vehicles (id) ON DELETE RESTRICT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    on_shift BOOLEAN NOT NULL DEFAULT false,
    archived_at TIMESTAMPTZ,
    location_x_m INTEGER,
    location_y_m INTEGER,
    location_recorded_at TIMESTAMPTZ,
    CONSTRAINT couriers_location_check CHECK (
        num_nonnulls(location_x_m, location_y_m, location_recorded_at) IN (0, 3)
    )
);

CREATE TABLE delivery_assignments (
    order_id BIGINT PRIMARY KEY REFERENCES orders (id) ON DELETE RESTRICT,
    courier_id BIGINT NOT NULL REFERENCES couriers (id) ON DELETE RESTRICT,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    picked_up_at TIMESTAMPTZ,
    delivered_at TIMESTAMPTZ,
    CONSTRAINT delivery_assignments_pickup_time_check
        CHECK (picked_up_at >= assigned_at),
    CONSTRAINT delivery_assignments_delivery_time_check
        CHECK (delivered_at IS NULL OR (picked_up_at IS NOT NULL AND delivered_at >= picked_up_at))
);

CREATE UNIQUE INDEX delivery_assignments_one_active_per_courier_idx
    ON delivery_assignments (courier_id)
    WHERE delivered_at IS NULL;

COMMIT;
