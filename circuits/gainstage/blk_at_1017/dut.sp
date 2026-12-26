* Adapted from Analog Circuits SKY130. analogtobi_1017, core. See docs/blocks.md.
.subckt blk_at_1017 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vdd vdd ${pmos} ${mir}
${prefix}2 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n5 vss vss ${nmos} ${width}
${prefix}5 vb1 n5 vss vss ${nmos} ${width}
${prefix}6 vout1 n5 vss vss ${nmos} ${width}
${prefix}7 n6 vin1 vb1 vss ${nmos} ${width}
C8 vout1 vss 1p
.ends blk_at_1017
