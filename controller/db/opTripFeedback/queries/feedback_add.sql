    begin try
        BEGIN TRANSACTION
            declare @driverCode int 
            declare @smartCode int
            declare @carCode int 
            select @driverCode = taxiCode ,@carCode = KhodroCode ,@smartCode = hoshCode from  contacts where contid = @tripCode 

            declare @activeFeedbackCount int 
            select @activeFeedbackCount = count(*) from  tblTripFeedback where tripCode = @tripCode and finishedTime is null
            if(@activeFeedbackCount>0)
            BEGIN
                select cast(0 as bit) as status ,'این شکایت قبلا ثبت گردیده است' as [message]
            end
            ELSE
            BEGIN

                INSERT INTO [dbo].[tblTripFeedback]
                        ([ratingItems]
                        ,[description]
                        ,[tripCode]
                        ,[driverCode]
                        ,[smartCode]
                        ,[carCode]
                        ,[voiceId]
                        ,[saveUserId]
                        ,[saveTime]
                        ,[callerNumber]
                        ,[startTime]
                        ,[status]
                        ,[score])
                VALUES
                        (@ratingItems
                        ,@description
                        ,@tripCode
                        ,@driverCode
                        ,@smartCode
                        ,@carCode
                        ,@voiceId
                        ,@opCode
                        ,getDate()
                        ,@callerNumber
                        ,getDate()
                        ,0
                        ,@score)

                declare @operatorAutoCalcCahrge int
                select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
                if( isnull(@operatorAutoCalcCahrge,0)=1) 
                begin
                    exec OperatorSetCreditDebitService @opCode,@opCode,5,@tripCode,0,0,'',0
                end 
            
                update tblCallResult set opResult = 11 where voiceId = @voiceId
                select cast(1 as bit) as status ,'با موفقیت ثبت گردید' as [message]

                declare @custMobile varchar(11)
                select @custMobile = tblCustomer.mobile from  contacts
                left outer join tblCustomer on custCode = custId 
                where contid = @tripCode
                
                declare @coName varchar(50)
                select @coName = bisimName from  savabet

                if(@score=1)
                BEGIN
                    insert into tblSms (receiver,msgText) values (@custMobile,concat('مشترک گرامی، از اینکه تجربه خوشایندی را با ',@coName,' داشته‌اید و رضایت خود را با ما در میان گذاشته‌اید، صمیمانه سپاسگزاریم. داشتن مشتریان ارزشمندی چون شما باعث افتخار ماست. بازخورد مثبت شما را به تاکسیران مربوطه منتقل کرده و از ایشان تقدیر و تشکر خواهیم نمود.'))
                    insert into tblSms (receiver,msgText) values (dbo.Node_DriverCode2CarMobile(@driverCode),concat(
                            'تاکسیران گرامی،
                            به شما افتخار می‌کنیم!
                            مشترک ',@coName,'، رضایت و قدردانی خود را از خدمات شایسته شما اعلام کرده است.
                            از تلاش، تعهد و رفتار حرفه‌ای شما صمیمانه سپاسگزاریم.
                            رضایت مسافران، افتخار ماست.
                            با آرزوی سلامتی و موفقیت')
                            )
                END
                ELSE
                BEGIN
                    insert into tblSms (receiver,msgText) values (@custMobile,concat('مشترک گرامی، ضمن عذرخواهی بابت تجربه ناخوشایند شما، گزارش شما در سامانه ',@coName,' ثبت شد. کارشناسان ما در اسرع وقت جهت پیگیری با شما تماس خواهند گرفت.'))
                    insert into tblSms (receiver,msgText) values (dbo.Node_DriverCode2CarMobile(@driverCode),'همکار محترم، یک گزارش شکایت از شما ثبت گردید. کارشناسان ما در اسرع وقت جهت پیگیری با شما تماس خواهند گرفت.')
                END               
            end
        COMMIT TRANSACTION; 
    end try
    begin catch
	    ROLLBACK;
    end catch
