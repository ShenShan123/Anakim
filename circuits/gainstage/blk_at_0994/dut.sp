* Adapted from Analog Circuits SKY130. analogtobi_0994, core. See docs/blocks.md.
.subckt blk_at_0994 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n6 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n5 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n5 vss vss ${nmos} ${width}
${prefix}6 n6 vin1 vss vss ${nmos} ${width}
${prefix}7 n5 vin1 vss vss ${nmos} ${width}
C8 n6 vin1 1p
C9 n5 vin1 1p
R10 vout1 vss 10k
.ends blk_at_0994
