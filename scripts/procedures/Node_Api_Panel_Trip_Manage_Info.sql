Create proc [dbo].[Node_Api_Panel_Trip_Manage_Info]
@chanel int = 0
as
begin
	begin try
		declare @autoFreeTripEnable tinyint = 0
		select @autoFreeTripEnable = FreeService from  Savabet

		select @autoFreeTripEnable as autoFreeTripEnable 

	end try
	begin catch	
	end catch
end
