Create proc [dbo].[Node_Api_Voip_AddRing]
@number varchar(15)
,@uniqueId varchar(30)
AS
BEGIN
    declare @codeCity varchar(6)
    declare @0codeCity varchar(6)
	select @0codeCity=PerCodeCity from Savabet
    set @codeCity=SUBSTRING(@0codeCity,2,(len(@0codeCity-1)))  

    declare @num2 varchar(20)
    set @num2=@Number;

	if (substring(@num2,1,6)='0098'+@codeCity)
	begin
	   set @num2=substring(@num2,7,len(@num2)-6)
	end
	if (substring(@num2,1,5)='+98'+@codeCity)
	begin
	   set @num2=substring(@num2,6,len(@num2)-5)
	end
	if (substring(@num2,1,4)='0098')
	begin
	   set @num2=substring(@num2,5,len(@num2)-4)
	end
	if (substring(@num2,1,3)=@0codeCity)
	begin
	   set @num2=substring(@num2,4,len(@num2)-3)
	end
	if (substring(@num2,1,2)=@codeCity)
	begin
	   set @num2=substring(@num2,3,len(@num2)-2)
	end
	if (substring(@num2,1,3)='+98')
	begin
	   set @num2=substring(@num2,4,len(@num2)-3)
	end
	if (substring(@num2,1,2)='00')
	begin
	   set @num2=substring(@num2,3,len(@num2)-2)
	end
	if (substring(@num2,1,2)='98')
	begin
	   set @num2=substring(@num2,3,len(@num2)-2)
	end
	if (substring(@num2,1,1)='0')
	begin
	   set @num2=substring(@num2,2,len(@num2)-1)
	end
	if (substring(@num2,1,2)='09')
	begin
	   set @num2=substring(@num2,1,len(@num2)-1)
	end


  declare @eshid int
  declare @eshname varchar(50)
  select top 1 @eshid=EshId,@eshname=EshName from Eshterakat inner join EshTels on(EshCode=EshId) where EshTel=@num2 or MainMob=@num2
  
  if isnull(@eshid,0)=0
  begin 
    set @eshid=0
    set @eshname='نا مشخص'
    select top 1 @eshname=MoshName from Moshtarek where MoshTel=@num2 or MoshZone=@num2 order by MoshId desc
  end  
  INSERT INTO [RingLogs]
           (RTel
		    ,[saveDate]
           ,[saveTime]
           ,RName
           ,Eshcode
		   ,Uniqueid)
     VALUES
           (@num2
		    ,dbo.FN_MiladiToShamsi(GETDATE())
           ,convert(char(5),CONVERT(time,GETDATE()))
           ,@eshname
		   ,@eshid
		   ,@Uniqueid)
	select 1 as [status],'' as msg


END
