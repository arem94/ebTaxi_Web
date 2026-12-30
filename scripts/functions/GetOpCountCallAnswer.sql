create function GetOpCountCallAnswer(@date nchar(10),@opCode int)
RETURNS int
as 
begin
	
	declare @count int = 0
	select @count = count(CrId)
	from CreditDebitOperator
	where opCode=@opCode
	and savedate=@date
	and isnull(Expired,0)=0
	and TaskType=1
	group by savedate
	order by savedate
	return @count
end