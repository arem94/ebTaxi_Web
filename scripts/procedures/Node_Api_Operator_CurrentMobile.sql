Create proc [dbo].[Node_Api_Operator_CurrentMobile]
@telNo varchar(11)
AS
BEGIN

	set @telNo = dbo.RemoveFirstZero(@telNo)
    select distinct top 10 (Moshzone)  as telNo
	from Moshtarek 
	where MoshTel=@telNo
    and len(Moshzone)>9 
	and isnull(IsArcMob,0)=0
	and IsArc<>2 
 
end

