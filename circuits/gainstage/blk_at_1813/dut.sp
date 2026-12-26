* Adapted from Analog Circuits SKY130. analogtobi_1813, core. See docs/blocks.md.
.subckt blk_at_1813 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 vout1 n13 vss vss ${nmos} ${width}
${prefix}3 n12 vin1 n11 vss ${nmos} ${width}
${prefix}4 n9 vin2 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n6 n6 vss vss ${nmos} ${width}
${prefix}13 n10 n6 vss vss ${nmos} ${width}
${prefix}14 n8 vb1 n10 vss ${nmos} ${width}
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}17 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}18 vb1 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1813
