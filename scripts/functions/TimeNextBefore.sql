create FUNCTION [dbo].[TimeNextBefore] (@timein varchar(8),@minute int)  
RETURNS varchar(8)
AS  
BEGIN 
  DECLARE @timeout  VARCHAR(8) = ''
  DECLARE @t VARCHAR(8) = @timein
  SELECT @timeout=CAST( DATEADD(MINUTE, @minute, CAST(@t AS TIME))   AS TIME) 
   Return @timeout
END
