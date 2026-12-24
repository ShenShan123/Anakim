* Gain 100, a 1 kHz pole and a 500 kHz resonance with Q = 10. The loop gain crosses unity three times.
.param rid=1 pi=3.14159265358979 c1='1/(2000*pi*1000)' c2=1n l2='1/((2*pi*500k)*(2*pi*500k)*c2)' r2='sqrt(l2/c2)/10'
E1 a 0 0 fb 100
R1 a b 1k
C1 b 0 c1
E2 c 0 b 0 1
R2 c d r2
L2 d e l2
C2 e 0 c2
E3 out 0 e 0 1
Vloop out fb 0
Rf fb 0 1k
.option unwrap=1
.ac dec 48 1 1e9
.lstb mode=single vsource=vloop
.measure ac row_id param='rid'
.measure ac first find lstb(p) when lstb(db)=0 cross=1
.measure ac phase find lstb(p) when lstb(db)=0 cross=last
.measure ac cross_db find lstb(db) when lstb(p)=0 cross=1
.end
