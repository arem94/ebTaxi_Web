Create function [dbo].[AddSeperator](@price decimal(18,2))
Returns nvarchar(100)
as
begin
declare @temp nvarchar(100)
SELECT @temp=  REPLACE(CONVERT(VARCHAR, CONVERT(MONEY, @price), 1), '.00', '') 
return @temp
end
