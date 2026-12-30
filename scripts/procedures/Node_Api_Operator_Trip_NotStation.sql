Create proc [dbo].[Node_Api_Operator_Trip_NotStation]
@opCode int
AS
BEGIN
	declare @changestchanle int
	declare @fromSt1 int
	declare @fromSt2 int
	declare @toSt1 int
	declare @toSt2 int

	select @changestchanle=isnull(operatorChangeStChanel,-100) from Savabet 

	select @fromSt1=isnull(FromSt,-100),@fromSt2 =isnull(FromSt2,-100),@toSt1=isnull(ToSt,-100),@toSt2=isnull(ToSt2,-100)   from Chanels
	where ChId=@changestchanle

	select 
	stcode as stCode ,
	moshaddr+' '+isnull(moshzang,'') as [address],
	contid as tripCode,
	contdate as callDate,
	ContTime as callTime,
	moshname as custName,
	dbo.GetOpVoiceUrl(@opCode)+isnull(voipId,'') as voipUrl,
	Contacts.UserId as opTel,
	dbo.Node_NormalizePhone( Moshtarek.moshTel) as custTel,
	dbo.Node_NormalizePhone( Moshtarek.MoshZone) as custMobile,
	0 as suggestStCode,
	1 as [changeStType]
    from Contacts inner join Moshtarek on(MoshID=MoshCode)
     left outer join Eshterakat on(EshId=EshCode)
     left outer join manageTaxi.dbo.Users on(User01=Contacts.UserId)
    where (Status=0 or Status=10 or Status=13) 
		and moshCode is not null

	and StCode in(
	 select stid from Stations where StId is not null
	 and ( (stid >=@fromSt1) and (stid<=@toSt1)
	 or    (stid >=@fromSt2) and (stid<=@toSt2) )
	)

	union all 

	select 
	t1.stCode,
	MoshAddr as [address],
	tblWrongStReport.tripCode,
	contdate as callDate,
	ContTime as callTime,
	MoshName as custName,
	dbo.GetOpVoiceUrl(@opCode)+isnull(voipId,'') as voipUrl,
	t1.UserId as opTel,
	dbo.Node_NormalizePhone( Moshtarek.moshTel) as custTel,
	dbo.Node_NormalizePhone( Moshtarek.MoshZone) as custMobile,
	isnull(suggestStCode,0) as suggestStCode,
	2 as [changeStType]

	from tblWrongStReport 
	left outer join ContactsTemp  as t1 on tripCode = t1.contId 
	left outer join Moshtarek on moshId = moshCode
	where contId is not null
	and checked is null
	and datediff(MINUTE,saveDate,getDAte())<4

end

