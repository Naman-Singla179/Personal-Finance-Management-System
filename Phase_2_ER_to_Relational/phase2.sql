CREATE TABLE User (
    User_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Password_Hash VARCHAR(255) NOT NULL,
    Date_Joined DATE NOT NULL
);

CREATE TABLE Account (
    Account_ID INT PRIMARY KEY,
    User_ID INT NOT NULL,
    Account_Name VARCHAR(50) NOT NULL,
    Type VARCHAR(20) NOT NULL CHECK (Type IN ('Bank', 'Cash', 'Credit')),
    Current_Balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    Currency VARCHAR(10) NOT NULL DEFAULT 'INR',
    FOREIGN KEY (User_ID) REFERENCES User(User_ID)
);

CREATE TABLE Category (
    Category_ID INT PRIMARY KEY,
    Category_Name VARCHAR(50) UNIQUE NOT NULL,
    Type VARCHAR(20) NOT NULL CHECK (Type IN ('Income', 'Expense'))
);

CREATE TABLE Transaction_Table (
    Transaction_ID INT PRIMARY KEY,
    Account_ID INT NOT NULL,
    Category_ID INT NOT NULL,
    Date DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    Notes VARCHAR(255),
    Type VARCHAR(20) NOT NULL CHECK (Type IN ('Income', 'Expense')),
    FOREIGN KEY (Account_ID) REFERENCES Account(Account_ID),
    FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID)
);

CREATE TABLE Budget (
    Budget_ID INT PRIMARY KEY,
    Category_ID INT NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Monthly_Limit DECIMAL(12,2) NOT NULL CHECK (Monthly_Limit >= 0),
    CHECK (End_Date >= Start_Date),
    FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID)
);

CREATE TABLE Shared_Group (
    Group_ID INT PRIMARY KEY,
    Group_Name VARCHAR(100) NOT NULL,
    Creation_Date DATE NOT NULL,
    Description VARCHAR(255)
);

CREATE TABLE Financial_Goal (
    Goal_ID INT PRIMARY KEY,
    User_ID INT NOT NULL,
    Goal_Name VARCHAR(100) NOT NULL,
    Target_Amount DECIMAL(12,2) NOT NULL CHECK (Target_Amount > 0),
    Target_Date DATE NOT NULL,
    FOREIGN KEY (User_ID) REFERENCES User(User_ID)
);

CREATE TABLE Monthly_Report (
    Report_ID INT PRIMARY KEY,
    User_ID INT NOT NULL,
    Report_Month INT NOT NULL CHECK (Report_Month BETWEEN 1 AND 12),
    Report_Year INT NOT NULL,
    Summary_Text TEXT NOT NULL,
    Generation_Date DATE NOT NULL,
    FOREIGN KEY (User_ID) REFERENCES User(User_ID)
);

CREATE TABLE User_Shared_Group (
    User_ID INT NOT NULL,
    Group_ID INT NOT NULL,
    Join_Date DATE NOT NULL,
    Role VARCHAR(20) NOT NULL CHECK (Role IN ('Admin', 'Member')),
    PRIMARY KEY (User_ID, Group_ID),
    FOREIGN KEY (User_ID) REFERENCES User(User_ID),
    FOREIGN KEY (Group_ID) REFERENCES Shared_Group(Group_ID)
);

CREATE TABLE Transaction_Split_User (
    Transaction_ID INT NOT NULL,
    User_ID INT NOT NULL,
    Split_Amount DECIMAL(12,2) NOT NULL CHECK (Split_Amount > 0),
    Settlement_Status VARCHAR(20) NOT NULL CHECK (Settlement_Status IN ('Pending', 'Settled')),
    PRIMARY KEY (Transaction_ID, User_ID),
    FOREIGN KEY (Transaction_ID) REFERENCES Transaction_Table(Transaction_ID),
    FOREIGN KEY (User_ID) REFERENCES User(User_ID)
);