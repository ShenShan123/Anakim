* Differential CMOS output stage with AC coupling into the floating 50 ohm load.
.subckt ac_push_pull ip im op om vdd vss
Vbias bg vss 'vd*vb'
Cip ip gp 5p
Cim im gm 5p
Rbp gp bg 50k
Rbm gm bg 50k
${prefix}1 dp gp vss vss ${nmos} ${width} M=8
${prefix}2 dp gp vdd vdd ${pmos} ${mir} M=16
${prefix}3 dm gm vss vss ${nmos} ${width} M=8
${prefix}4 dm gm vdd vdd ${pmos} ${mir} M=16
Cop dp op 20p
Com dm om 20p
.ends ac_push_pull
