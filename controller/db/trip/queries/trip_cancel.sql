   update Contacts set 
    status=6 
	,dest=' كنسل توسط '
    ,Finished=1
    ,Finishdate=dbo.FN_MiladiToShamsi(GETDATE()) 
    ,FinishTime=convert(char(8),CONVERT(time,GETDATE())) 
     where contid=@tripCode