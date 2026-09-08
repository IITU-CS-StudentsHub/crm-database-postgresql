-- =====================================================================
-- Advanced Database Theory - Project: CRM System
-- Team: Novikov Maxim, Akhanov Alisher | Group: IT3-2304
-- Schema (Project Part 0, Task 3)
-- =====================================================================

-- CREATE DATABASE CRM;   -- created automatically by docker (POSTGRES_DB=crm)

CREATE TABLE Roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE Permissions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE Role_Permissions (
    role_id INTEGER REFERENCES Roles(id),
    permission_id INTEGER REFERENCES Permissions(id),
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE Employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    position VARCHAR(50),
    role_id INTEGER REFERENCES Roles(id),
    created_at DATE
);

CREATE TABLE Clients (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100),
    phone VARCHAR(20),
    created_at DATE,
    updated_at DATE
);

CREATE TABLE Deals (
    id SERIAL PRIMARY KEY,
    client_id INTEGER REFERENCES Clients(id),
    assigned_to INTEGER REFERENCES Employees(id),
    amount INTEGER,
    status VARCHAR(20) CHECK (status IN ('new', 'negotiation', 'closed', 'canceled')),
    created_at DATE,
    updated_at DATE
);

CREATE TABLE Tasks (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    assigned_to INTEGER REFERENCES Employees(id),
    created_by INTEGER REFERENCES Employees(id),
    status VARCHAR(20) CHECK (status IN ('pending', 'in_progress', 'completed')),
    due_date DATE,
    created_at DATE,
    updated_at DATE
);

CREATE TABLE Orders (
    id SERIAL PRIMARY KEY,
    client_id INTEGER REFERENCES Clients(id),
    order_number VARCHAR(50) NOT NULL,
    total_amount INTEGER,
    status VARCHAR(20) CHECK (status IN ('new', 'processing', 'shipped')),
    created_at DATE,
    updated_at DATE
);

CREATE TABLE Products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price INTEGER
);

CREATE TABLE Order_Items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES Orders(id),
    product_id INTEGER REFERENCES Products(id),
    quantity INTEGER NOT NULL
);

CREATE TABLE Invoices (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES Orders(id),
    total_amount INTEGER,
    status VARCHAR(20) CHECK (status IN ('unpaid', 'paid')),
    created_at DATE,
    updated_at DATE
);

CREATE TABLE Logistics (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES Orders(id),
    delivery_status VARCHAR(20) CHECK (delivery_status IN ('pending', 'shipped', 'delivered')),
    tracking_number VARCHAR(50),
    estimated_delivery DATE,
    created_at DATE,
    updated_at DATE
);
