* Adapted from Analog Circuits SKY130. analogtobi_2166, core. See docs/blocks.md.
.subckt blk_at_2166 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n12 vss ${nmos} ${width}
${prefix}2 n13 vin2 n12 vss ${nmos} ${width}
${prefix}3 n12 vb1 vss vss ${nmos} ${width}
${prefix}4 n13 n10 n8 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n7 vdd ${pmos} ${mir}
${prefix}6 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n11 vss vss ${nmos} ${width}
${prefix}12 n9 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n9 vdd vdd ${pmos} ${mir}
R14 vdd n11 10k
R15 vdd n9 10k
.ends blk_at_2166
