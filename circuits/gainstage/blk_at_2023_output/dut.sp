* Adapted from Analog Circuits SKY130. analogtobi_2023, output. See docs/blocks.md.
.subckt blk_at_2023_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin2 n12 n16 ${pmos} ${mir}
${prefix}2 n14 vin1 n12 n16 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n15 n18 vss ${nmos} ${width}
${prefix}5 n14 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n14 vss vss ${nmos} ${width}
${prefix}7 n17 n14 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n10 n19 vss vss ${nmos} ${width}
${prefix}10 n19 n19 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 n19 n11 vdd vdd ${pmos} ${mir}
R14 vb2 vss 10k
${prefix}15 n11 n13 vb2 vss ${nmos} ${width}
${prefix}16 n13 vb2 vss vss ${nmos} ${width}
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}19 vss n7 vout1 vss ${nmos} ${width}
${prefix}20 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n7 n9 vss vss ${nmos} ${width}
${prefix}22 vdd n7 vout1 vdd ${pmos} ${mir}
R23 n8 n9 10k
R24 n9 n7 10k
R25 n7 vout1 10k
.ends blk_at_2023_output
