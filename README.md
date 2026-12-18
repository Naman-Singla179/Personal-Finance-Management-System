# Personal Finance Management System — DBMS Project (`Personal_Finance_DB`)

**Author:** Naman Singla (Roll No. `2510992548`, Section `G-9`, Chitkara University)  
**Database Engine:** MySQL 8.0+ (uses `DEFAULT (CURRENT_DATE)` expression defaults)

This repository contains the phase-wise source code and SQL scripts for the **Personal Finance Management System** database project, progressing from requirements analysis and ER-to-relational mapping to BCNF normalization and MySQL stored programs.

---

## Source Code & SQL Scripts (Phase-Wise)

```text
.
├── Phase_1_Case_Study/
│   └── README.md                 # Domain scope, 8 entities, 8 relationships, and business rules
├── Phase_2_ER_to_Relational/
│   └── phase2.sql                # Initial 10-table relational DDL mapped directly from the ER diagram
├── Phase_3_Normalization_and_SQL/
│   ├── nom_table.sql             # Final BCNF DDL (creates Personal_Finance_DB and 10 normalized tables)
│   └── insert.sql                # Sample seed records across all 10 tables
└── Phase_4_Stored_Programs/
    ├── Cursor.sql                # Cursor procedures: sp_GenerateMonthlyReports_Cursor, sp_AuditMonthlyBudgets_Cursor
    ├── Stored_Procedures.sql     # Transactional procedures: sp_RecordTransactionAndCheckBudget, sp_SettleSplitExpense
    ├── Functions.sql             # User-defined functions: fn_GetGoalProgress, fn_GetRemainingBudget
    └── Triggers.sql              # Integrity triggers: trg_UpdateAccountBalance_AfterInsert, trg_ValidateSplitAmount_BeforeInsert
```

---

## Phase Breakdown

### Phase 1 — Case Study & Requirements (`Phase_1_Case_Study/`)
- Establishes scope (inspired by YNAB and Splitwise), 8 core entities (`User`, `Account`, `Category`, `Transaction`, `Budget`, `Shared_Group`, `Financial_Goal`, `Monthly_Report`), 8 relationships (six `1:N`, two `M:N`), and project constraints. See [`Phase_1_Case_Study/README.md`](Phase_1_Case_Study/README.md).

### Phase 2 — ER Modelling to Relational Schema (`Phase_2_ER_to_Relational/`)
- **`phase2.sql`**: Initial `CREATE TABLE` definitions for all 10 tables (`User`, `Account`, `Category`, `Transaction_Table`, `Budget`, `Shared_Group`, `Financial_Goal`, `Monthly_Report`, `User_Shared_Group`, `Transaction_Split_User`). Retained as the pre-normalization Phase 2 milestone (still includes `Transaction_Table.Type`).

### Phase 3 — Normalization (1NF → BCNF) & SQL Implementation (`Phase_3_Normalization_and_SQL/`)
- **`nom_table.sql`**: Creates `Personal_Finance_DB` and the 10 BCNF-normalized tables (removes the redundant transitive `Type` column from `Transaction_Table`, removes derived `Current_Progress` from storage, splits composite `Name` into `First_Name` and `Last_Name`, and adds `DEFAULT (CURRENT_DATE)` plus `ON DELETE CASCADE` / `ON DELETE RESTRICT` rules).
- **`insert.sql`**: Populates all 10 tables with sample data (3 users, 4 accounts, 4 categories, 4 transactions, 3 budgets, 2 shared groups, 2 financial goals, 2 monthly reports, 5 group memberships, and 6 split-expense entries).

### Phase 4 — Stored Programs & Exception Handling (`Phase_4_Stored_Programs/`)
- **`Cursor.sql`**:
  - `sp_GenerateMonthlyReports_Cursor(p_Month, p_Year)` — iterates over all users and inserts missing `Monthly_Report` entries inside a transaction.
  - `sp_AuditMonthlyBudgets_Cursor(p_Month, p_Year)` — audits active budgets for a month and reports `SAFE`, `WARNING (>= 75% Used)`, or `EXCEEDED` in `Temp_Budget_Audit`.
- **`Stored_Procedures.sql`**:
  - `sp_RecordTransactionAndCheckBudget(...)` — validates account/category existence and Bank/Cash funds before inserting a transaction, then reports budget status via `OUT` parameters.
  - `sp_SettleSplitExpense(...)` — atomically debits the debtor account, credits the creditor account, and marks `Transaction_Split_User.Settlement_Status = 'Settled'`.
- **`Functions.sql`**:
  - `fn_GetGoalProgress(p_Goal_ID)` — dynamically calculates savings goal progress percentage (capped at `100.00`).
  - `fn_GetRemainingBudget(p_Category_ID, p_Month, p_Year)` — calculates remaining category budget for a month (returns `NULL` if no budget exists).
- **`Triggers.sql`**:
  - `trg_UpdateAccountBalance_AfterInsert` (`AFTER INSERT` on `Transaction_Table`) — updates `Account.Current_Balance` based on `Category.Type`.
  - `trg_ValidateSplitAmount_BeforeInsert` (`BEFORE INSERT` on `Transaction_Split_User`) — blocks inserts when total split shares exceed the parent transaction `Amount`.

---

## Execution Order (MySQL 8.0+)

> **Note:** Do not run `Phase_2_ER_to_Relational/phase2.sql` together with `Phase_3_Normalization_and_SQL/nom_table.sql` in the same database—`phase2.sql` is the pre-normalization milestone schema.

1. **Create normalized database & tables:**
   Run `Phase_3_Normalization_and_SQL/nom_table.sql`.
2. **Load sample data:**
   Select the database first (`USE Personal_Finance_DB;`), then run `Phase_3_Normalization_and_SQL/insert.sql`.
   *(Running `insert.sql` before `Triggers.sql` preserves the initial `Account.Current_Balance` seed values.)*
3. **Install Phase 4 stored programs:**
   Run `Phase_4_Stored_Programs/Cursor.sql` (already includes `USE Personal_Finance_DB;`), and after running `USE Personal_Finance_DB;`, run:
   - `Phase_4_Stored_Programs/Stored_Procedures.sql`
   - `Phase_4_Stored_Programs/Functions.sql`
   - `Phase_4_Stored_Programs/Triggers.sql`
