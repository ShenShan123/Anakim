.subckt gate_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=8
${prefix}2 a enb b vdd ${pmos} ${width} M=8
.ends gate_cell

* Two matched half circuits, ideal transconductors and common-mode reference.
.subckt section vin bp lp cm
Gsum cm bp cur='gmu*1u*(v(vin,cm)-damp*v(bp,cm)-v(lp,cm))'
Gint cm lp cur='gmu*1u*v(bp,cm)'
Cbp bp cm 'cpf*1p'
Clp lp cm 'cpf*1p'
.ends section
.subckt gm_c_biquad ip im op om vdd vss
Xgp ip p vdd vss vdd vss gate_cell
Xgm im m vdd vss vdd vss gate_cell
Rbp p cm 1meg
Rbm m cm 1meg
Ecm cm vss vol='v(vdd)*0.5'
Xp p bp op cm section
Xm m bm om cm section
.ends gm_c_biquad
