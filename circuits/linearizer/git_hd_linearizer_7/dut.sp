* SkyWater gate bank with a resistor ladder and summed output
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_linearizer_7 vin out vdd vss
Rt1 ref1 vss 'rk*1k'
Ri1 vin x1 'rk*10k'
Rf1 x1 y1 'rk*15k'
Rb1 x1 ref1 'rk*30k'
${prefix}h4_0 vss x1 y1 vss ${nmos} ${width}
${prefix}h4_1 vdd x1 y1 vdd ${pmos} ${mir}
${prefix}h6_0 vss y1 z1 vss ${nmos} ${width}
${prefix}h6_1 vdd y1 z1 vdd ${pmos} ${mir}
Rs1 z1 out 'rk*10k'
Rt2 ref2 ref1 'rk*1k'
Ri2 vin x2 'rk*10k'
Rf2 x2 y2 'rk*15k'
Rb2 x2 ref2 'rk*30k'
${prefix}h13_0 vss x2 y2 vss ${nmos} ${width}
${prefix}h13_1 vdd x2 y2 vdd ${pmos} ${mir}
${prefix}h15_0 vss y2 z2 vss ${nmos} ${width}
${prefix}h15_1 vdd y2 z2 vdd ${pmos} ${mir}
Rs2 z2 out 'rk*10k'
Rt3 ref3 ref2 'rk*1k'
Ri3 vin x3 'rk*10k'
Rf3 x3 y3 'rk*15k'
Rb3 x3 ref3 'rk*30k'
${prefix}h22_0 vss x3 y3 vss ${nmos} ${width}
${prefix}h22_1 vdd x3 y3 vdd ${pmos} ${mir}
${prefix}h24_0 vss y3 z3 vss ${nmos} ${width}
${prefix}h24_1 vdd y3 z3 vdd ${pmos} ${mir}
Rs3 z3 out 'rk*10k'
Rt4 ref4 ref3 'rk*1k'
Ri4 vin x4 'rk*10k'
Rf4 x4 y4 'rk*15k'
Rb4 x4 ref4 'rk*30k'
${prefix}h31_0 vss x4 y4 vss ${nmos} ${width}
${prefix}h31_1 vdd x4 y4 vdd ${pmos} ${mir}
${prefix}h33_0 vss y4 z4 vss ${nmos} ${width}
${prefix}h33_1 vdd y4 z4 vdd ${pmos} ${mir}
Rs4 z4 out 'rk*10k'
Rt5 ref5 ref4 'rk*1k'
Ri5 vin x5 'rk*10k'
Rf5 x5 y5 'rk*15k'
Rb5 x5 ref5 'rk*30k'
${prefix}h40_0 vss x5 y5 vss ${nmos} ${width}
${prefix}h40_1 vdd x5 y5 vdd ${pmos} ${mir}
${prefix}h42_0 vss y5 z5 vss ${nmos} ${width}
${prefix}h42_1 vdd y5 z5 vdd ${pmos} ${mir}
Rs5 z5 out 'rk*10k'
Rt6 ref6 ref5 'rk*1k'
Ri6 vin x6 'rk*10k'
Rf6 x6 y6 'rk*15k'
Rb6 x6 ref6 'rk*30k'
${prefix}h49_0 vss x6 y6 vss ${nmos} ${width}
${prefix}h49_1 vdd x6 y6 vdd ${pmos} ${mir}
${prefix}h51_0 vss y6 z6 vss ${nmos} ${width}
${prefix}h51_1 vdd y6 z6 vdd ${pmos} ${mir}
Rs6 z6 out 'rk*10k'
Rt7 ref7 ref6 'rk*1k'
Ri7 vin x7 'rk*10k'
Rf7 x7 y7 'rk*15k'
Rb7 x7 ref7 'rk*30k'
${prefix}h58_0 vss x7 y7 vss ${nmos} ${width}
${prefix}h58_1 vdd x7 y7 vdd ${pmos} ${mir}
${prefix}h60_0 vss y7 z7 vss ${nmos} ${width}
${prefix}h60_1 vdd y7 z7 vdd ${pmos} ${mir}
Rs7 z7 out 'rk*10k'
Rtop ref7 vdd 'rk*1k'
.ends git_hd_linearizer_7
