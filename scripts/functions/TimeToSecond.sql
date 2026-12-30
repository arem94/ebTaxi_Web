
create  FUNCTION [dbo].[TimeToSecond] (@time char(8))  
RETURNS int
AS  
BEGIN 
  DECLARE @sec  int
  
  if len(ltrim(rtrim(isnull(@time,''))))<8
  begin
    set @sec=0
  end
  else
  if (ISNUMERIC(SUBSTRING(@time,1,2))=0)or(ISNUMERIC(SUBSTRING(@time,4,2))=0)or(ISNUMERIC(SUBSTRING(@time,4,2))=0)
  begin
    set @sec=0
  end
  else
  begin
    set @sec =cast(SUBSTRING(@time,7,2) as int)
    set @sec=@sec+(cast(SUBSTRING(@time,4,2) as int))*60
    set @sec=@sec+(cast(SUBSTRING(@time,1,2) as int))*3600
  end

 Return @sec

END
