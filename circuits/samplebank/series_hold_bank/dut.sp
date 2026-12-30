* Two series transmission gates with a midpoint bleed.
.subckt series_hold_bank vclk1 vclk2 vdd vin1 vout1 vss
${prefix}n1 mid vclk1 vin1 vss ${nmos} ${width} M=2
${prefix}p1 mid vclk2 vin1 vdd ${pmos} ${mir} M=2
${prefix}n2 vout1 vclk1 mid vss ${nmos} ${width} M=2
${prefix}p2 vout1 vclk2 mid vdd ${pmos} ${mir} M=2
Rmid mid vss 100meg
Chold vout1 vss 1p
.ends series_hold_bank
