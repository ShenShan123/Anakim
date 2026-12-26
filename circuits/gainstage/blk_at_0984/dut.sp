* Adapted from Analog Circuits SKY130. analogtobi_0984, core. See docs/blocks.md.
.subckt blk_at_0984 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}2 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n10 n14 vdd ${pmos} ${mir}
${prefix}4 vout1 n10 n13 vdd ${pmos} ${mir}
${prefix}5 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n7 vdd vdd ${pmos} ${mir}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 n8 vb1 vss vss ${nmos} ${width}
${prefix}10 n12 vin2 n8 vss ${nmos} ${width}
${prefix}11 n11 n12 n8 vss ${nmos} ${width}
${prefix}12 vout1 n11 n12 vss ${nmos} ${width}
${prefix}13 n15 vin1 n8 vss ${nmos} ${width}
${prefix}14 n9 n15 n8 vss ${nmos} ${width}
${prefix}15 n7 n9 n15 vss ${nmos} ${width}
${prefix}16 n10 vb1 vss vss ${nmos} ${width}
.ends blk_at_0984
