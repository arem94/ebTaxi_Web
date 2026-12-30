Create function [dbo].[GetTripStatus] (@tripCode int)
returns int 
as
begin
  declare @isReserve int = 0

  select @isReserve = count(*) from tblReserve
  where tripCode = @tripCode


  declare @status int = -2		
  select 
  @status = case 
  when status=6 --cancel
  then -1  
  when status=0 and ISNULL(taxicode,0)=0 --waiting
  then 0  
  when (ISNULL(taxicode,0)>0) and (Finished=1)  --finished
  then 2
  when ISNULL(taxicode,0)>0 and isnull(arrivedTime,'') = '' and isnull(PUGTime,'') = '' and @isReserve = 1  -- driverAccept
  then 40 
  when ISNULL(taxicode,0)>0 and isnull(arrivedTime,'') = '' and isnull(PUGTime,'') = ''   -- driverAccept
  then 1 
  when ISNULL(taxicode,0)>0 and isnull(PUGTime,'') = ''  -- arrived
  then 4 
  when ISNULL(taxicode,0)>0 and isnull(PUGTime,'') <> ''   -- pug
  then 3 
  End 
  from contacts where  ContId=@tripCode order by contid desc
 
  return @status

end