# CommerceIQ

### D2C E-Commerce & Inventory Database Management System

CommerceIQ is a SQL-first portfolio project focused on relational database engineering, transactional integrity, inventory management, large-scale synthetic data processing, query optimization, full-stack integration and machine learning-based demand forecasting.

## Project Architecture

React Frontend → Django REST API → MySQL Database → Analytics and Machine Learning

## Technology Stack

| Component          | Technology                    |
| ------------------ | ----------------------------- |
| Database           | MySQL 8.0, InnoDB             |
| Database Modelling | MySQL Workbench               |
| Backend            | Python, Django REST Framework |
| Frontend           | React, HTML, CSS, Bootstrap   |
| Data Generation    | Faker, NumPy, Pandas          |
| Machine Learning   | Scikit-learn                  |
| API Testing        | Postman                       |
| Version Control    | Git and GitHub                |

## Planned Project Scale

- 18 core operational tables
- 8 analytics and system tables
- 26 total database tables
- Approximately 5.5 million core records
- 24 months of synthetic historical data
- 20–25 advanced analytical queries
- 6 stored procedures
- 3 stored functions
- 3 triggers
- 5 views
- 3 summary tables
- 10 benchmarking scenarios
- 11 REST API endpoints
- 4 frontend screens
- 1 evaluated demand forecasting model

## Core Business Modules

- Customer Management
- Product Catalog
- Order Management
- Payment and Shipment Management
- Inventory Management
- Supplier and Procurement Management
- Business Analytics
- Demand Forecasting
- Inventory Replenishment

## Engineering Objectives

- Maintain relational integrity and normalization.
- Prevent overselling using ACID transactions and concurrency control.
- Implement scalable data ingestion.
- Optimize queries using indexes and partitioning.
- Automate analytical summaries and incremental ETL.
- Forecast SKU-level demand and recommend replenishment.

## Development Roadmap

| Phase                                 | Days  |
| ------------------------------------- | ----- |
| Database Architecture and Schema      | 1–2   |
| Synthetic Data and Quality            | 3–4   |
| Advanced SQL and Transactions         | 5–7   |
| Database Performance Optimization     | 8–10  |
| Automation and Security               | 11    |
| Full Stack Integration                | 12–14 |
| Machine Learning and Final Validation | 14–15 |

## Documentation

- [Requirements](docs/requirements.md)
- [Business Workflows](docs/business_workflows.md)
- [Entities and Relationships](docs/entities_relationships.md)
- [Naming Conventions](docs/naming_conventions.md)
- [Initial ER Diagram](docs/erd/commerceiq_initial_erd.pdf)

## Current Progress

- [x] Requirement Analysis
- [x] Business Workflows
- [x] Entity and Relationship Planning
- [x] Initial 26-table ER Diagram
- [ ] Repository Setup
- [ ] Physical Database Schema
- [ ] Synthetic Data Generation
- [ ] Advanced SQL Implementation
- [ ] Performance Benchmarking
- [ ] Backend and Frontend Integration
- [ ] Demand Forecasting
- [ ] Final Testing

## Project Scope

This project is a local educational portfolio prototype. It uses synthetic business data and simulated payment processing. Planned performance improvements will be evaluated through actual benchmarking experiments.

## Status

Under Development — Day 1
