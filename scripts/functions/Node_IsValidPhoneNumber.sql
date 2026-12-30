Create FUNCTION [dbo].[Node_IsValidPhoneNumber] (@phone NVARCHAR(20))
RETURNS BIT
AS
BEGIN
    DECLARE @cleanPhone NVARCHAR(20)
    SET @cleanPhone = REPLACE(REPLACE(REPLACE(REPLACE(@phone, ' ', ''), '-', ''), '(', ''), ')', '')

    -- اگر فقط شامل ارقام نباشد
    IF @cleanPhone LIKE '%[^0-9]%'
        RETURN 0

    DECLARE @len INT = LEN(@cleanPhone)


    -- موبایل معتبر: 11 رقم با 09 شروع یا 10 رقم با 9 شروع
    IF (@len = 11 AND @cleanPhone LIKE '09[0-9]%') 
        OR (@len = 10 AND @cleanPhone LIKE '9[0-9]%')
        RETURN 1

    -- تلفن ثابت معتبر:
    -- حالت کامل با کد و صفر اول (مثلاً 021xxxxxxx)
    IF (@len = 11 AND @cleanPhone LIKE '0[1-9][0-9]%')
        RETURN 1

    -- حالت بدون کد شهر، فقط شماره (مثلاً 33456789): 8 رقمی و شروع با 2 تا 6
    IF (@len = 8 AND @cleanPhone LIKE '[2-9][0-9]%')
        RETURN 1

    -- حالت بدون کد شهر، فقط شماره (مثلاً 33456789): 8 رقمی و شروع با 2 تا 6
    IF (@len = 5 AND @cleanPhone LIKE '[2-6][0-9]%')
        RETURN 1

    RETURN 0

END