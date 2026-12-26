* Adapted from Analog Circuits SKY130. analogtobi_2204, core. See docs/blocks.md.
.subckt blk_at_2204 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n17 n13 vss vss ${nmos} ${width}
${prefix}2 n15 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n10 n17 vss ${nmos} ${width}
${prefix}4 n8 n10 n15 vss ${nmos} ${width}
${prefix}5 n18 vref1 n8 vss ${nmos} ${width}
${prefix}6 n16 n19 n8 vss ${nmos} ${width}
${prefix}7 n8 n9 vss vss ${nmos} ${width}
${prefix}8 n13 vb2 n16 vdd ${pmos} ${mir}
${prefix}9 n8 vb2 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n11 vdd vdd ${pmos} ${mir}
R17 n14 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n11 vb3 n14 vss ${nmos} ${width}
${prefix}20 vin1 n8 vout1 vout1 ${nmos} ${width}
R21 n12 vss 10k
R22 n19 vss 10k
R23 vout1 n19 10k
C24 vout1 n12 1p
.ends blk_at_2204
