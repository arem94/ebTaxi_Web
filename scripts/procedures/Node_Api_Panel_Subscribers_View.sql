Create proc [dbo].[Node_Api_Panel_Subscribers_View]
@userCode int,
@sName varchar(50),
@sMobile varchar(11),
@sAddress varchar(200),
@sId int,
@offset int
as
begin
	SELECT [EshId] as [sId]
      ,[EshName] as sName
      ,[EshAddr] as sAddress
      ,[EshClass] as sGrade
      ,[StCode2] as sOriginStCode
      ,[MainMob] as sMobile
      ,[Email]   as sEmail
	  ,COUNT(*) OVER () AS totalCount

	FROM [Eshterakat]
	where 
	([EshName] LIKE '%'+@sName+'%' or isnull(@sName,'')='') 
	and ([MainMob] LIKE '%'+@sMobile+'%'  or isnull(@sMobile,'')='') 
	and ([EshAddr] LIKE '%'+@sAddress+'%'  or isnull(@sAddress,'')='') 
	and ([EshId] = @sId or isnull(@sId,'')='') 
  	order by [EshId] desc  OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY

end