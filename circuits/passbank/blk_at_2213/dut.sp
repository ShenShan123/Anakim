* Adapted from Analog Circuits SKY130. analogtobi_2213, core. See docs/blocks.md.
.subckt blk_at_2213 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n17 n13 vss vss ${nmos} ${width}
${prefix}2 n15 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n10 n17 vss ${nmos} ${width}
${prefix}4 n9 n10 n15 vss ${nmos} ${width}
${prefix}5 n18 vref1 n9 vss ${nmos} ${width}
${prefix}6 n16 n19 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}9 n9 vb3 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n20 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb4 n11 vdd vdd ${pmos} ${mir}
R17 n14 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n11 vb4 n14 vss ${nmos} ${width}
${prefix}20 vin1 n9 vout1 vout1 ${nmos} ${width}
R21 n12 vss 10k
R22 n19 vss 10k
R23 vout1 n19 10k
C24 vout1 n12 1p
.ends blk_at_2213
