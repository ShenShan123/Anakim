* Adapted from Analog Circuits SKY130. analogtobi_0979, core. See docs/blocks.md.
.subckt blk_at_0979 vb1 vdd vin1 vout1 vss
${prefix}1 n5 vb1 n6 vdd ${pmos} ${mir}
${prefix}2 vout1 vin1 vdd vdd ${pmos} ${mir}
${prefix}3 n6 vin1 vdd vdd ${pmos} ${mir}
${prefix}4 n7 vin1 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vss vss ${nmos} ${width}
${prefix}6 n5 n7 vss vss ${nmos} ${width}
${prefix}7 vout1 n5 vss vss ${nmos} ${width}
C8 vout1 n6 1p
.ends blk_at_0979
