Create FUNCTION dbo.[Node_NormalizePhone] (@inputNumber VARCHAR(20))
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @cleanedNumber VARCHAR(20)
    DECLARE @result VARCHAR(20)
    
    -- حذف تمام کاراکترهای غیرعددی
    SET @cleanedNumber = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                         @inputNumber, '-', ''), ' ', ''), '(', ''), ')', ''), '+', '')
    
	set @cleanedNumber = RIGHT(@cleanedNumber, 10)

    -- بررسی شماره‌های همراه
    IF LEN(@cleanedNumber) = 10 AND @cleanedNumber LIKE '9%'
    BEGIN
        SET @result = '0' + @cleanedNumber
    END
    ELSE IF LEN(@cleanedNumber) = 11 AND @cleanedNumber LIKE '09%'
    BEGIN
        SET @result = @cleanedNumber
    END
    -- بررسی شماره‌های ثابت (به عنوان مثال پیش‌شماره 021)
    ELSE IF LEN(@cleanedNumber) >= 8 AND @cleanedNumber LIKE '021%'
    BEGIN
        SET @result = RIGHT(@cleanedNumber, LEN(@cleanedNumber) - 3)
    END
    ELSE IF LEN(@cleanedNumber) >= 8 AND @cleanedNumber LIKE '21%'
    BEGIN
        SET @result = RIGHT(@cleanedNumber, LEN(@cleanedNumber) - 2)
    END
    ELSE
    BEGIN
        -- اگر هیچکدام از شرایط بالا برقرار نبود، شماره را بدون تغییر برگردان
        SET @result = @cleanedNumber
    END
    
    RETURN @result
END
