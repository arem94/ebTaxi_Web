 begin try
    begin transaction;

        update tblTripFeedbackActor set
            actionTime = getDate(),
            actionType = @actionType,
            [description] = @description
        where opCode = @opCode 
        and feedbackCode = @feedbackCode 
        and actionTime is null
    
        if(@actionType = 3)
        begin
            update [dbo].[tblTripFeedback] 
            set 
                startTime = dateadd(hour,2,getDate()) 
                ,retryCount = isnull(retryCount,0)+1
                ,status = 2
            where id = @feedbackCode
        end
        ELSE
        BEGIN
            update tblTripFeedback set finishedTime = getDate(),status = 10 where id = @feedbackCode
        END
        
        declare @operatorAutoCalcCahrge int
        
        select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
        if( isnull(@operatorAutoCalcCahrge,0)=1) 
        begin
            exec OperatorSetCreditDebitService @opCode,@opCode,10,@feedbackCode,0,0,'',0
        end     
        
        select cast(1 as bit) as status ,'با موفقیت ثبت گردید' as [message]
        
    commit transaction;
 end try
 begin catch
     rollback;
 end catch