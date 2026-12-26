* Adapted from Analog Circuits SKY130. analogtobi_2212, core. See docs/blocks.md.
.subckt blk_at_2212 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n16 n13 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n10 n16 vss ${nmos} ${width}
${prefix}4 n9 n10 n14 vss ${nmos} ${width}
${prefix}5 n17 vref1 n9 vss ${nmos} ${width}
${prefix}6 n15 n18 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n15 vdd ${pmos} ${mir}
${prefix}9 n9 vb3 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n19 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n19 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n11 n13 vb4 vss ${nmos} ${width}
${prefix}17 n13 vb4 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 n9 vout1 vout1 ${nmos} ${width}
R21 n12 vss 10k
R22 n18 vss 10k
R23 vout1 n18 10k
C24 vout1 n12 1p
.ends blk_at_2212
