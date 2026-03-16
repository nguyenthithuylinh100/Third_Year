exec sp_addlogin TranThanhPhong,123
use BT1_TKCSDL
exec sp_adduser TranThanhPhong,TranThanhPhong
grant select on DSHS10A1 to TranThanhPhong with grant option

exec sp_addlogin PhamVanNam,123
use BT1_TKCSDL
exec sp_adduser PhamVanNam,PhamVanNam
grant select on DSHS10A2 to PhamVanNam with grant option