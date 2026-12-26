* Adapted from Analog Circuits SKY130. analogtobi_2153, core. See docs/blocks.md.
.subckt blk_at_2153 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 n10 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n7 n11 ${pmos} ${mir}
${prefix}4 n10 vin1 n7 n11 ${pmos} ${mir}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}11 vb2 n9 vdd vdd ${pmos} ${mir}
R12 n12 vss 10k
${prefix}13 vb2 vb2 vss vss ${nmos} ${width}
${prefix}14 n9 vb2 n12 vss ${nmos} ${width}
.ends blk_at_2153
