Create FUNCTION [dbo].[Node_IsTrueTime] (@StartTime1 char(8))  
RETURNS bit
AS  
BEGIN 
	declare @result bit = 0
	declare @temp varchar(8) = replace(@StartTime1,' ','')
	if len(@temp)=8
	begin
		declare @partCount int
		select @partCount = sum(case when len([value])=2 then 1 else 0 end)
		from string_split(@temp,':')
		where cast([value] as int)<60
		and cast(subString(@temp,0,3) as int)<24 
		if(@partCount=3)
		begin
			set @result = 1
		end
	end
	 
	return @result
END