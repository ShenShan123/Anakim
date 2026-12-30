* T switch grounds its midpoint during hold.
.subckt shunted_hold_bank vclk1 vclk2 vdd vin1 vout1 vss
${prefix}n1 mid vclk1 vin1 vss ${nmos} ${width} M=2
${prefix}p1 mid vclk2 vin1 vdd ${pmos} ${mir} M=2
${prefix}n2 vout1 vclk1 mid vss ${nmos} ${width} M=2
${prefix}p2 vout1 vclk2 mid vdd ${pmos} ${mir} M=2
${prefix}ns mid vclk2 vss vss ${nmos} ${width}
Chold vout1 vss 1p
.ends shunted_hold_bank
