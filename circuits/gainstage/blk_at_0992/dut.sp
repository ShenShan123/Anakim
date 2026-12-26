* Adapted from Analog Circuits SKY130. analogtobi_0992, core. See docs/blocks.md.
.subckt blk_at_0992 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n5 n8 vdd ${pmos} ${mir}
${prefix}2 n10 n5 n6 vdd ${pmos} ${mir}
${prefix}3 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n11 vss vss ${nmos} ${width}
${prefix}8 n5 n11 vss vss ${nmos} ${width}
${prefix}9 n7 n11 vss vss ${nmos} ${width}
${prefix}10 n12 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 vout1 n10 n12 vss ${nmos} ${width}
${prefix}13 n10 n10 n9 vss ${nmos} ${width}
${prefix}14 n8 vin2 n7 vss ${nmos} ${width}
${prefix}15 n6 vin1 n7 vss ${nmos} ${width}
C16 vout1 vss 1p
.ends blk_at_0992
