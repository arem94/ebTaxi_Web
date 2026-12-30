Create FUNCTION [dbo].[NormalizedNationalCode] (@nationalCode  nvarchar(15))  
RETURNS nvarchar(10)
AS  
BEGIN 
    declare @Natonalcode10 varchar(100)
   set @Natonalcode10=ltrim(ltrim(@nationalCode))

   while (len(@Natonalcode10)<10) 
   begin
     set @Natonalcode10='0'+@Natonalcode10
   end
   return @Natonalcode10

END