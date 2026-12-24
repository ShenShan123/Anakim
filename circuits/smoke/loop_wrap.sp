* Unity feedback around gain 20 and four equal 1 kHz poles. Both margins must be negative without wrapping.
.param rid=1 c1='1/(2000*3.14159265358979*1000)'
Vin in 0 0
E1 a 0 in fb 20
R1 a b 1k
C1 b 0 c1
E2 c 0 b 0 1
R2 c d 1k
C2 d 0 c1
E3 e 0 d 0 1
R3 e f 1k
C3 f 0 c1
E4 g 0 f 0 1
R4 g h 1k
C4 h 0 c1
E5 out 0 h 0 1
Vloop out fb 0
Rf fb 0 1k
.option unwrap=1
.ac dec 48 1 1e9
.lstb mode=single vsource=vloop
.measure ac row_id param='rid'
.measure ac phase find lstb(p) when lstb(db)=0 cross=last
.measure ac cross_db find lstb(db) when lstb(p)=0 cross=1
.end
