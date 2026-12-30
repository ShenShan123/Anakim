* Low-pass input network ahead of the sampling switch.
.subckt filtered_hold_bank vclk1 vclk2 vdd vin1 vout1 vss
Rin vin1 front 2k
Cin front vss 500f
${prefix}n1 vout1 vclk1 front vss ${nmos} ${width} M=2
${prefix}p1 vout1 vclk2 front vdd ${pmos} ${mir} M=2
Chold vout1 vss 1p
.ends filtered_hold_bank
