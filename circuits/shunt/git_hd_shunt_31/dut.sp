* SkyWater gate bank with a resistor ladder and summed output
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_shunt_31 vin out vdd vss
Rt1 ref1 vss 'rk*1k'
${prefix}h1_0 z1 vin vdd vdd ${pmos} ${mir}
${prefix}h1_1 vdd ref1 z1 vdd ${pmos} ${mir}
${prefix}h1_2 vss ref1 h1_7 vss ${nmos} ${width}
${prefix}h1_3 h1_7 vin z1 vss ${nmos} ${width}
Rs1 z1 out 'rk*10k'
Rt2 ref2 ref1 'rk*1k'
${prefix}h7_0 z2 vin vdd vdd ${pmos} ${mir}
${prefix}h7_1 vdd ref2 z2 vdd ${pmos} ${mir}
${prefix}h7_2 vss ref2 h7_7 vss ${nmos} ${width}
${prefix}h7_3 h7_7 vin z2 vss ${nmos} ${width}
Rs2 z2 out 'rk*10k'
Rt3 ref3 ref2 'rk*1k'
${prefix}h13_0 z3 vin vdd vdd ${pmos} ${mir}
${prefix}h13_1 vdd ref3 z3 vdd ${pmos} ${mir}
${prefix}h13_2 vss ref3 h13_7 vss ${nmos} ${width}
${prefix}h13_3 h13_7 vin z3 vss ${nmos} ${width}
Rs3 z3 out 'rk*10k'
Rt4 ref4 ref3 'rk*1k'
${prefix}h19_0 z4 vin vdd vdd ${pmos} ${mir}
${prefix}h19_1 vdd ref4 z4 vdd ${pmos} ${mir}
${prefix}h19_2 vss ref4 h19_7 vss ${nmos} ${width}
${prefix}h19_3 h19_7 vin z4 vss ${nmos} ${width}
Rs4 z4 out 'rk*10k'
Rt5 ref5 ref4 'rk*1k'
${prefix}h25_0 z5 vin vdd vdd ${pmos} ${mir}
${prefix}h25_1 vdd ref5 z5 vdd ${pmos} ${mir}
${prefix}h25_2 vss ref5 h25_7 vss ${nmos} ${width}
${prefix}h25_3 h25_7 vin z5 vss ${nmos} ${width}
Rs5 z5 out 'rk*10k'
Rt6 ref6 ref5 'rk*1k'
${prefix}h31_0 z6 vin vdd vdd ${pmos} ${mir}
${prefix}h31_1 vdd ref6 z6 vdd ${pmos} ${mir}
${prefix}h31_2 vss ref6 h31_7 vss ${nmos} ${width}
${prefix}h31_3 h31_7 vin z6 vss ${nmos} ${width}
Rs6 z6 out 'rk*10k'
Rt7 ref7 ref6 'rk*1k'
${prefix}h37_0 z7 vin vdd vdd ${pmos} ${mir}
${prefix}h37_1 vdd ref7 z7 vdd ${pmos} ${mir}
${prefix}h37_2 vss ref7 h37_7 vss ${nmos} ${width}
${prefix}h37_3 h37_7 vin z7 vss ${nmos} ${width}
Rs7 z7 out 'rk*10k'
Rt8 ref8 ref7 'rk*1k'
${prefix}h43_0 z8 vin vdd vdd ${pmos} ${mir}
${prefix}h43_1 vdd ref8 z8 vdd ${pmos} ${mir}
${prefix}h43_2 vss ref8 h43_7 vss ${nmos} ${width}
${prefix}h43_3 h43_7 vin z8 vss ${nmos} ${width}
Rs8 z8 out 'rk*10k'
Rt9 ref9 ref8 'rk*1k'
${prefix}h49_0 z9 vin vdd vdd ${pmos} ${mir}
${prefix}h49_1 vdd ref9 z9 vdd ${pmos} ${mir}
${prefix}h49_2 vss ref9 h49_7 vss ${nmos} ${width}
${prefix}h49_3 h49_7 vin z9 vss ${nmos} ${width}
Rs9 z9 out 'rk*10k'
Rt10 ref10 ref9 'rk*1k'
${prefix}h55_0 z10 vin vdd vdd ${pmos} ${mir}
${prefix}h55_1 vdd ref10 z10 vdd ${pmos} ${mir}
${prefix}h55_2 vss ref10 h55_7 vss ${nmos} ${width}
${prefix}h55_3 h55_7 vin z10 vss ${nmos} ${width}
Rs10 z10 out 'rk*10k'
Rt11 ref11 ref10 'rk*1k'
${prefix}h61_0 z11 vin vdd vdd ${pmos} ${mir}
${prefix}h61_1 vdd ref11 z11 vdd ${pmos} ${mir}
${prefix}h61_2 vss ref11 h61_7 vss ${nmos} ${width}
${prefix}h61_3 h61_7 vin z11 vss ${nmos} ${width}
Rs11 z11 out 'rk*10k'
Rt12 ref12 ref11 'rk*1k'
${prefix}h67_0 z12 vin vdd vdd ${pmos} ${mir}
${prefix}h67_1 vdd ref12 z12 vdd ${pmos} ${mir}
${prefix}h67_2 vss ref12 h67_7 vss ${nmos} ${width}
${prefix}h67_3 h67_7 vin z12 vss ${nmos} ${width}
Rs12 z12 out 'rk*10k'
Rt13 ref13 ref12 'rk*1k'
${prefix}h73_0 z13 vin vdd vdd ${pmos} ${mir}
${prefix}h73_1 vdd ref13 z13 vdd ${pmos} ${mir}
${prefix}h73_2 vss ref13 h73_7 vss ${nmos} ${width}
${prefix}h73_3 h73_7 vin z13 vss ${nmos} ${width}
Rs13 z13 out 'rk*10k'
Rt14 ref14 ref13 'rk*1k'
${prefix}h79_0 z14 vin vdd vdd ${pmos} ${mir}
${prefix}h79_1 vdd ref14 z14 vdd ${pmos} ${mir}
${prefix}h79_2 vss ref14 h79_7 vss ${nmos} ${width}
${prefix}h79_3 h79_7 vin z14 vss ${nmos} ${width}
Rs14 z14 out 'rk*10k'
Rt15 ref15 ref14 'rk*1k'
${prefix}h85_0 z15 vin vdd vdd ${pmos} ${mir}
${prefix}h85_1 vdd ref15 z15 vdd ${pmos} ${mir}
${prefix}h85_2 vss ref15 h85_7 vss ${nmos} ${width}
${prefix}h85_3 h85_7 vin z15 vss ${nmos} ${width}
Rs15 z15 out 'rk*10k'
Rt16 ref16 ref15 'rk*1k'
${prefix}h91_0 z16 vin vdd vdd ${pmos} ${mir}
${prefix}h91_1 vdd ref16 z16 vdd ${pmos} ${mir}
${prefix}h91_2 vss ref16 h91_7 vss ${nmos} ${width}
${prefix}h91_3 h91_7 vin z16 vss ${nmos} ${width}
Rs16 z16 out 'rk*10k'
Rt17 ref17 ref16 'rk*1k'
${prefix}h97_0 z17 vin vdd vdd ${pmos} ${mir}
${prefix}h97_1 vdd ref17 z17 vdd ${pmos} ${mir}
${prefix}h97_2 vss ref17 h97_7 vss ${nmos} ${width}
${prefix}h97_3 h97_7 vin z17 vss ${nmos} ${width}
Rs17 z17 out 'rk*10k'
Rt18 ref18 ref17 'rk*1k'
${prefix}h103_0 z18 vin vdd vdd ${pmos} ${mir}
${prefix}h103_1 vdd ref18 z18 vdd ${pmos} ${mir}
${prefix}h103_2 vss ref18 h103_7 vss ${nmos} ${width}
${prefix}h103_3 h103_7 vin z18 vss ${nmos} ${width}
Rs18 z18 out 'rk*10k'
Rt19 ref19 ref18 'rk*1k'
${prefix}h109_0 z19 vin vdd vdd ${pmos} ${mir}
${prefix}h109_1 vdd ref19 z19 vdd ${pmos} ${mir}
${prefix}h109_2 vss ref19 h109_7 vss ${nmos} ${width}
${prefix}h109_3 h109_7 vin z19 vss ${nmos} ${width}
Rs19 z19 out 'rk*10k'
Rt20 ref20 ref19 'rk*1k'
${prefix}h115_0 z20 vin vdd vdd ${pmos} ${mir}
${prefix}h115_1 vdd ref20 z20 vdd ${pmos} ${mir}
${prefix}h115_2 vss ref20 h115_7 vss ${nmos} ${width}
${prefix}h115_3 h115_7 vin z20 vss ${nmos} ${width}
Rs20 z20 out 'rk*10k'
Rt21 ref21 ref20 'rk*1k'
${prefix}h121_0 z21 vin vdd vdd ${pmos} ${mir}
${prefix}h121_1 vdd ref21 z21 vdd ${pmos} ${mir}
${prefix}h121_2 vss ref21 h121_7 vss ${nmos} ${width}
${prefix}h121_3 h121_7 vin z21 vss ${nmos} ${width}
Rs21 z21 out 'rk*10k'
Rt22 ref22 ref21 'rk*1k'
${prefix}h127_0 z22 vin vdd vdd ${pmos} ${mir}
${prefix}h127_1 vdd ref22 z22 vdd ${pmos} ${mir}
${prefix}h127_2 vss ref22 h127_7 vss ${nmos} ${width}
${prefix}h127_3 h127_7 vin z22 vss ${nmos} ${width}
Rs22 z22 out 'rk*10k'
Rt23 ref23 ref22 'rk*1k'
${prefix}h133_0 z23 vin vdd vdd ${pmos} ${mir}
${prefix}h133_1 vdd ref23 z23 vdd ${pmos} ${mir}
${prefix}h133_2 vss ref23 h133_7 vss ${nmos} ${width}
${prefix}h133_3 h133_7 vin z23 vss ${nmos} ${width}
Rs23 z23 out 'rk*10k'
Rt24 ref24 ref23 'rk*1k'
${prefix}h139_0 z24 vin vdd vdd ${pmos} ${mir}
${prefix}h139_1 vdd ref24 z24 vdd ${pmos} ${mir}
${prefix}h139_2 vss ref24 h139_7 vss ${nmos} ${width}
${prefix}h139_3 h139_7 vin z24 vss ${nmos} ${width}
Rs24 z24 out 'rk*10k'
Rt25 ref25 ref24 'rk*1k'
${prefix}h145_0 z25 vin vdd vdd ${pmos} ${mir}
${prefix}h145_1 vdd ref25 z25 vdd ${pmos} ${mir}
${prefix}h145_2 vss ref25 h145_7 vss ${nmos} ${width}
${prefix}h145_3 h145_7 vin z25 vss ${nmos} ${width}
Rs25 z25 out 'rk*10k'
Rt26 ref26 ref25 'rk*1k'
${prefix}h151_0 z26 vin vdd vdd ${pmos} ${mir}
${prefix}h151_1 vdd ref26 z26 vdd ${pmos} ${mir}
${prefix}h151_2 vss ref26 h151_7 vss ${nmos} ${width}
${prefix}h151_3 h151_7 vin z26 vss ${nmos} ${width}
Rs26 z26 out 'rk*10k'
Rt27 ref27 ref26 'rk*1k'
${prefix}h157_0 z27 vin vdd vdd ${pmos} ${mir}
${prefix}h157_1 vdd ref27 z27 vdd ${pmos} ${mir}
${prefix}h157_2 vss ref27 h157_7 vss ${nmos} ${width}
${prefix}h157_3 h157_7 vin z27 vss ${nmos} ${width}
Rs27 z27 out 'rk*10k'
Rt28 ref28 ref27 'rk*1k'
${prefix}h163_0 z28 vin vdd vdd ${pmos} ${mir}
${prefix}h163_1 vdd ref28 z28 vdd ${pmos} ${mir}
${prefix}h163_2 vss ref28 h163_7 vss ${nmos} ${width}
${prefix}h163_3 h163_7 vin z28 vss ${nmos} ${width}
Rs28 z28 out 'rk*10k'
Rt29 ref29 ref28 'rk*1k'
${prefix}h169_0 z29 vin vdd vdd ${pmos} ${mir}
${prefix}h169_1 vdd ref29 z29 vdd ${pmos} ${mir}
${prefix}h169_2 vss ref29 h169_7 vss ${nmos} ${width}
${prefix}h169_3 h169_7 vin z29 vss ${nmos} ${width}
Rs29 z29 out 'rk*10k'
Rt30 ref30 ref29 'rk*1k'
${prefix}h175_0 z30 vin vdd vdd ${pmos} ${mir}
${prefix}h175_1 vdd ref30 z30 vdd ${pmos} ${mir}
${prefix}h175_2 vss ref30 h175_7 vss ${nmos} ${width}
${prefix}h175_3 h175_7 vin z30 vss ${nmos} ${width}
Rs30 z30 out 'rk*10k'
Rt31 ref31 ref30 'rk*1k'
${prefix}h181_0 z31 vin vdd vdd ${pmos} ${mir}
${prefix}h181_1 vdd ref31 z31 vdd ${pmos} ${mir}
${prefix}h181_2 vss ref31 h181_7 vss ${nmos} ${width}
${prefix}h181_3 h181_7 vin z31 vss ${nmos} ${width}
Rs31 z31 out 'rk*10k'
Rtop ref31 vdd 'rk*1k'
.ends git_hd_shunt_31
