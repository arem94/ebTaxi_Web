Create FUNCTION [dbo].[Node_NormalizePersianText] (@txt NVARCHAR(MAX))
RETURNS NVARCHAR(MAX)
AS
BEGIN
    SET @txt = REPLACE(@txt, N'ي', N'ی')
    SET @txt = REPLACE(@txt, N'ك', N'ک')
    RETURN @txt
END