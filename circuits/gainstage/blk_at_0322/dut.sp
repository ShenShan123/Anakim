* Adapted from Analog Circuits SKY130. analogtobi_0322, core. See docs/blocks.md.
.subckt blk_at_0322 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 n6 ib1 vss ${nmos} ${width}
${prefix}2 n5 vin1 ib1 vss ${nmos} ${width}
${prefix}3 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n5 vdd vdd ${pmos} ${mir}
C5 vout1 n6 1p
C6 n6 vss 1p
.ends blk_at_0322
