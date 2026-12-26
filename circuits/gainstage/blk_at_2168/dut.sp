* Adapted from Analog Circuits SKY130. analogtobi_2168, core. See docs/blocks.md.
.subckt blk_at_2168 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n13 vss ${nmos} ${width}
${prefix}2 n14 vin2 n13 vss ${nmos} ${width}
${prefix}3 n13 vb1 vss vss ${nmos} ${width}
${prefix}4 n14 n11 n10 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n9 vdd ${pmos} ${mir}
${prefix}6 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n12 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 vb3 n12 vss vss ${nmos} ${width}
${prefix}12 n8 n12 vss vss ${nmos} ${width}
${prefix}13 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n12 vb3 vdd vdd ${pmos} ${mir}
R15 n12 n8 10k
.ends blk_at_2168
