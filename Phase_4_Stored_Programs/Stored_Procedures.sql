DELIMITER //
CREATE PROCEDURE sp_RecordTransactionAndCheckBudget(
    IN p_Trans_ID INT,
    IN p_Account_ID INT,
    IN p_Category_ID INT,
    IN p_Date DATE,
    IN p_Amount DECIMAL(12,2),
    IN p_Notes VARCHAR(255),
    OUT p_Status VARCHAR(40),
    OUT p_Message VARCHAR(255)
)
BEGIN
    DECLARE v_Acc_Type VARCHAR(20);
    DECLARE v_Acc_Balance DECIMAL(12,2);
    DECLARE v_Cat_Type VARCHAR(20);
    DECLARE v_Limit DECIMAL(12,2);
    DECLARE v_Spent DECIMAL(12,2);
    DECLARE v_Not_Found INT DEFAULT 0;
    DECLARE v_Error_Msg TEXT;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Not_Found = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_Error_Msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_Status = 'FAILED';
        SET p_Message = CONCAT('Transaction Rolled Back: ', v_Error_Msg);
    END;

    START TRANSACTION;

    IF p_Amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transaction amount must be strictly greater than zero.';
    END IF;

    SELECT Type, Current_Balance INTO v_Acc_Type, v_Acc_Balance
    FROM Account WHERE Account_ID = p_Account_ID;

    IF v_Acc_Type IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Account_ID: Account does not exist.';
    END IF;

    SELECT Type INTO v_Cat_Type
    FROM Category WHERE Category_ID = p_Category_ID;

    IF v_Cat_Type IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid Category_ID: Category does not exist.';
    END IF;

    IF v_Cat_Type = 'Expense' AND v_Acc_Type IN ('Bank', 'Cash') AND v_Acc_Balance < p_Amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient funds in selected Bank/Cash account.';
    END IF;

    INSERT INTO Transaction_Table (Transaction_ID, Account_ID, Category_ID, Date, Amount, Notes)
    VALUES (p_Trans_ID, p_Account_ID, p_Category_ID, p_Date, p_Amount, p_Notes);

    COMMIT;

    SELECT Monthly_Limit INTO v_Limit
    FROM Budget
    WHERE Category_ID = p_Category_ID
      AND p_Date BETWEEN Start_Date AND End_Date
    LIMIT 1;

    SELECT COALESCE(SUM(Amount), 0.00) INTO v_Spent
    FROM Transaction_Table
    WHERE Category_ID = p_Category_ID
      AND MONTH(Date) = MONTH(p_Date)
      AND YEAR(Date) = YEAR(p_Date);

    IF v_Cat_Type = 'Expense' AND v_Limit IS NOT NULL AND v_Spent > v_Limit THEN
        SET p_Status = 'SUCCESS (BUDGET WARNING)';
        SET p_Message = CONCAT('Transaction saved, but budget exceeded by Rs ', (v_Spent - v_Limit));
    ELSE
        SET p_Status = 'SUCCESS';
        SET p_Message = 'Transaction recorded successfully within monthly budget.';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_SettleSplitExpense(
    IN p_Transaction_ID INT,
    IN p_Debtor_User_ID INT,
    IN p_Debtor_Account_ID INT,
    IN p_Creditor_Account_ID INT,
    OUT p_Status VARCHAR(40),
    OUT p_Message VARCHAR(255)
)
BEGIN
    DECLARE v_Split_Amount DECIMAL(12,2);
    DECLARE v_Status VARCHAR(20);
    DECLARE v_Debtor_Balance DECIMAL(12,2);
    DECLARE v_Creditor_Exists INT DEFAULT 0;
    DECLARE v_Not_Found INT DEFAULT 0;
    DECLARE v_Error_Msg TEXT;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Not_Found = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_Error_Msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_Status = 'SETTLEMENT FAILED';
        SET p_Message = CONCAT('Rolled Back: ', v_Error_Msg);
    END;

    START TRANSACTION;

    SELECT Split_Amount, Settlement_Status
    INTO v_Split_Amount, v_Status
    FROM Transaction_Split_User
    WHERE Transaction_ID = p_Transaction_ID AND User_ID = p_Debtor_User_ID;

    IF v_Split_Amount IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No split record found for this Transaction and User.';
    END IF;

    IF v_Status = 'Settled' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This split expense is already settled.';
    END IF;

    SELECT Current_Balance INTO v_Debtor_Balance
    FROM Account
    WHERE Account_ID = p_Debtor_Account_ID AND User_ID = p_Debtor_User_ID;

    IF v_Debtor_Balance IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Debtor account not found or does not belong to this user.';
    END IF;

    IF v_Debtor_Balance < v_Split_Amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance in debtor account to settle split.';
    END IF;

    SELECT COUNT(*) INTO v_Creditor_Exists
    FROM Account WHERE Account_ID = p_Creditor_Account_ID;

    IF v_Creditor_Exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Creditor receiving account does not exist.';
    END IF;

    UPDATE Account SET Current_Balance = Current_Balance - v_Split_Amount
    WHERE Account_ID = p_Debtor_Account_ID;

    UPDATE Account SET Current_Balance = Current_Balance + v_Split_Amount
    WHERE Account_ID = p_Creditor_Account_ID;

    UPDATE Transaction_Split_User SET Settlement_Status = 'Settled'
    WHERE Transaction_ID = p_Transaction_ID AND User_ID = p_Debtor_User_ID;

    COMMIT;

    SET p_Status = 'SETTLED';
    SET p_Message = CONCAT('Successfully transferred Rs ', v_Split_Amount, ' and marked split as Settled.');
END //
DELIMITER ;