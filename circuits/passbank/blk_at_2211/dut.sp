* Adapted from Analog Circuits SKY130. analogtobi_2211, core. See docs/blocks.md.
.subckt blk_at_2211 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n15 n12 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n9 n15 vss ${nmos} ${width}
${prefix}4 n8 n9 n13 vss ${nmos} ${width}
${prefix}5 n16 vref1 n8 vss ${nmos} ${width}
${prefix}6 n14 n18 n8 vss ${nmos} ${width}
${prefix}7 n8 vb2 vss vss ${nmos} ${width}
${prefix}8 n12 vb3 n14 vdd ${pmos} ${mir}
${prefix}9 n8 vb3 n16 vdd ${pmos} ${mir}
${prefix}10 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n19 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n19 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
R15 vdd n17 10k
R16 n10 vss 10k
${prefix}17 n10 n10 n17 vdd ${pmos} ${mir}
${prefix}18 vin1 n8 vout1 vout1 ${nmos} ${width}
R19 n11 vss 10k
R20 n18 vss 10k
R21 vout1 n18 10k
C22 vout1 n11 1p
.ends blk_at_2211
