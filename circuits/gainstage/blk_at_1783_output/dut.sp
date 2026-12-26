* Adapted from Analog Circuits SKY130. analogtobi_1783, output. See docs/blocks.md.
.subckt blk_at_1783_output vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n18 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n18 vss ${nmos} ${width}
${prefix}4 n9 n13 n16 vss ${nmos} ${width}
${prefix}5 n19 vin1 n11 vss ${nmos} ${width}
${prefix}6 n17 vin2 n11 vss ${nmos} ${width}
${prefix}7 n11 n12 vss vss ${nmos} ${width}
${prefix}8 n15 vb2 n17 vdd ${pmos} ${mir}
${prefix}9 n9 vb2 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n13 n12 vss ${nmos} ${width}
${prefix}13 n12 n12 vss vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb3 vss vss ${nmos} ${width}
${prefix}16 vb3 vb3 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}19 vss n8 vout1 vss ${nmos} ${width}
${prefix}20 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n8 n10 vss vss ${nmos} ${width}
${prefix}22 vdd n8 vout1 vdd ${pmos} ${mir}
R23 n9 n10 10k
R24 n10 n8 10k
R25 n8 vout1 10k
.ends blk_at_1783_output
