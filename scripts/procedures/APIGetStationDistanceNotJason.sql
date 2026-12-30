create proc [dbo].[APIGetStationDistanceNotJason]
@userId int
,@formStationCode int
,@toStationCode int
AS
BEGIN

    declare @id int
	declare @normalDistance int
    declare @trafficallDistance int
    declare @normalDurationTime int
    declare @trafficallDurationTime int

	select top 1 isnull(normalDistance,0) as normalDistance
	,isnull(trafficallDistance,0) as trafficallDistance
	,isnull(normalDurationTime,0) as normalDurationTime
	,isnull(trafficallDurationTime,0) as trafficallDurationTime
	 from StationsDistance where fromStation=@formStationCode and toStation=@toStationCode
	 order by id desc
    
end     


