Create proc [dbo].[Node_Api_Voip_CallNotify_Shortage_Op_List]
@opCount int = -1
AS
BEGIN
	declare @CallNotify_Op_Shortage_Active tinyint = 1
	DECLARE @operators TABLE (opCode INT,mobile varchar(11));
	if(@opCount<3)
	begin
		insert into @operators
		select top 20 user01,user05 from ManageTaxi.dbo.users as t1
		left outer join (select userId,count(*) as cnt from (select top 10000 * from Contacts order by contid desc) as t group by userId) as t2 on t2.userId = user01 
		where isArchive <>1 and isnull(userSip,0) > 0 and isnull(user05,'') <> ''
		and user01 not in  (select userId as cnt from (select top 200 * from Contacts order by contid desc) as t group by userId)
		and isnull(DATEDIFF(MINUTE,lastNotifyCallTime,getDate()),10000) > 40
		and @CallNotify_Op_Shortage_Active = 1
		and  FORMAT(GETDATE(),'HH') < 23 
		and  FORMAT(GETDATE(),'HH') > 6
		order by notifyCallCount asc,t2.cnt desc
		update ManageTaxi.dbo.users set notifyCallCount  = isnull(notifyCallCount,0) +1,lastNotifyCallTime = GETDATE()  where user01 in (select opCode from @operators)
	end
	select * from @operators

END
