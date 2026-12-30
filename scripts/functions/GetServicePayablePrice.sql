
create FUNCTION [dbo].[GetServicePayablePrice](@serviceId int)
RETURNS numeric(18,0)
AS
BEGIN
   declare @finished int
   declare @mabSer numeric(18,0)
   declare @mabDef numeric(18,0)
   declare @maxDiscount numeric(18,0)
   declare @perDiscount tinyint
   declare @priceDiscount numeric(18,0)=0

   select @finished=isnull(finished,0),@mabSer=isnull(mabSer,0),@mabDef=isnull(mabdef,0)
   ,@maxDiscount=maxdiscount,@perDiscount=perdiscount from Contacts where ContId=@serviceId

   set @mabSer=isnull(@mabSer,0)
   set @mabdef=isnull(@mabdef,0)
   set @maxDiscount=isnull(@maxDiscount,0)
   set @perDiscount=isnull(@perDiscount,0)

   if isnull(@finished,0)=0 
   begin
     set @priceDiscount=@mabdef-floor(ROUND(dbo.GetDiscountService(@mabdef,@perDiscount,@maxDiscount),3))
   end
   else
   begin
     set @priceDiscount=@mabSer-floor(ROUND(dbo.GetDiscountService(@mabSer,@perDiscount,@maxDiscount),3))
   end
   return isnull(@priceDiscount,0)
END
