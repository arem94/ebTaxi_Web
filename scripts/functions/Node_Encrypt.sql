Create FUNCTION [dbo].[Node_Encrypt]
(
    @PlainText NVARCHAR(50)
)
RETURNS VARCHAR(1000)
AS
BEGIN
	DECLARE @Passphrase NVARCHAR(128) = 'erfanianKey'
    DECLARE @Encrypted VARBINARY(256)
    DECLARE @Result VARCHAR(1000)
    
    -- رمزنگاری اصلی
    SET @Encrypted = ENCRYPTBYPASSPHRASE(@Passphrase, @PlainText)
    
    -- تبدیل به Base64 برای ذخیره‌سازی به صورت VARCHAR
    SET @Result = CAST(N'' AS XML).value(
        'xs:base64Binary(sql:variable("@Encrypted"))', 
        'VARCHAR(1000)')
    
    RETURN @Result
END