# CommerceIQ — Requirements Document

## 1. Project Name
CommerceIQ — D2C E-Commerce & Inventory Database Management System

## 2. Project Objective
To develop a scalable, SQL-first e-commerce and inventory management system that supports business transactions, inventory management, analytics, demand forecasting and intelligent replenishment.

## 3. Functional Requirements
- Customer and address management
- Product catalog and SKU management
- Order placement and cancellation
- Simulated payment and refund management
- Shipment tracking
- Warehouse and inventory management
- Supplier and procurement management
- Product return management
- Business analytics and reporting
- Demand forecasting
- Intelligent stock replenishment
- Audit tracking

## 4. Non-Functional Requirements
- Scalability
- Query performance
- Data integrity
- Transaction reliability
- Concurrency control
- Database security
- Backup and recovery
- Maintainability

## 5. Technology Stack
- Database: MySQL 8.0, InnoDB
- Backend: Python, Django REST Framework
- Frontend: React, HTML, CSS, Bootstrap
- Data Engineering: Faker, NumPy, Pandas
- Machine Learning: Scikit-learn
- API Testing: Postman
- Version Control: Git and GitHub

## 6. Database Scale
- Planned tables: 26
- Target core records: 5.5 million+
- Customers: 100,000
- Orders: 500,000
- Order items: 1,500,000
- Inventory movements: 2,000,000

## 7. Business Rules
- Inventory must not become negative.
- Orders must be rejected when sufficient stock is unavailable.
- Failed transactions must be rolled back.
- Duplicate order requests must be prevented.
- Order cancellation must release allocated stock.
- Stock receiving and returns must update inventory and the movement ledger.
- Unauthorized database operations must be denied.

## 8. Project Scope
The project is a local, SQL-first portfolio prototype. Real payment gateways, cloud deployment, microservices and distributed big-data technologies are outside the project scope.