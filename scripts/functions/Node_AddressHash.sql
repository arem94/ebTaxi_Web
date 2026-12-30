Create FUNCTION [dbo].[Node_AddressHash]
(
    @txt NVARCHAR(500)
)
RETURNS BINARY(32)
AS
BEGIN
    IF @txt IS NULL
        RETURN NULL;

    -- Normalize Persian chars
    SET @txt = REPLACE(@txt, N'ي', N'ی');
    SET @txt = REPLACE(@txt, N'ك', N'ک');

    -- Remove invisible chars & spaces
    SET @txt = REPLACE(@txt, NCHAR(8204), N''); -- نیم‌فاصله
    SET @txt = REPLACE(@txt, NCHAR(8205), N'');
    SET @txt = REPLACE(@txt, NCHAR(160),  N'');
    SET @txt = REPLACE(@txt, N' ',        N'');

    -- Trim (safety)
    SET @txt = LTRIM(RTRIM(@txt));

    RETURN HASHBYTES('SHA2_256', @txt);
END
