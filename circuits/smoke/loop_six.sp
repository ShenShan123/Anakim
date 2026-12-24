* Unity feedback around gain 1e5 and six equal 1 kHz poles. The phase margin is below -180 degrees.
.param rid=1 c1='1/(2000*3.14159265358979*1000)'
E1 a1 0 0 fb 100k
R1 a1 b1 1k
C1 b1 0 c1
E2 a2 0 b1 0 1
R2 a2 b2 1k
C2 b2 0 c1
E3 a3 0 b2 0 1
R3 a3 b3 1k
C3 b3 0 c1
E4 a4 0 b3 0 1
R4 a4 b4 1k
C4 b4 0 c1
E5 a5 0 b4 0 1
R5 a5 b5 1k
C5 b5 0 c1
E6 a6 0 b5 0 1
R6 a6 b6 1k
C6 b6 0 c1
E7 out 0 b6 0 1
Vloop out fb 0
Rf fb 0 1k
.option unwrap=1
.ac dec 48 1 1e9
.lstb mode=single vsource=vloop
.measure ac row_id param='rid'
.measure ac phase find lstb(p) when lstb(db)=0 cross=last
.measure ac cross_db find lstb(db) when lstb(p)=0 cross=1
.end
