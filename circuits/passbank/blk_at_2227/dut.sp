* Adapted from Analog Circuits SKY130. analogtobi_2227, core. See docs/blocks.md.
.subckt blk_at_2227 vb1 vb2 vb3 vb4 vdd vin1 vout1 vref1 vss
${prefix}1 n19 n21 n14 n16 ${pmos} ${mir}
${prefix}2 n20 vref1 n14 n16 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}5 n10 vb3 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 vb2 vss vss ${nmos} ${width}
${prefix}9 n19 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n20 vss ${nmos} ${width}
${prefix}11 n10 n11 n19 vss ${nmos} ${width}
${prefix}12 n22 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n22 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb4 vss vss ${nmos} ${width}
${prefix}16 n9 vb4 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n12 vdd vdd ${pmos} ${mir}
R19 vb4 n9 10k
${prefix}20 vin1 n10 vout1 vout1 ${nmos} ${width}
R21 n13 vss 10k
R22 n21 vss 10k
R23 vout1 n21 10k
C24 vout1 n13 1p
.ends blk_at_2227
