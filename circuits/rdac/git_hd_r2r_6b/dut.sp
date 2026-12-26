* Six-bit R-2R network with buffered normalized code
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_r2r_6b vin out vdd vss
Ebit0 b0 vss vol='vd*(floor(2*v(vin)/vd+0.001)-2*floor(1*v(vin)/vd+0.001))'
${prefix}h1_0 vss h1_6 y0 vss ${nmos} ${width}
${prefix}h1_1 h1_6 b0 vdd vdd ${pmos} ${mir}
${prefix}h1_2 h1_6 b0 vss vss ${nmos} ${width}
${prefix}h1_3 vdd h1_6 y0 vdd ${pmos} ${mir}
Rbit0 out y0 'rk*2k'
Rseg0 out tap1 'rk*1k'
Ebit1 b1 vss vol='vd*(floor(4*v(vin)/vd+0.001)-2*floor(2*v(vin)/vd+0.001))'
${prefix}h8_0 vss h8_6 y1 vss ${nmos} ${width}
${prefix}h8_1 h8_6 b1 vdd vdd ${pmos} ${mir}
${prefix}h8_2 h8_6 b1 vss vss ${nmos} ${width}
${prefix}h8_3 vdd h8_6 y1 vdd ${pmos} ${mir}
Rbit1 tap1 y1 'rk*2k'
Rseg1 tap1 tap2 'rk*1k'
Ebit2 b2 vss vol='vd*(floor(8*v(vin)/vd+0.001)-2*floor(4*v(vin)/vd+0.001))'
${prefix}h15_0 vss h15_6 y2 vss ${nmos} ${width}
${prefix}h15_1 h15_6 b2 vdd vdd ${pmos} ${mir}
${prefix}h15_2 h15_6 b2 vss vss ${nmos} ${width}
${prefix}h15_3 vdd h15_6 y2 vdd ${pmos} ${mir}
Rbit2 tap2 y2 'rk*2k'
Rseg2 tap2 tap3 'rk*1k'
Ebit3 b3 vss vol='vd*(floor(16*v(vin)/vd+0.001)-2*floor(8*v(vin)/vd+0.001))'
${prefix}h22_0 vss h22_6 y3 vss ${nmos} ${width}
${prefix}h22_1 h22_6 b3 vdd vdd ${pmos} ${mir}
${prefix}h22_2 h22_6 b3 vss vss ${nmos} ${width}
${prefix}h22_3 vdd h22_6 y3 vdd ${pmos} ${mir}
Rbit3 tap3 y3 'rk*2k'
Rseg3 tap3 tap4 'rk*1k'
Ebit4 b4 vss vol='vd*(floor(32*v(vin)/vd+0.001)-2*floor(16*v(vin)/vd+0.001))'
${prefix}h29_0 vss h29_6 y4 vss ${nmos} ${width}
${prefix}h29_1 h29_6 b4 vdd vdd ${pmos} ${mir}
${prefix}h29_2 h29_6 b4 vss vss ${nmos} ${width}
${prefix}h29_3 vdd h29_6 y4 vdd ${pmos} ${mir}
Rbit4 tap4 y4 'rk*2k'
Rseg4 tap4 tap5 'rk*1k'
Ebit5 b5 vss vol='vd*(floor(64*v(vin)/vd+0.001)-2*floor(32*v(vin)/vd+0.001))'
${prefix}h36_0 vss h36_6 y5 vss ${nmos} ${width}
${prefix}h36_1 h36_6 b5 vdd vdd ${pmos} ${mir}
${prefix}h36_2 h36_6 b5 vss vss ${nmos} ${width}
${prefix}h36_3 vdd h36_6 y5 vdd ${pmos} ${mir}
Rbit5 tap5 y5 'rk*2k'
Rterm tap5 vss 'rk*2k'
.ends git_hd_r2r_6b
