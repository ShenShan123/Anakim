* Adapted from Analog Circuits SKY130. analogtobi_1814, output. See docs/blocks.md.
.subckt blk_at_1814_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n8 n16 vss vss ${nmos} ${width}
${prefix}3 n15 vin1 n14 vss ${nmos} ${width}
${prefix}4 n12 vin2 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n13 vss vss ${nmos} ${width}
${prefix}15 n13 n13 vss vss ${nmos} ${width}
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n11 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}19 vss n7 vout1 vss ${nmos} ${width}
${prefix}20 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n7 n9 vss vss ${nmos} ${width}
${prefix}22 vdd n7 vout1 vdd ${pmos} ${mir}
R23 n8 n9 10k
R24 n9 n7 10k
R25 n7 vout1 10k
.ends blk_at_1814_output
