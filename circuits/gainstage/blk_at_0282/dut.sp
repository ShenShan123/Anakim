* Adapted from Analog Circuits SKY130. analogtobi_0282, core. See docs/blocks.md.
.subckt blk_at_0282 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 ib1 vss ${nmos} ${width}
${prefix}2 n6 vin1 ib1 vss ${nmos} ${width}
C3 vout1 vss 1p
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
.ends blk_at_0282
