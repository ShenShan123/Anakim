* Adapted from Analog Circuits SKY130. analogtobi_2010, core. See docs/blocks.md.
.subckt blk_at_2010 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n12 n15 ${pmos} ${mir}
${prefix}2 n13 vin1 n12 n15 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n8 n11 vss ${nmos} ${width}
${prefix}11 n9 n6 n7 vss ${nmos} ${width}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 n6 n6 n9 vss ${nmos} ${width}
${prefix}14 n11 n11 vss vss ${nmos} ${width}
${prefix}15 vb1 n9 vss vss ${nmos} ${width}
${prefix}16 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 vb1 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2010
