Create FUNCTION [dbo].[GetPercentTaxi] (@taxicode int,@IsInternetService int)
RETURNS int  AS  
BEGIN 
   Declare @Result int
   declare @PercentCallDriver int
   declare @PercentIntDriver int

   declare @AccountingMethod int
   select @AccountingMethod=AccountingMethod from Savabet 

   if isnull(@AccountingMethod,0)=0 
   begin
     set @Result=0
   end
   else
   if @AccountingMethod=1
   begin
       select @PercentCallDriver=PercentCall,@PercentIntDriver=PercentInt from Savabet 
	  
	   if (isnull(@IsInternetService,0)=0)
	   begin 
		 set @Result=isnull(@PercentCallDriver,0) 
	   end
	   else
	   begin 
		 set @Result=isnull(@PercentIntDriver,0) 
	   end
   end
   else
   if @AccountingMethod=2
   begin
      select top 1  @PercentCallDriver=PercentCallDriver,@PercentIntDriver=PercentIntDriver from carkhat where Khat2=@taxicode  and KhatId=dbo.getBisimLine() and toDate is  null order by FromDate desc
	   if (isnull(@IsInternetService,0)=0)
	   begin 
		 set @Result=isnull(@PercentCallDriver,0) 
	   end
	   else
	   begin 
		 set @Result=isnull(@PercentIntDriver,0) 
	   end
   end
 
   Return  isnull(@Result,0) 
END

