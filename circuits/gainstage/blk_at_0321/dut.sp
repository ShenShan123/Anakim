* Adapted from Analog Circuits SKY130. analogtobi_0321, core. See docs/blocks.md.
.subckt blk_at_0321 ib1 vdd vin1 vout1 vss
${prefix}1 n5 vin1 ib1 vss ${nmos} ${width}
${prefix}2 vout1 n6 ib1 vss ${nmos} ${width}
${prefix}3 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n5 vdd vdd ${pmos} ${mir}
R5 n6 vss 10k
R6 vout1 n6 10k
C7 vout1 vss 1p
.ends blk_at_0321
