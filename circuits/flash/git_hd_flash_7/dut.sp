* SkyWater gate bank with a resistor ladder and summed output
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_flash_7 vin out vdd vss
Rt1 ref1 vss 'rk*1k'
Ecmp1 x1 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref1)/vd))'
${prefix}h2_0 vss x1 raw1 vss ${nmos} ${width}
${prefix}h2_1 vdd x1 raw1 vdd ${pmos} ${mir}
${prefix}h4_0 vss h4_6 z1 vss ${nmos} ${width}
${prefix}h4_1 h4_6 raw1 vdd vdd ${pmos} ${mir}
${prefix}h4_2 h4_6 raw1 vss vss ${nmos} ${width}
${prefix}h4_3 vdd h4_6 z1 vdd ${pmos} ${mir}
Rs1 z1 out 'rk*10k'
Rt2 ref2 ref1 'rk*1k'
Ecmp2 x2 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref2)/vd))'
${prefix}h11_0 vss x2 raw2 vss ${nmos} ${width}
${prefix}h11_1 vdd x2 raw2 vdd ${pmos} ${mir}
${prefix}h13_0 vss h13_6 z2 vss ${nmos} ${width}
${prefix}h13_1 h13_6 raw2 vdd vdd ${pmos} ${mir}
${prefix}h13_2 h13_6 raw2 vss vss ${nmos} ${width}
${prefix}h13_3 vdd h13_6 z2 vdd ${pmos} ${mir}
Rs2 z2 out 'rk*10k'
Rt3 ref3 ref2 'rk*1k'
Ecmp3 x3 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref3)/vd))'
${prefix}h20_0 vss x3 raw3 vss ${nmos} ${width}
${prefix}h20_1 vdd x3 raw3 vdd ${pmos} ${mir}
${prefix}h22_0 vss h22_6 z3 vss ${nmos} ${width}
${prefix}h22_1 h22_6 raw3 vdd vdd ${pmos} ${mir}
${prefix}h22_2 h22_6 raw3 vss vss ${nmos} ${width}
${prefix}h22_3 vdd h22_6 z3 vdd ${pmos} ${mir}
Rs3 z3 out 'rk*10k'
Rt4 ref4 ref3 'rk*1k'
Ecmp4 x4 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref4)/vd))'
${prefix}h29_0 vss x4 raw4 vss ${nmos} ${width}
${prefix}h29_1 vdd x4 raw4 vdd ${pmos} ${mir}
${prefix}h31_0 vss h31_6 z4 vss ${nmos} ${width}
${prefix}h31_1 h31_6 raw4 vdd vdd ${pmos} ${mir}
${prefix}h31_2 h31_6 raw4 vss vss ${nmos} ${width}
${prefix}h31_3 vdd h31_6 z4 vdd ${pmos} ${mir}
Rs4 z4 out 'rk*10k'
Rt5 ref5 ref4 'rk*1k'
Ecmp5 x5 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref5)/vd))'
${prefix}h38_0 vss x5 raw5 vss ${nmos} ${width}
${prefix}h38_1 vdd x5 raw5 vdd ${pmos} ${mir}
${prefix}h40_0 vss h40_6 z5 vss ${nmos} ${width}
${prefix}h40_1 h40_6 raw5 vdd vdd ${pmos} ${mir}
${prefix}h40_2 h40_6 raw5 vss vss ${nmos} ${width}
${prefix}h40_3 vdd h40_6 z5 vdd ${pmos} ${mir}
Rs5 z5 out 'rk*10k'
Rt6 ref6 ref5 'rk*1k'
Ecmp6 x6 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref6)/vd))'
${prefix}h47_0 vss x6 raw6 vss ${nmos} ${width}
${prefix}h47_1 vdd x6 raw6 vdd ${pmos} ${mir}
${prefix}h49_0 vss h49_6 z6 vss ${nmos} ${width}
${prefix}h49_1 h49_6 raw6 vdd vdd ${pmos} ${mir}
${prefix}h49_2 h49_6 raw6 vss vss ${nmos} ${width}
${prefix}h49_3 vdd h49_6 z6 vdd ${pmos} ${mir}
Rs6 z6 out 'rk*10k'
Rt7 ref7 ref6 'rk*1k'
Ecmp7 x7 vss vol='0.5*v(vdd)*(1-tanh(20*v(vin,ref7)/vd))'
${prefix}h56_0 vss x7 raw7 vss ${nmos} ${width}
${prefix}h56_1 vdd x7 raw7 vdd ${pmos} ${mir}
${prefix}h58_0 vss h58_6 z7 vss ${nmos} ${width}
${prefix}h58_1 h58_6 raw7 vdd vdd ${pmos} ${mir}
${prefix}h58_2 h58_6 raw7 vss vss ${nmos} ${width}
${prefix}h58_3 vdd h58_6 z7 vdd ${pmos} ${mir}
Rs7 z7 out 'rk*10k'
Rtop ref7 vdd 'rk*1k'
.ends git_hd_flash_7
