* Adapted from Analog Circuits SKY130. analogtobi_1025, core. See docs/blocks.md.
.subckt blk_at_1025 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n12 n11 vdd ${pmos} ${mir}
${prefix}2 n6 n12 n10 vdd ${pmos} ${mir}
${prefix}3 n8 n12 n13 vdd ${pmos} ${mir}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
R9 n8 n12 10k
${prefix}10 vout1 n7 vss vss ${nmos} ${width}
${prefix}11 n12 n9 vss vss ${nmos} ${width}
${prefix}12 n5 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n7 n6 vss vss ${nmos} ${width}
${prefix}15 n6 n6 vss vss ${nmos} ${width}
${prefix}16 n11 vin1 n5 vss ${nmos} ${width}
${prefix}17 n10 vin2 n5 vss ${nmos} ${width}
C18 vout1 vss 1p
C19 vout1 n7 1p
.ends blk_at_1025
