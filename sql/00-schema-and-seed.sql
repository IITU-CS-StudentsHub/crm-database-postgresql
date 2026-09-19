CREATE DATABASE CRM;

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

-- Task 3: Insert Data

INSERT INTO Roles (name) VALUES
('admin'),
('sales_manager'),
('sales_rep'),
('analyst'),
('logistics');

INSERT INTO Permissions (name) VALUES
('manage_users'),
('view_clients'),
('edit_clients'),
('view_deals'),
('edit_deals'),
('edit_tasks'),
('manage_orders'),
('manage_invoices'),
('manage_logistics'),
('view_reports');

INSERT INTO Role_Permissions (role_id, permission_id) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
(1, 6),
(1, 7),
(1, 8),
(1, 9),
(1, 10),
(2, 2),
(2, 3),
(2, 4),
(2, 5),
(2, 6),
(2, 7),
(2, 10),
(3, 2),
(3, 3),
(3, 4),
(3, 5),
(3, 6),
(4, 2),
(4, 4),
(4, 10),
(5, 6),
(5, 7),
(5, 9);

INSERT INTO Employees (name, email, position, role_id, created_at) VALUES
('Steve Jobs', 'steve.jobs@crm-system.com', 'CEO', 1, '2026-01-05'),
('Alisher Akhanov', 'alisher.akhanov@crm-system.com', 'CRM Administrator', 1, '2026-01-05'),
('Maxim Novikov', 'maxim.novikov@crm-system.com', 'Head of Sales', 2, '2026-01-05'),
('Elon Musk', 'elon.musk@crm-system.com', 'Senior Sales Manager', 2, '2026-01-12'),
('Tomiris Issabekova', 'tomiris.issabekova@crm-system.com', 'Sales Representative', 3, '2026-01-19'),
('Dauren Sartov', 'dauren.sartov@crm-system.com', 'Sales Representative', 3, '2026-02-02'),
('Zhanel Arystambaeva', 'zhanel.arystambaeva@crm-system.com', 'Data Analyst', 4, '2026-02-16'),
('Aily Bialieva', 'aily.bialieva@crm-system.com', 'Business Analyst', 4, '2026-03-02'),
('Adema Lain', 'adema.lain@crm-system.com', 'Logistics Coordinator', 5, '2026-01-19');

INSERT INTO Clients (name, contact_email, phone, created_at, updated_at) VALUES
('Client Zhanel', 'client.zhanel@gmail.com', '+77012998500', '2026-01-08', '2026-01-22'),
('Client Tomiris', 'client.tomiris@gmail.com', '+77479430815', '2026-01-08', '2026-04-08'),
('Client Maxim', 'client.maxim@gmail.com', '+77012721960', '2026-01-15', '2026-01-15'),
('Client Alisher', 'client.alisher@gmail.com', '+77478056747', '2026-01-22', '2026-04-22'),
('Client Aily', 'client.aily@gmail.com', '+77019236009', '2026-01-29', '2026-04-29'),
('Client Adema', 'client.adema@gmail.com', '+77478400346', '2026-02-03', '2026-02-03'),
('Client Dauren', 'client.dauren@gmail.com', '+77011042527', '2026-02-11', '2026-05-12'),
('Client Sultanbeibarys', 'client.sultanbeibarys@gmail.com', '+77472354318', '2026-02-24', '2026-02-24'),
('Client Magomedsultan', 'client.magomedsultan@gmail.com', '+77015819091', '2026-03-10', '2026-03-10'),
('Client Zhanelpatimat', 'client.zhanelpatimat@gmail.com', '+77478543956', '2026-03-23', '2026-03-23'),
('Client Zeinel', 'client.zeinel@gmail.com', '+77019225646', '2026-04-07', '2026-09-04'),
('Client Olzhas', 'client.olzhas@gmail.com', '+77476271957', '2026-04-20', '2026-04-20');

INSERT INTO Products (name, price) VALUES
('iPhone 15 128GB', 389990),
('iPhone 15 Pro 256GB', 549990),
('iPhone 16 128GB', 459990),
('iPhone 16 Plus 256GB', 559990),
('iPhone 16 Pro 256GB', 649990),
('iPhone 16 Pro Max 512GB', 849990),
('iPhone 16e 128GB', 349990),
('iPhone 17 256GB', 529990),
('iPhone Air 256GB', 649990),
('iPhone 17 Pro 256GB', 749990),
('iPhone 17 Pro Max 256GB', 849990),
('iPhone 17 Pro Max 1TB', 1149990);

INSERT INTO Deals (client_id, assigned_to, amount, status, created_at, updated_at) VALUES
(1, 4, 900000, 'closed', '2026-01-19', '2026-01-24'),
(4, 5, 2500000, 'canceled', '2026-01-22', '2026-02-16'),
(1, 4, 1800000, 'closed', '2026-01-25', '2026-02-07'),
(1, 3, 450000, 'closed', '2026-02-02', '2026-03-01'),
(4, 3, 2500000, 'closed', '2026-02-11', '2026-03-04'),
(6, 4, 4500000, 'closed', '2026-02-12', '2026-02-21'),
(6, 5, 4500000, 'closed', '2026-02-28', '2026-03-06'),
(8, 4, 900000, 'negotiation', '2026-03-25', '2026-03-31'),
(5, 5, 900000, 'negotiation', '2026-03-30', '2026-04-04'),
(10, 3, 6000000, 'canceled', '2026-04-01', '2026-04-19'),
(4, 4, 4500000, 'closed', '2026-04-15', '2026-04-30'),
