* Split the storage capacitor around a series settling resistor.
.subckt split_hold_bank vclk1 vclk2 vdd vin1 vout1 vss
${prefix}n1 mid vclk1 vin1 vss ${nmos} ${width} M=2
${prefix}p1 mid vclk2 vin1 vdd ${pmos} ${mir} M=2
Cmid mid vss 500f
Rtrack mid vout1 1k
Chold vout1 vss 1p
.ends split_hold_bank
