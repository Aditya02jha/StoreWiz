-- src/main/resources/data.sql
-- Initial data for your inventory system

-- Insert default categories
INSERT INTO category (id, name, description, code) VALUES
(1, 'Electronics', 'Electronic components and devices', 'ELEC'),
(2, 'Office Supplies', 'General office and stationery items', 'OFFICE'),
(3, 'Raw Materials', 'Raw materials for manufacturing', 'RAW'),
(4, 'Finished Goods', 'Ready to sell products', 'FINISHED')
ON CONFLICT (id) DO NOTHING;

-- Insert sample vendors
INSERT INTO vendor (id, name, contact_person, email, phone, address, tax_id, status, credit_limit, payment_terms_days, created_at) VALUES
(1, 'TechCorp Solutions', 'John Smith', 'john@techcorp.com', '+1-555-0101', '123 Tech Street, Silicon Valley, CA', 'TC123456789', 'ACTIVE', 50000.00, 30, CURRENT_TIMESTAMP),
(2, 'Office Plus', 'Sarah Johnson', 'sarah@officeplus.com', '+1-555-0102', '456 Business Ave, New York, NY', 'OP987654321', 'ACTIVE', 25000.00, 15, CURRENT_TIMESTAMP),
(3, 'Material Masters', 'Mike Wilson', 'mike@materialmasters.com', '+1-555-0103', '789 Industrial Blvd, Detroit, MI', 'MM555666777', 'ACTIVE', 75000.00, 45, CURRENT_TIMESTAMP)
ON CONFLICT (id) DO NOTHING;

-- Insert sample products
INSERT INTO product (id, name, description, sku, unit_price, unit, min_stock_level, max_stock_level, category_id, created_at, created_by, active) VALUES
(1, 'Laptop Computer', 'Business grade laptop computer', 'LAP-001', 899.99, 'pieces', 5, 50, 1, CURRENT_TIMESTAMP, 'system', true),
(2, 'Office Chair', 'Ergonomic office chair', 'CHR-001', 299.99, 'pieces', 10, 100, 2, CURRENT_TIMESTAMP, 'system', true),
(3, 'Printer Paper', 'A4 size printer paper - 500 sheets', 'PPR-001', 12.99, 'packs', 20, 200, 2, CURRENT_TIMESTAMP, 'system', true),
(4, 'Steel Rod', '6mm steel rod for construction', 'STL-001', 45.50, 'meters', 100, 1000, 3, CURRENT_TIMESTAMP, 'system', true),
(5, 'Smartphone', 'Latest model smartphone', 'PHN-001', 699.99, 'pieces', 3, 30, 1, CURRENT_TIMESTAMP, 'system', true)
ON CONFLICT (id) DO NOTHING;

-- Insert vendor-product relationships
INSERT INTO vendor_product (id, vendor_id, product_id, vendor_price, vendor_product_code, lead_time_days, minimum_order_quantity) VALUES
(1, 1, 1, 850.00, 'TC-LAP-001', 7, 1),
(2, 1, 5, 650.00, 'TC-PHN-001', 5, 1),
(3, 2, 2, 275.00, 'OP-CHR-001', 14, 5),
(4, 2, 3, 11.50, 'OP-PPR-001', 3, 10),
(5, 3, 4, 42.00, 'MM-STL-001', 21, 50)
ON CONFLICT (id) DO NOTHING;

-- Initialize current stock for products
INSERT INTO current_stock (product_id, available_quantity, reserved_quantity, average_cost, last_updated) VALUES
(1, 25, 0, 850.00, CURRENT_TIMESTAMP),
(2, 45, 0, 275.00, CURRENT_TIMESTAMP),
(3, 150, 0, 11.50, CURRENT_TIMESTAMP),
(4, 500, 0, 42.00, CURRENT_TIMESTAMP),
(5, 15, 0, 650.00, CURRENT_TIMESTAMP)
ON CONFLICT (product_id) DO NOTHING;

-- Insert initial inventory transactions
INSERT INTO inventory_transaction (id, product_id, type, quantity, unit_cost, reference, notes, transaction_date, performed_by, stock_before, stock_after) VALUES
(1, 1, 'STOCK_IN', 25, 850.00, 'INITIAL-001', 'Initial stock setup', CURRENT_TIMESTAMP, 'system', 0, 25),
(2, 2, 'STOCK_IN', 45, 275.00, 'INITIAL-002', 'Initial stock setup', CURRENT_TIMESTAMP, 'system', 0, 45),
(3, 3, 'STOCK_IN', 150, 11.50, 'INITIAL-003', 'Initial stock setup', CURRENT_TIMESTAMP, 'system', 0, 150),
(4, 4, 'STOCK_IN', 500, 42.00, 'INITIAL-004', 'Initial stock setup', CURRENT_TIMESTAMP, 'system', 0, 500),
(5, 5, 'STOCK_IN', 15, 650.00, 'INITIAL-005', 'Initial stock setup', CURRENT_TIMESTAMP, 'system', 0, 15)
ON CONFLICT (id) DO NOTHING;

-- Reset sequences (PostgreSQL specific)
SELECT setval('category_id_seq', (SELECT MAX(id) FROM category));
SELECT setval('vendor_id_seq', (SELECT MAX(id) FROM vendor));
SELECT setval('product_id_seq', (SELECT MAX(id) FROM product));
SELECT setval('vendor_product_id_seq', (SELECT MAX(id) FROM vendor_product));
SELECT setval('inventory_transaction_id_seq', (SELECT MAX(id) FROM inventory_transaction));