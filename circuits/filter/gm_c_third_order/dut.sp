.subckt gate_cell a b en enb vdd vss
${prefix}1 a en b vss ${nmos} ${width} M=8
${prefix}2 a enb b vdd ${pmos} ${width} M=8
.ends gate_cell

* Buffered RC input pole ahead of a leaky two-integrator section.
.subckt section vin bp lp cm
Rin vin pre '0.5meg/gmu'
Cin pre cm 'cpf*1p'
Gsum cm bp cur='gmu*1u*(v(pre,cm)-damp*v(bp,cm)-v(lp,cm))'
Gint cm lp cur='gmu*1u*v(bp,cm)'
Cbp bp cm 'cpf*1p'
Clp lp cm 'cpf*1p'
Rbp bp cm 1g
Rlp lp cm 1g
.ends section
.subckt gm_c_third_order ip im op om vdd vss
Xgp ip p vdd vss vdd vss gate_cell
Xgm im m vdd vss vdd vss gate_cell
Rbp p cm 1meg
Rbm m cm 1meg
Ecm cm vss vol='v(vdd)*0.5'
Xp p bp op cm section
Xm m bm om cm section
.ends gm_c_third_order
