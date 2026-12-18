INSERT INTO User (User_ID, First_Name, Last_Name, Email, Password_Hash, Date_Joined) VALUES
(1, 'Naman', 'Singla', 'naman.singla@chitkara.edu.in', 'hash_ns_992548', '2026-08-01'),
(2, 'Anshu', 'Singla', 'anshu.singla@gmail.com', 'hash_as_112233', '2026-08-05'),
(3, 'Rohan', 'Sharma', 'rohan.sharma@chitkara.edu.in', 'hash_rs_445566', '2026-08-10');

INSERT INTO Account (Account_ID, User_ID, Account_Name, Type, Current_Balance, Currency) VALUES
(101, 1, 'HDFC Student Savings', 'Bank', 24500.00, 'INR'),
(102, 1, 'Hostel Cash Wallet', 'Cash', 2200.00, 'INR'),
(103, 2, 'SBI Main Account', 'Bank', 38000.00, 'INR'),
(104, 3, 'ICICI Campus Card', 'Credit', 8500.00, 'INR');

INSERT INTO Category (Category_ID, Category_Name, Type) VALUES
(1, 'Internship Stipend', 'Income'),
(2, 'Food & Dining', 'Expense'),
(3, 'Hostel & Mess Fee', 'Expense'),
(4, 'Books & Stationery', 'Expense');

INSERT INTO Transaction_Table (Transaction_ID, Account_ID, Category_ID, Date, Amount, Notes) VALUES
(1001, 101, 1, '2026-10-01', 15000.00, 'October AI/ML Internship Stipend'),
(1002, 101, 2, '2026-10-05', 1200.00, 'Group dinner at Campus Cafe'),
(1003, 102, 4, '2026-10-08', 650.00, 'DBMS & Java reference books'),
(1004, 103, 3, '2026-10-10', 4500.00, 'Shared flat electricity and Wi-Fi bill');

INSERT INTO Budget (Budget_ID, Category_ID, Start_Date, End_Date, Monthly_Limit) VALUES
(201, 2, '2026-10-01', '2026-10-31', 4000.00),
(202, 3, '2026-10-01', '2026-10-31', 6000.00),
(203, 4, '2026-10-01', '2026-10-31', 1500.00);

INSERT INTO Shared_Group (Group_ID, Group_Name, Creation_Date, Description) VALUES
(301, 'G-9 Project Team', '2026-08-15', 'Shared food and printing expenses for university group'),
(302, 'Flatmates Block B', '2026-09-01', 'Monthly rent, Wi-Fi, and electricity split');

INSERT INTO Financial_Goal (Goal_ID, User_ID, Goal_Name, Target_Amount, Target_Date) VALUES
(401, 1, 'New Coding Laptop Fund', 65000.00, '2027-03-31'),
(402, 2, 'Emergency Medical Reserve', 25000.00, '2027-01-15');

INSERT INTO Monthly_Report (Report_ID, User_ID, Report_Month, Report_Year, Summary_Text, Generation_Date) VALUES
(501, 1, 10, 2026, 'Total Income: Rs 15000 | Total Expense: Rs 1850 | Savings rate: 87.6%. Within Food & Books budgets.', '2026-10-31'),
(502, 2, 10, 2026, 'Total Expense: Rs 4500 on utilities. Pending split settlements of Rs 3000 from flatmates.', '2026-10-31');

INSERT INTO User_Shared_Group (User_ID, Group_ID, Join_Date, Role) VALUES
(1, 301, '2026-08-15', 'Admin'),
(2, 301, '2026-08-16', 'Member'),
(3, 301, '2026-08-16', 'Member'),
(1, 302, '2026-09-01', 'Member'),
(2, 302, '2026-09-01', 'Admin');

INSERT INTO Transaction_Split_User (Transaction_ID, User_ID, Split_Amount, Settlement_Status) VALUES
(1002, 1, 400.00, 'Settled'),
(1002, 2, 400.00, 'Settled'),
(1002, 3, 400.00, 'Pending'),
(1004, 1, 1500.00, 'Pending'),
(1004, 2, 1500.00, 'Settled'),
(1004, 3, 1500.00, 'Pending');