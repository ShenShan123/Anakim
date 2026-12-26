* Adapted from Analog Circuits SKY130. analogtobi_2892, core. See docs/blocks.md.
.subckt blk_at_2892 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 n9 n13 ${pmos} ${mir}
${prefix}2 n11 vss n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n7 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n17 n8 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
R14 vdd n8 10k
${prefix}15 n16 n8 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vss vss ${nmos} ${width}
${prefix}17 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}18 n8 n16 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}20 n9 vclk2 n10 vss ${nmos} ${width}
C21 n10 vout1 1p
C22 n9 vss 1p
.ends blk_at_2892
