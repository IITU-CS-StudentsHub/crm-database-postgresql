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
(7, 4, 450000, 'negotiation', '2026-04-20', '2026-04-30'),
(9, 3, 1800000, 'closed', '2026-04-26', '2026-05-10'),
(3, 4, 6000000, 'canceled', '2026-05-07', '2026-05-16'),
(2, 5, 3200000, 'closed', '2026-05-10', '2026-06-07'),
(1, 5, 6000000, 'closed', '2026-05-13', '2026-05-21'),
(4, 6, 650000, 'closed', '2026-05-18', '2026-05-30'),
(11, 6, 6000000, 'closed', '2026-05-29', '2026-06-05'),
(10, 3, 3200000, 'canceled', '2026-05-29', '2026-06-11'),
(10, 4, 900000, 'closed', '2026-06-04', '2026-06-25'),
(7, 5, 3200000, 'closed', '2026-06-04', '2026-06-14'),
(3, 6, 1200000, 'negotiation', '2026-06-22', '2026-06-29'),
(10, 5, 2500000, 'canceled', '2026-06-24', '2026-07-17'),
(5, 4, 3200000, 'canceled', '2026-06-25', '2026-07-21'),
(10, 6, 1500000, 'closed', '2026-07-07', '2026-07-15'),
(4, 6, 1500000, 'closed', '2026-07-08', '2026-08-02'),
(3, 5, 900000, 'closed', '2026-07-16', '2026-07-24'),
(3, 6, 2500000, 'closed', '2026-07-17', '2026-08-08'),
(9, 6, 1800000, 'closed', '2026-07-24', '2026-08-22'),
(12, 4, 2500000, 'negotiation', '2026-08-06', '2026-08-13'),
(1, 6, 900000, 'negotiation', '2026-08-15', '2026-08-25'),
(9, 4, 1800000, 'closed', '2026-09-05', '2026-09-29'),
(5, 6, 3200000, 'negotiation', '2026-09-06', '2026-09-08'),
(10, 3, 1500000, 'negotiation', '2026-09-11', '2026-09-16'),
(10, 5, 6000000, 'closed', '2026-09-13', '2026-09-20'),
(7, 4, 4500000, 'closed', '2026-09-16', '2026-09-24'),
(2, 4, 3200000, 'new', '2026-10-01', '2026-10-01'),
(9, 5, 650000, 'new', '2026-10-04', '2026-10-04'),
(9, 4, 650000, 'new', '2026-10-07', '2026-10-07'),
(12, 3, 900000, 'new', '2026-10-18', '2026-10-18');

INSERT INTO Tasks (title, assigned_to, created_by, status, due_date, created_at, updated_at) VALUES
('Configure CRM roles and permissions', 2, 1, 'completed', '2026-01-13', '2026-01-06', '2026-01-11'),
('Import client base into CRM', 2, 1, 'completed', '2026-01-18', '2026-01-08', '2026-01-12'),
('Set up sales pipeline stages', 3, 1, 'completed', '2026-01-26', '2026-01-12', '2026-01-20'),
('Call Client Zhanel about iPhone 16 Pro offer', 5, 3, 'completed', '2026-01-24', '2026-01-21', '2026-01-24'),
('Prepare January sales report', 7, 3, 'completed', '2026-02-22', '2026-02-17', '2026-02-20'),
('Negotiate bulk discount with Client Tomiris', 4, 3, 'completed', '2026-02-19', '2026-02-09', '2026-02-15'),
('Organize courier contracts for Almaty', 9, 1, 'completed', '2026-03-02', '2026-02-16', '2026-02-22'),
('Follow up with Client Dauren after first purchase', 6, 4, 'completed', '2026-03-07', '2026-03-02', '2026-03-05'),
('Q1 revenue analysis', 8, 1, 'completed', '2026-04-11', '2026-04-01', '2026-04-11'),
('Update product price list', 2, 3, 'completed', '2026-04-10', '2026-04-06', '2026-04-10'),
('Arrange express delivery for Client Maxim', 9, 4, 'completed', '2026-04-14', '2026-04-12', '2026-04-14'),
('Present iPhone Air to Client Magomedsultan', 5, 4, 'completed', '2026-05-18', '2026-05-11', '2026-05-15'),
('Monthly KPI dashboard for sales team', 7, 3, 'completed', '2026-06-08', '2026-06-01', '2026-06-04'),
('Resolve delayed invoice for Client Alisher', 6, 3, 'completed', '2026-06-20', '2026-06-15', '2026-06-18'),
('Audit user access rights', 2, 1, 'completed', '2026-07-11', '2026-07-01', '2026-07-02'),
('H1 customer segmentation report', 8, 1, 'completed', '2026-07-20', '2026-07-06', '2026-07-17'),
('Close deal with Client Sultanbeibarys', 4, 3, 'completed', '2026-07-30', '2026-07-20', '2026-07-28'),
('Prepare iPhone 17 launch campaign', 3, 1, 'completed', '2026-09-14', '2026-08-24', '2026-08-29'),
('Collect feedback from Client Zhanelpatimat', 5, 3, 'completed', '2026-09-14', '2026-09-07', '2026-09-08'),
('Q3 revenue analysis', 8, 1, 'in_progress', '2026-10-15', '2026-10-01', '2026-10-03'),
('Confirm delivery address with Client Olzhas', 9, 4, 'in_progress', '2026-10-12', '2026-10-07', '2026-10-09'),
('Send iPhone 17 Pro quote to Client Zhanel', 6, 4, 'in_progress', '2026-10-19', '2026-10-12', '2026-10-14'),
('Clean up duplicate client records', 2, 3, 'pending', '2026-10-25', '2026-10-15', '2026-10-15'),
('Plan Q4 sales targets', 3, 1, 'pending', '2026-10-30', '2026-10-16', '2026-10-16'),
('Call Client Zeinel about trade-in program', 5, 3, 'pending', '2026-10-24', '2026-10-19', '2026-10-19');

INSERT INTO Orders (client_id, order_number, total_amount, status, created_at, updated_at) VALUES
(1, 'ORD-2026-0001', 1699980, 'shipped', '2026-01-12', '2026-01-15'),
(2, 'ORD-2026-0002', 3299960, 'shipped', '2026-01-20', '2026-01-28'),
(2, 'ORD-2026-0003', 1279980, 'shipped', '2026-01-28', '2026-01-30'),
(2, 'ORD-2026-0004', 1949950, 'shipped', '2026-02-05', '2026-02-07'),
(7, 'ORD-2026-0005', 2799960, 'shipped', '2026-02-14', '2026-02-17'),
(3, 'ORD-2026-0006', 649990, 'shipped', '2026-02-14', '2026-02-16'),
(8, 'ORD-2026-0007', 529990, 'shipped', '2026-02-25', '2026-02-28'),
(3, 'ORD-2026-0008', 2789950, 'shipped', '2026-03-06', '2026-03-07'),
(3, 'ORD-2026-0009', 349990, 'shipped', '2026-03-15', '2026-03-16'),
(6, 'ORD-2026-0010', 1869970, 'shipped', '2026-03-27', '2026-03-28'),
(7, 'ORD-2026-0011', 989980, 'shipped', '2026-04-03', '2026-04-06'),
(5, 'ORD-2026-0012', 919980, 'shipped', '2026-04-11', '2026-04-13'),
(6, 'ORD-2026-0013', 1949950, 'shipped', '2026-04-11', '2026-04-13'),
(1, 'ORD-2026-0014', 849990, 'shipped', '2026-04-24', '2026-04-26'),
(8, 'ORD-2026-0015', 749990, 'shipped', '2026-05-08', '2026-05-10'),
(3, 'ORD-2026-0016', 1349970, 'shipped', '2026-05-19', '2026-05-22'),
(11, 'ORD-2026-0017', 2439960, 'shipped', '2026-05-30', '2026-05-31'),
(5, 'ORD-2026-0018', 1049970, 'shipped', '2026-06-09', '2026-06-10'),
(3, 'ORD-2026-0019', 349990, 'shipped', '2026-06-18', '2026-06-21'),
(2, 'ORD-2026-0020', 1849970, 'shipped', '2026-06-27', '2026-06-29'),
(4, 'ORD-2026-0021', 1299980, 'shipped', '2026-07-07', '2026-07-10'),
(10, 'ORD-2026-0022', 2049970, 'shipped', '2026-07-21', '2026-07-28'),
(9, 'ORD-2026-0023', 2759970, 'shipped', '2026-08-04', '2026-08-12'),
(3, 'ORD-2026-0024', 649990, 'shipped', '2026-08-15', '2026-08-16'),
(4, 'ORD-2026-0025', 649990, 'shipped', '2026-08-15', '2026-08-17'),
(4, 'ORD-2026-0026', 529990, 'shipped', '2026-08-28', '2026-08-31'),
(3, 'ORD-2026-0027', 1519960, 'shipped', '2026-09-10', '2026-09-18'),
(8, 'ORD-2026-0028', 849990, 'shipped', '2026-09-22', '2026-09-23'),
(2, 'ORD-2026-0029', 849990, 'processing', '2026-10-06', '2026-10-07'),
(4, 'ORD-2026-0030', 1119980, 'new', '2026-10-14', '2026-10-14'),
(2, 'ORD-2026-0031', 3449970, 'new', '2026-10-19', '2026-10-19');

INSERT INTO Order_Items (order_id, product_id, quantity) VALUES
(1, 6, 2),
(2, 12, 1),
(2, 10, 2),
(2, 5, 1),
(3, 10, 1),
(3, 8, 1),
(4, 1, 5),
(5, 2, 2),
(5, 11, 2),
(6, 5, 1),
(7, 8, 1),
(8, 2, 1),
(8, 8, 3),
(8, 9, 1),
(9, 7, 1),
(10, 10, 1),
(10, 4, 2),
(11, 8, 1),
(11, 3, 1),
(12, 3, 2),
(13, 1, 5),
(14, 11, 1),
(15, 10, 1),
(16, 9, 1),
(16, 7, 2),
(17, 8, 3),
(17, 11, 1),
(18, 7, 3),
(19, 7, 1),
(20, 5, 2),
(20, 2, 1),
(21, 9, 2),
(22, 10, 1),
(22, 5, 2),
(23, 12, 2),
(23, 3, 1),
(24, 5, 1),
(25, 9, 1),
(26, 8, 1),
(27, 1, 3),
(27, 7, 1),
(28, 6, 1),
(29, 6, 1),
(30, 4, 2),
(31, 12, 3);

INSERT INTO Invoices (order_id, total_amount, status, created_at, updated_at) VALUES
(1, 1699980, 'paid', '2026-01-12', '2026-01-13'),
(2, 1649980, 'paid', '2026-01-21', '2026-01-26'),
(2, 1649980, 'paid', '2026-01-28', '2026-02-02'),
(3, 1279980, 'paid', '2026-01-29', '2026-02-03'),
(4, 1949950, 'paid', '2026-02-05', '2026-02-09'),
(5, 2799960, 'paid', '2026-02-15', '2026-02-18'),
(6, 649990, 'paid', '2026-02-14', '2026-02-19'),
(7, 529990, 'paid', '2026-02-26', '2026-03-02'),
(8, 2789950, 'paid', '2026-03-07', '2026-03-11'),
(9, 349990, 'paid', '2026-03-15', '2026-03-16'),
(10, 1869970, 'paid', '2026-03-28', '2026-03-31'),
(11, 989980, 'paid', '2026-04-03', '2026-04-08'),
(12, 919980, 'paid', '2026-04-12', '2026-04-17'),
(13, 1949950, 'paid', '2026-04-12', '2026-04-13'),
(14, 849990, 'paid', '2026-04-25', '2026-04-26'),
(15, 749990, 'paid', '2026-05-09', '2026-05-14'),
(16, 1349970, 'paid', '2026-05-19', '2026-05-20'),
(17, 2439960, 'paid', '2026-05-30', '2026-06-04'),
(18, 1049970, 'paid', '2026-06-10', '2026-06-13'),
(19, 349990, 'paid', '2026-06-18', '2026-06-21'),
(20, 1849970, 'paid', '2026-06-27', '2026-06-30'),
(21, 1299980, 'paid', '2026-07-07', '2026-07-08'),
(22, 1024980, 'paid', '2026-07-21', '2026-07-24'),
(22, 1024990, 'paid', '2026-07-28', '2026-07-29'),
(23, 1379980, 'paid', '2026-08-05', '2026-08-06'),
(23, 1379990, 'paid', '2026-08-12', '2026-08-15'),
(24, 649990, 'paid', '2026-08-15', '2026-08-16'),
(25, 649990, 'paid', '2026-08-16', '2026-08-19'),
(26, 529990, 'paid', '2026-08-28', '2026-08-31'),
(27, 759980, 'paid', '2026-09-11', '2026-09-12'),
(27, 759980, 'paid', '2026-09-18', '2026-09-21'),
(28, 849990, 'paid', '2026-09-22', '2026-09-23'),
(29, 849990, 'unpaid', '2026-10-07', '2026-10-07');

INSERT INTO Logistics (order_id, delivery_status, tracking_number, estimated_delivery, created_at, updated_at) VALUES
(1, 'delivered', 'TRK-2026-0001', '2026-01-20', '2026-01-15', '2026-01-20'),
(2, 'delivered', 'TRK-2026-0002', '2026-01-25', '2026-01-22', '2026-01-26'),
(3, 'delivered', 'TRK-2026-0003', '2026-02-02', '2026-01-30', '2026-02-04'),
(4, 'delivered', 'TRK-2026-0004', '2026-02-11', '2026-02-07', '2026-02-12'),
(5, 'delivered', 'TRK-2026-0005', '2026-02-23', '2026-02-17', '2026-02-24'),
(6, 'delivered', 'TRK-2026-0006', '2026-02-22', '2026-02-16', '2026-02-22'),
(7, 'delivered', 'TRK-2026-0007', '2026-03-03', '2026-02-28', '2026-03-03'),
(8, 'delivered', 'TRK-2026-0008', '2026-03-12', '2026-03-07', '2026-03-13'),
(9, 'delivered', 'TRK-2026-0009', '2026-03-22', '2026-03-16', '2026-03-24'),
(10, 'delivered', 'TRK-2026-0010', '2026-03-31', '2026-03-28', '2026-03-31'),
(11, 'delivered', 'TRK-2026-0011', '2026-04-11', '2026-04-06', '2026-04-10'),
(12, 'delivered', 'TRK-2026-0012', '2026-04-19', '2026-04-13', '2026-04-19'),
(13, 'delivered', 'TRK-2026-0013', '2026-04-18', '2026-04-13', '2026-04-17'),
(14, 'delivered', 'TRK-2026-0014', '2026-05-02', '2026-04-26', '2026-05-04'),
(15, 'delivered', 'TRK-2026-0015', '2026-05-16', '2026-05-10', '2026-05-18'),
(16, 'delivered', 'TRK-2026-0016', '2026-05-25', '2026-05-22', '2026-05-26'),
(17, 'delivered', 'TRK-2026-0017', '2026-06-04', '2026-05-31', '2026-06-04'),
(18, 'delivered', 'TRK-2026-0018', '2026-06-15', '2026-06-10', '2026-06-15'),
(19, 'delivered', 'TRK-2026-0019', '2026-06-27', '2026-06-21', '2026-06-28'),
(20, 'delivered', 'TRK-2026-0020', '2026-07-03', '2026-06-29', '2026-07-02'),
(21, 'delivered', 'TRK-2026-0021', '2026-07-15', '2026-07-10', '2026-07-17'),
(22, 'delivered', 'TRK-2026-0022', '2026-07-27', '2026-07-23', '2026-07-26'),
(23, 'delivered', 'TRK-2026-0023', '2026-08-10', '2026-08-06', '2026-08-10'),
(24, 'delivered', 'TRK-2026-0024', '2026-08-20', '2026-08-16', '2026-08-19'),
(25, 'delivered', 'TRK-2026-0025', '2026-08-20', '2026-08-17', '2026-08-21'),
(26, 'delivered', 'TRK-2026-0026', '2026-09-05', '2026-08-31', '2026-09-06'),
(27, 'shipped', 'TRK-2026-0027', '2026-09-17', '2026-09-12', '2026-09-13'),
(28, 'shipped', 'TRK-2026-0028', '2026-09-26', '2026-09-23', '2026-09-24'),
(29, 'pending', 'TRK-2026-0029', '2026-10-14', '2026-10-07', '2026-10-07');
