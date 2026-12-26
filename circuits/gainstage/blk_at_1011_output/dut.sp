* Adapted from Analog Circuits SKY130. analogtobi_1011, output. See docs/blocks.md.
.subckt blk_at_1011_output vb1 vb2 vb3 vb4 vb5 vb6 vcm1 vdd vin1 vin2 vout1 vss
${prefix}1 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 n21 vcm1 n18 vdd ${pmos} ${mir}
${prefix}3 vss n13 n18 vdd ${pmos} ${mir}
${prefix}4 n17 vb2 n20 vdd ${pmos} ${mir}
${prefix}5 n16 vb2 n19 vdd ${pmos} ${mir}
${prefix}6 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 n20 vb1 vdd vdd ${pmos} ${mir}
R8 n17 n13 10k
R9 n13 n16 10k
${prefix}10 n23 n21 vss vss ${nmos} ${width}
${prefix}11 n16 vb5 n23 vss ${nmos} ${width}
${prefix}12 n22 n21 vss vss ${nmos} ${width}
${prefix}13 n17 vb5 n22 vss ${nmos} ${width}
${prefix}14 n15 vb3 vss vss ${nmos} ${width}
${prefix}15 n19 vin1 n15 vss ${nmos} ${width}
${prefix}16 n20 vin2 n15 vss ${nmos} ${width}
${prefix}17 n21 n21 vss vss ${nmos} ${width}
${prefix}18 n24 vb6 vss vss ${nmos} ${width}
${prefix}19 n25 vb6 vss vss ${nmos} ${width}
${prefix}20 n16 vb4 n25 vss ${nmos} ${width}
${prefix}21 n17 vb4 n24 vss ${nmos} ${width}
${prefix}22 vss n12 vout1 vss ${nmos} ${width}
${prefix}23 n12 n14 vdd vdd ${pmos} ${mir}
${prefix}24 n12 n14 vss vss ${nmos} ${width}
${prefix}25 vdd n12 vout1 vdd ${pmos} ${mir}
R26 n13 n14 10k
R27 n14 n12 10k
R28 n12 vout1 10k
.ends blk_at_1011_output
