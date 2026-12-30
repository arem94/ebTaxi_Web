Create proc [dbo].[Node_Api_Panel_Report_Verify_Code]
@userCode int
as
begin
	select phoneNumber ,vCode from  tblValidation
	where isnull(isExpire,0) = 0 
	and saveDate >DATEADD(Minute,-15,GETUTCDATE())
	group by phoneNumber,vCode
end