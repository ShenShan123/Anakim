* Adapted from Analog Circuits SKY130. analogtobi_2230, core. See docs/blocks.md.
.subckt blk_at_2230 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n18 n20 n13 n15 ${pmos} ${mir}
${prefix}2 n19 vref1 n13 n15 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb3 n17 vdd ${pmos} ${mir}
${prefix}5 n9 vb3 n16 vdd ${pmos} ${mir}
${prefix}6 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n19 vb2 vss vss ${nmos} ${width}
${prefix}9 n18 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n10 n19 vss ${nmos} ${width}
${prefix}11 n9 n10 n18 vss ${nmos} ${width}
${prefix}12 n21 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n21 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n11 n13 vb4 vss ${nmos} ${width}
${prefix}17 n13 vb4 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 n9 vout1 vout1 ${nmos} ${width}
R21 n12 vss 10k
R22 n20 vss 10k
R23 vout1 n20 10k
C24 vout1 n12 1p
.ends blk_at_2230
