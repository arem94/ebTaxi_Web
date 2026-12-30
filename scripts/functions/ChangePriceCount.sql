
create  function [dbo].[ChangePriceCount](
@tripcode int
)
RETURNS  int
As
begin
  declare @chCount int=0
  select @chCount=count(id) from ContactsPriceLog where tripCode=@tripcode
  return   isnull(@chCount,0)
end

