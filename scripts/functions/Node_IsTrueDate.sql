Create FUNCTION [dbo].[Node_IsTrueDate] (@Date char(10))  
RETURNS bit
AS  
BEGIN 
	declare @result bit = 0
	declare @temp varchar(10) = replace(@Date,' ','')
	if len(@temp)=10
	begin
		declare @partCount int
		select @partCount = sum(case when len([value])=2 or len([value])=4 then 1 else 0 end)
		from string_split(@temp,'/')
		where cast([value] as int)<=31
		or cast([value] as int)>=1000
		if(@partCount=3)
		begin
			set @result = 1
		end
	end
	 
	return @result
END