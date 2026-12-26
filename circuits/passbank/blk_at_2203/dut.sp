* Adapted from Analog Circuits SKY130. analogtobi_2203, core. See docs/blocks.md.
.subckt blk_at_2203 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n16 n13 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n10 n16 vss ${nmos} ${width}
${prefix}4 n8 n10 n14 vss ${nmos} ${width}
${prefix}5 n17 vref1 n8 vss ${nmos} ${width}
${prefix}6 n15 n18 n8 vss ${nmos} ${width}
${prefix}7 n8 n9 vss vss ${nmos} ${width}
${prefix}8 n13 vb2 n15 vdd ${pmos} ${mir}
${prefix}9 n8 vb2 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 n9 vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vb3 vss 10k
${prefix}16 n11 n13 vb3 vss ${nmos} ${width}
${prefix}17 n13 vb3 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 n8 vout1 vout1 ${nmos} ${width}
R21 n12 vss 10k
R22 n18 vss 10k
R23 vout1 n18 10k
C24 vout1 n12 1p
.ends blk_at_2203
