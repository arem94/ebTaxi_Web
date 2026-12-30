Create  PROCEDURE [dbo].[Node_Api_Core_Payment_Sep_Done](@resNum uniqueidentifier)
as
begin

update tblPayment 
set isDone = 1,
[statusStr] = 'موفق',
finishedTime = getDate()
where uuid = @resNum

declare @id int
declare @amount int
declare @refNum varchar(100)
declare @payerType varchar(100)
declare @reciverType varchar(100)
declare @payerId varchar(100)
declare @reciverId varchar(100)
select @amount = amount,
@refNum = refrenceNum,
@id = id,
@payerType = payerType,
@payerId = payerId,
@reciverId = reciverId,
@reciverType = reciverType
from tblPayment where uuid = @resNum

if(@payerType = 'DRIVER' )
begin
	declare @driverCode int = cast(@payerId as int)
	exec insertDriverFinance @driverCode,0,@amount,1,0,@resNum,0
end

if(@payerType = 'CUSTOMER' )
begin
	declare @customerCode int = cast(@payerId as int)
	exec insertCustomerFinance @customerCode,0,@amount,1,0,@resNum,0
end


select concat(dbo.AddSeperator(@amount*dbo.GetCurrencyExchangeRate()),dbo.GetCurrencyUnit())  as amount,@refNum as refNum , @resNum as resNum
end


