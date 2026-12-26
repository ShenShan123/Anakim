* Adapted from Analog Circuits SKY130. analogtobi_1944, core. See docs/blocks.md.
.subckt blk_at_1944 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n13 vss ${nmos} ${width}
${prefix}2 n12 vin2 n13 vss ${nmos} ${width}
${prefix}3 n13 n10 vss vss ${nmos} ${width}
${prefix}4 n12 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vss vss ${nmos} ${width}
${prefix}9 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n8 vb1 vss ${nmos} ${width}
${prefix}11 n9 n6 n7 vss ${nmos} ${width}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 n6 n6 n9 vss ${nmos} ${width}
${prefix}14 vb1 vb1 vss vss ${nmos} ${width}
${prefix}15 n11 n9 vss vss ${nmos} ${width}
${prefix}16 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}17 n6 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_1944
