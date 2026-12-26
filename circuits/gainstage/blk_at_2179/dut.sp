* Adapted from Analog Circuits SKY130. analogtobi_2179, core. See docs/blocks.md.
.subckt blk_at_2179 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n12 vss ${nmos} ${width}
${prefix}2 n13 vin2 n12 vss ${nmos} ${width}
${prefix}3 n12 vb1 vss vss ${nmos} ${width}
${prefix}4 n13 n10 n9 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n8 vdd ${pmos} ${mir}
${prefix}6 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 n14 vdd ${pmos} ${mir}
${prefix}11 vb2 n11 vss vss ${nmos} ${width}
${prefix}12 n7 n11 vss vss ${nmos} ${width}
${prefix}13 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}14 n11 vb2 vdd vdd ${pmos} ${mir}
R15 n11 n7 10k
.ends blk_at_2179
