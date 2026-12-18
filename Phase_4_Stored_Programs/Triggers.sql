DELIMITER //
CREATE TRIGGER trg_UpdateAccountBalance_AfterInsert
AFTER INSERT ON Transaction_Table
FOR EACH ROW
BEGIN
    DECLARE v_Cat_Type VARCHAR(20);

    SELECT Type INTO v_Cat_Type
    FROM Category
    WHERE Category_ID = NEW.Category_ID;

    IF v_Cat_Type IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trigger Error: Linked Category type could not be found.';
    END IF;

    IF v_Cat_Type = 'Income' THEN
        UPDATE Account
        SET Current_Balance = Current_Balance + NEW.Amount
        WHERE Account_ID = NEW.Account_ID;
    ELSEIF v_Cat_Type = 'Expense' THEN
        UPDATE Account
        SET Current_Balance = Current_Balance - NEW.Amount
        WHERE Account_ID = NEW.Account_ID;
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_ValidateSplitAmount_BeforeInsert
BEFORE INSERT ON Transaction_Split_User
FOR EACH ROW
BEGIN
    DECLARE v_Total_Trans_Amount DECIMAL(12,2);
    DECLARE v_Already_Split DECIMAL(12,2);

    SELECT Amount INTO v_Total_Trans_Amount
    FROM Transaction_Table
    WHERE Transaction_ID = NEW.Transaction_ID;

    SELECT COALESCE(SUM(Split_Amount), 0.00) INTO v_Already_Split
    FROM Transaction_Split_User
    WHERE Transaction_ID = NEW.Transaction_ID;

    IF (v_Already_Split + NEW.Split_Amount) > v_Total_Trans_Amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Split Error: Sum of split amounts exceeds the total transaction amount.';
    END IF;
END //
DELIMITER ;