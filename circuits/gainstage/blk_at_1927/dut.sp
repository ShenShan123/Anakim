* Adapted from Analog Circuits SKY130. analogtobi_1927, core. See docs/blocks.md.
.subckt blk_at_1927 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n13 vss ${nmos} ${width}
${prefix}2 n10 vin2 n13 vss ${nmos} ${width}
${prefix}3 n13 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vss vss ${nmos} ${width}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n8 vb1 vss ${nmos} ${width}
${prefix}11 n9 n6 n7 vss ${nmos} ${width}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 n6 n6 n9 vss ${nmos} ${width}
${prefix}14 vb1 vb1 vss vss ${nmos} ${width}
${prefix}15 n12 n9 vss vss ${nmos} ${width}
${prefix}16 n8 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n6 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n12 vdd vdd ${pmos} ${mir}
.ends blk_at_1927
