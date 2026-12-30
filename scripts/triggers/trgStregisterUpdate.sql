Create TRIGGER [dbo].[trgStregisterUpdate] ON [dbo].[StRegister] 
FOR UPDATE
AS
    declare @StRId  int
	declare @StrInTime char(8)
	declare @StrOutDate char(10)
	declare @StrOutTime char(8)	
	declare @ExitType	tinyint	

    select @StrInTime=i.StrInTime
	,@StRId=i.StRId 
	,@StrOutDate=i.StrOutDate
	,@StrOutTime=i.StrOutTime
	,@ExitType=i.ExitType
	from inserted i;	
	
--	if update(Status)
	 update StRegisterTemp set
	 StrOutDate=@StrOutDate
	,StrOutTime=@StrOutTime
	,ExitType=@ExitType

	 where StRId=@StRId
	