Create proc [dbo].[Node_Api_Operator_CurrentDestAddress]
@telNo varchar(11)
AS
BEGIN
	
	set @telNo = dbo.RemoveFirstZero(@telNo)

	SELECT top 60
	maghsad as [address],
	case when isnull(ltrim(rtrim(Moshzone)),'')='' then MoshTel else MoshZone end as  mobile ,
	MoshTel as telNo,
	'' as zang,
	stcode2  as stCode
	FROM Contacts
	left outer join Moshtarek on moshCode= moshId
	where MoshTel=@telNo
	and isnull(maghsad,'')<>''
	group by maghsad,Moshzone,MoshTel,stcode2
	order by count(*) desc

end