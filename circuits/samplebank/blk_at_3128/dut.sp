* Adapted from Analog Circuits SKY130. analogtobi_3128, core. See docs/blocks.md.
.subckt blk_at_3128 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n15 vss vss ${nmos} ${width}
${prefix}6 n13 vss n12 vss ${nmos} ${width}
${prefix}7 n11 n11 n12 vss ${nmos} ${width}
${prefix}8 n12 n8 vss vss ${nmos} ${width}
${prefix}9 vout1 n15 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 n9 vss vss ${nmos} ${width}
${prefix}12 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 n9 vss 10k
${prefix}15 vb2 n11 n9 vss ${nmos} ${width}
${prefix}16 n11 n9 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}20 n10 vclk2 n11 vss ${nmos} ${width}
C21 n11 vout1 1p
C22 n10 vss 1p
.ends blk_at_3128
