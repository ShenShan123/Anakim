* Adapted from Analog Circuits SKY130. analogtobi_1789, output. See docs/blocks.md.
.subckt blk_at_1789_output vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n18 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n18 vss ${nmos} ${width}
${prefix}4 n10 n13 n16 vss ${nmos} ${width}
${prefix}5 n19 vin1 n12 vss ${nmos} ${width}
${prefix}6 n17 vin2 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n17 vdd ${pmos} ${mir}
${prefix}9 n10 vb3 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n20 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}19 vss n9 vout1 vss ${nmos} ${width}
${prefix}20 n9 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n9 n11 vss vss ${nmos} ${width}
${prefix}22 vdd n9 vout1 vdd ${pmos} ${mir}
R23 n10 n11 10k
R24 n11 n9 10k
R25 n9 vout1 10k
.ends blk_at_1789_output
