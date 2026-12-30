Create proc [dbo].[Node_Api_Panel_Trip_Uncancel]
@userCode int =0 ,
@tripCode int = 0
as
begin
	update Contacts set status=1 
	,dest=null
    ,Finished=0
    ,Finishdate=null
    ,FinishTime=null
     where contid=@tripCode
	 declare @driverCode int 
	 select @driverCode = taxiCode from  ContactsTemp where contid = @tripCode 
	 declare @msg varchar(500)  = Concat('{"type":',6,',"result":',1,',"msg":"'+'همکار گرامی سفر',@tripCode,' مجدد به شما تعلق گرفت'+'"}')
	exec dbo.Node_Api_Core_Driver_Message_Send @receiver = @driverCode,@msgText = @msg,@ttl = 120


	 UPDATE stRegister 
     SET stroutdate = dbo.Node_2ShamsiDate(Getdate()), 
         strouttime = dbo.Node_2Time(getDate()),
         tripCode=@tripCode,
		 exitType=0
     WHERE stroutdate IS NULL 
     AND taxicode = @driverCode 


	 UPDATE stRegisterTemp 
     SET stroutdate = dbo.Node_2ShamsiDate(Getdate()), 
         strouttime = dbo.Node_2Time(getDate()),
         tripCode=@tripCode,
		 exitType=0
     WHERE stroutdate IS NULL 
     AND taxicode = @driverCode 

	select 1 as status,'با موفقیت به راننده بازگشت' as msg
end


