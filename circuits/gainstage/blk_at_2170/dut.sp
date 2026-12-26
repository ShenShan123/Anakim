* Adapted from Analog Circuits SKY130. analogtobi_2170, core. See docs/blocks.md.
.subckt blk_at_2170 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n12 vss ${nmos} ${width}
${prefix}2 n14 vin2 n12 vss ${nmos} ${width}
${prefix}3 n12 vb1 vss vss ${nmos} ${width}
${prefix}4 n14 n10 n9 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n8 vdd ${pmos} ${mir}
${prefix}6 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
R11 n11 vss 10k
${prefix}12 vb3 n13 n11 vss ${nmos} ${width}
${prefix}13 n13 n11 vss vss ${nmos} ${width}
${prefix}14 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb3 vdd vdd ${pmos} ${mir}
.ends blk_at_2170
