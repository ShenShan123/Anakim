* Adapted from Analog Circuits SKY130. analogtobi_2130, core. See docs/blocks.md.
.subckt blk_at_2130 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n8 n12 ${pmos} ${mir}
${prefix}4 n11 vin1 n8 n12 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n13 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n10 vss vss ${nmos} ${width}
${prefix}13 n7 n10 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb2 vdd vdd ${pmos} ${mir}
R16 n10 n7 10k
.ends blk_at_2130
