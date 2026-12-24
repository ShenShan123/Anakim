* Unity feedback around gain 100 and one 1 kHz pole. Compare with the closed-form margin.
.param rid=1 a0=100 c1='1/(2000*3.14159265358979*1000)'
Vone i1 0 0
E1 a1 0 i1 f1 a0
R1 a1 o1 1k
C1 o1 0 c1
E2 b1 0 o1 0 1
Vloop b1 f1 0
Rf f1 0 1k
.option unwrap=1
.ac dec 48 1 1e9
.lstb mode=single vsource=vloop
.measure ac row_id param='rid'
.measure ac phase find lstb(p) when lstb(db)=0 cross=last
.measure ac unity when lstb(db)=0 cross=last
.measure ac dc_db find lstb(db) at=1
.end
