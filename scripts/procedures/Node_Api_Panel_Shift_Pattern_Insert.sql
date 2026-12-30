Create proc [dbo].[Node_Api_Panel_Shift_Pattern_Insert]
@userCode int,
@shiftCode int,
@shiftGroupCode NVarchar(2000),
@dayNumber int,
@forcePresence bit,
@forceAbsence bit,
@forceAbsenceAtOtherTimes bit
as
begin

	declare @isAllow int = 1;

	if exists (
		select 1
		from tblShiftPattern sp
		join STRING_SPLIT(@shiftGroupCode, ',') sg
			on sp.shiftGroupCode = CAST(sg.value AS int)
		where sp.dayNumber = @dayNumber
		  and sp.shiftCode = @shiftCode
		  and (
				(isnull(@forcePresence,0) = 1 and (sp.forceAbsence = 1 or sp.forcePresence = 1))
			 or (isnull(@forceAbsence,0) = 1 and (sp.forcePresence = 1 or sp.forceAbsence = 1))
		  )
	)
	begin
		set @isAllow = 0;
	end

	if(@isAllow = 1)
	begin
		insert into tblShiftPattern (shiftCode,shiftGroupCode,dayNumber,forcePresence,forceAbsence,forceAbsenceAtOtherTimes)
		select @shiftCode,cast([value] as int),@dayNumber,@forcePresence,@forceAbsence,@forceAbsenceAtOtherTimes from  String_split(@shiftGroupCode	,',')
		
		select 1 as status ,'با موفقیت افزوده شد' as msg
	end
	else
	begin
		select 0 as status ,'این رکورد تکراری یا مخالف شروط دیگر است' as msg

	end

end