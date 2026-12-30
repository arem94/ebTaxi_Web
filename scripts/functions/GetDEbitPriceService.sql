
create  FUNCTION [dbo].[GetDEbitPriceService] (@ServiceId int)
RETURNS int  AS  
BEGIN 
   Declare @Result int=0
   declare @PriceCallDriver int=0
   declare @PriceIntDriver int=0
   declare @khodroCode int
   declare @taxiCode int
   declare @userId int
   declare @AccountingMethod int
   select @AccountingMethod=AccountingMethod from Savabet 
   
   
   select @khodroCode=KhodroCode,@taxiCode=taxicode,@userId=UserId  from contacts where contid=@ServiceId
   select top 1  @PriceCallDriver=PriceCallDriver,@PriceIntDriver=PriceIntDriver from carkhat where Khat2=@taxiCode and CarId=@khodroCode  and KhatId=dbo.getBisimLine() order by FromDate desc
    
   if (isnull(@khodroCode,0)<>0)and(@AccountingMethod=2)
   begin
     if isnull(@userId,0)=0 
	 begin
	   set @Result=isnull(@PriceIntDriver,0)
	 end
	 else
	 begin
	   set @Result=isnull(@PriceCallDriver,0)
	 end
   end

   Return  isnull(@Result,0) 
END

