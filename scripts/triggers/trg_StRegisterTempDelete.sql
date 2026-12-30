Create Trigger dbo.[trgStregisterTempDelete] on [dbo].[StRegisterTemp]
For Delete 
As
Begin
    update StRegister
    set 
         StrOutDate = dbo.Node_2ShamsiDate(getDate())
        ,StrOutTime = dbo.Node_2Time(getDate())
    From StRegister
    inner join 
        deleted on deleted.sTRid = StRegister.StRId
     	where StRegister.StrOutTime is null

End