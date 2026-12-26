* SkyWater gate bank with a resistor ladder and summed output
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_shunt_7 vin out vdd vss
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
Rtop ref7 vdd 'rk*1k'
.ends git_hd_shunt_7
