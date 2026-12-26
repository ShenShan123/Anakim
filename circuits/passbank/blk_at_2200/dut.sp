* Adapted from Analog Circuits SKY130. analogtobi_2200, core. See docs/blocks.md.
.subckt blk_at_2200 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n17 n14 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n11 n17 vss ${nmos} ${width}
${prefix}4 n9 n11 n15 vss ${nmos} ${width}
${prefix}5 n18 vref1 n9 vss ${nmos} ${width}
${prefix}6 n16 n19 n9 vss ${nmos} ${width}
${prefix}7 n9 n10 vss vss ${nmos} ${width}
${prefix}8 n14 vb2 n16 vdd ${pmos} ${mir}
${prefix}9 n9 vb2 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb3 vss vss ${nmos} ${width}
${prefix}16 n8 vb3 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n12 vdd vdd ${pmos} ${mir}
R19 vb3 n8 10k
${prefix}20 vin1 n9 vout1 vout1 ${nmos} ${width}
R21 n13 vss 10k
R22 n19 vss 10k
R23 vout1 n19 10k
C24 vout1 n13 1p
.ends blk_at_2200
