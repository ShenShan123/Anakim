* Adapted from Analog Circuits SKY130. analogtobi_2036, core. See docs/blocks.md.
.subckt blk_at_2036 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n7 vin1 n14 vss ${nmos} ${width}
${prefix}3 n11 vin2 n14 vss ${nmos} ${width}
${prefix}4 n14 n12 vss vss ${nmos} ${width}
${prefix}5 n7 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n9 vb1 vss ${nmos} ${width}
${prefix}12 n10 n6 n8 vss ${nmos} ${width}
${prefix}13 n9 n9 n8 vss ${nmos} ${width}
${prefix}14 n6 n6 n10 vss ${nmos} ${width}
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n13 n10 vss vss ${nmos} ${width}
${prefix}17 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}18 n6 n13 vdd vdd ${pmos} ${mir}
${prefix}19 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}20 n13 n13 vdd vdd ${pmos} ${mir}
.ends blk_at_2036
