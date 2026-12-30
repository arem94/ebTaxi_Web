Create proc [dbo].[Node_Api_Operator_Archive_Address]
@tel varchar(10),			
@address varchar(200),
@station int
AS
BEGIN
   update moshtarek set isarc=2 where moshTel=@tel
   and MoshAddr=@address
   and isnull(LastSt,0)=@station			
end
