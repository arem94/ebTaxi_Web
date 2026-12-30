Create FUNCTION [dbo].[Node_GetStRegList] (@stcode int)  
RETURNS varchar(500)
AS  
BEGIN 
  DECLARE @RetStr  as varchar(500)
  set @RetStr=''
  select  @RetStr = case when @RetStr='' then @RetStr else concat(@RetStr,',') end +CAST(TaxiCode as varchar(10)) + case when Jensiat <> 1 then '_' else '' end
  from StRegisterTemp
  left outer join drivers on smartCode = ParNo
  where StrOutDate is null 
  and StationCode=@Stcode
  order by regTime asc,strid asc
 
  Return @RetStr

END
