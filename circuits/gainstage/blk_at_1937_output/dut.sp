* Adapted from Analog Circuits SKY130. analogtobi_1937, output. See docs/blocks.md.
.subckt blk_at_1937_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin1 n14 vss ${nmos} ${width}
${prefix}2 n10 vin2 n14 vss ${nmos} ${width}
${prefix}3 n14 n11 vss vss ${nmos} ${width}
${prefix}4 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vss vss ${nmos} ${width}
${prefix}7 n10 n15 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vss vss ${nmos} ${width}
${prefix}9 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n13 vss vss ${nmos} ${width}
${prefix}15 n13 n13 vss vss ${nmos} ${width}
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n12 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}19 vss n7 vout1 vss ${nmos} ${width}
${prefix}20 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n7 n9 vss vss ${nmos} ${width}
${prefix}22 vdd n7 vout1 vdd ${pmos} ${mir}
R23 n8 n9 10k
R24 n9 n7 10k
R25 n7 vout1 10k
.ends blk_at_1937_output
