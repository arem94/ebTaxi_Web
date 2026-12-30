Create  proc [dbo].[Node_Api_Panel_Trip_Cancel_Reject]
@userCode int =0 ,
@tripCode int = 0
as
begin
      
     declare @carcode int
	 declare @driverCode int
	 declare @message varchar(150)
	 declare @message2 varchar(150)
	 declare @coName varchar(70)
	 declare @canceled int

	 select @coName=trim(Coname) from Company where Coid=1

	 set @message='{"type":0,"msg":" همکار گرامی سرویس پیگیری شد ، لطفا منتظر بمانید "}'
	 set @message2='همکار گرامی سرویس پیگیری شد ، لطفا منتظر بمانید'

	 if (isnull(@coName,'')='تاکسي هوشمند 1828 اراک') 
	 begin
	    set @message='{"type":0,"msg":"همکار گرامی سرویس پیگیری شد. لطفا منتظر بمانید(سریعا با مسافر تماس بگیرید)"}'
	    set @message2='همکار گرامی سرویس پیگیری شد. لطفا منتظر بمانید(سریعا با مسافر تماس بگیرید)'
	 end

	 select @canceled=canceled from Contacts where ContId=isnull(@tripCode,0)

	 if isnull(@canceled,0)<>0 
	 begin
	   select @driverCode=taxicode,@carcode=khodrocode from Contacts where ContId=@canceled

		 set @driverCode=isnull(@driverCode,0)
    
		 exec Node_Api_Core_Driver_Message_Send @driverCode,@message,120

			 update Contacts set status=6,taxicode=@driverCode
			 ,SendDate=dbo.GetServerDate()
			 ,SendTime=dbo.GetServerTime()
			 ,UserChId=@userCode
			 ,ChCode=0
			 ,KhodroCode=@carcode
			 where ContId=@tripCode
      end

	select 1 as status,'فرم با موفقیت پیگیری شد'  as msg

end


