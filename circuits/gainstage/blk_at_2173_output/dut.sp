* Adapted from Analog Circuits SKY130. analogtobi_2173, output. See docs/blocks.md.
.subckt blk_at_2173_output vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n9 vin1 n15 vss ${nmos} ${width}
${prefix}2 n16 vin2 n15 vss ${nmos} ${width}
${prefix}3 n15 vb1 vss vss ${nmos} ${width}
${prefix}4 n16 n13 n12 vdd ${pmos} ${mir}
${prefix}5 n9 n13 n11 vdd ${pmos} ${mir}
${prefix}6 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n14 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n11 vss vss ${nmos} ${width}
${prefix}12 n17 n11 vss vss ${nmos} ${width}
${prefix}13 vb3 n14 n17 vss ${nmos} ${width}
${prefix}14 n14 n14 vss vss ${nmos} ${width}
${prefix}15 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 vss n8 vout1 vss ${nmos} ${width}
${prefix}19 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}20 n8 n10 vss vss ${nmos} ${width}
${prefix}21 vdd n8 vout1 vdd ${pmos} ${mir}
R22 n9 n10 10k
R23 n10 n8 10k
R24 n8 vout1 10k
.ends blk_at_2173_output
