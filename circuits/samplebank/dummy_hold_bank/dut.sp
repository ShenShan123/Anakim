* Opposite-phase dummy transistors reduce turn-off charge.
.subckt dummy_hold_bank vclk1 vclk2 vdd vin1 vout1 vss
${prefix}n1 vout1 vclk1 vin1 vss ${nmos} ${width} M=2
${prefix}p1 vout1 vclk2 vin1 vdd ${pmos} ${mir} M=2
${prefix}nd vout1 vclk2 vout1 vss ${nmos} ${width}
${prefix}pd vout1 vclk1 vout1 vdd ${pmos} ${mir}
Chold vout1 vss 1p
.ends dummy_hold_bank
