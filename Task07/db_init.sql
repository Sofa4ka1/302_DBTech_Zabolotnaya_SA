PRAGMA foreign_keys = ON;
PRAGMA synchronous = OFF;
PRAGMA journal_mode = MEMORY;
PRAGMA temp_store = MEMORY;

DROP TABLE IF EXISTS work_orders;
DROP TABLE IF EXISTS employee_services;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS vehicle_categories;
DROP TABLE IF EXISTS work_schedules;
DROP TABLE IF EXISTS employees;

BEGIN TRANSACTION;

CREATE TABLE employees (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'mechanic',
    commission_rate REAL NOT NULL CHECK (commission_rate >= 0 AND commission_rate <= 100),
    hire_date TEXT NOT NULL DEFAULT (date('now')),
    fired_at TEXT,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    CHECK ((is_active = 1 AND fired_at IS NULL) OR (is_active = 0 AND fired_at IS NOT NULL))
);

CREATE TABLE work_schedules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    employee_id INTEGER NOT NULL,
    work_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    is_day_off INTEGER NOT NULL DEFAULT 0 CHECK (is_day_off IN (0, 1)),
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE RESTRICT,
    UNIQUE (employee_id, work_date)
);

CREATE TABLE vehicle_categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE services (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id INTEGER NOT NULL,
    title TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
    price REAL NOT NULL CHECK (price >= 0),
    FOREIGN KEY (category_id) REFERENCES vehicle_categories(id) ON DELETE RESTRICT,
    UNIQUE (category_id, title)
);

CREATE TABLE employee_services (
    employee_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    PRIMARY KEY (employee_id, service_id),
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE RESTRICT,
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE RESTRICT
);

CREATE TABLE work_orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    employee_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    vehicle_plate TEXT NOT NULL,
    scheduled_at TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'booked' CHECK (status IN ('booked', 'completed', 'cancelled')),
    completed_at TEXT,
    actual_price REAL NOT NULL CHECK (actual_price >= 0),
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE RESTRICT,
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE RESTRICT,
    CHECK ((status = 'completed' AND completed_at IS NOT NULL) OR (status != 'completed'))
);

CREATE INDEX idx_work_schedules_date ON work_schedules(work_date);
CREATE INDEX idx_services_category ON services(category_id);
CREATE INDEX idx_work_orders_employee ON work_orders(employee_id);
CREATE INDEX idx_work_orders_status_completed ON work_orders(status, completed_at);
INSERT INTO employees (full_name, role, commission_rate, hire_date, fired_at, is_active) VALUES
    ('Ivan Petrov', 'mechanic', 35.0, '2025-01-10', NULL, 1),
    ('Elena Smirnova', 'mechanic', 40.0, '2025-02-01', NULL, 1),
    ('Dmitry Volkov', 'mechanic', 30.0, '2024-09-15', '2026-10-31', 0);

INSERT INTO work_schedules (employee_id, work_date, start_time, end_time, is_day_off) VALUES
    (1, '2026-12-10', '09:00', '18:00', 0),
    (2, '2026-12-10', '10:00', '19:00', 0),
    (2, '2026-12-11', '00:00', '00:00', 1),
    (3, '2026-10-20', '09:00', '18:00', 0);
INSERT INTO vehicle_categories (name) VALUES
    ('Passenger'),
    ('SUV'),
    ('Commercial');

INSERT INTO services (category_id, title, duration_minutes, price) VALUES
    (1, 'Oil and Filter Change', 60, 4500.0),
    (2, 'Brake Pads Replacement', 90, 7200.0),
    (3, 'Suspension Diagnostics', 120, 8500.0);

INSERT INTO employee_services (employee_id, service_id) VALUES
    (1, 1),
    (1, 2),
    (2, 2),
    (2, 3),
    (3, 1);

INSERT INTO work_orders (employee_id, service_id, vehicle_plate, scheduled_at, status, completed_at, actual_price) VALUES
    (1, 1, 'A123BC77', '2026-12-10 10:00', 'completed', '2026-12-10 11:05', 4500.0),
    (2, 2, 'E456KX77', '2026-12-10 12:00', 'booked', NULL, 7200.0),
    (3, 1, 'M789OT77', '2026-10-15 14:00', 'completed', '2026-10-15 15:00', 4200.0);

COMMIT;