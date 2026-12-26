* Adapted from Analog Circuits SKY130. analogtobi_2154, output. See docs/blocks.md.
.subckt blk_at_2154_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n17 vss vss ${nmos} ${width}
${prefix}2 n17 n17 vss vss ${nmos} ${width}
${prefix}3 n8 vin2 n14 n18 ${pmos} ${mir}
${prefix}4 n17 vin1 n14 n18 ${pmos} ${mir}
${prefix}5 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}6 n15 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n16 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n12 vb2 vss ${nmos} ${width}
${prefix}11 n13 n10 n11 vss ${nmos} ${width}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n10 n10 n13 vss ${nmos} ${width}
${prefix}14 vb2 vb2 vss vss ${nmos} ${width}
${prefix}15 n16 n13 vss vss ${nmos} ${width}
${prefix}16 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}17 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}20 vss n7 vout1 vss ${nmos} ${width}
${prefix}21 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n9 vss vss ${nmos} ${width}
${prefix}23 vdd n7 vout1 vdd ${pmos} ${mir}
R24 n8 n9 10k
R25 n9 n7 10k
R26 n7 vout1 10k
.ends blk_at_2154_output
