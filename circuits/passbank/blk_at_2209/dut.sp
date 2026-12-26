* Adapted from Analog Circuits SKY130. analogtobi_2209, core. See docs/blocks.md.
.subckt blk_at_2209 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n17 n14 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n11 n17 vss ${nmos} ${width}
${prefix}4 n10 n11 n15 vss ${nmos} ${width}
${prefix}5 n18 vref1 n10 vss ${nmos} ${width}
${prefix}6 n16 n19 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n16 vdd ${pmos} ${mir}
${prefix}9 n10 vb3 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n20 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb4 vss vss ${nmos} ${width}
${prefix}16 n9 vb4 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n12 vdd vdd ${pmos} ${mir}
R19 vb4 n9 10k
${prefix}20 vin1 n10 vout1 vout1 ${nmos} ${width}
R21 n13 vss 10k
R22 n19 vss 10k
R23 vout1 n19 10k
C24 vout1 n13 1p
.ends blk_at_2209
