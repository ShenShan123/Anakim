* Adapted from Analog Circuits SKY130. analogtobi_3294, core. See docs/blocks.md.
.subckt blk_at_3294 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n14 n9 n13 ${pmos} ${mir}
${prefix}4 n10 vss n9 n13 ${pmos} ${mir}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n11 n10 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 n7 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n8 vdd vdd ${pmos} ${mir}
R14 vdd n15 10k
R15 n8 vss 10k
${prefix}16 n8 n8 n15 vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}18 n13 vclk2 n14 vss ${nmos} ${width}
${prefix}19 n13 vclk1 vss vss ${nmos} ${width}
${prefix}20 n12 vclk2 vss vss ${nmos} ${width}
C21 n14 vout1 1p
C22 n13 n12 1p
.ends blk_at_3294
