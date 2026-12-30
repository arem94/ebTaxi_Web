Create FUNCTION [dbo].[GetTaximeterStatus] (@serviceCode int)
RETURNS tinyint  AS  
BEGIN 

   declare @SerType tinyint
   declare @istaximetr tinyint
   declare @taximetr tinyint
   declare @softTMEnable tinyint
   declare @taximeterEnableIndisposal tinyint
   set @istaximetr=0

   select @taximetr=isnull(TaxiMetr,0),@taximeterEnableIndisposal=isnull(taximeterEnableIndisposal,0) from Savabet
   
   if (@taximetr=1)
   begin

     if (@taximeterEnableIndisposal=0 )
     begin
       set @istaximetr=1
     end
     else
     begin
      select  @SerType=SerType,@softTMEnable = (case when isnull(Mabdef,0) > 0 then 0 else 1 end) from ContactsTemp where ContId=@serviceCode
	  if (isnull(@SerType,0)<>1)
	   set @istaximetr=1
      if @softTMEnable = 0
		set @istaximetr = 0
	 end

   end
   
   return @istaximetr

END


