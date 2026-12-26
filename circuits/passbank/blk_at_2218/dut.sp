* Adapted from Analog Circuits SKY130. analogtobi_2218, core. See docs/blocks.md.
.subckt blk_at_2218 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n19 n21 n14 n16 ${pmos} ${mir}
${prefix}2 n20 vref1 n14 n16 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb2 n18 vdd ${pmos} ${mir}
${prefix}5 n9 vb2 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n10 vss vss ${nmos} ${width}
${prefix}9 n19 n10 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n20 vss ${nmos} ${width}
${prefix}11 n9 n11 n19 vss ${nmos} ${width}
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
R22 n21 vss 10k
R23 vout1 n21 10k
C24 vout1 n13 1p
.ends blk_at_2218
