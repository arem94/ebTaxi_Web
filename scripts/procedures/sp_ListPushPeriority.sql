Create  procedure [dbo].[sp_ListPushPeriority]
AS
BEGIN
  select *,PushSecond,PushAll,ExpTime,ExpTime2,ExpTimeAll,PushTaxi1,StCode,dbo.GetServerTime() as serverTime 
  ,dbo.GetPushStatus(stcode,2) as IsActiveSecodPush,dbo.GetPushStatus(stcode,3) as IsActiveThirdPush
  ,ABS(dbo.DiffMin(dbo.GetServerTime(),ContTime)) as diftime
  from Contacts inner join Moshtarek on(MoshID=MoshCode)
  where (Status=0 or Status=10 or Status=13) 
  and isnull(WaitingAccept,0)=1
end


