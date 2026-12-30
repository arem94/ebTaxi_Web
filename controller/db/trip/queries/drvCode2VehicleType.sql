declare @carCode int = dbo.Node_driverCode2carcode(@driverCode)
select carClass as class,degree as degree from  Khodro
left outer join CarType on CType = CarType.TCode
where id = @carCode

