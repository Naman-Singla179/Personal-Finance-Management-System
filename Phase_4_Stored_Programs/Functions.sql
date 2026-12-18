DELIMITER //
CREATE FUNCTION fn_GetGoalProgress(p_Goal_ID INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_User_ID INT;
    DECLARE v_Target_Amount DECIMAL(12,2);
    DECLARE v_Total_Balance DECIMAL(12,2);
    DECLARE v_Progress DECIMAL(5,2);
    DECLARE v_Not_Found INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Not_Found = 1;

    SELECT User_ID, Target_Amount
    INTO v_User_ID, v_Target_Amount
    FROM Financial_Goal
    WHERE Goal_ID = p_Goal_ID;

    IF v_Not_Found = 1 OR v_Target_Amount IS NULL OR v_Target_Amount <= 0 THEN
        RETURN 0.00;
    END IF;

    SELECT COALESCE(SUM(Current_Balance), 0.00)
    INTO v_Total_Balance
    FROM Account
    WHERE User_ID = v_User_ID;

    SET v_Progress = ROUND((v_Total_Balance / v_Target_Amount) * 100, 2);

    IF v_Progress > 100.00 THEN
        SET v_Progress = 100.00;
    END IF;

    RETURN v_Progress;
END //
DELIMITER ;

DELIMITER //
CREATE FUNCTION fn_GetRemainingBudget(p_Category_ID INT, p_Month INT, p_Year INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_Limit DECIMAL(12,2);
    DECLARE v_Spent DECIMAL(12,2);
    DECLARE v_Month_Start DATE;
    DECLARE v_Month_End DATE;
    DECLARE v_No_Budget INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_No_Budget = 1;

    IF p_Month < 1 OR p_Month > 12 OR p_Year < 2000 THEN
        RETURN NULL;
    END IF;

    SET v_Month_Start = STR_TO_DATE(CONCAT(p_Year, '-', LPAD(p_Month, 2, '0'), '-01'), '%Y-%m-%d');
    SET v_Month_End = LAST_DAY(v_Month_Start);

    SELECT Monthly_Limit
    INTO v_Limit
    FROM Budget
    WHERE Category_ID = p_Category_ID
      AND Start_Date <= v_Month_End
      AND End_Date >= v_Month_Start
    LIMIT 1;

    IF v_No_Budget = 1 OR v_Limit IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT COALESCE(SUM(Amount), 0.00)
    INTO v_Spent
    FROM Transaction_Table
    WHERE Category_ID = p_Category_ID
      AND MONTH(Date) = p_Month
      AND YEAR(Date) = p_Year;

    RETURN (v_Limit - v_Spent);
END //
DELIMITER ;