# AIUB Stationery Store

A simple desktop application for managing a university stationery store. It runs on one Windows machine with a local SQL Server database.

## Getting started

You need a Windows PC with:

- [Visual Studio 2026](https://visualstudio.microsoft.com/) with the **.NET desktop development** workload (includes the .NET 10 SDK)
- [SQL Server Express](https://www.microsoft.com/sql-server/sql-server-downloads)
- [SQL Server Management Studio (SSMS)](https://learn.microsoft.com/sql/ssms/download-sql-server-management-studio-ssms)

### 1. Set up the database

1. Open SSMS and connect to `.\SQLEXPRESS` using **Windows Authentication**.
2. Open `Database/AIUBStationeryStore.sql` and press **Execute** (F5).

This creates the `dbAIUBStore` database, three tables, 7 sample categories and 12 sample products. The script is safe to run again.

### 2. Check the connection string

The connection string is in `AIUBStationeryStore/App.config`:

```xml
<add name="connString"
     connectionString="Data Source=.\SQLEXPRESS;Initial Catalog=dbAIUBStore;Integrated Security=True;TrustServerCertificate=True;" />
```

If your SQL Server instance has a different name (for example `DESKTOP-XXXX\SQLEXPRESS`), change only the `Data Source` part.

### 3. Run the app

1. Open `AIUBStationeryStore.sln` in Visual Studio.
2. Press **Ctrl+Shift+B** to build. NuGet packages are restored automatically.
3. Press **F5** to run.

On first use, click **Create account** on the login screen, then log in with your new username and password.

## Features

- Sign up and login with validation (name, phone, username, password)
- Passwords are stored as PBKDF2 hashes, never as plain text
- Product management in a `DataGridView`: add, update, delete
- Click a row to load it into the input boxes for editing
- Search products by name or category
- Category management: add, rename, delete
- Low stock items (5 or fewer) are shown in red
- Delete confirmation and input validation on every form
- All SQL uses parameterized queries

## Architecture

* A **Windows Forms** front end written in C# on **.NET 10**
* A **data access layer** (ADO.NET with `Microsoft.Data.SqlClient`) where all SQL lives
* A **SQL Server Express** database holding users, categories and products

## Project structure

```
AIUBStationeryStore/
├── Database/
│   └── AIUBStationeryStore.sql      # creates the database, tables and sample data
├── AIUBStationeryStore/
│   ├── Program.cs                   # start-up: login -> main -> logout -> login
│   ├── App.config                   # connection string
│   ├── Models/                      # User, Category, Product
│   ├── DataAccess/                  # DbHelper and one repository per table
│   ├── Services/                    # PasswordHasher, Session, Validator
│   └── Forms/                       # frmLogin, frmRegister, frmMain, frmCategories
└── AIUBStationeryStore.sln
```

## Database

| Table | Columns |
|---|---|
| `tbl_users` | UserId, FullName, Phone, Username (unique), PasswordHash, Role, CreatedAt |
| `tbl_categories` | CategoryId, CategoryName (unique) |
| `tbl_products` | ProductId, ProductName, CategoryId (foreign key), Price, StockQuantity, Description, CreatedAt |

A category that still has products cannot be deleted.

## Notes

Every account created on the sign-up screen has full access (the `Role` column is stored as `Admin`). Anyone who can open the app can create an account, so this is not suitable for a shared or public setup without adding an admin approval step.

This is a learning project. It does not include orders, billing or reports.
