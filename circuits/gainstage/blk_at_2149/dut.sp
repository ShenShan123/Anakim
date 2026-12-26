* Adapted from Analog Circuits SKY130. analogtobi_2149, core. See docs/blocks.md.
.subckt blk_at_2149 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n8 n12 ${pmos} ${mir}
${prefix}4 n11 vin1 n8 n12 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 vb2 vss vss ${nmos} ${width}
${prefix}11 n7 vb2 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 n10 vdd vdd ${pmos} ${mir}
R14 vb2 n7 10k
.ends blk_at_2149
