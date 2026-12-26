* Adapted from Analog Circuits SKY130. analogtobi_0980, core. See docs/blocks.md.
.subckt blk_at_0980 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n11 n6 n10 vdd ${pmos} ${mir}
${prefix}2 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n6 n7 vdd ${pmos} ${mir}
${prefix}4 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
C7 vout1 vss 1p
C8 n9 vss 1p
C9 vout1 n11 1p
${prefix}10 vout1 ib1 vss vss ${nmos} ${width}
${prefix}11 ib1 ib1 vss vss ${nmos} ${width}
${prefix}12 n6 ib1 vss vss ${nmos} ${width}
${prefix}13 n8 ib1 vss vss ${nmos} ${width}
${prefix}14 n10 vin1 n8 vss ${nmos} ${width}
${prefix}15 n9 vin2 n8 vss ${nmos} ${width}
.ends blk_at_0980
