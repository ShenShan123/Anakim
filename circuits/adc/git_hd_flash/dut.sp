* Buffered smooth three-bit thermometer ADC
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_flash vin out vdd vss
R1 vss r1 'rk*1k'
E1 x1 vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r1)/vd))'
C1 t1 vss 100f
${prefix}h3_0 h3_6 h3_7 vdd vdd ${pmos} ${width}
${prefix}h3_1 vdd h3_8 h3_7 vdd ${pmos} ${width}
${prefix}h3_2 vdd h3_6 t1 vdd ${pmos} ${width}
${prefix}h3_3 h3_8 x1 vdd vdd ${pmos} ${width}
${prefix}h3_4 h3_6 h3_7 vss vss ${nmos} ${width}
${prefix}h3_5 vss h3_8 h3_7 vss ${nmos} ${width}
${prefix}h3_6 vss h3_6 t1 vss ${nmos} ${width}
${prefix}h3_7 h3_8 x1 vss vss ${nmos} ${width}
R2 r1 r2 'rk*1k'
E2 x2 vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r2)/vd))'
C2 t2 vss 100f
${prefix}h14_0 h14_6 h14_7 vdd vdd ${pmos} ${width}
${prefix}h14_1 vdd h14_8 h14_7 vdd ${pmos} ${width}
${prefix}h14_2 vdd h14_6 t2 vdd ${pmos} ${width}
${prefix}h14_3 h14_8 x2 vdd vdd ${pmos} ${width}
${prefix}h14_4 h14_6 h14_7 vss vss ${nmos} ${width}
${prefix}h14_5 vss h14_8 h14_7 vss ${nmos} ${width}
${prefix}h14_6 vss h14_6 t2 vss ${nmos} ${width}
${prefix}h14_7 h14_8 x2 vss vss ${nmos} ${width}
R3 r2 r3 'rk*1k'
E3 x3 vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r3)/vd))'
C3 t3 vss 100f
${prefix}h25_0 h25_6 h25_7 vdd vdd ${pmos} ${width}
${prefix}h25_1 vdd h25_8 h25_7 vdd ${pmos} ${width}
${prefix}h25_2 vdd h25_6 t3 vdd ${pmos} ${width}
${prefix}h25_3 h25_8 x3 vdd vdd ${pmos} ${width}
${prefix}h25_4 h25_6 h25_7 vss vss ${nmos} ${width}
${prefix}h25_5 vss h25_8 h25_7 vss ${nmos} ${width}
${prefix}h25_6 vss h25_6 t3 vss ${nmos} ${width}
${prefix}h25_7 h25_8 x3 vss vss ${nmos} ${width}
R4 r3 r4 'rk*1k'
E4 x4 vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r4)/vd))'
C4 t4 vss 100f
${prefix}h36_0 h36_6 h36_7 vdd vdd ${pmos} ${width}
${prefix}h36_1 vdd h36_8 h36_7 vdd ${pmos} ${width}
${prefix}h36_2 vdd h36_6 t4 vdd ${pmos} ${width}
${prefix}h36_3 h36_8 x4 vdd vdd ${pmos} ${width}
${prefix}h36_4 h36_6 h36_7 vss vss ${nmos} ${width}
${prefix}h36_5 vss h36_8 h36_7 vss ${nmos} ${width}
${prefix}h36_6 vss h36_6 t4 vss ${nmos} ${width}
${prefix}h36_7 h36_8 x4 vss vss ${nmos} ${width}
R5 r4 r5 'rk*1k'
E5 x5 vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r5)/vd))'
C5 t5 vss 100f
${prefix}h47_0 h47_6 h47_7 vdd vdd ${pmos} ${width}
${prefix}h47_1 vdd h47_8 h47_7 vdd ${pmos} ${width}
${prefix}h47_2 vdd h47_6 t5 vdd ${pmos} ${width}
${prefix}h47_3 h47_8 x5 vdd vdd ${pmos} ${width}
${prefix}h47_4 h47_6 h47_7 vss vss ${nmos} ${width}
${prefix}h47_5 vss h47_8 h47_7 vss ${nmos} ${width}
${prefix}h47_6 vss h47_6 t5 vss ${nmos} ${width}
${prefix}h47_7 h47_8 x5 vss vss ${nmos} ${width}
R6 r5 r6 'rk*1k'
E6 x6 vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r6)/vd))'
C6 t6 vss 100f
${prefix}h58_0 h58_6 h58_7 vdd vdd ${pmos} ${width}
${prefix}h58_1 vdd h58_8 h58_7 vdd ${pmos} ${width}
${prefix}h58_2 vdd h58_6 t6 vdd ${pmos} ${width}
${prefix}h58_3 h58_8 x6 vdd vdd ${pmos} ${width}
${prefix}h58_4 h58_6 h58_7 vss vss ${nmos} ${width}
${prefix}h58_5 vss h58_8 h58_7 vss ${nmos} ${width}
${prefix}h58_6 vss h58_6 t6 vss ${nmos} ${width}
${prefix}h58_7 h58_8 x6 vss vss ${nmos} ${width}
R7 r6 r7 'rk*1k'
E7 x7 vss vol='0.5*v(vdd)*(1+tanh(slope*v(vin,r7)/vd))'
C7 t7 vss 100f
${prefix}h69_0 h69_6 h69_7 vdd vdd ${pmos} ${width}
${prefix}h69_1 vdd h69_8 h69_7 vdd ${pmos} ${width}
${prefix}h69_2 vdd h69_6 t7 vdd ${pmos} ${width}
${prefix}h69_3 h69_8 x7 vdd vdd ${pmos} ${width}
${prefix}h69_4 h69_6 h69_7 vss vss ${nmos} ${width}
${prefix}h69_5 vss h69_8 h69_7 vss ${nmos} ${width}
${prefix}h69_6 vss h69_6 t7 vss ${nmos} ${width}
${prefix}h69_7 h69_8 x7 vss vss ${nmos} ${width}
R8 r7 vdd 'rk*1k'
Ecode out vss vol='(v(t1)+v(t2)+v(t3)+v(t4)+v(t5)+v(t6)+v(t7))/8'
.ends git_hd_flash
