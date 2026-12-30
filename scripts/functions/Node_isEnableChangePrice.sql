Create FUNCTION [dbo].[Node_isEnableChangePrice](@tripCode int)
returns tinyint as
begin 
  declare @enableChangePrice tinyint
  select  @enableChangePrice= isnull(enableChangePrice,0) from savabet
  return @enableChangePrice
end