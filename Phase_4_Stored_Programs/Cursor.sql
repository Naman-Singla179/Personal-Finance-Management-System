USE Personal_Finance_DB;

DELIMITER //
CREATE PROCEDURE sp_GenerateMonthlyReports_Cursor(IN p_Month INT, IN p_Year INT)
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_User_ID INT;
    DECLARE v_Full_Name VARCHAR(105);
    DECLARE v_Income DECIMAL(12,2);
    DECLARE v_Expense DECIMAL(12,2);
    DECLARE v_Savings DECIMAL(12,2);
    DECLARE v_Exists INT;
    DECLARE v_Next_Report_ID INT;
    DECLARE v_Summary TEXT;
    DECLARE v_Err TEXT;

    DECLARE cur_Users CURSOR FOR
        SELECT User_ID, CONCAT(First_Name, ' ', Last_Name) FROM User;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_Err = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'ERROR' AS Status, v_Err AS Message;
    END;

    IF p_Month < 1 OR p_Month > 12 OR p_Year < 2000 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid month or year provided for report generation.';
    END IF;

    START TRANSACTION;
    OPEN cur_Users;

    user_loop: LOOP
        FETCH cur_Users INTO v_User_ID, v_Full_Name;
        IF v_Done = 1 THEN
            LEAVE user_loop;
        END IF;

        SELECT COUNT(*) INTO v_Exists
        FROM Monthly_Report
        WHERE User_ID = v_User_ID AND Report_Month = p_Month AND Report_Year = p_Year;

        IF v_Exists = 0 THEN
            SELECT COALESCE(SUM(t.Amount), 0.00) INTO v_Income
            FROM Transaction_Table t
            INNER JOIN Account a ON t.Account_ID = a.Account_ID
            INNER JOIN Category c ON t.Category_ID = c.Category_ID
            WHERE a.User_ID = v_User_ID AND c.Type = 'Income'
              AND MONTH(t.Date) = p_Month AND YEAR(t.Date) = p_Year;

            SELECT COALESCE(SUM(t.Amount), 0.00) INTO v_Expense
            FROM Transaction_Table t
            INNER JOIN Account a ON t.Account_ID = a.Account_ID
            INNER JOIN Category c ON t.Category_ID = c.Category_ID
            WHERE a.User_ID = v_User_ID AND c.Type = 'Expense'
              AND MONTH(t.Date) = p_Month AND YEAR(t.Date) = p_Year;

            SET v_Savings = v_Income - v_Expense;
            SET v_Summary = CONCAT(
                'Summary for ', v_Full_Name, ' (', p_Month, '/', p_Year, '): ',
                'Income = Rs ', v_Income, ' | Expense = Rs ', v_Expense,
                ' | Net Savings = Rs ', v_Savings
            );

            SELECT COALESCE(MAX(Report_ID), 500) + 1 INTO v_Next_Report_ID FROM Monthly_Report;

            INSERT INTO Monthly_Report (Report_ID, User_ID, Report_Month, Report_Year, Summary_Text, Generation_Date)
            VALUES (v_Next_Report_ID, v_User_ID, p_Month, p_Year, v_Summary, CURRENT_DATE);
        END IF;
    END LOOP;

    CLOSE cur_Users;
    COMMIT;

    SELECT * FROM Monthly_Report WHERE Report_Month = p_Month AND Report_Year = p_Year;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_AuditMonthlyBudgets_Cursor(IN p_Month INT, IN p_Year INT)
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_Budget_ID INT;
    DECLARE v_Category_ID INT;
    DECLARE v_Category_Name VARCHAR(50);
    DECLARE v_Limit DECIMAL(12,2);
    DECLARE v_Spent DECIMAL(12,2);
    DECLARE v_Remaining DECIMAL(12,2);
    DECLARE v_Usage_Pct DECIMAL(6,2);
    DECLARE v_Alert_Status VARCHAR(30);
    DECLARE v_Month_Start DATE;
    DECLARE v_Month_End DATE;
    DECLARE v_Err TEXT;

    DECLARE cur_Budgets CURSOR FOR
        SELECT b.Budget_ID, b.Category_ID, c.Category_Name, b.Monthly_Limit
        FROM Budget b
        INNER JOIN Category c ON b.Category_ID = c.Category_ID
        WHERE b.Start_Date <= v_Month_End
          AND b.End_Date >= v_Month_Start;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_Err = MESSAGE_TEXT;
        SELECT 'AUDIT FAILED' AS Status, v_Err AS Message;
    END;

    IF p_Month < 1 OR p_Month > 12 OR p_Year < 2000 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid month or year entered for budget audit.';
    END IF;

    SET v_Month_Start = STR_TO_DATE(CONCAT(p_Year, '-', LPAD(p_Month, 2, '0'), '-01'), '%Y-%m-%d');
    SET v_Month_End = LAST_DAY(v_Month_Start);

    CREATE TEMPORARY TABLE IF NOT EXISTS Temp_Budget_Audit (
        Budget_ID INT,
        Category_Name VARCHAR(50),
        Monthly_Limit DECIMAL(12,2),
        Actual_Spent DECIMAL(12,2),
        Remaining DECIMAL(12,2),
        Usage_Percent DECIMAL(6,2),
        Alert_Status VARCHAR(30)
    );
    TRUNCATE TABLE Temp_Budget_Audit;

    OPEN cur_Budgets;

    budget_loop: LOOP
        FETCH cur_Budgets INTO v_Budget_ID, v_Category_ID, v_Category_Name, v_Limit;
        IF v_Done = 1 THEN
            LEAVE budget_loop;
        END IF;

        SELECT COALESCE(SUM(Amount), 0.00) INTO v_Spent
        FROM Transaction_Table
        WHERE Category_ID = v_Category_ID
          AND MONTH(Date) = p_Month
          AND YEAR(Date) = p_Year;

        SET v_Remaining = v_Limit - v_Spent;

        IF v_Limit = 0 THEN
            SET v_Usage_Pct = 100.00;
        ELSE
            SET v_Usage_Pct = ROUND((v_Spent / v_Limit) * 100, 2);
        END IF;

        IF v_Remaining < 0 THEN
            SET v_Alert_Status = 'EXCEEDED';
        ELSEIF v_Usage_Pct >= 75.00 THEN
            SET v_Alert_Status = 'WARNING (>= 75% Used)';
        ELSE
            SET v_Alert_Status = 'SAFE';
        END IF;

        INSERT INTO Temp_Budget_Audit
        VALUES (v_Budget_ID, v_Category_Name, v_Limit, v_Spent, v_Remaining, v_Usage_Pct, v_Alert_Status);
    END LOOP;

    CLOSE cur_Budgets;

    SELECT * FROM Temp_Budget_Audit;
END //
DELIMITER ;