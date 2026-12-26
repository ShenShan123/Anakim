* Adapted from Analog Circuits SKY130. analogtobi_2154, core. See docs/blocks.md.
.subckt blk_at_2154 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n14 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n11 n15 ${pmos} ${mir}
${prefix}4 n14 vin1 n11 n15 ${pmos} ${mir}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n9 vb2 vss ${nmos} ${width}
${prefix}11 n10 n7 n8 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n7 n7 n10 vss ${nmos} ${width}
${prefix}14 vb2 vb2 vss vss ${nmos} ${width}
${prefix}15 n13 n10 vss vss ${nmos} ${width}
${prefix}16 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
.ends blk_at_2154
