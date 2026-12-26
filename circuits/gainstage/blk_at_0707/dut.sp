* Adapted from Analog Circuits SKY130. analogtobi_0707, core. See docs/blocks.md.
.subckt blk_at_0707 vb1 vb2 vdd vin1 vout1 vss
C1 n6 vout1 1p
${prefix}2 n6 vb2 vin1 vss ${nmos} ${width}
${prefix}3 vout1 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_0707
