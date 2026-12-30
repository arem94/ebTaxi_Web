Create FUNCTION dbo.Node_Decrypt
(
    @EncryptedText VARCHAR(300)
)
RETURNS NVARCHAR(1000)
AS
BEGIN
	declare @Passphrase NVARCHAR(128) = 'erfanianKey'
    DECLARE @Encrypted VARBINARY(256)
    DECLARE @Result NVARCHAR(1000)
    
    -- تبدیل از Base64 به VARBINARY
    SET @Encrypted = CAST(N'' AS XML).value(
        'xs:base64Binary(sql:variable("@EncryptedText"))', 
        'VARBINARY(256)')
    
    -- رمزگشایی
    SET @Result = DECRYPTBYPASSPHRASE(@Passphrase, @Encrypted)
    
    RETURN @Result
END