Create proc [dbo].[Node_Api_Operator_CurrentAddress]
@telNo varchar(11)
AS
BEGIN
	
	set @telNo = dbo.RemoveFirstZero(@telNo)

	SELECT top 60
	MoshAddr as [address],
	case when isnull(ltrim(rtrim(Moshzone)),'')='' then MoshTel else MoshZone end as  mobile ,
	MoshTel as telNo,
	'' as zang,
	LastSt  as stCode
	FROM Moshtarek 
	where MoshTel=@telNo
	and isarc<>2
	group by MoshAddr,Moshzone,MoshTel,LastSt
	order by count(*) desc

	--WHERE moshId IN (
	--	SELECT MAX (MoshId)
	--	FROM Moshtarek 
	--	where
	--	MoshTel=@telNo
	--	and len(Moshzone)>9 
	--	and isnull(IsArcMob,0)=0 
	--	and IsArc<>2 
	--	GROUP BY MoshAddr) 
	--ORDER BY moshId DESC

end


