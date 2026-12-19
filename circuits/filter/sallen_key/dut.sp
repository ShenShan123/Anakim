.subckt gate_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=8
${prefix}2 a enb b vdd ${pmos} ${width} M=8
.ends gate_cell

* Unity follower with positive capacitive feedback. Sense the band-pass drop across R2.
.subckt section vin bp lp cm
R1 vin junction '1meg/gmu'
R2 junction x '1meg/gmu'
C1 junction lp '2*cpf*1p/damp'
C2 x cm '0.5*cpf*1p*damp'
Ebp bp cm vol='v(junction,x)'
Rbp bp cm 1meg
Ebuf lp cm vol='v(x,cm)'
.ends section
.subckt sallen_key ip im op om vdd vss
Xgp ip p vdd vss vdd vss gate_cell
Xgm im m vdd vss vdd vss gate_cell
Rbp p cm 1meg
Rbm m cm 1meg
Ecm cm vss vol='v(vdd)*0.5'
Xp p bp op cm section
Xm m bm om cm section
.ends sallen_key
