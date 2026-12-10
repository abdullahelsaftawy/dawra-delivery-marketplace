# Dawra — Local Delivery & Fulfillment Marketplace

![.NET 10](https://img.shields.io/badge/.NET-10.0-512BD4?style=flat-square&logo=dotnet&logoColor=white)
![ASP.NET Core](https://img.shields.io/badge/ASP.NET_Core-Web_App-512BD4?style=flat-square&logo=dotnet&logoColor=white)
![SQL Server](https://img.shields.io/badge/Microsoft_SQL_Server-2022_(T--SQL)-CC2927?style=flat-square&logo=microsoftsqlserver&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Supported-2496ED?style=flat-square&logo=docker&logoColor=white)

A full-stack local delivery and fulfillment management platform built with **ASP.NET Core (.NET 10)** and **Microsoft SQL Server (T-SQL)**. Dawra connects local **restaurants** and **pharmacies** with customers across geographic delivery zones, supported by a fleet of delivery riders and two tiers of platform administrators.

Developed as part of **Databases I** at the **German University in Cairo (GUC)**.

---

## Architecture & Database Design

The system progresses across three engineering layers:
1. **Conceptual & Logical Schema (`docs/`):** Full Enhanced Entity-Relationship Diagram ([EERD.pdf](docs/EERD.pdf)) and normalized Relational Schema ([Relational_Schema.pdf](docs/Relational_Schema.pdf)) covering role specialization (`Admin`, `Partner`, `Rider`, `Customer`), business subtypes (`Restaurant`, `Pharmacy`), multi-vendor orders split into per-business `Suborder` units, zone-based delivery pricing, payments, vouchers, and ratings.
2. **Relational Engine (`database/`):** Stored procedures, views, transactional constraints, and seed data written in T-SQL for SQL Server 2022.
3. **Web Application (`*.cs`):** Server-rendered ASP.NET Core application featuring cookie authentication, CSRF antiforgery protection, Content-Security-Policy (`CSP`) headers, and fixed-window IP rate limiting on account endpoints.

```mermaid
flowchart LR
    subgraph Roles["Platform Roles"]
        C["Customer"]
        P["Partner (Merchant)"]
        R["Delivery Rider"]
        A["Zone / Super Admin"]
    end

    subgraph App["ASP.NET Core (.NET 10)"]
        Auth["Cookie Auth + Rate Limiter + Antiforgery"]
        Shop["Shop, Cart & Multi-Business Checkout"]
        Partner["Business Onboarding & Catalog"]
        Ops["Rider Dispatch, Admin Governance & Reports"]
    end

    subgraph DB["SQL Server 2022 (T-SQL)"]
        Procs["Stored Procedures & Views"]
        Tables["Normalized Relational Schema"]
    end

    Roles --> Auth --> Shop & Partner & Ops --> Procs --> Tables
```

---

## Role Workflows & Key Features

| Role | Capabilities |
|---|---|
| **Customer** | Manage wallet balance, saved payment cards, and zone-linked delivery addresses; browse restaurants & pharmacies with category/cuisine filters; build multi-vendor carts; redeem promo vouchers at checkout; track per-business suborder deliveries; save favorites & submit order ratings. |
| **Partner** | Apply for restaurant or pharmacy approval; manage store hours, contact details, and product catalogs (pricing, availability, discounts); monitor incoming suborders, sales revenue, and customer feedback. |
| **Rider** | Toggle shift availability within an assigned geographic zone; accept and update delivery statuses; track completed deliveries, ratings, and earnings. |
| **Zone & Super Admin** | Approve, monitor, suspend, or reinstate businesses; manage vouchers, blacklists, and order discrepancies; create delivery zones, set zone fees, and assign Zone Admins (*Super Admin*); inspect analytical reports across zones, daily revenue, riders, and products. |

---

## Repository Structure

| Path | Description |
|---|---|
| `Program.cs` | ASP.NET Core pipeline, cookie auth, rate limiting, security headers, and route registration |
| `Database.cs` | `Microsoft.Data.SqlClient` data-access wrapper for T-SQL stored procedures and queries |
| `Accounts.cs` | Login, registration, session management, and role-based onboarding |
| `Shop.cs` / `CustomerOrders.cs` | Storefront browsing, cart management, checkout flow, order tracking, and feedback |
| `PartnerManagement.cs` | Merchant application, business profile management, and product catalog CRUD |
| `Workspaces.cs` / `Flow.cs` | Role-tailored dashboards for Customers, Partners, Riders, and Admins |
| `AdminManagement.cs` / `Reports.cs` | Platform governance, zone & voucher administration, and operational analytics |
| `Html.cs` / `Assets.cs` / `Messages.cs` | Server-side HTML rendering engine, styling, and user notifications |
| `database/MS3_Database_Solution.sql` | Base SQL Server schema and stored procedures consumed by the web app |
| `database/Milestone2_Full_Schema_And_Procedures.sql` | Complete Milestone 2 T-SQL DDL, stored procedures, functions, and views |
| `database/Team_89.sql` | Custom SQL helper view (`h_ProductCategories`) |
| `database/seed_data.sql` | Initial platform seed data (zones, businesses, products, and sample accounts) |
| `docs/EERD.pdf` | Enhanced Entity-Relationship Diagram |
| `docs/Relational_Schema.pdf` | Complete Relational Database Schema specification |
| `run-mac.sh` | One-command macOS launcher using Docker (SQL Server 2022) + .NET 10 SDK |

---

## Getting Started

### Option 1 — macOS / Linux (Docker + .NET 10 SDK)

Prerequisites: [Docker Desktop](https://www.docker.com/products/docker-desktop/) and the [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0).

```bash
# Starts SQL Server 2022 in Docker, initializes & seeds the database on first run,
# and launches the web app at http://localhost:5089
./run-mac.sh

# Optional: drop and rebuild the database from scratch
./run-mac.sh --reset
```

### Option 2 — Windows (SQL Server Express + .NET 10 SDK)

1. Prepare `database/seed_data.sql` by replacing `Team_XX` with `Team_00`, then initialize the database:
   ```powershell
   sqlcmd -S '.\SQLEXPRESS' -E -C -b -i 'database\MS3_Database_Solution.sql'
   sqlcmd -S '.\SQLEXPRESS' -E -C -b -i 'database\seed_data.sql'
   sqlcmd -S '.\SQLEXPRESS' -E -C -b -i 'database\Team_89.sql'
   ```
2. Configure the connection string and run the application:
   ```powershell
   $env:ConnectionStrings__Marketplace = 'Server=.\SQLEXPRESS;Database=LocalDeliveryMarketplace_Team_00;Integrated Security=True;TrustServerCertificate=True'
   dotnet run --project Marketplace.csproj --urls http://localhost:5089
   ```

### Demo Credentials

Once running at `http://localhost:5089`, sign in with the seeded **Super Admin** account or register a new Customer, Partner, or Rider account:
- **Username:** `mona.hassan`
- **Password:** `Pass@001`
