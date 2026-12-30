Create PROCEDURE [dbo].[Node_Api_Operator_Accessibility] (@tariffCode int = 0,@classCode int = 0) 
AS 
BEGIN
	
	if(@classCode = 0)
	begin
		select @classCode = classCode from tblTariff 
		where tId = @tariffCode
	end
	select id,title,isnull(withoutDestination,0)  as withoutDestination from tblAccessibilities
	where showOperator = 1
	and 
	(classCode is null or isnull(@classCode,0) = 0 or @classCode in (select value from string_split(classCode,',')))
	order by sortOrder desc
end
