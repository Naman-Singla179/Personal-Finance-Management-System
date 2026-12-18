# Phase 1: Case Study & System Requirements

Phase 1 defines the domain scope, entities, relationships, and business rules for the **Personal Finance Management System**. No SQL scripts are required in this phase; the relational schema and SQL implementation begin in Phase 2 and Phase 3.

## System Overview
- **Purpose:** Manage personal financial health by tracking daily transactions, enforcing monthly category budgets, balancing shared group expenses, monitoring savings goals, and generating monthly financial reports.
- **Reference Systems:**
  - **YNAB** (`www.ynab.com`) — budget allocation rules, monthly rollover tracking, and expense categorization.
  - **Splitwise** (`www.splitwise.com`) — multi-user expense splitting, debt settlement ledgers, and shared group management.
- **Included Scope:** User registration, account tracking (`Bank`, `Cash`, `Credit`), transaction logging, budget categorization, shared group ledger balancing, financial goals, and monthly summary report generation logic.
- **Excluded Scope:** Live bank API synchronization, stock market trading, cryptocurrency tracking, and direct payment gateway processing.

## Identified Entities (8)
| Entity | Primary Attribute | Key Attributes & Notes |
| --- | --- | --- |
| `User` | `User_ID` | Composite `Name` (`First`, `Last`), `Email` (Unique), `Password_Hash`, `Date_Joined` |
| `Account` | `Account_ID` | `Account_Name`, `Type` (`Bank`, `Cash`, `Credit`), `Current_Balance`, `Currency` |
| `Category` | `Category_ID` | `Category_Name`, `Type` (`Income`, `Expense`) |
| `Transaction` | `Transaction_ID` | `Date`, `Amount` (`> 0`), `Notes`, `Type` (later removed in Phase 3 3NF) |
| `Budget` | `Budget_ID` | `Start_Date`, `End_Date`, `Monthly_Limit` (`>= 0`) |
| `Shared_Group` | `Group_ID` | `Group_Name`, `Creation_Date`, `Description` |
| `Financial_Goal` | `Goal_ID` | `Goal_Name`, `Target_Amount`, `Target_Date`, `Current_Progress` (Derived) |
| `Monthly_Report` | `Report_ID` | `Report_Month`, `Report_Year`, `Summary_Text`, `Generation_Date` |

## Identified Relationships (8)
- **1:N Relationships (6):** `Owns` (`User`–`Account`), `Classifies` (`Category`–`Transaction`), `Funds` (`Account`–`Transaction`), `Allocates` (`Category`–`Budget`), `Generates` (`User`–`Monthly_Report`), `Sets` (`User`–`Financial_Goal`).
- **M:N Relationships (2):**
  - `Forms` (`User`–`Shared_Group`) with relationship attributes `Join_Date`, `Role` (`Admin`, `Member`).
  - `Involves` (`Transaction`–`User`) with relationship attributes `Split_Amount`, `Settlement_Status` (`Pending`, `Settled`).

## Key Constraints & Business Rules
1. Every primary key and `User.Email` must be unique.
2. Every transaction belongs to exactly one `Account` and one `Category`, with `Amount > 0`.
3. Every `Budget` maps to one `Category` with `Monthly_Limit >= 0` and `End_Date >= Start_Date`.
4. `Current_Progress` in `Financial_Goal` is dynamically derived from active account balances against `Target_Amount`.
5. Split shares for a shared transaction must not exceed the total transaction amount.
